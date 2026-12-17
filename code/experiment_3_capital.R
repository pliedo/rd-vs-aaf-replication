# Experiment 3. What AAF premium lets the joint plant recover the extra
# investment as well as match the specialized plant's operating margin?
# Run from the repository root: Rscript --vanilla code/experiment_3_capital.R

# 1. Recreate the paths and read the assumptions in data/model_parameters.csv.
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)  # Specialized RD benchmark and four joint settings
source("code/refinery.R", local = TRUE)    # Monthly margins per 100 kg before support

# 2. Put the plant investment and the per-batch margin on the same scale.
# Use annual feed mass if supplied. Otherwise convert annual soybean oil
# intake from US gallons to pounds and then to kilograms.
annual_kg <- p$annual_feed_mass_throughput
if (is.na(annual_kg)) {
  annual_lb <- p$capex_reference_volume_capacity * p$soybean_oil_lb_per_us_gal
  annual_kg <- annual_lb * 0.45359237
}
batches_per_month <- annual_kg / p$feed_basis / 12
stopifnot(is.finite(batches_per_month), batches_per_month > 0)
discounted_batches <- batches_per_month * sum(discount)

# 3. The reference investment is $20 million. Zero investment reproduces
# experiment 2 with no naphtha support. Keep RD support fixed throughout.
capital_costs <- p$incremental_capex * c(0, 0.5, 1, 1.5, 2)
capital <- data.frame()
for (cost in capital_costs) {
  # The present value of the plant's extra margin must equal the upfront
  # cost. Dividing by discounted batches gives the required advantage per batch.
  target <- cost / discounted_batches
  solution <- solve_support(model, objective = "parity", rd_rate = p$rd_support,
                            naphtha_rate = 0, target = target)
  solution$capital_usd <- cost
  solution$batches_per_month <- batches_per_month
  solution$rd_rate <- p$rd_support
  solution$target_usd_per_batch <- target
  solution$premium <- solution$rate - p$rd_support
  capital <- rbind(capital, solution)
}

# 4. Save each path and plot the distribution at each investment level.
write.csv(capital, file.path(tables, "capital_by_path.csv"), row.names = FALSE)
capital_samples <- data.frame(
  path_id = capital$path_id, experiment = "capital",
  scenario = paste0("capex_", capital$capital_usd / 1e6, "M"),
  measure = "aaf_premium", usd_per_gal = capital$premium
)
source("code/report_results.R", local = TRUE)
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
labels <- setNames(paste0("Investment $", capital_costs / 1e6, "M"), unique(capital_samples$scenario))
threshold_histograms(capital_samples, file.path(figures, "capital_cost.png"),
                     "Parity after incremental investment", "AAF support minus RD support (2025 USD/gal)", labels)
message("Experiment 3 complete. Mean AAF premium (USD/gal) by incremental investment:")
print(aggregate(premium ~ capital_usd, capital, mean))
