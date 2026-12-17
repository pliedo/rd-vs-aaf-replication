# Experiment 1. What common support per gallon of RD and AAF covers
# operating costs?
# Run from the repository root: Rscript --vanilla code/experiment_1_break_even.R

# 1. Recreate the same price paths in each experiment. The seed, hydrogen
# price, discount rate and other assumptions are in data/model_parameters.csv.
source("code/estimate_and_simulate_prices.R", local = TRUE)
source("code/load_hysys.R", local = TRUE)  # Specialized RD benchmark and four joint settings
source("code/refinery.R", local = TRUE)    # Monthly margins per 100 kg before support

# 2. The specialized plant always produces the same number of RD gallons.
# Divide any shortfall in its discounted average margin by those gallons.
# A plant that already covers operating costs requires zero support.
specialized_margin <- colSums(model$specialized * discount) / sum(discount)
specialized_rate <- pmax(0, -specialized_margin / q_rd$rd)

# 3. The joint plant can change its mix as the common support increases.
# At each trial rate it selects the highest margin in each month. Naphtha
# earns its market price but receives no support in this experiment.
joint <- solve_support(model, objective = "break_even")

# 4. On each path the smaller rate is enough for at least one plant to
# break even. Take the minimum before averaging across paths.
break_even <- data.frame(
  path_id = sim$path_id,
  specialized = specialized_rate,
  joint = joint$rate,
  first = pmin(specialized_rate, joint$rate),
  joint_away_from_fixed_share = joint$away_from_fixed_share
)
write.csv(break_even, file.path(tables, "break_even_by_path.csv"), row.names = FALSE)

# 5. Put the three outcomes side by side in the figure. Keep their path
# identifiers so run_all.R can compare them with the other experiments.
break_even_samples <- data.frame(
  path_id = rep(sim$path_id, 3),
  experiment = "break_even",
  scenario = rep(c("specialized", "joint", "first"), each = nrow(break_even)),
  measure = "common_rate",
  usd_per_gal = c(break_even$specialized, break_even$joint, break_even$first)
)
source("code/report_results.R", local = TRUE)
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
threshold_histograms(break_even_samples, file.path(figures, "break_even.png"),
                     "Operating break-even", "Common support for RD and AAF (2025 USD/gal)",
                     c(specialized = "Specialized RD", joint = "Flexible joint", first = "First refinery"))
message("Experiment 1 complete. Mean common support (USD/gal) by refinery and for the first to break even:")
print(colMeans(break_even[c("specialized", "joint", "first")]))
