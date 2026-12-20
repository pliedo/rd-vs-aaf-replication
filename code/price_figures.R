# Descriptive and simulated prices, all in 2025 USD per US gallon.
price_figures <- function(sim, illustrative_id, figure_dir) {
  fuels <- names(sim$prices)
  labels <- c(gasoline = "Gasoline", naphtha = "Naphtha", diesel = "Diesel", jet = "Jet fuel")
  colors <- c(gasoline = "#176693", naphtha = "#176693", diesel = "#B0531D", jet = "#247554")
  panel <- function(dates, values, title, ylab = "2025 USD/gal") {
    plot(dates, rep(NA_real_, length(dates)), type = "n", ylim = range(values),
         xlab = "", ylab = ylab, main = title, las = 1, bty = "l")
    abline(h = axTicks(2), col = "#E1E5E7", lwd = 0.7)
  }
  png(file.path(figure_dir, "historical_prices.png"), 1600, 800, res = 145)
  tryCatch({
    par(mar = c(3.6, 5, 3.3, 1), mgp = c(3.1, 0.7, 0), las = 1)
    h <- sim$history
    historical <- setdiff(names(h), "month")
    panel(h$month, as.matrix(h[historical]), "U.S. Gulf Coast monthly spot prices")
    for (f in historical) lines(h$month, h[[f]], col = colors[f], lwd = 1.6)
    legend("topright", legend = labels[historical], col = colors[historical], lty = 1, lwd = 2,
           horiz = TRUE, bty = "n")
  }, finally = dev.off())

  price_panels <- function(all_paths) {
    file <- if (all_paths) "all_price_paths.png" else "illustrative_price_path.png"
    path <- match(illustrative_id, sim$path_id)
    stopifnot(!is.na(path))
    png(file.path(figure_dir, file), 1550, 1280, res = 150)
    on.exit(dev.off())
    par(mfrow = c(3, 1), mar = c(2.6, 4.8, 1.8, 1.3), oma = c(1.1, 0.4, 3.4, 0),
        mgp = c(2.9, 0.7, 0), las = 1)
    for (f in fuels) {
      a <- sim$anchors[[f]]
      price <- sim$prices[[f]]
      dates <- sim$dates
      label <- if (f == "naphtha") "Renewable naphtha (75% of wholesale gasoline)" else labels[[f]]
      panel(dates, range(price, a$low, a$high), label)
      if (all_paths) {
        matlines(as.numeric(dates), price, lty = 1, lwd = 0.5,
                 col = adjustcolor(colors[[f]], alpha.f = 0.035))
        lines(dates, a$low, col = "#384D57", lty = 3, type = "s")
        lines(dates, a$high, col = "#384D57", lty = 3, type = "s")
      } else {
        # The supply-case anchors change in January and stay fixed for the rest of each year.
        step_dates <- rep(dates, each = 2)[-1]
        low <- head(rep(a$low, each = 2), -1)
        high <- head(rep(a$high, each = 2), -1)
        polygon(c(step_dates, rev(step_dates)), c(low, rev(high)),
                col = adjustcolor(colors[[f]], alpha.f = 0.16), border = NA)
        lines(dates, price[, path], col = colors[[f]], lwd = 1.5)
      }
      lines(dates, a$median, type = "s", col = "#232627", lty = 2, lwd = 1.4)
    }
    title <- if (all_paths) sprintf("All %s joint price paths", format(length(sim$path_id), big.mark = ",")) else
      paste("Monthly prices on joint path", illustrative_id)
    key <- if (all_paths) "Dashed: baseline     Dotted: high- and low-supply anchors" else
      "Solid: simulated price     Dashed: baseline     Shading: high- and low-supply anchors"
    mtext(title, outer = TRUE, side = 3, line = 1.8, font = 2, cex = 1.2)
    mtext(key, outer = TRUE, side = 3, line = 0.3, cex = 0.82)
    mtext("Calendar year", outer = TRUE, side = 1, line = -0.3)
  }
  price_panels(FALSE)
  price_panels(TRUE)
}
