# Individual experiments draw their own histograms. run_all.R also combines
# their path-level outcomes to compare support across volatility deciles.

volatility_scores <- function(sim) {
  sd_by_fuel <- function(around_baseline) {
    vapply(names(sim$prices), function(f) {
      price <- sim$prices[[f]]
      if (around_baseline) price <- price - sim$anchors[[f]]$median
      apply(price, 2, sd)
    }, numeric(length(sim$path_id)))
  }
  level <- sd_by_fuel(FALSE)
  deviation <- sd_by_fuel(TRUE)
  n <- length(sim$path_id)
  stopifnot(n >= 10L)
  groups <- function(score) {
    ord <- order(score, sim$path_id)
    k <- n %/% 10L
    g <- rep("middle", n)
    g[head(ord, k)] <- "low"
    g[tail(ord, k)] <- "high"
    g
  }
  names_level <- setNames(as.data.frame(level), paste0("sd_", colnames(level)))
  names_deviation <- setNames(as.data.frame(deviation), paste0("deviation_sd_", colnames(deviation)))
  data.frame(path_id = sim$path_id, names_level, names_deviation,
             level_score = rowMeans(level), level_group = groups(rowMeans(level)),
             deviation_score = rowMeans(deviation), deviation_group = groups(rowMeans(deviation)))
}

threshold_histograms <- function(d, file, heading, xlabel, labels) {
  scenarios <- unique(d$scenario)
  panels <- length(scenarios)
  cols <- if (panels <= 3L) panels else 3L
  rows <- ceiling(panels / cols)
  png(file, width = 470 * cols + 90, height = 335 * rows + 130, res = 115)
  on.exit(dev.off())
  par(mfrow = c(rows, cols), mar = c(3.6, 4.2, 2.4, 1), oma = c(2.4, 0.5, 3.6, 0.6),
      mgp = c(2.7, 0.65, 0), las = 1, cex = 0.9)
  common_breaks <- if (all(d$experiment == "break_even"))
    seq(0, max(0.01, d$usd_per_gal), length.out = 26) else NULL
  for (sc in scenarios) {
    x <- d$usd_per_gal[d$scenario == sc]
    mu <- mean(x)
    label <- unname(labels[sc])
    if (!is.null(common_breaks)) {
      breaks <- common_breaks
    } else if (diff(range(x)) < 1e-12) {
      pad <- max(0.05, abs(mu) * 0.02)
      breaks <- mu + seq(-1, 1, length.out = 12) * pad
    } else {
      breaks <- seq(min(x), max(x), length.out = 26)
    }
    hist(x, breaks = breaks, main = label, xlab = "", ylab = "Paths",
         col = "#94B9CD", border = "white", axes = FALSE)
    ticks <- pretty(range(breaks), n = 4)
    axis(1, at = ticks[ticks >= min(breaks) & ticks <= max(breaks)])
    axis(2, las = 1)
    abline(v = mu, col = "#8B391F", lwd = 2, lty = 2)
    mtext(sprintf("Mean %.3f", mu), side = 3, adj = 1, line = 0.12,
          cex = 0.73, col = "#7C3522")
  }
  mtext(heading, side = 3, outer = TRUE, line = 1.8, cex = 1.15, font = 2)
  scale_note <- if (is.null(common_breaks)) "Horizontal scales vary across panels." else "Horizontal scales match across refineries."
  mtext(paste("Dashed lines mark path means.", scale_note),
        side = 3, outer = TRUE, line = 0.38, cex = 0.82)
  mtext(xlabel, side = 1, outer = TRUE, line = 0.6)
}

report_results <- function(samples, sim, figure_dir, table_dir) {
  vol <- volatility_scores(sim)
  write.csv(vol, file.path(table_dir, "volatility_by_path.csv"), row.names = FALSE)
  groups <- split(samples, interaction(samples$experiment, samples$measure, samples$scenario,
                                       drop = TRUE, lex.order = TRUE))
  summaries <- lapply(groups, function(d) {
    x <- d$usd_per_gal
    stopifnot(!anyDuplicated(d$path_id), setequal(d$path_id, sim$path_id), all(is.finite(x)))
    data.frame(d[1, c("experiment", "scenario", "measure")], paths = length(x),
               mean = mean(x), sd = sd(x), p05 = quantile(x, 0.05, names = FALSE),
               median = median(x), p95 = quantile(x, 0.95, names = FALSE),
               zero_share = mean(x == 0), row.names = NULL)
  })
  summary <- do.call(rbind, summaries)
  write.csv(summary, file.path(table_dir, "support_summary.csv"), row.names = FALSE)

  contrasts <- lapply(groups, function(d) {
    i <- match(d$path_id, vol$path_id)
    do.call(rbind, lapply(c("level", "deviation"), function(definition) {
      g <- vol[[paste0(definition, "_group")]][i]
      lo <- d$usd_per_gal[g == "low"]
      hi <- d$usd_per_gal[g == "high"]
      data.frame(d[1, c("experiment", "scenario", "measure")], volatility = definition,
                 paths_low = length(lo), paths_high = length(hi),
                 low_mean = mean(lo), high_mean = mean(hi), high_minus_low = mean(hi) - mean(lo),
                 low_median = median(lo), high_median = median(hi), row.names = NULL)
    }))
  })
  write.csv(do.call(rbind, contrasts), file.path(table_dir, "volatility_deciles.csv"), row.names = FALSE)

  invisible(summary)
}
