experiment_1 <- function(model, table_dir) {
  s <- model$q_rd
  specialized_margin <- colSums(model$specialized * model$w) / sum(model$w)
  specialized <- pmax(0, -specialized_margin / (s$rd + s$aaf))
  joint <- solve_support(model, objective = "break_even")
  first <- pmin(specialized, joint$rate)
  by_path <- data.frame(path_id = model$path_id, specialized = specialized, joint = joint$rate,
                        first = first, joint_away_from_fixed_share = joint$away_from_fixed_share)
  write.csv(by_path, file.path(table_dir, "break_even_by_path.csv"), row.names = FALSE)
  do.call(rbind, lapply(c("specialized", "joint", "first"), function(k)
    rate_sample(model$path_id, "break_even", k, "common_rate", by_path[[k]])))
}
