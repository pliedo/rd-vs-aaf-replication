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

# 3. Vary the renewable naphtha anchor share with identical latent shocks.
# Diesel and jet prices are fixed path by path; support is added separately.
gas <- annual_anchors("gasoline", annual, years)
share_cases <- sort(unique(c(.65, p$naphtha_gasoline_share, .85)))
compare <- function(share) {
  a <- anchors
  a$naphtha <- gas * share
  paths <- simulate_prices(fits, copula, a, p)
  stopifnot(identical(paths[c("diesel", "jet")], sim$prices[c("diesel", "jet")]))
  sim$prices <- paths
  source("code/refinery.R", local = TRUE)
  do.call(rbind, lapply(c(0, 1, 2), function(rate) {
    result <- solve_support(model, rd_rate = p$rd_support, naphtha_rate = rate)
    data.frame(share = share, support = rate, price = mean(paths$naphtha),
               premium = mean(result$rate - p$rd_support),
               switching_pct = 100 * mean(result$away_from_fixed_share))
  }))
}
comparison <- do.call(rbind, lapply(share_cases, compare))
print(comparison)
write.csv(comparison, file.path(tables, "naphtha_share_sensitivity.csv"), row.names = FALSE)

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


# 5. Regenerate the pricing note using the same results.
note_dir <- if (length(args)) args[1] else "misc"
dir.create(note_dir, recursive = TRUE, showWarnings = FALSE)
figure_link <- if (length(args)) "figure/naphtha_spreads.png" else "../output/figure/naphtha_spreads.png"
early_stats <- describe(early)
late_stats <- describe(late)
ci <- change(100 * (1 - n/g))
rows <- vapply(share_cases, function(sh) {
  d <- comparison[comparison$share == sh, ]
  sprintf("| %.0f%% | %.3f | %.3f | %.3f | %.1f%% |", 100*sh,
          d$premium[1], d$premium[2], d$premium[3], d$switching_pct[3])
}, character(1))
writeLines(c(
  "# Historical naphtha benchmarks and model sensitivity", "",
  "The [wholesale gasoline proxy note](naphtha-gasoline-proxy.md) explains the product, historical movements, EPA valuation and the 75% benchmark used in the main experiments. This companion note examines the stability of conventional heavy naphtha prices and tests the impact of alternative anchor shares.", "",
  "## Historical benchmark stability", "",
  sprintf("Across the matched monthly sample, the heavy naphtha share of gasoline averaged %.1f%%. The average discount increased from %.1f%% through 2015 to %.1f%% thereafter (%.1f percentage points, HAC 95%% interval %.1f to %.1f). The April 2015 change to a barge assessment complicates inference.", 100*mean(n/g), early_stats["mean_discount_pct"], late_stats["mean_discount_pct"], ci[1], ci[2], ci[3]), "",
  paste0("![Annual differences relative to gasoline and Brent](", figure_link, ")"), "",
  sprintf("In 2016–September 2025, same-month Brent tracked conventional heavy naphtha with MAE $%.3f/gal. The earlier percentage and fixed-dollar gasoline discounts gave $%.3f and $%.3f. These are contemporaneous comparisons, not forecasts of renewable naphtha. Brent is a crude oil benchmark and is not an experiment anchor.", score(brent)["mae"], score(g*mean((n/g)[early]))["mae"], score(g+mean((n-g)[early]))["mae"]), "",
  "## Sensitivity of experiment 2 to the renewable naphtha valuation", "",
  "Each row retains the same monthly naphtha AR(2) dynamics, copula, wholesale diesel and jet prices, engineering grid and 1,000 common shock paths. Only the three annual naphtha anchors change proportionally with the gasoline share. The table reports mean AAF premiums in 2025 USD/gal and the share of months away from the fixed joint setting at $2/gal naphtha support.", "",
  "| Gasoline share | No naphtha support | $1/gal | $2/gal | Switching at $2/gal |",
  "| ---: | ---: | ---: | ---: | ---: |", rows, "",
  "At the fixed 400°F setting both refineries yield the same quantity of naphtha. Its value cancels in their margin difference there; it affects relative support when the joint refinery changes setting and affects absolute operating break-even even without switching.", "",
  "Run `Rscript --vanilla code/naphtha_pricing.R` to regenerate this note and table. See [source definitions](../data/SOURCES.txt)."
), file.path(note_dir, "naphtha-pricing.md"), useBytes = TRUE)
