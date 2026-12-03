experiment_3 <- function(model, p, table_dir, capital_costs = p$incremental_capex * c(0, 0.5, 1, 1.5, 2)) {
  mass <- p$annual_feed_mass_throughput
  if (is.na(mass)) mass <- p$capex_reference_volume_capacity * p$soybean_oil_lb_per_us_gal * 0.45359237
  batches <- mass / p$feed_basis / 12
  stopifnot(is.finite(batches), batches > 0)
  results <- lapply(capital_costs, function(cost) {
    target <- cost / (batches * sum(model$w))
    d <- solve_support(model, rd_rate = p$rd_support, target = target)
    transform(d, capital_usd = cost, batches_per_month = batches, rd_rate = p$rd_support,
              target_usd_per_batch = target, premium = rate - p$rd_support)
  })
  by_path <- do.call(rbind, results)
  write.csv(by_path, file.path(table_dir, "capital_by_path.csv"), row.names = FALSE)
  rate_sample(by_path$path_id, "capital", paste0("capex_", by_path$capital_usd / 1e6, "M"),
              "aaf_premium", by_path$premium)
}
