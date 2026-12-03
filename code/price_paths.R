# Fit the three historical series, estimate the Gaussian copula, and simulate joint paths.
read_parameters <- function() {
  p <- read.csv("data/model_parameters.csv")
  stopifnot(!anyDuplicated(p$parameter), is.numeric(p$value))
  as.list(setNames(p$value, p$parameter))
}

normal_scores <- function(x) qnorm((rank(x, ties.method = "average") - 0.5) / length(x))

# Extend the two adjacent log-price slopes to the endpoints u = 0 and u = 1.
price_quantile <- function(u, low, median, high) {
  log_ratio <- ifelse(u <= 0.5, log(median / low), log(high / median))
  exp(log(median) + (u - 0.5) * log_ratio / 0.45)
}

fit_fuel <- function(fuel, real_price, dates) {
  y <- log(real_price)
  z <- normal_scores(y - ave(y, format(dates, "%m"), FUN = mean))
  lags <- as.data.frame(embed(z, 3L))
  names(lags) <- c("score", "lag1", "lag2")
  # The same response months enter both likelihoods and the nested F test.
  ar1 <- lm(score ~ lag1, lags)
  ar2 <- lm(score ~ lag1 + lag2, lags)
  phi <- unname(coef(ar2)[2:3])
  min_root <- min(Mod(polyroot(c(1, -phi))))
  if (min_root <= 1) stop("Nonstationary AR(2) for ", fuel)
  rho1 <- phi[1] / (1 - phi[2])
  rho2 <- phi[1] * rho1 + phi[2]
  shock_sd <- sqrt(1 - sum(phi * c(rho1, rho2)))
  stopifnot(is.finite(shock_sd), shock_sd > 0)

  fits <- list(ar1, ar2)
  coefficients <- do.call(rbind, lapply(seq_along(fits), function(k) {
    model <- fits[[k]]
    estimates <- coef(summary(model))
    data.frame(fuel = fuel, model = paste0("AR", k), n = nobs(model),
               term = rownames(estimates), estimate = unname(estimates[, 1]),
               std_error = unname(estimates[, 2]), t = unname(estimates[, 3]),
               p_value = unname(estimates[, 4]), residual_sd = sigma(model),
               simulation_shock_sd = if (k == 2L) shock_sd else NA_real_,
               row.names = NULL)
  }))
  nested <- anova(ar1, ar2)
  diagnostics <- do.call(rbind, lapply(seq_along(fits), function(k) {
    model <- fits[[k]]
    lb6 <- Box.test(resid(model), lag = 6, type = "Ljung-Box", fitdf = k)
    lb12 <- Box.test(resid(model), lag = 12, type = "Ljung-Box", fitdf = k)
    data.frame(fuel = fuel, model = paste0("AR", k), n = nobs(model),
               aic = AIC(model), bic = BIC(model),
               min_ar_root_modulus = min(Mod(polyroot(c(1, -coef(model)[-1])))),
               ljung_box_q6 = unname(lb6$statistic), q6_df = 6 - k, q6_p = lb6$p.value,
               ljung_box_q12 = unname(lb12$statistic), q12_df = 12 - k, q12_p = lb12$p.value,
               added_lag_F = if (k == 2L) nested$F[2] else NA_real_,
               added_lag_df1 = if (k == 2L) 1L else NA_integer_,
               added_lag_df2 = if (k == 2L) df.residual(ar2) else NA_integer_,
               added_lag_p = if (k == 2L) nested[["Pr(>F)"]][2] else NA_real_)
  }))
  list(phi = phi, shock_sd = shock_sd, residual = resid(ar2),
       coefficients = coefficients, diagnostics = diagnostics)
}

monthly_anchors <- function(dates, fuels) {
  a <- read.csv("data/aeo2026_fuel_anchors.csv")
  stopifnot(!anyDuplicated(a[c("year", "fuel")]))
  years <- as.integer(format(dates, "%Y"))
  setNames(lapply(fuels, function(f) {
    rows <- a[a$fuel == f, ]
    anchors <- rows[match(years, rows$year),
                    c("p05_2025_usd_per_gal", "p50_2025_usd_per_gal", "p95_2025_usd_per_gal")]
    names(anchors) <- c("low", "median", "high")
    stopifnot(all(is.finite(as.matrix(anchors))), all(anchors$low > 0),
              all(anchors$low < anchors$median), all(anchors$median < anchors$high))
    anchors
  }), fuels)
}

