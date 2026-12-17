# Experiment 2. How much more support per gallon does AAF need than RD
# for the joint plant to earn the specialized plant's operating margin?
# Run from the repository root: Rscript --vanilla code/experiment_2_relative_support.R

# 1. Recreate the price paths using the seed in data/model_parameters.csv.
# The two plants face the same prices on each path.
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)  # Specialized RD benchmark and four joint settings
source("code/refinery.R", local = TRUE)    # Monthly margins per 100 kg before support

# 2. Hold RD support fixed. Both plants receive the specified naphtha
# support on the gallons they produce. All amounts are 2025 USD per gallon.
rd_rate <- p$rd_support
naphtha_rates <- c(0, 1, 2)

# 3. For each naphtha scenario, solve for AAF support on every price path.
# The joint plant can switch settings every month as the trial rate changes.
# Subtract RD support to express the answer as an AAF premium.
relative_support <- data.frame()
for (naphtha_rate in naphtha_rates) {
  solution <- solve_support(model, objective = "parity", rd_rate = rd_rate,
                            naphtha_rate = naphtha_rate)
  solution$naphtha_rate <- naphtha_rate
  solution$rd_rate <- rd_rate
  solution$premium <- solution$rate - rd_rate
  relative_support <- rbind(relative_support, solution)
}
write.csv(relative_support, file.path(tables, "relative_support_by_path.csv"), row.names = FALSE)

# 4. Each row already averages the monthly fuel mix at that path's parity
# rate. Now average across paths. The switching share measures the fraction
# of months spent away from the joint plant's maximum-RD setting.
fuel_mix <- aggregate(cbind(mean_aaf_gal, mean_rd_gal, mean_naphtha_gal, away_from_fixed_share) ~
                        rd_rate + naphtha_rate, data = relative_support, FUN = mean)
write.csv(fuel_mix, file.path(tables, "relative_support_fuel_mix.csv"), row.names = FALSE)

# 5. Plot the distribution of the AAF premium for each naphtha scenario.
relative_samples <- data.frame(
  path_id = relative_support$path_id, experiment = "relative_support",
  scenario = paste0("naphtha_", relative_support$naphtha_rate),
  measure = "aaf_premium", usd_per_gal = relative_support$premium
)
source("code/report_results.R", local = TRUE)
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
labels <- setNames(paste0("Naphtha $", naphtha_rates, "/gal"), paste0("naphtha_", naphtha_rates))
threshold_histograms(relative_samples, file.path(figures, "relative_support.png"),
                     "Parity with naphtha support", "AAF support minus RD support (2025 USD/gal)", labels)
message("Experiment 2 complete. Mean AAF premium by naphtha support (USD/gal):")
print(aggregate(premium ~ naphtha_rate, relative_support, mean))
