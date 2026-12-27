# scripts/segment_lut_area_lib.R, scripts/segment_flow_lib.R and scripts/segment_flow_check_lib.R in
# one environment, as the scripts that use them load them, and a made-up basin (#374).
segment_flow_libs <- function() {
  d <- testthat::test_path("..", "..", "scripts")
  testthat::skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  e <- new.env(parent = asNamespace("wet"))
  for (f in c("segment_lut_area_lib.R", "segment_flow_lib.R", "segment_flow_check_lib.R")) {
    sys.source(file.path(d, f), envir = e)
  }
  e
}

# Three polygons and seven segments. 11 and 12 are on polygon 91's line, 12 above its outlet (the
# case); 13 is coded as its polygon 92; 14 is on 92's line, its polygon coded above it; 15 is a side
# channel in 91; 16 is a tree segment in the case with no routed flow; 17 has no polygon.
sf_polygons <- function() {
  data.frame(watershed_feature_id = c(91L, 92L, 93L), wscode = c("100.1", "100.2", "100.3"),
             upstream_area_m2 = c(117.31e6, 23.77e6, 9.13e6))
}
sf_segments <- function() {
  data.frame(
    linear_feature_id = 11:17, watershed_group_code = "SALR",
    watershed_feature_id = c(91L, 91L, 92L, 92L, 91L, 93L, NA),
    own_line = c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, FALSE),
    sl = c("100.1.1", "100.1.3", "100.2.2", "100.2.1", "100.1.3", "100.3.7", "100.4"),
    pl = c("100.1.1", "100.1.1", "100.2.2", "100.2.2", "100.1.1", "100.3.2", NA),
    poly_lower = c(FALSE, TRUE, FALSE, FALSE, TRUE, TRUE, NA),
    area_tree_m2 = c(117.01e6, 41.93e6, 23.5e6, 23.1e6, NA, 7.07e6, NA)
  )
}
# the same segments as the check's own query gives them
sf_apart <- function() {
  s <- sf_segments()
  data.frame(s[c("linear_feature_id", "watershed_group_code", "watershed_feature_id")],
             blue_line_key = c(1, 1, 2, 2, 5, 3, 4), watershed_key = c(1, 1, 2, 2, 1, 3, 4),
             wscode = c("100.1", "100.1", "100.2", "100.2", "100.1", "100.3", "100.4"),
             code_below = s$poly_lower, tree_ha = s$area_tree_m2 / 1e4)
}
# The build before the rule, as wet makes it: monthly rows of both sources. 14's routed flow is far
# under the balance's, and 12's is under 0.2 of the balance's at the polygon's outlet and over 0.2
# of it at the segment, so a pick made on the scaled flow differs there.
sf_monthly <- function(time = c("month", "doy")) {
  time <- match.arg(time)
  t <- if (time == "month") 0:12 else 1:365
  days <- if (time == "month") unname(c(365.25, wet_month_days())) else rep(1, 365)
  p <- sf_polygons()
  s <- sf_segments()[1:6, ]
  area <- p$upstream_area_m2[match(s$watershed_feature_id, p$watershed_feature_id)]
  depth <- c(611.7, 402.3, 377.9)[match(s$watershed_feature_id, p$watershed_feature_id)] / 365.25
  shape <- 1 + 0.73 * sin(t / max(t) * 6)
  if (time == "month") shape[1] <- mean(shape[-1])
  base <- function(i) {
    data.frame(linear_feature_id = rep(s$linear_feature_id[i], each = length(t)), t = rep(t, length(i)),
               watershed_group_code = "SALR", period = "1981-2010")
  }
  pack <- function(x) stats::setNames(x[c("linear_feature_id", "watershed_group_code", "t", "runoff_mm", "q_m3s",
                                          "coverage", "period", "pick")],
                                      c("linear_feature_id", "watershed_group_code", time, "runoff_mm", "q_m3s",
                                        "coverage", "period", "pick"))
  b <- base(1:6)
  b$runoff_mm <- as.vector(outer(shape * days, depth))
  b$q_m3s <- wet_mm_to_m3s(b$runoff_mm, rep(area, each = length(t)), rep(days, 6))
  b$coverage <- 0.97
  b$pick <- rep(c(FALSE, TRUE, FALSE, TRUE, FALSE, TRUE), each = length(t))
  r <- base(1:5)
  r$q_m3s <- 1.0003 * b$q_m3s[seq_len(nrow(r))] * rep(c(0.9, 0.12, 1.1, 0.05, 0.01), each = length(t))
  r$runoff_mm <- r$q_m3s * rep(days, 5) * 86400 / rep(area[1:5], each = length(t)) * 1000
  r$runoff_mm[r$linear_feature_id == 15L] <- NA
  r$coverage <- NA_real_
  r$pick <- rep(c(TRUE, FALSE, TRUE, FALSE, TRUE), each = length(t))
  list(wet_balance = pack(b), pcic_routed = pack(r))
}
# and with the rule, by the functions the tables are made with
sf_build <- function(e, old) {
  s <- sf_segments()
  p <- sf_polygons()
  ratio <- e$sfl_ratio(data.frame(s, case = e$sla_class(data.frame(wf = s$watershed_feature_id, s)) == "downstream"),
                       p$upstream_area_m2[match(s$watershed_feature_id, p$watershed_feature_id)])
  lapply(stats::setNames(names(old), names(old)), function(src) {
    x <- old[[src]]
    k <- if (src == "wet_balance") ratio[match(x$linear_feature_id, s$linear_feature_id)] else rep(NA_real_, nrow(x))
    x$q_m3s <- e$sfl_flow(x$q_m3s, k)
    x$area_source <- e$sfl_area_source(k)
    x
  })
}
