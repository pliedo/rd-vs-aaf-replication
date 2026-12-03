# Run or source this file from the package root.
hysys_file <- "data/public_hysys_yields.csv"
# hysys_file <- Sys.getenv("RD_AAF_PRIVATE_HYSYS")

load_hysys <- function(path) {
  if (!nzchar(path) || !file.exists(path)) {
    stop("Set the HYSYS input path to an existing CSV.")
  }

  hysys <- read.csv(path, stringsAsFactors = FALSE)
  engineering_columns <- c(
    "mode", "feed_kg", "jet_kg", "rd_kg", "naphtha_kg", "hydrogen_kg"
  )
  stopifnot(all(engineering_columns %in% names(hysys)))
  amounts <- as.matrix(hysys[engineering_columns[-1]])
  stopifnot(is.numeric(amounts), all(is.finite(amounts)), all(amounts >= 0))
  stopifnot(all(hysys$feed_kg == 100))
  stopifnot(all(hysys$mode %in% c("diesel_fractionation", "jet_fractionation")))

  if ("feed_conversion_wt_pct" %in% names(hysys)) {
    benchmark <- hysys$setting == "rd_max"
    setting <- paste0(hysys$feed_conversion_wt_pct, "% conversion")
    joint_count <- 4L
  } else {
    stopifnot("temperature_F" %in% names(hysys))
    benchmark <- hysys$temperature_F == 400
    setting <- paste0(hysys$temperature_F, " F")
    joint_count <- 17L
  }

  joint <- hysys$mode == "jet_fractionation"
  stopifnot(sum(benchmark & !joint) == 1L, sum(benchmark & joint) == 1L)
  stopifnot(sum(joint) == joint_count, !anyDuplicated(setting[joint]))
  hysys$operating_setting <- setting
  list(
    specialized = hysys[benchmark & !joint, , drop = FALSE],
    fixed_joint = hysys[benchmark & joint, , drop = FALSE],
    flexible_joint = hysys[joint, , drop = FALSE]
  )
}

refinery_inputs <- load_hysys(hysys_file)
