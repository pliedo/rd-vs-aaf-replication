# Usage from the repository root: Rscript --vanilla code/run_all.R [output_directory]
source("code/price_paths.R")
source("code/price_figures.R")
source("code/load_hysys.R")
source("code/refinery.R")
source("code/experiment_1_break_even.R")
source("code/experiment_2_relative_support.R")
source("code/experiment_3_capital.R")
source("code/experiment_4_timing.R")
source("code/report_results.R")
source("code/checks.R")

run_replication <- function(output_dir = "output", p = read_parameters(), inputs = refinery_inputs) {
  figures <- file.path(output_dir, "figure")
  tables <- file.path(output_dir, "table")
  dir.create(figures, recursive = TRUE, showWarnings = FALSE)
  dir.create(tables, recursive = TRUE, showWarnings = FALSE)
  check_price_generator()
  check_refinery_math()
  check_volatility()
  message("Estimating fuel dynamics and generating ", p$total_paths, " joint paths ...")
  sim <- generate_price_paths(p, tables)
  price_figures(sim, p$illustrative_path_id, figures)
  model <- build_refineries(sim, inputs, p)
  message("Solving four experiments with ", nrow(model$q), " joint settings ...")
  samples <- rbind(experiment_1(model, tables), experiment_2(model, p, tables),
                   experiment_3(model, p, tables), experiment_4(model, p, tables))
  check_experiment_results(samples, p)
  summary <- report_results(samples, sim, figures, tables)
  message("All checks passed. ", length(sim$dates), " months and ", length(sim$path_id),
          " shared paths. Figures and tables written to ", output_dir, ".")
  invisible(summary)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 1L) stop("Usage: Rscript code/run_all.R [output_directory]")
  run_replication(if (length(args)) args[1] else "output")
}
