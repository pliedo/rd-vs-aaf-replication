assert_close <- function(actual, expected, tolerance = 1e-8) {
  stopifnot(length(actual) == length(expected), all(is.finite(actual)), all(is.finite(expected)),
            all(abs(actual - expected) <= tolerance))
}

# Check observed naphtha, all three wholesale anchors and the revenue term.
check_naphtha <- function(sim, quantities, margins, feed_cost, p) {
  stopifnot(identical(names(sim$prices), c("diesel", "jet", "naphtha")))
  raw <- read.csv("data/historical_fuel_and_cpi.csv")
  i <- match(sim$history$month, as.Date(raw$month))
  assert_close(sim$history$naphtha,
               raw$naphtha_nominal_usd_per_gal[i] * p$cpi_u_2025 / raw$cpi_u_nsa[i])
  # First and last matched Y values in the two Quality Bank exhibits.
  assert_close(42 * raw$naphtha_nominal_usd_per_gal[i[c(1, 115, 116, 232)]],
               c(82.2231, 47.7475, 40.1250, 68.4212))
  wholesale <- read.csv("data/aeo2026_fuel_anchors.csv")
  stopifnot(p$naphtha_gasoline_share == .75)
  for (fuel in c("diesel", "jet", "naphtha")) {
    source <- if (fuel != "naphtha" && price_basis == "end_user")
      read.csv("data/aeo2026_end_user_fuel_anchors.csv") else wholesale
    benchmark <- if (fuel == "naphtha") "gasoline" else fuel
    a <- source[source$fuel == benchmark, ]
    i <- match(as.integer(format(sim$dates, "%Y")), a$year)
    ref <- a[i, c("p05_2025_usd_per_gal", "p50_2025_usd_per_gal", "p95_2025_usd_per_gal")]
    if (fuel == "naphtha") ref <- ref * .75
    assert_close(as.matrix(sim$anchors[[fuel]]), as.matrix(ref))
  }
  # The independent wholesale gasoline extraction supplies a cross-check.
  gas <- read.csv("data/aeo2026_wholesale_gasoline.csv")
  a <- subset(wholesale, fuel == "gasoline")
  assert_close(as.matrix(a[match(gas$year, a$year), 3:5]), as.matrix(gas[, 2:4]))
  for (j in c(1L, which.max(quantities$naphtha))) {
    q <- quantities[j, ]
    implied <- margins[[j]] + feed_cost + q$hydrogen_cost -
      q$rd * sim$prices$diesel - q$aaf * sim$prices$jet
    assert_close(implied, q$naphtha * sim$prices$naphtha)
  }
}

