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

# 4. Reproduce the two pricing notes in separate environments. The gasoline
# proxy is an alternative valuation and does not change the experiments.
source("code/naphtha_pricing.R", local = new.env(parent = environment()))
source("code/naphtha_gasoline_proxy.R", local = new.env(parent = environment()), encoding = "UTF-8")
message("All checks passed. ", length(sim$dates), " months and ", length(sim$path_id),
        " shared paths. Figures and tables written to ", output_dir, ".")
