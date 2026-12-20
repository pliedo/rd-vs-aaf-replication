# Estimate the fuel price model and simulate monthly prices.
# Run from the repository root. An optional argument saves sim as an RDS.
# Each experiment sources this script and uses sim directly in memory.

# 1. Put all historical prices in 2025 USD per US gallon.
parameters <- read.csv("data/model_parameters.csv")
stopifnot(!anyDuplicated(parameters$parameter), is.numeric(parameters$value))
p <- as.list(setNames(parameters$value, parameters$parameter))
# Putting gasoline last holds diesel and jet paths fixed in the heavy naphtha test.
fuels <- c("diesel", "jet", "gasoline")
history <- read.csv("data/historical_fuel_and_cpi.csv")
history$month <- as.Date(history$month)
history <- history[order(history$month), ]
stopifnot(identical(history$month, seq(as.Date("2006-06-01"), as.Date("2025-09-01"), by = "month")),
          all(is.finite(history$cpi_u_nsa)), all(history$cpi_u_nsa > 0))
for (fuel in fuels) {
  spot <- history[[paste0(fuel, "_nominal_usd_per_gal")]]
  stopifnot(length(spot) == nrow(history), all(is.finite(spot)), all(spot > 0))
  history[[fuel]] <- spot * p$cpi_u_2025 / history$cpi_u_nsa
}
history <- history[c("month", fuels)]

# 2. Estimate each fuel separately. Removing the calendar-month mean
# compares a January observation with other Januaries, and so on.
# The rank adjustment keeps the smallest and largest scores finite.
normal_scores <- function(x) qnorm((rank(x, ties.method = "average") - 0.5) / length(x))
fit_price <- function(price, month, fuel) {
  log_price <- log(price)
  seasonal_mean <- ave(log_price, format(month, "%m"), FUN = mean)
  score <- normal_scores(log_price - seasonal_mean)

  # Both regressions use the same 230 response months, including for the F test.
  lags <- as.data.frame(embed(score, 3L))
  names(lags) <- c("score", "lag1", "lag2")
  ar1 <- lm(score ~ lag1, lags)
  ar2 <- lm(score ~ lag1 + lag2, lags)

  # Simulate the centered AR(2). The first two autocorrelations determine
  # the innovation scale that gives the simulated score unit variance.
  phi <- unname(coef(ar2)[2:3])
  if (min(Mod(polyroot(c(1, -phi)))) <= 1) stop("Nonstationary AR(2) for ", fuel)
  rho1 <- phi[1] / (1 - phi[2])
  rho2 <- phi[1] * rho1 + phi[2]
  shock_sd <- sqrt(1 - sum(phi * c(rho1, rho2)))
  stopifnot(is.finite(shock_sd), shock_sd > 0)
  list(phi = phi, shock_sd = shock_sd, residual = resid(ar2), ar1 = ar1, ar2 = ar2)
}

fits <- list()
coefficients_by_fuel <- list()
diagnostics_by_fuel <- list()
innovation_scores <- matrix(NA_real_, nrow(history) - 2L, length(fuels),
                            dimnames = list(NULL, fuels))
for (fuel in fuels) {
  fit <- fit_price(history[[fuel]], history$month, fuel)
  fits[[fuel]] <- fit
  innovation_scores[, fuel] <- normal_scores(fit$residual)
  ar1 <- fit$ar1
  ar2 <- fit$ar2
  nested <- anova(ar1, ar2)

  # Store both specifications so the reader can compare fit and residual
  # autocorrelation. Only AR(2) supplies the dynamics used below.
  models <- list(ar1, ar2)
  for (k in 1:2) {
    model_fit <- models[[k]]
    estimates <- coef(summary(model_fit))
    key <- paste(fuel, k)
    coefficients_by_fuel[[key]] <- data.frame(
      fuel = fuel, model = paste0("AR", k), n = nobs(model_fit),
      term = rownames(estimates), estimate = unname(estimates[, 1]),
      std_error = unname(estimates[, 2]), t = unname(estimates[, 3]),
      p_value = unname(estimates[, 4]), residual_sd = sigma(model_fit),
      simulation_shock_sd = if (k == 2L) fit$shock_sd else NA_real_, row.names = NULL
    )
    lb6 <- Box.test(resid(model_fit), lag = 6, type = "Ljung-Box", fitdf = k)
    lb12 <- Box.test(resid(model_fit), lag = 12, type = "Ljung-Box", fitdf = k)
    diagnostics_by_fuel[[key]] <- data.frame(
      fuel = fuel, model = paste0("AR", k), n = nobs(model_fit),
      aic = AIC(model_fit), bic = BIC(model_fit),
      min_ar_root_modulus = min(Mod(polyroot(c(1, -coef(model_fit)[-1])))),
      ljung_box_q6 = unname(lb6$statistic), q6_df = 6 - k, q6_p = lb6$p.value,
      ljung_box_q12 = unname(lb12$statistic), q12_df = 12 - k, q12_p = lb12$p.value,
      added_lag_F = if (k == 2L) nested$F[2] else NA_real_,
      added_lag_df1 = if (k == 2L) 1L else NA_integer_,
      added_lag_df2 = if (k == 2L) df.residual(ar2) else NA_integer_,
      added_lag_p = if (k == 2L) nested[["Pr(>F)"]][2] else NA_real_
    )
  }
}
ar_coefficients <- do.call(rbind, coefficients_by_fuel)
ar_diagnostics <- do.call(rbind, diagnostics_by_fuel)