check_price_generator <- function() {
  assert_close(price_quantile(c(0, .05, .5, .95, 1), 2, 3, 6),
               c(2 * (2 / 3)^(1/9), 2, 3, 6, 6 * 2^(1/9)))
  fuels <- c("diesel", "jet", "naphtha")
  p <- list(months = 3, burn_in = 4, independent_paths = 1, total_paths = 2, r_seed = 19)
  fits <- setNames(rep(list(list(phi = c(.6, -.2), shock_sd = .7)), 3), fuels)
  a <- setNames(rep(list(data.frame(low = rep(2, 3), median = 3, high = 6)), 3), fuels)
  C <- matrix(c(1, .3, .2, .3, 1, .7, .2, .7, 1), nrow = 3)
  sim <- simulate_prices(fits, C, a, p)
  # Independently step the recursion, then index the retained months, on both shock signs.
  set.seed(19, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  noise <- t(chol(C)) %*% matrix(rnorm(3 * 7), nrow = 3)
  for (i in 1:2) {
    z <- matrix(0, 3, 9)
    for (t in 1:7) z[, t + 2] <- .6 * z[, t+1] - .2 * z[, t] + .7 * c(1, -1)[i] * noise[, t]
    for (j in 1:3) assert_close(sim[[j]][, i], price_quantile(pnorm(z[j, 7:9]), 2, 3, 6))
  }
}

check_refinery_math <- function(masks) {
  # Two months and two settings. The month-one winner changes before the parity rate.
  m <- list(joint = list(matrix(c(-4, -1)), matrix(c(-5, -9))), specialized = matrix(0, 2, 1),
            q = data.frame(aaf = c(1, 3), rd = c(2, 1), naphtha = c(1, 1)),
            q_rd = data.frame(aaf = 0, rd = 2, naphtha = 1), fixed = 1L, w = c(1, .8), path_id = 1L)
  always <- solve_support(m)
  assert_close(always$rate, (5 + .8) / (3 + .8))
  assert_close(always$away_from_fixed_share, .5)
  assert_close(solve_support(m, naphtha_rate = 2)$rate, always$rate)
  early <- solve_support(m, paid = c(TRUE, FALSE))
  late <- solve_support(m, paid = c(FALSE, TRUE))
  assert_close(early$rate, (5 + .8) / 3)
  assert_close(late$rate, (4 + .8 * 9) / (.8 * 3))
  assert_close(early$discounted_joint_payments_usd, early$rate * 3)
  # Fixed technology gives the closed-form gap divided by discounted eligible gallons.
  m$joint <- m$joint[1]
  m$q <- m$q[1, , drop = FALSE]
  assert_close(solve_support(m, paid = c(FALSE, TRUE))$rate, (4 + .8) / .8)
  assert_close(solve_support(m, target = 2)$rate, (4 + .8 + 2 * sum(m$w)) / sum(m$w))
  assert_close(solve_support(m, objective = "break_even")$rate, (4 + .8) / (3 * sum(m$w)))
  m$joint[[1]][, 1] <- 5
  assert_close(solve_support(m, objective = "break_even")$rate, 0)
  assert_close(solve_support(m)$rate, -5)
  # Check the schedules actually used, including any partial final year.
  months <- seq_along(masks$continuous)
  stopifnot(all(masks$continuous),
            identical(masks$intermittent_4, rep(c(rep(TRUE, 48), rep(FALSE, 48)), length.out = length(months))),
            identical(masks$intermittent_8, rep(c(rep(TRUE, 96), rep(FALSE, 96)), length.out = length(months))),
            identical(masks$first_4, months <= 48), identical(masks$first_8, months <= 96),
            identical(masks$delay_4, months > 48), identical(masks$delay_8, months > 96))
  dates <- as.Date(c("2029-09-01", "2029-10-01", "2030-01-01", "2036-09-01", "2036-10-01", "2048-12-01"))
  soy <- soybean_oil_price(dates)
  assert_close(soy[2] / soy[1], .450 / .465)
  stopifnot(soy[3] < soy[2])
  assert_close(soy[4:6], rep(soy[4], 3))
}

check_experiment_results <- function(samples, p) {
  select <- function(exp, scenario, measure) {
    d <- samples[samples$experiment == exp & samples$scenario == scenario & samples$measure == measure, ]
    stopifnot(nrow(d) == p$total_paths, !anyDuplicated(d$path_id))
    d$usd_per_gal[order(d$path_id)]
  }
  first <- select("break_even", "first", "common_rate")
  stopifnot(all(first >= 0))
  assert_close(first, pmin(select("break_even", "specialized", "common_rate"),
                           select("break_even", "joint", "common_rate")))
  parity <- select("relative_support", "naphtha_0", "aaf_premium")
  assert_close(parity, select("capital", "capex_0M", "aaf_premium"))
  # Exp. 4 reports the absolute AAF rate. Compare in the same units as exp. 2.
  assert_close(parity + p$rd_support, select("timing", "continuous", "paid_aaf_rate"))
  capital <- samples[samples$experiment == "capital", ]
  cost <- as.numeric(sub("M$", "", sub("^capex_", "", capital$scenario)))
  for (idx in split(seq_len(nrow(capital)), capital$path_id)) {
    stopifnot(all(diff(capital$usd_per_gal[idx[order(cost[idx])]]) >= -1e-8))
  }
  invisible(TRUE)
}

check_volatility <- function() {
  baseline <- 1:12
  # Every path tracks the same trend at a different level. Deviations have zero dispersion.
  price <- outer(baseline, 1:20, "+")
  sim <- list(path_id = 1:20, prices = list(diesel = price, jet = price, naphtha = price),
              anchors = rep(list(list(median = baseline)), 3))
  names(sim$anchors) <- names(sim$prices)
  vol <- volatility_scores(sim)
  assert_close(vol$level_score, rep(sd(baseline), 20))
  assert_close(vol$deviation_score, rep(0, 20))
  stopifnot(identical(vol$path_id[vol$deviation_group == "low"], 1:2),
            identical(vol$path_id[vol$deviation_group == "high"], 19:20))
}
