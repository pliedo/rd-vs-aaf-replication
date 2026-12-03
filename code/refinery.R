# Margins are in 2025 USD per 100 kg of feed. Index all price matrices by month, then path.
soybean_oil_price <- function(dates) {
  soy <- read.csv("data/usda_soybean_oil_prices.csv")
  start <- as.Date(soy$marketing_year_start)
  end <- as.Date(soy$marketing_year_end)
  gdp <- read.csv("data/aeo2026_gdp_price_index.csv")
  stopifnot(all(diff(start) > 0), all(start[-1] == head(end, -1) + 1),
            all(dates >= min(start)), !anyDuplicated(gdp$calendar_year))
  # After the projection ends, fix both the nominal quote and the deflator at September 2036.
  effective_date <- pmin(dates, max(end))
  my <- findInterval(as.numeric(effective_date), as.numeric(start))
  index <- gdp$gdp_chain_price_index_2012_eq_1
  real <- soy$nominal_usd_per_lb[my] * index[match(2025L, gdp$calendar_year)] /
    index[match(as.integer(format(effective_date, "%Y")), gdp$calendar_year)]
  stopifnot(all(is.finite(real)), all(real > 0))
  real
}

build_refineries <- function(sim, inputs, p) {
  lb_per_kg <- 1 / 0.45359237
  us_gal_per_m3 <- 1000 / 3.785411784
  quantities <- function(h) {
    data.frame(setting = h$operating_setting, aaf = h$jet_kg * us_gal_per_m3 / p$aaf_density,
               rd = h$rd_kg * us_gal_per_m3 / p$rd_density,
               naphtha = h$naphtha_kg * us_gal_per_m3 / p$naphtha_density,
               hydrogen_cost = h$hydrogen_kg * lb_per_kg * p$hydrogen_price)
  }
  stopifnot(all(inputs$flexible_joint$feed_kg == p$feed_basis),
            inputs$specialized$feed_kg == p$feed_basis, inputs$specialized$jet_kg == 0)
  q <- quantities(inputs$flexible_joint)
  q_rd <- quantities(inputs$specialized)
  feed_cost <- soybean_oil_price(sim$dates) * p$feed_basis * lb_per_kg
  margin <- function(row) {
    row$aaf * sim$prices$jet + row$rd * sim$prices$diesel + row$naphtha * sim$prices$gasoline -
      feed_cost - row$hydrogen_cost
  }
  fixed <- match(inputs$fixed_joint$operating_setting, q$setting)
  stopifnot(!is.na(fixed), all(q$aaf > 0), q_rd$rd > 0)
  list(joint = lapply(seq_len(nrow(q)), function(i) margin(q[i, ])),
       specialized = margin(q_rd), q = q, q_rd = q_rd, fixed = fixed,
       w = (1 + p$annual_discount_rate)^(-(seq_along(sim$dates) - 1) / 12),
       path_id = sim$path_id)
}

# Solve on each path. At every trial rate, take the maximum across settings in each month.
# A positive AAF yield in every joint setting guarantees a unique signed parity rate.
solve_support <- function(model, objective = c("parity", "break_even"), rd_rate = 0,
                          naphtha_rate = 0, paid = rep(TRUE, length(model$w)), target = 0) {
  objective <- match.arg(objective)
  w <- model$w
  weight <- w / sum(w)
  q <- model$q
  spec <- model$q_rd
  common <- objective == "break_even"
  stopifnot(is.logical(paid), length(paid) == length(w), any(paid), !anyNA(paid),
            is.finite(target), is.finite(rd_rate), is.finite(naphtha_rate))
  eligible <- if (common) q$aaf + q$rd else q$aaf
  # For parity the comparator receives the same fixed RD and naphtha rates.
  comparator <- if (common) 0 else model$specialized + rd_rate * spec$rd + naphtha_rate * spec$naphtha
  intercept <- lapply(seq_len(nrow(q)), function(j)
    model$joint[[j]] + rd_rate * q$rd[j] + naphtha_rate * q$naphtha[j] - comparator)
  slope <- outer(as.numeric(paid), eligible)
  min_slope <- sum(weight[paid]) * min(eligible)
  stopifnot(min_slope > 0)
  months <- seq_along(w)
  solve_path <- function(id) {
    base <- vapply(intercept, function(m) m[, id], numeric(length(w)))
    gap <- function(x) {
      values <- base + x * slope
      chosen <- max.col(values, ties.method = "first")
      sum(weight * values[cbind(months, chosen)]) - target
    }
    zero <- gap(0)
    if (abs(zero) < 1e-12 || (common && zero > 0)) {
      rate <- 0
    } else {
      # The pathwise discounted slope is at least min_slope, even when the winner changes.
      bound <- -zero / min_slope - sign(zero) * 1e-7
      interval <- sort(c(0, bound))
      rate <- uniroot(gap, interval, tol = 1e-10)$root
    }
    values <- base + rate * slope
    chosen <- max.col(values, ties.method = "first")
    residual <- sum(weight * values[cbind(months, chosen)]) - target
    stopifnot(if (common && rate == 0) residual >= -1e-8 else abs(residual) < 1e-7)
    eligible_pv <- sum(w * paid * eligible[chosen])
    payments <- rate * eligible_pv + sum(w * (rd_rate * q$rd[chosen] +
                                               naphtha_rate * q$naphtha[chosen]))
    c(rate = rate, mean_aaf_gal = mean(q$aaf[chosen]), mean_rd_gal = mean(q$rd[chosen]),
      mean_naphtha_gal = mean(q$naphtha[chosen]), away_from_fixed_share = mean(chosen != model$fixed),
      discounted_paid_eligible_gal = eligible_pv, discounted_joint_payments_usd = payments,
      attained_minus_target_usd_per_batch = residual)
  }
  solutions <- t(vapply(seq_along(model$path_id), solve_path, numeric(8)))
  data.frame(path_id = model$path_id, solutions, row.names = NULL)
}

# Samples supplied to the common histogram and volatility reports.
rate_sample <- function(path_id, experiment, scenario, measure, value) {
  data.frame(path_id, experiment, scenario, measure, usd_per_gal = value)
}
