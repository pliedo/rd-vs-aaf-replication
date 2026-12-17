# Reproduce misc/naphtha-pricing.md from the repository root.
# Rscript --vanilla code/naphtha_pricing.R
# The three main prices, including naphtha, are fitted by the shared script.
message("Gulf Coast naphtha price comparison")
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)

# 1. Compare like-for-like Gulf Coast prices. X1 and Y are the gasoline
# and naphtha observations from Exhibit B in each Quality Bank filing.
h <- read.csv("data/historical_fuel_and_cpi.csv")
h <- h[order(h$month), ]
stopifnot(identical(as.Date(h$month), history$month))
deflator <- p$cpi_u_2025 / h$cpi_u_nsa
n <- history$naphtha
g <- h$qb_gasoline_nominal_usd_per_gal * deflator
eia_gas <- h$gasoline_nominal_usd_per_gal * deflator
brent <- h$brent_nominal_usd_per_gal * deflator
stopifnot(all(is.finite(c(g, eia_gas, brent))), all(c(g, eia_gas, brent) > 0))
year <- as.integer(format(history$month, "%Y"))
early <- year <= 2015
late <- !early
describe <- function(i, price = g) {
  a <- n[i]
  b <- price[i]
  c(months = length(a), level_cor = cor(a, b), log_change_cor = cor(diff(log(a)), diff(log(b))),
    mean_ratio = mean(a / b), mean_discount_pct = 100 * mean(1 - a / b),
    mean_spread = mean(a - b), above = sum(a > b))
}
print(rbind(QB_full = describe(rep(TRUE, length(n))), QB_to_2015 = describe(early),
            QB_since_2016 = describe(late), QB_2016_21 = describe(late & year <= 2021),
            QB_since_2022 = describe(year >= 2022),
            EIA_full = describe(rep(TRUE, length(n)), eia_gas),
            EIA_to_2015 = describe(early, eia_gas), EIA_since_2016 = describe(late, eia_gas),
            Brent_to_2015 = describe(early, brent), Brent_since_2016 = describe(late, brent)))

# The split follows the two filings. Use a Bartlett HAC covariance with
# 12 monthly lags, no prewhitening or small-sample multiplier.
change <- function(y) {
  fit <- lm(y ~ late)
  x <- model.matrix(fit)
  z <- x * resid(fit)
  bread <- solve(crossprod(x))
  meat <- crossprod(z)
  for (k in 1:12) {
    cross <- crossprod(tail(z, -k), head(z, -k))
    meat <- meat + (1 - k / 13) * (cross + t(cross))
  }
  se <- sqrt((bread %*% meat %*% bread)[2, 2])
  unname(coef(fit)[2]) + c(change = 0, lower = -1, upper = 1) * qnorm(.975) * se
}
print(rbind(discount_pp = change(100 * (1 - n/g)), spread_usd = change(n - g)))
cat("Late discount excluding 2022 and 2023 (%):",
    100 * mean((1 - n/g)[late & !year %in% 2022:2023]), "\n")

# 2. Compare contemporaneous benchmarks. Only the first
# window enters the fitted percentage and dollar adjustments.
score <- function(pred) {
  err <- (pred - n)[late]
  c(bias = mean(err), mae = mean(abs(err)), rmse = sqrt(mean(err^2)))
}
print(rbind(gasoline = score(g), ratio = score(g * mean((n/g)[early])),
            spread = score(g + mean((n-g)[early])), brent = score(brent)))
annual_gap <- tapply(n - brent, year, mean)
extremes <- range(annual_gap[table(year) == 12L])
cat("Range of complete calendar-year naphtha minus Brent averages (USD/gal):", extremes, "\n")

