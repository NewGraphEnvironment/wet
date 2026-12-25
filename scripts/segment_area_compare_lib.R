# The comparison behind scripts/segment_area_compare.R (#373): two builds of the catchment tree's
# segment_traits dataset, row by row, to show that giving segments measured further down their river
# the main-flow tree's area changed that and nothing else. In no published tree's code list: it reads
# two trees and makes nothing in either, and it is apart from the libs the build sources so that a
# later fix here stales no tree. Tested by tests/testthat/test-segment_area_compare_lib.R.

# An area's change is the area before over the area after, less one: 0.05 read 5 % high before.
sac_gaps <- c(0.01, 0.05, 0.10, 0.25, 0.50, 1)

# `old` and `new`: one row per segment, the same segments in each (refused otherwise), `old` with
# the columns before area_source, `new` with it. Every column but log_area and area_source is held
# identical on every row (an NA equal to an NA alone), and log_area on every row whose area_source is
# not mainflow_tree. Returns n; `other`, the rows differing by column; `outside`, the rows whose
# log_area differs outside the case; `case`, the case's rows (linear_feature_id,
# watershed_group_code, trait_status, before and after in km2, change); and by_source.
sac_compare <- function(old, new) {
  cols <- setdiff(names(new), "area_source")
  if (!identical(names(old), cols)) stop("the trees' columns differ by more than area_source")
  for (x in list(old, new)) {
    if (anyNA(x$linear_feature_id) || anyDuplicated(x$linear_feature_id)) stop("a segment id is missing or repeated")
  }
  if (nrow(old) != nrow(new)) stop("the two trees hold different segments")
  i <- match(new$linear_feature_id, old$linear_feature_id)
  if (anyNA(i)) stop("the two trees hold different segments")
  if (!identical(i, seq_along(i))) old <- old[i, ]
  same <- function(a, b) (is.na(a) & is.na(b)) | (a == b) %in% TRUE
  case <- new$area_source %in% "mainflow_tree"
  held <- setdiff(cols, c("linear_feature_id", "log_area"))
  other <- vapply(held, function(k) sum(!same(old[[k]], new[[k]])), 0L)
  before <- 10^old$log_area[case]
  after <- 10^new$log_area[case]
  list(
    n = nrow(new), other = other, outside = sum(!same(old$log_area, new$log_area) & !case),
    case = data.frame(new[case, c("linear_feature_id", "watershed_group_code", "trait_status")], before = before,
                      after = after, change = before / after - 1, row.names = NULL, stringsAsFactors = FALSE),
    by_source = table(factor(new$area_source, c("polygon", "mainflow_tree")), useNA = "always")
  )
}

# Nothing but the area moved, and it moved only on rows that say so.
sac_ok <- function(cmp) all(cmp$other == 0L) && cmp$outside == 0L && nrow(cmp$case) > 0L && !anyNA(cmp$case$change)

# The report's lines for `cmp`, of the trees whose parts digests are `old_md5` and `new_md5`; `river`
# the ids of the segments printed one by one, headed by `river_name`. No path or time.
sac_lines <- function(cmp, old_md5, new_md5, river, river_name) {
  cnt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
  k <- cmp$case
  g <- split(k$change, k$watershed_group_code)
  g <- g[order(names(g), method = "radix")]
  j <- match(river, k$linear_feature_id)
  moved <- cmp$other[cmp$other > 0L]
  past <- function(f) cnt(vapply(sac_gaps, function(t) sum(f(k$change, t)), 0L))
  c(
    paste("# The catchment tree before and after segments measured further down their river took their own area",
          "(#373), by scripts/segment_area_compare.R"),
    "",
    sprintf("before: tree parts md5 %s", old_md5),
    sprintf("after:  tree parts md5 %s", new_md5),
    "",
    sprintf("segments compared: %s, the same in both trees", cnt(cmp$n)),
    sprintf("area_source: polygon %s, mainflow_tree %s, none %s", cnt(cmp$by_source[[1]]), cnt(cmp$by_source[[2]]),
            cnt(cmp$by_source[[3]])),
    sprintf("rows differing in any column but log_area and area_source: %s (%s) -> %s", cnt(sum(cmp$other)),
            if (length(moved)) paste(names(moved), moved, collapse = ", ") else "no column",
            if (length(moved)) "FAIL" else "pass"),
    sprintf("rows whose log_area differs where area_source is not mainflow_tree: %s -> %s", cnt(cmp$outside),
            if (cmp$outside == 0L) "pass" else "FAIL"),
    sprintf("rows with the main-flow tree's area: %s; trait_status %s", cnt(nrow(k)),
            paste(names(table(k$trait_status)), cnt(as.integer(table(k$trait_status))), collapse = ", ")),
    "",
    "## The change on those rows: the area before over the area after, less one",
    sprintf("over %3g %% either way: %s; read high before %s, low %s", 100 * sac_gaps,
            past(function(v, t) abs(v) > t), past(function(v, t) v > t), past(function(v, t) v < -t)),
    sprintf("quartiles: %s", paste(sprintf("%.1f %%", 100 * stats::quantile(k$change, c(.25, .5, .75), na.rm = TRUE)),
                                   collapse = ", ")),
    "",
    sprintf("## %s", river_name),
    sprintf("segment %-9s before %10.2f km2  after %10.2f km2", river, k$before[j], k$after[j]),
    "",
    "## By watershed group (rows with the main-flow tree's area, over 5 % either way, the largest change)",
    sprintf("%s %s %s %.1f %%", names(g), cnt(lengths(g)), cnt(vapply(g, function(v) sum(abs(v) > 0.05), 0L)),
            100 * vapply(g, function(v) v[which.max(abs(v))], 0))
  )
}
