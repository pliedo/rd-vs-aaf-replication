# Reproduce misc/naphtha-pricing.md from the repository root.
# Rscript --vanilla code/naphtha_pricing.R
# This script builds both specifications directly from the input data.
message("Gulf Coast naphtha price comparison")
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)

# 1. Compare like-for-like Gulf Coast prices. X1 and Y are the gasoline
# and naphtha observations from Exhibit B in each Quality Bank filing.
h <- read.csv("data/historical_fuel_and_cpi.csv")
h <- h[order(h$month), ]
stopifnot(identical(as.Date(h$month), history$month))
deflator <- p$cpi_u_2025 / h$cpi_u_nsa
n <- h$naphtha_nominal_usd_per_gal * deflator
stopifnot(length(n) == nrow(history), all(is.finite(n)), all(n > 0),
          all(abs(h$naphtha_nominal_usd_per_gal[c(1, 115, 116, 232)] * 42 -
                  c(82.2231, 47.7475, 40.1250, 68.4212)) < 1e-8))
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

# 3. Match the annual valuation and random draws, varying only the history
# used for the third series. Diesel and jet come first in the Cholesky factor.
stopifnot(price_basis == "wholesale")
shared <- c("diesel", "jet")
heavy_fit <- fit_price(n, history$month, "naphtha")
heavy_scores <- cbind(innovation_scores[, shared], naphtha = normal_scores(heavy_fit$residual))
heavy_cor <- cor(heavy_scores)
alternative <- simulate_prices(c(fits[shared], list(naphtha = heavy_fit)), heavy_cor, sim$anchors, p)
stopifnot(identical(alternative[shared], sim$prices[shared]),
          identical(sim$prices$naphtha, sim$gasoline * p$naphtha_gasoline_share))

# Recompute margins and optimize each path without reading any saved results.
evaluate <- function(price, share = p$naphtha_gasoline_share) {
  sim$prices$naphtha <- price
  source("code/refinery.R", local = TRUE)
  parity <- lapply(0:2, function(rate)
    solve_support(model, rd_rate = p$rd_support, naphtha_rate = rate))
  premiums <- sapply(parity, function(z) z$rate - p$rd_support)
  summary <- data.frame(share = share, support = 0:2, price = mean(price),
                        premium = colMeans(premiums),
                        switching_pct = sapply(parity, function(z) 100 * mean(z$away_from_fixed_share)))
  if (share != p$naphtha_gasoline_share) return(list(summary = summary))

  # At the central valuation also compare operating costs, capital and timing.
  annual_kg <- p$annual_feed_mass_throughput
  if (is.na(annual_kg))
    annual_kg <- p$capex_reference_volume_capacity * p$soybean_oil_lb_per_us_gal * 0.45359237
  target <- p$incremental_capex / (annual_kg / p$feed_basis / 12 * sum(discount))
  paths <- cbind(pmax(0, -colSums(model$specialized * discount) / sum(discount) / q_rd$rd),
                 solve_support(model, objective = "break_even")$rate, premiums,
                 solve_support(model, rd_rate = p$rd_support, target = target)$rate - p$rd_support,
                 solve_support(model, rd_rate = p$rd_support, paid = month > 48)$rate)
  list(summary = summary, paths = paths)
}
main <- evaluate(sim$prices$naphtha)
heavy <- evaluate(alternative$naphtha)
share_cases <- c(.65, p$naphtha_gasoline_share, .85)
comparison <- do.call(rbind, lapply(share_cases, function(sh) {
  if (sh == p$naphtha_gasoline_share) main$summary else evaluate(sim$gasoline * sh, sh)$summary
}))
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
root <- if (length(args)) "https://github.com/pliedo/rd-vs-aaf-replication/blob/main" else ".."
stat_row <- function(label, fit, correlations) {
  sprintf("| %s | %.3f | %.3f | %.3f | %.3f | %.3f |", label, fit$phi[1], fit$phi[2],
          fit$shock_sd, correlations[1], correlations[2])
}
outcomes <- c("Break-even, RD specialist", "Break-even, joint plant",
              "Parity, no naphtha payment", "Parity, $1 per naphtha gallon",
              "Parity, $2 per naphtha gallon",
              sprintf("Parity, $%g million investment", p$incremental_capex / 1e6),
              "Parity, four-year delay")
diff_cents <- 100 * colMeans(abs(main$paths - heavy$paths))
outcome_rows <- sprintf("| %s | %.4f | %.4f | %s |", outcomes, colMeans(main$paths),
                        colMeans(heavy$paths), ifelse(diff_cents < .001, "<0.001", sprintf("%.3f", diff_cents)))