# 3. Fit the EIA gasoline alternative on the same dates. The common first
# two rows of the Cholesky factor keep diesel and jet identical path by path.
common <- c("diesel", "jet")
gas_fit <- fit_price(eia_gas, history$month, "gasoline")
gas_scores <- cbind(innovation_scores[, common], gasoline = normal_scores(gas_fit$residual))
gas_paths <- simulate_prices(c(fits[common], list(gasoline = gas_fit)), cor(gas_scores),
                             c(anchors[common], list(gasoline = annual_anchors("gasoline", annual, years))), p)
stopifnot(identical(gas_paths[common], sim$prices[common]))
shifted <- function(gap) {
  a <- anchors
  a$naphtha <- a$naphtha + gap
  stopifnot(all(a$naphtha$low > 0))
  simulate_prices(fits, copula, a, p)$naphtha
}
compare <- function(price) {
  # Revalue naphtha for both configurations, retaining the same HYSYS grid.
  sim$prices$naphtha <- price
  source("code/refinery.R", local = TRUE)
  do.call(rbind, lapply(c(0, 1, 2), function(rate) {
    out <- solve_support(model, rd_rate = p$rd_support, naphtha_rate = rate)
    data.frame(support = rate, price = mean(price), premium = mean(out$rate - p$rd_support),
               switching_pct = 100 * mean(out$away_from_fixed_share))
  }))
}
# Isolate the effect of changing only the historical dynamics.
gas_level <- anchors
gas_level$naphtha <- annual_anchors("gasoline", annual, years)
alternative <- simulate_prices(fits, copula, gas_level, p)
print(rbind(gasoline = compare(gas_paths$gasoline),
            naphtha_at_gasoline_anchors = compare(alternative$naphtha),
            naphtha = compare(sim$prices$naphtha),
            low = compare(shifted(extremes[1])), high = compare(shifted(extremes[2]))))

# 4. The sign is the same for both series. A negative value means that
# naphtha traded below the comparison price.
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
png(file.path(figures, "naphtha_spreads.png"), width = 1560, height = 790, res = 165)
tryCatch({
  x <- as.integer(names(annual_gap))
  gas_gap <- tapply(n - g, year, mean)
  blue <- "#175A83"
  ochre <- "#A84C1D"
  ink <- "#1A2C3A"
  par(mar = c(4.3, 4.2, 4.5, 1.3), mgp = c(2.4, .6, 0), las = 1, family = "sans",
      fg = ink, col.axis = ink, col.lab = ink)
  plot(x, 100 * gas_gap, type = "n", xlab = "", ylab = "", xlim = c(2005.75, 2025.4),
       ylim = c(-92, 43), axes = FALSE, xaxs = "i", yaxs = "i")
  at <- seq(-80, 40, 20)
  abline(h = at, col = "#DEE5E9", lwd = .85)
  abline(h = 0, col = "#8E9FA8", lwd = 1.3)
  ticks <- c(seq(2006, 2022, 2), 2025)
  axis(1, at = ticks, labels = ticks, tick = FALSE, cex.axis = .89)
  axis(2, at = at, tick = FALSE, cex.axis = .89)
  lines(x, 100 * annual_gap, col = blue, lwd = 2.6, type = "o", pch = 16, cex = .74)
  lines(x, 100 * gas_gap, col = ochre, lwd = 2.6, type = "o", pch = 16, cex = .74)
  mtext("Gulf Coast naphtha relative to gasoline and Brent", side = 3,
        line = 2.45, adj = 0, font = 2, cex = 1.28, col = ink)
  mtext("Annual mean price difference in 2025 US cents per gallon", side = 3,
        line = .83, adj = 0, cex = .93, col = "#456173")
  legend("bottomleft", inset = c(.015,.025), legend = c("Naphtha minus gasoline", "Naphtha minus Brent"),
         col = c(ochre, blue), lty = 1, lwd = 2.6, pch = 16, bty = "n", cex = .89,
         text.col = ink, y.intersp = 1.28)
  mtext("Monthly observations from June 2006 to September 2025. The first and last years are partial.",
        side = 1, line = 2.65, adj = 0, cex = .78, col = "#456173")
}, finally = dev.off())