# 3. Estimate the Gaussian copula. Each row contains the three innovations
# for the same historical month, so the correlation is contemporaneous.
copula <- cor(innovation_scores)

# 4. Use AEO Table 57 wholesale diesel and jet; renewable naphtha is
# valued at 75% of wholesale gasoline in each annual supply case.
# The separate end-user sensitivity changes diesel and jet only.

dates <- seq(as.Date(sprintf("%04d-01-01", as.integer(p$start_year))),
             by = "month", length.out = p$months)
years <- as.integer(format(dates, "%Y"))
annual <- read.csv("data/aeo2026_fuel_anchors.csv")
price_basis <- Sys.getenv("RD_AAF_PRICE_BASIS", "wholesale")
stopifnot(price_basis %in% c("wholesale", "end_user"),
          !anyDuplicated(annual[c("year", "fuel")]),
          p$naphtha_gasoline_share > 0, p$naphtha_gasoline_share <= 1)
if (price_basis == "end_user") {
  end_user <- read.csv("data/aeo2026_end_user_fuel_anchors.csv")
  annual <- rbind(subset(annual, fuel == "gasoline"),
                  subset(end_user, fuel %in% c("diesel", "jet")))
}
annual_anchors <- function(fuel, annual, years) {
  rows <- annual[annual$fuel == fuel, ]
  a <- rows[match(years, rows$year),
            c("p05_2025_usd_per_gal", "p50_2025_usd_per_gal", "p95_2025_usd_per_gal")]
  names(a) <- c("low", "median", "high")
  stopifnot(all(is.finite(as.matrix(a))), all(a$low > 0),
            all(a$low < a$median), all(a$median < a$high))
  a
}
anchors <- setNames(lapply(fuels, annual_anchors, annual = annual, years = years), fuels)

# 5. Convert a percentile into a price. Interpolate in logs on either side
# of the median and extend those slopes beyond the 5th and 95th percentiles.
price_quantile <- function(u, low, median, high) {
  log_ratio <- ifelse(u <= 0.5, log(median / low), log(high / median))
  exp(log(median) + (u - 0.5) * log_ratio / 0.45)
}

# 6. Draw all three innovations together. The small example in checks.R
# exercises this same recursion with known coefficients and only two paths.
simulate_prices <- function(fits, copula, anchors, p) {
  fuels <- names(fits)
  stopifnot(identical(names(anchors), fuels))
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

  # The centered recursion is linear. Reversing every shock reverses the
  # score, giving a second path with complementary percentiles each month.
  prices <- list()
  for (j in seq_along(fuels)) {
    positive <- matrix(kept[, , j], nrow = months)
    u <- pnorm(cbind(positive, -positive))
    a <- anchors[[j]]
    value <- price_quantile(u, a$low, a$median, a$high)
    stopifnot(all(is.finite(value)), all(value > 0))
    prices[[fuels[j]]] <- value
  }
  prices
}

# 7. Each matrix has months in rows and paths in columns. For example,
# sim$prices$jet[, 700] is the full jet price series for the illustrative path.
prices <- simulate_prices(fits, copula, anchors, p)
# Keep the three fitted markets separate from the three refinery products.
# Naphtha is a fixed share of the realized gasoline price in every month.
products <- prices[c("diesel", "jet")]
products$naphtha <- p$naphtha_gasoline_share * prices$gasoline
product_anchors <- anchors[c("diesel", "jet")]
product_anchors$naphtha <- p$naphtha_gasoline_share * anchors$gasoline
sim <- list(dates = dates, path_id = seq_len(p$total_paths), prices = products,
            anchors = product_anchors, history = history, seed = p$r_seed,
            gasoline = prices$gasoline)

# Standalone estimation can export prices. When an experiment sources this
# script, its optional command-line argument is the output directory instead.
args <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) stop("Supply at most one output path.")
output_dir <- if (price_basis == "end_user") "output/end_user" else "output"
if (sys.nframe() == 0L) {
  if (length(args)) saveRDS(sim, args[1])
  message(length(sim$path_id), " joint paths of ", length(sim$dates), " months generated.")
} else if (length(args)) {
  output_dir <- args[1]
}
if (price_basis == "end_user" && normalizePath(output_dir, mustWork = FALSE) == normalizePath("output", mustWork = FALSE))
  stop("End-user sensitivity must use a separate output directory.")
tables <- file.path(output_dir, "table")
figures <- file.path(output_dir, "figure")
dir.create(tables, recursive = TRUE, showWarnings = FALSE)
write.csv(ar_coefficients, file.path(tables, "ar_coefficients.csv"), row.names = FALSE)
write.csv(ar_diagnostics, file.path(tables, "ar_diagnostics.csv"), row.names = FALSE)
write.csv(data.frame(fuel = fuels, copula), file.path(tables, "innovation_correlation.csv"),
          row.names = FALSE)