writeLines(c(
  "# How much does the naphtha price assumption matter?", "",
  paste0("The [pricing note](", root, "/misc/naphtha-gasoline-proxy.md) explains why we value renewable naphtha at 75% of wholesale gasoline. ",
         "Here we ask two questions. Does the choice of historical price series affect our results? What happens if the refinery receives a different share of gasoline’s value?"), "",
  "## Which monthly price movements should we use?", "",
  "We use EIA Gulf Coast gasoline, diesel and jet fuel spot prices. This keeps the region and data source consistent and lets us apply the 25% discount to the simulated gasoline price each month. Neither gasoline nor conventional heavy naphtha measures a sale of renewable naphtha.", "",
  sprintf("For comparison, we use Platts Gulf Coast heavy naphtha assessments published in the Trans Alaska Pipeline System Quality Bank filings. We match all %d months from June 2006 through September 2025, adjust for inflation and remove calendar-month effects. Two lags leave %d common observations for fitting the regressions and measuring how their unexpected price movements coincide.", nrow(history), nrow(heavy_scores)), "",
  "| History for the third price | First lag | Second lag | Shock scale | Correlation with diesel shocks | Correlation with jet shocks |",
  "|:---|---:|---:|---:|---:|---:|",
  stat_row("EIA gasoline", fits$gasoline, copula[shared, "gasoline"]),
  stat_row("Platts heavy naphtha", heavy_fit, heavy_cor[shared, "naphtha"]), "",
  "The first two columns give the AR(2) coefficients on normalized price scores. The shock scale gives the simulation a long-run score variance of one. The last two columns are Gaussian copula correlations based on ranked residuals. Gasoline has a larger shock scale, but both series move similarly with diesel and jet shocks.", "",
  "## Does that difference change the support needed?", "",
  sprintf("Both simulations use 75%% of the same three annual AEO wholesale gasoline projections as naphtha benchmarks. In the alternative, monthly fluctuations around those benchmarks follow heavy naphtha. We use the same random draws, verify identical diesel and jet prices in every month of all %s paths, and let the joint plant choose its best setting each month.", format(p$total_paths, big.mark = ",")), "",
  "The two middle columns report mean support in 2025 dollars per eligible gallon. Break-even covers operating costs. Parity measures how much more support a gallon of alternative aviation fuel (AAF) needs than a gallon of renewable diesel (RD) for the plants to earn the same discounted margin, with the indicated investment or payment schedule. The last column averages absolute differences across matched paths so that increases and decreases cannot offset each other.", "",
  "| Outcome | Gasoline | Heavy naphtha | Mean absolute difference (¢/gal) |",
  "|:---|---:|---:|---:|", outcome_rows, "",
  sprintf("The largest difference occurs with $2 per gallon of naphtha support. The joint plant moves away from 400°F in %.2f%% of months with gasoline and %.2f%% with heavy naphtha. The difference in mean AAF premiums is %.3f cents per gallon.", main$summary$switching_pct[3], heavy$summary$switching_pct[3], 100*abs(main$summary$premium[3] - heavy$summary$premium[3])), "",
  "## What if the discount is different?", "",
  "Here we keep the gasoline paths fixed and change the share the refinery earns before support. The three payment columns give the mean AAF parity premium in 2025 dollars per gallon. A negative premium means the joint plant could give up revenue on each jet gallon and still match the specialist.", "",
  "| Gasoline share | No naphtha support | $1/gal | $2/gal | Months away from 400°F at $2/gal |",
  "| ---: | ---: | ---: | ---: | ---: |", rows, "",
  "At 400°F both plants sell the same amount of naphtha. Its price cancels when we compare margins. With $2 of support, the joint plant often shifts to a setting that produces more naphtha. The assumed value per gallon then matters considerably more than which historical series we use.", "",
  "## How stable is the historical discount?", "",
  sprintf("Using matched Platts assessments for both products, heavy naphtha averaged %.1f%% of gasoline. The average discount rose from %.1f%% through 2015 to %.1f%% thereafter. The difference was %.1f percentage points (95%% interval %.1f to %.1f, allowing for serial correlation over 12 months). The switch to a barge quotation in April 2015 complicates interpretation.", 100*mean(n/g), early_stats["mean_discount_pct"], late_stats["mean_discount_pct"], ci[1], ci[2], ci[3]), "",
  paste0("![Annual differences relative to gasoline and Brent](", figure_link, ")"), "",
  sprintf("In 2016–September 2025, the mean absolute gap between heavy naphtha and same-month Brent was $%.3f/gal. Applying the percentage or dollar discounts estimated through 2015 to observed gasoline prices gave errors of $%.3f and $%.3f. These comparisons describe conventional heavy naphtha. The experiments use AEO wholesale gasoline for renewable naphtha.", score(brent)["mae"], score(g*mean((n/g)[early]))["mae"], score(g+mean((n-g)[early]))["mae"]), "",
  paste0("Run [the R script](", root, "/code/naphtha_pricing.R) from the repository root with `Rscript --vanilla code/naphtha_pricing.R`. It uses the [source data](", root, "/data/SOURCES.txt) and shared price and refinery functions directly. No experiment outputs are required.")
), file.path(note_dir, "naphtha-pricing.md"), useBytes = TRUE)
