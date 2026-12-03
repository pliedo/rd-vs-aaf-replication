payment_schedules <- function(months) {
  year <- (seq_len(months) - 1L) %/% 12L
  list(continuous = rep(TRUE, months),
       intermittent_4 = year %% 8L < 4L, intermittent_8 = year %% 16L < 8L,
       first_4 = year < 4L, first_8 = year < 8L,
       delay_4 = year >= 4L, delay_8 = year >= 8L)
}

experiment_4 <- function(model, p, table_dir) {
  schedules <- payment_schedules(length(model$w))
  results <- lapply(names(schedules), function(name) {
    paid <- schedules[[name]]
    d <- solve_support(model, rd_rate = p$rd_support, paid = paid)
    transform(d, schedule = name, paid_months = sum(paid))
  })
  by_path <- do.call(rbind, results)
  continuous <- by_path[by_path$schedule == "continuous", ]
  by_path$change_from_continuous <- by_path$rate - continuous$rate[match(by_path$path_id, continuous$path_id)]
  write.csv(by_path, file.path(table_dir, "timing_by_path.csv"), row.names = FALSE)
  cash <- aggregate(cbind(discounted_paid_eligible_gal, discounted_joint_payments_usd,
                          away_from_fixed_share) ~ schedule + paid_months, by_path, mean)
  write.csv(cash, file.path(table_dir, "timing_payments.csv"), row.names = FALSE)
  changing <- by_path$schedule != "continuous"
  rbind(rate_sample(by_path$path_id, "timing", by_path$schedule, "paid_aaf_rate", by_path$rate),
        rate_sample(by_path$path_id[changing], "timing", by_path$schedule[changing],
                    "change_from_continuous", by_path$change_from_continuous[changing]))
}
