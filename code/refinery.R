# Read this after estimate_and_simulate_prices.R and load_hysys.R.
# Steps 1–4 calculate operating margins before support. Step 5 shows how
# the joint refinery responds to each candidate level of support.

# 1. Match USDA quotes to October–September marketing years. The deflator
# changes in January, so two months with the same quote can have different
# real prices. Hold the last real price fixed after the projection ends.
soybean_oil_price <- function(dates) {
  soy <- read.csv("data/usda_soybean_oil_prices.csv")
  start <- as.Date(soy$marketing_year_start)
  end <- as.Date(soy$marketing_year_end)
  gdp <- read.csv("data/aeo2026_gdp_price_index.csv")
  stopifnot(all(diff(start) > 0), all(start[-1] == head(end, -1) + 1),
            all(dates >= min(start)), !anyDuplicated(gdp$calendar_year))
  effective_date <- pmin(dates, max(end))
  my <- findInterval(as.numeric(effective_date), as.numeric(start))
  index <- gdp$gdp_chain_price_index_2012_eq_1
  real <- soy$nominal_usd_per_lb[my] * index[match(2025L, gdp$calendar_year)] /
    index[match(as.integer(format(effective_date, "%Y")), gdp$calendar_year)]
  stopifnot(all(is.finite(real)), all(real > 0))
  real
}
lb_per_kg <- 1 / 0.45359237
feed_cost <- soybean_oil_price(sim$dates) * p$feed_basis * lb_per_kg

# 2. Convert kg to cubic metres using the product densities, then to US
# gallons. Hydrogen is purchased by the pound and varies across settings.
settings <- rbind(refinery_inputs$specialized, refinery_inputs$flexible_joint)
stopifnot(all(settings$feed_kg == p$feed_basis), settings$jet_kg[1] == 0)
us_gal_per_m3 <- 1000 / 3.785411784
quantities <- data.frame(
  setting = settings$operating_setting,
  aaf = settings$jet_kg * us_gal_per_m3 / p$aaf_density,
  rd = settings$rd_kg * us_gal_per_m3 / p$rd_density,
  naphtha = settings$naphtha_kg * us_gal_per_m3 / p$naphtha_density,
  hydrogen_cost = settings$hydrogen_kg * lb_per_kg * p$hydrogen_price
)

# 3. Each setting gives one matrix of 2025 USD per batch. Rows are months
# and columns are paths. Both plants face the same price and feed cost
# in any given cell. The naphtha price excludes any separate support.
margins <- list()
for (j in seq_len(nrow(quantities))) {
  revenue <- quantities$aaf[j] * sim$prices$jet +
             quantities$rd[j] * sim$prices$diesel +
             quantities$naphtha[j] * sim$prices$naphtha
  margins[[j]] <- revenue - feed_cost - quantities$hydrogen_cost[j]
}

# 4. Row 1 belongs to the specialized plant. All other rows are options
# for the joint plant. Month 1 has a discount factor of one.
q_rd <- quantities[1, ]
q <- quantities[-1, ]
fixed <- match(refinery_inputs$fixed_joint$operating_setting, q$setting)
stopifnot(!is.na(fixed), all(q$aaf > 0), q_rd$rd > 0)
month <- seq_along(sim$dates)
discount <- (1 + p$annual_discount_rate)^(-(month - 1) / 12)
model <- list(joint = margins[-1], specialized = margins[[1]], q = q, q_rd = q_rd,
              fixed = fixed, w = discount, path_id = sim$path_id)

# 5. Find one support level per path. The plant can still change settings
# every month. Experiments specify which gallons qualify, when support is
# available and how much extra margin the joint plant needs to earn.
solve_support <- function(model, objective = c("parity", "break_even"), rd_rate = 0,
                          naphtha_rate = 0, paid = rep(TRUE, length(model$w)), target = 0) {
  objective <- match.arg(objective)
  w <- model$w
  weight <- w / sum(w)
  q <- model$q
  spec <- model$q_rd
  stopifnot(is.logical(paid), length(paid) == length(w), any(paid), !anyNA(paid),
            is.finite(target), is.finite(rd_rate), is.finite(naphtha_rate))

  # For break-even, compare the joint margin with zero. For parity, both
  # plants receive the same fixed RD and naphtha support on their own gallons.
  if (objective == "break_even") {
    eligible <- q$aaf + q$rd
    comparator <- 0
  } else {
    eligible <- q$aaf
    comparator <- model$specialized + rd_rate * spec$rd + naphtha_rate * spec$naphtha
  }
  intercept <- list()
  for (j in seq_len(nrow(q))) {
    intercept[[j]] <- model$joint[[j]] + rd_rate * q$rd[j] +
                      naphtha_rate * q$naphtha[j] - comparator
  }

  # Each column is a setting. A dollar of additional support raises its
  # margin by the number of eligible gallons in paid months and zero otherwise.
  slope <- outer(as.numeric(paid), eligible)
  min_slope <- sum(weight[paid]) * min(eligible)
  stopifnot(min_slope > 0)
  months <- seq_along(w)
  solutions <- matrix(NA_real_, nrow = length(model$path_id), ncol = 8L)
  colnames(solutions) <- c("rate", "mean_aaf_gal", "mean_rd_gal", "mean_naphtha_gal",
                           "away_from_fixed_share", "discounted_paid_eligible_gal",
                           "discounted_joint_payments_usd", "attained_minus_target_usd_per_batch")

  for (id in seq_along(model$path_id)) {
    # Extract one path. Each row compares the settings in the same month.
    base <- matrix(NA_real_, nrow = length(w), ncol = nrow(q))
    for (j in seq_len(nrow(q))) base[, j] <- intercept[[j]][, id]

    # Reoptimize at every trial rate x. Taking the best setting before
    # averaging allows the fuel mix to respond to both prices and support.
    gap <- function(x) {
      values <- base + x * slope
      chosen <- max.col(values, ties.method = "first")
      sum(weight * values[cbind(months, chosen)]) - target
    }

    # Only break-even has a zero floor. For parity the solution can be
    # negative. Even the lowest-yield setting earns at least min_slope per
    # dollar, giving an endpoint on the other side of the root.
    zero <- gap(0)
    if (abs(zero) < 1e-12 || (objective == "break_even" && zero > 0)) {
      rate <- 0
    } else {
      bound <- -zero / min_slope - sign(zero) * 1e-7
      rate <- uniroot(gap, sort(c(0, bound)), tol = 1e-10)$root
    }

    # Recover the monthly choices at the solution and verify the target.
    # Payments use discounted totals for one batch processed each month.
    values <- base + rate * slope
    chosen <- max.col(values, ties.method = "first")
    residual <- sum(weight * values[cbind(months, chosen)]) - target
    if (objective == "break_even" && rate == 0) {
      stopifnot(residual >= -1e-8)
    } else {
      stopifnot(abs(residual) < 1e-7)
    }
    eligible_pv <- sum(w * paid * eligible[chosen])
    payments <- rate * eligible_pv +
                sum(w * (rd_rate * q$rd[chosen] + naphtha_rate * q$naphtha[chosen]))
    solutions[id, ] <- c(rate, mean(q$aaf[chosen]), mean(q$rd[chosen]),
                         mean(q$naphtha[chosen]), mean(chosen != model$fixed),
                         eligible_pv, payments, residual)
  }
  data.frame(path_id = model$path_id, solutions, row.names = NULL)
}