simulate_prices <- function(fits, copula, anchors, p) {
  fuels <- names(fits)
  nf <- length(fuels)
  months <- p$months
  burn <- p$burn_in
  pairs <- p$independent_paths
  stopifnot(p$total_paths == 2L * pairs, burn >= 0, months > 0, pairs > 0)
  L <- t(chol(copula))  # L %*% t(L) is the fitted innovation correlation matrix.
  phi <- vapply(fits, "[[", numeric(2), "phi")
  shock_sd <- vapply(fits, "[[", numeric(1), "shock_sd")
  set.seed(p$r_seed, kind = "Mersenne-Twister", normal.kind = "Inversion",
           sample.kind = "Rejection")
  draws <- array(rnorm(nf * (burn + months) * pairs), c(nf, burn + months, pairs))
  lag2 <- lag1 <- matrix(0, nf, pairs)
  kept <- array(NA_real_, c(months, pairs, nf))
  # Simulate deviations from the fitted AR mean. The latent marginal has mean 0, variance 1.
  for (t in seq_len(burn + months)) {
    innovations <- L %*% matrix(draws[, t, ], nrow = nf)
    current <- phi[1, ] * lag1 + phi[2, ] * lag2 + shock_sd * innovations
    if (t > burn) kept[t - burn, , ] <- t(current)
    lag2 <- lag1
    lag1 <- current
  }
  setNames(lapply(seq_along(fuels), function(j) {
    positive <- matrix(kept[, , j], nrow = months)
    # With centered linear dynamics and zero initialization, reversed shocks give -Z exactly.
    u <- pnorm(cbind(positive, -positive))
    a <- anchors[[j]]
    value <- price_quantile(u, a$low, a$median, a$high)
    stopifnot(all(is.finite(value)), all(value > 0))
    value
  }), fuels)
}

generate_price_paths <- function(p = read_parameters(), table_dir = "output/table") {
  fuels <- c("gasoline", "diesel", "jet")
  h <- read.csv("data/historical_fuel_and_cpi.csv")
  h$month <- as.Date(h$month)
  h <- h[order(h$month), ]
  stopifnot(identical(h$month, seq(as.Date("2006-06-01"), as.Date("2025-09-01"), by = "month")),
            all(is.finite(h$cpi_u_nsa)), all(h$cpi_u_nsa > 0))
  history <- data.frame(month = h$month)
  for (f in fuels) {
    spot <- h[[paste0(f, "_nominal_usd_per_gal")]]
    stopifnot(length(spot) == nrow(h), all(is.finite(spot)), all(spot > 0))
    history[[f]] <- spot * p$cpi_u_2025 / h$cpi_u_nsa
  }
  fits <- setNames(lapply(fuels, function(f) fit_fuel(f, history[[f]], history$month)), fuels)
  copula <- cor(vapply(fits, function(fit) normal_scores(fit$residual),
                       numeric(nrow(h) - 2L)))
  dates <- seq(as.Date(sprintf("%04d-01-01", as.integer(p$start_year))),
               by = "month", length.out = p$months)
  anchors <- monthly_anchors(dates, fuels)
  prices <- simulate_prices(fits, copula, anchors, p)

  dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
  write.csv(do.call(rbind, lapply(fits, "[[", "coefficients")),
            file.path(table_dir, "ar_coefficients.csv"), row.names = FALSE)
  write.csv(data.frame(fuel = fuels, copula), file.path(table_dir, "innovation_correlation.csv"),
            row.names = FALSE)
  write.csv(do.call(rbind, lapply(fits, "[[", "diagnostics")),
            file.path(table_dir, "ar_diagnostics.csv"), row.names = FALSE)
  list(dates = dates, path_id = seq_len(p$total_paths), prices = prices,
       anchors = anchors, history = history, seed = p$r_seed)
}

# Optional standalone export: Rscript code/price_paths.R /path/outside/repo/prices.rds
if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 1L) stop("Usage: Rscript code/price_paths.R [prices.rds]")
  paths <- generate_price_paths()
  if (length(args) == 1L) saveRDS(paths, args[1])
  message(length(paths$path_id), " joint paths of ", length(paths$dates), " months generated.")
}
