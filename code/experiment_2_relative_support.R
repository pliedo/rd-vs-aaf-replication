experiment_2 <- function(model, p, table_dir, naphtha_rates = c(0, 1, 2)) {
  results <- lapply(naphtha_rates, function(n) {
    d <- solve_support(model, rd_rate = p$rd_support, naphtha_rate = n)
    transform(d, naphtha_rate = n, rd_rate = p$rd_support, premium = rate - p$rd_support)
  })
  by_path <- do.call(rbind, results)
  write.csv(by_path, file.path(table_dir, "relative_support_by_path.csv"), row.names = FALSE)
  # Mean gallons per 100 kg batch, averaging months and then paths at each path's parity rate.
  mix <- aggregate(cbind(mean_aaf_gal, mean_rd_gal, mean_naphtha_gal, away_from_fixed_share) ~
                     rd_rate + naphtha_rate, data = by_path, FUN = mean)
  write.csv(mix, file.path(table_dir, "relative_support_fuel_mix.csv"), row.names = FALSE)
  rate_sample(by_path$path_id, "relative_support", paste0("naphtha_", by_path$naphtha_rate),
              "aaf_premium", by_path$premium)
}
