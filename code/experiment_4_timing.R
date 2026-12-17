# Experiment 4. How much AAF support is needed in the months when it is
# available if the joint plant must match the specialized plant over its life?
# Run from the repository root: Rscript --vanilla code/experiment_4_timing.R

# 1. Recreate the paths with the seed in data/model_parameters.csv.
# Both refineries start in month 1 and operate through the entire horizon.
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)  # Specialized RD benchmark and four joint settings
source("code/refinery.R", local = TRUE)    # Monthly margins per 100 kg before support

# 2. TRUE means that AAF gallons qualify for support that month. Count
# years from zero, so months 1–48 fall in years 0–3. The remainder after
# division by 8 restarts the four-years-on, four-years-off cycle.
year <- (month - 1L) %/% 12L
schedules <- list(
  continuous = rep(TRUE, length(month)),
  intermittent_4 = year %% 8L < 4L,
  intermittent_8 = year %% 16L < 8L,
  first_4 = year < 4L,
  first_8 = year < 8L,
  delay_4 = year >= 4L,
  delay_8 = year >= 8L
)

# 3. Only the timing of AAF support changes. In unpaid months the plant
# still chooses its best setting at market prices and the fixed RD support.
timing <- data.frame()
for (schedule in names(schedules)) {
  paid <- schedules[[schedule]]
  solution <- solve_support(model, objective = "parity", rd_rate = p$rd_support,
                            naphtha_rate = 0, paid = paid)
  solution$schedule <- schedule
  solution$paid_months <- sum(paid)
  timing <- rbind(timing, solution)
}

# 4. Pair each result with continuous support on the very same price path.
# A positive difference means more support is required per paid AAF gallon.
continuous <- timing[timing$schedule == "continuous", ]
same_path <- match(timing$path_id, continuous$path_id)
timing$change_from_continuous <- timing$rate - continuous$rate[same_path]
write.csv(timing, file.path(tables, "timing_by_path.csv"), row.names = FALSE)

# 5. A higher rate can apply to fewer gallons. Report both discounted
# gallons and total support for one batch processed every month.
payments <- aggregate(cbind(discounted_paid_eligible_gal, discounted_joint_payments_usd,
                            away_from_fixed_share) ~ schedule + paid_months, timing, mean)
write.csv(payments, file.path(tables, "timing_payments.csv"), row.names = FALSE)

# 6. Show the absolute AAF rate and the change from continuous support.
# Omit the continuous schedule from the second plot since its change is zero.
rates <- data.frame(path_id = timing$path_id, experiment = "timing", scenario = timing$schedule,
                    measure = "paid_aaf_rate", usd_per_gal = timing$rate)
changing <- timing$schedule != "continuous"
changes <- rates[changing, ]
changes$measure <- "change_from_continuous"
changes$usd_per_gal <- timing$change_from_continuous[changing]
timing_samples <- rbind(rates, changes)

source("code/report_results.R", local = TRUE)
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
labels <- c(continuous = "Continuous", intermittent_4 = "4 years on / 4 off",
            intermittent_8 = "8 years on / 8 off", first_4 = "First 4 years only",
            first_8 = "First 8 years only", delay_4 = "Start after 4 years", delay_8 = "Start after 8 years")
threshold_histograms(rates, file.path(figures, "timing_rates.png"),
                     "Parity under different payment schedules", "AAF support in paid months (2025 USD/gal)", labels)
threshold_histograms(changes, file.path(figures, "timing_changes.png"),
                     "Change from continuous support on the same path", "Change in required AAF support (2025 USD/gal)", labels)
message("Experiment 4 complete. Mean AAF support and change from continuous support (USD/gal):")
print(aggregate(cbind(rate, change_from_continuous) ~ schedule, timing, mean))
