# Which settings can the refinery choose? Run from the repository root.
# To use the restricted data locally, switch the two input lines below.
hysys_file <- "data/public_hysys_yields.csv"
# hysys_file <- Sys.getenv("RD_AAF_PRIVATE_HYSYS")

# 1. Each row gives kg of product and kg of hydrogen per batch of soybean oil.
if (!nzchar(hysys_file) || !file.exists(hysys_file)) stop("Check the HYSYS input path.")
hysys <- read.csv(hysys_file)
parameters <- read.csv("data/model_parameters.csv")
mass_columns <- c("feed_kg", "jet_kg", "rd_kg", "naphtha_kg", "hydrogen_kg")
amounts <- as.matrix(hysys[mass_columns])
stopifnot(is.numeric(amounts), all(is.finite(amounts)), all(amounts >= 0),
          all(hysys$feed_kg == parameters$value[parameters$parameter == "feed_basis"]),
          all(hysys$mode %in% c("diesel_fractionation", "jet_fractionation")))

# 2. Figure D-2 gives the specialized benchmark. All four markers in D-3
# are available to the joint plant. Its RD maximum is a reference for
# measuring how often the plant switches away from this setting.
joint_rows <- hysys$mode == "jet_fractionation"
if ("feed_conversion_wt_pct" %in% names(hysys)) {
  hysys$operating_setting <- paste0(hysys$feed_conversion_wt_pct, "% conversion")
  rd_benchmark <- !joint_rows & hysys$setting == "rd_max"
  joint_benchmark <- joint_rows & hysys$setting == "rd_max"
  stopifnot(sum(joint_rows) == 4L)
} else {
  # The restricted grid identifies the two benchmarks by temperature.
  stopifnot("temperature_F" %in% names(hysys), sum(joint_rows) == 17L)
  hysys$operating_setting <- paste0(hysys$temperature_F, " F")
  rd_temp <- parameters$value[parameters$parameter == "specialized_temperature"]
  joint_temp <- parameters$value[parameters$parameter == "fixed_joint_temperature"]
  rd_benchmark <- !joint_rows & hysys$temperature_F == rd_temp
  joint_benchmark <- joint_rows & hysys$temperature_F == joint_temp
}

# 3. Keep the reference row in the choice set. Preserve the published row
# order so that an exact tie always selects the same setting.
stopifnot(sum(rd_benchmark) == 1L, sum(joint_benchmark) == 1L,
          !anyDuplicated(hysys$operating_setting[joint_rows]))
refinery_inputs <- list(
  specialized = hysys[rd_benchmark, ],
  fixed_joint = hysys[joint_benchmark, ],
  flexible_joint = hysys[joint_rows, ]
)
