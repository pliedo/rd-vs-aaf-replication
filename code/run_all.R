# From the repository root: Rscript --vanilla code/run_all.R [output_directory]
# Each script also runs independently. Repeating the seeded simulation is
# inexpensive and lets a reader start with any experiment in a clean session.

# 1. Run the experiments. Check the price matrices against the first run
# before comparing results across policies.
source("code/experiment_1_break_even.R", local = TRUE)
reference_prices <- sim$prices
source("code/experiment_2_relative_support.R", local = TRUE)
stopifnot(identical(sim$prices, reference_prices))
source("code/experiment_3_capital.R", local = TRUE)
stopifnot(identical(sim$prices, reference_prices))
source("code/experiment_4_timing.R", local = TRUE)
stopifnot(identical(sim$prices, reference_prices))

# 2. Verify the price recursion, monthly optimization and common scenarios.
samples <- rbind(break_even_samples, relative_samples, capital_samples, timing_samples)
source("code/checks.R", local = TRUE)
check_price_generator()
check_naphtha(sim, quantities, margins, feed_cost, p)
check_refinery_math(schedules)
check_volatility()
check_experiment_results(samples, p)

# 3. Add the price figures, summary statistics and volatility comparisons.
source("code/price_figures.R", local = TRUE)
price_figures(sim, p$illustrative_path_id, figures)
support_summary <- report_results(samples, sim, figures, tables)

# 4. Reproduce the pricing notes for the main run only.
if (price_basis == "wholesale") {
  source("code/naphtha_pricing.R", local = new.env(parent = environment()))
  source("code/naphtha_gasoline_proxy.R", local = new.env(parent = environment()), encoding = "UTF-8")
}
# For the default paired sensitivity compare the complete summaries by experiment.
if (price_basis == "end_user" && output_dir == "output/end_user" &&
    file.exists("output/table/support_summary.csv")) {
  main <- read.csv("output/table/support_summary.csv")
  sensitivity <- read.csv(file.path(tables, "support_summary.csv"))
  comparison <- merge(main, sensitivity, by = c("experiment", "scenario", "measure"),
                      suffixes = c("_wholesale", "_end_user"))
  stopifnot(nrow(comparison) == nrow(main), nrow(main) == nrow(sensitivity),
            all(comparison$paths_wholesale == comparison$paths_end_user))
  comparison$mean_difference <- comparison$mean_end_user - comparison$mean_wholesale
  write.csv(comparison, file.path(tables, "price_basis_comparison.csv"), row.names = FALSE)
}
message("All checks passed. ", length(sim$dates), " months and ", length(sim$path_id),
        " shared paths. Figures and tables written to ", output_dir, ".")
