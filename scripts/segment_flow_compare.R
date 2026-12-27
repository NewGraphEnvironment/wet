# What giving the balance's flow the segment's own area changed in the published discharge (#374):
# the set-aside build before the rule against the build with it, every monthly and daily row.
#
#   Rscript scripts/segment_flow_compare.R <set-aside manifest.json>
#   WET_SFC_TABLE=1 Rscript scripts/segment_flow_compare.R <set-aside manifest.json>
#     # the monthly table's files in place of a built tree
#
# On the balance's rows of the segments measured further down their river, the flow must be the
# earlier one times the main-flow tree's area over the polygon's and area_source mainflow_tree; on
# every other row the flow must be the earlier one to the bit and the mark polygon. Every other
# column must be identical on every row, and so must the watershed parts and the fit files. The rule
# is scripts/segment_flow_check_lib.R's, restated apart from the code that makes the tables.
#
# The set-aside tree is held to the parts digest the publish report named at old_report_at, the new
# one, data/publish/discharge/fwa/v1/, to the report at HEAD, and every file of both to its
# manifest. It can be rerun only while the set-aside copy exists. The database's main-flow tree and
# lookup must be the ones the segment report at HEAD names. Writes
# data/checks/segment_flow_compare_<release>.txt, which holds no path or time, before it exits
# non-zero on a failed check; WET_SFC_TABLE=1 writes data/logs/374/segment_flow_compare_table.txt
# in its place. WET_WORKERS processes (4 unless set), each one part at a time. Connection from
# WET_PG*; needs the province run.

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/segment_lut_area_lib.R")
source("scripts/segment_flow_check_lib.R")
source("scripts/discharge_publish_lib.R")  # the report's lines naming a tree
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
fmt_n <- function(x) formatC(x, format = "d", big.mark = ",")
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !file.exists(args[1])) {
  stop("usage: Rscript scripts/segment_flow_compare.R <set-aside manifest.json>")
}
table_only <- identical(Sys.getenv("WET_SFC_TABLE"), "1")
workers <- as.integer(Sys.getenv("WET_WORKERS", "4"))
stopifnot(!is.na(workers), workers >= 1L)
release <- wb_release()
key_dir <- wb_key_dir()
fit_dir <- wb_fit_dir(key_dir, release)
f_publish <- wb_report("discharge_publish", release)
f_segment <- wb_report("segment_output", release)
f_report <- if (table_only) {
  "data/logs/374/segment_flow_compare_table.txt"
} else {
  wb_report("segment_flow_compare", release)
}
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
old_report_at <- "5b45fbe6"  # the commit holding the set-aside build's publish report
bulkley <- c(17076630, 17077989, 17078112, 17077858, 17077857)

# ---- the two trees, each the one its report names -------------------------------------------------
report_at <- function(rev, f) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0(rev, ":", f))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show ", rev, ":", f, " failed: ", paste(x, collapse = " "))
  if (any(grepl("FAIL", x))) stop(f, " at ", rev, " names a failed check")
  x
}
tree <- function(manifest, rev, label) {
  k <- wet_catalog(manifest)
  # its parts, and the fit and receipt beside them
  lines <- c(publish_tree_line(k), publish_fit_lines(k))
  if (!all(lines %in% report_at(rev, f_publish))) {
    stop("the ", label, " tree is not the one ", f_publish, " names at ", rev, ": ", paste(lines, collapse = "; "))
  }
  list(cat = k, md5 = wet_catalog_digest(k), files = wet_catalog_files(k))
}
old <- tree(args[1], old_report_at, "set-aside")
new <- if (!table_only) tree(file.path("data", "publish", "discharge", "fwa", "v1", "manifest.json"), "HEAD", "new")
pg <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                 dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"),
                 password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10)
}
rd <- sfc_fetch(pg)
inputs <- c(paste("main-flow tree: md5", rd$tree_md5), paste("lookup: md5", rd$lut_md5))
seg_report <- if (table_only) readLines(f_segment) else report_at("HEAD", f_segment)
if (!all(inputs %in% seg_report)) {
  stop("the database's main-flow tree or lookup is not the one ", f_segment, " names: ", paste(inputs, collapse = "; "))
}
if (!table_only && !identical(attr(new$cat, "fit")$province_run, basename(key_dir))) {
  stop("the new tree was built from another province run than ", basename(key_dir))
}
rule <- sfc_rule(rd$apart, sfc_polygons(key_dir))[c("linear_feature_id", "case", "ratio")]
case_line <- paste("segments further down their river: md5", sfc_case_md5(rule))
if (!case_line %in% seg_report) stop("the rule restated does not give the segments ", f_segment, " names")
rm(rd)
stamp(fmt_n(sum(rule$case)), " segments in the case")

# ---- every segment part of both, a part at a time ---------------------------------------------------
seg_parts <- function(k) {
  k <- k[k$dataset %in% paste0("discharge/fwa/v1/segment_", c("monthly", "daily")), ]
  data.frame(time = ifelse(grepl("monthly$", k$dataset), "month", "doy"), source = k$source, code = k$code,
             href = k$href, bytes = k$bytes, rows = k$rows)
}
o <- seg_parts(old$cat)
n <- if (table_only) {
  o <- o[o$time == "month", ]
  # the table's own files and the sources each holds
  f <- list.files(file.path(fit_dir, "segment"), "[.]parquet$", full.names = TRUE)
  duck <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  held <- do.call(rbind, lapply(f, function(x) {
    h <- DBI::dbGetQuery(duck, sprintf("SELECT source, count(*)::DOUBLE AS rows FROM read_parquet('%s') GROUP BY 1", x))
    if (nrow(h)) data.frame(time = "month", h, code = sub("[.]parquet$", "", basename(x)), href = x)
  }))
  DBI::dbDisconnect(duck, shutdown = TRUE)
  held
} else {
  seg_parts(new$cat)
}
pairs <- merge(o, n[c("time", "source", "code", "href", "rows")], by = c("time", "source", "code"), all = TRUE,
               suffixes = c("_old", "_new"))
unpaired <- pairs[is.na(pairs$href_old) | is.na(pairs$href_new), ]
pairs <- pairs[!is.na(pairs$href_old) & !is.na(pairs$href_new), ]
pairs <- pairs[order(-pairs$bytes, pairs$time, pairs$source, pairs$code), ]
cl <- parallel::makeCluster(workers)
wd <- getwd()
parallel::clusterExport(cl, c("wd", "rule", "table_only"))
invisible(parallel::clusterEvalQ(cl, {
  setwd(wd)
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/segment_flow_check_lib.R")
  duck <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  DBI::dbExecute(duck, "SET threads = 2")
  DBI::dbWriteTable(duck, "rule", rule)
  rm(rule)
}))
verify <- function(files) {
  i <- split(order(-files$bytes), rep_len(seq_len(4L * workers), nrow(files)))
  v <- parallel::clusterApplyLB(cl, lapply(i, function(k) files[k, ]), function(f) wet_catalog_verify(f))
  v <- do.call(rbind, v)
  if (!all(v$ok)) stop("files do not match their manifest: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
  nrow(v)
}
n_files <- verify(old$files) + if (table_only) 0L else verify(new$files)
stamp(n_files, " files match their manifests")
r <- parallel::clusterApplyLB(cl, lapply(seq_len(nrow(pairs)), function(i) pairs[i, ]), function(p) {
  # the table's files hold both sources and no watershed group, which the publish adds
  rel <- function(f, where = "") sprintf("(SELECT * FROM read_parquet('%s', hive_partitioning = false)%s)", f, where)
  cols <- c(if (!table_only) "watershed_group_code", "runoff_mm", "coverage", "period", "pick")
  one <- if (table_only) sprintf(" WHERE source = '%s'", p$source) else ""
  k <- sfc_compare(duck, rel(p$href_old), rel(p$href_new, one), "rule", p$source, p$time, cols)
  cbind(p[c("time", "code")], k)
})
r <- do.call(rbind, r)
parallel::stopCluster(cl)
listed <- r$rows == pairs$rows_old & r$rows == pairs$rows_new  # r is in the pairs' order
sums <- setdiff(names(r), c("time", "code", "source", "largest"))
tot <- stats::aggregate(r[sums], r[c("time", "source")], sum)
tot$largest <- stats::aggregate(r["largest"], r[c("time", "source")], max)$largest
tot <- tot[order(tot$time != "month", tot$source), ]
stamp("compared")

# ---- how far the annual flow moved, and the upper Bulkley ---------------------------------------------
duck <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
DBI::dbWriteTable(duck, "rule", rule[rule$case, ])
m <- pairs[pairs$time == "month" & pairs$source == "wet_balance", ]
annual <- function(f) {
  sprintf("(SELECT linear_feature_id, q_m3s, pick FROM read_parquet([%s], hive_partitioning = false)
            WHERE month = 0 AND %s)", paste(sprintf("'%s'", unique(f)), collapse = ", "),
          if (table_only && identical(f, m$href_new)) "source = 'wet_balance'" else "true")
}
moved <- DBI::dbGetQuery(duck, sprintf("
  SELECT o.linear_feature_id::DOUBLE AS id, o.q_m3s AS was, n.q_m3s AS now, n.pick AS pick
  FROM %s o JOIN %s n USING (linear_feature_id) JOIN rule USING (linear_feature_id) ORDER BY 1",
  annual(m$href_old), annual(m$href_new)))
DBI::dbDisconnect(duck, shutdown = TRUE)
change <- ifelse(moved$was == 0, NA, moved$now / moved$was - 1)
moved_line <- function(k, label) {
  g <- change[k & !is.na(change)]
  sprintf("%-28s %7s %9.1f %9.1f %9.1f %9s %9s %9s", label, fmt_n(sum(k)), 100 * stats::quantile(g, 0.25),
          100 * stats::median(g), 100 * stats::quantile(g, 0.75), fmt_n(sum(abs(g) > 0.05)), fmt_n(sum(abs(g) > 0.25)),
          fmt_n(sum(g < -0.5)))
}
five <- moved[match(bulkley, moved$id), ]

# ---- the checks and the report ----------------------------------------------------------------------------
same_files <- function(role) {
  pick <- function(k) k[order(k$key), c("key", "md5")]
  a <- if (role == "watershed") old$cat[grepl("watershed_monthly$", old$cat$dataset), ] else attr(old$cat, "fit")$files
  b <- if (role == "watershed") new$cat[grepl("watershed_monthly$", new$cat$dataset), ] else attr(new$cat, "fit")$files
  a <- pick(a)
  b <- pick(b)
  c(files = nrow(b), same = sum(b$md5 == a$md5[match(b$key, a$key)], na.rm = TRUE), missing = sum(!a$key %in% b$key))
}
checks <- c(
  `every part has its twin in the other build` = nrow(unpaired) == 0L,
  `every pair holds the rows each build lists for it, none twice` = all(listed),
  stats::setNames(vapply(sfc_faults, function(k) sum(tot[[k]]) == 0, TRUE),
                  c("no row is in one build only", "every other column is identical on every row",
                    "every flow is the earlier one, times the two areas' ratio in the case",
                    "every mark is the rule's")),
  `no flow of routed PCIC's changed, and the balance's only in the case` =
    all(tot$scaled[tot$source == "wet_balance"] > 0) && all(tot$moved <= tot$scaled),
  `the upper Bulkley's five segments are in the case` = !anyNA(five$id)
)
if (!table_only) {
  ws <- same_files("watershed")
  fit <- same_files("fit")
  all_same <- function(x) x[["same"]] == x[["files"]] && x[["missing"]] == 0
  checks <- c(checks, `the watershed parts are byte for byte the earlier ones` = all_same(ws),
              `the fit files are byte for byte the earlier ones` = all_same(fit))
}
lines <- c(
  "The balance's flow on the segment's own area against the build before it (#374), by scripts/segment_flow_compare.R",
  if (table_only) "REHEARSAL: the monthly table's files, not a built tree", "",
  paste("before: tree parts md5", old$md5),
  if (!table_only) paste("after:  tree parts md5", new$md5),
  inputs, case_line, sprintf("the polygons' areas: province run %s", basename(key_dir)), "",
  "## Every row of both builds",
  "scaled: the balance's rows on segments measured further down their river; moved: every row whose flow changed;",
  "largest: the largest relative distance of a scaled flow from the earlier one times the two areas' ratio.",
  sprintf("%-8s %-12s %15s %9s %7s %6s %6s %12s %12s %9s", "rows by", "source", "rows", "one side", "other", "flow",
          "mark", "scaled", "moved", "largest"),
  sprintf("%-8s %-12s %15s %9.0f %7.0f %6.0f %6.0f %12s %12s %9.2g", tot$time, tot$source, fmt_n(tot$rows),
          tot$one_side, tot$other, tot$flow, tot$mark, fmt_n(tot$scaled), fmt_n(tot$moved), tot$largest),
  if (nrow(unpaired)) sprintf("in one build only: %s %s %s", unpaired$time, unpaired$source, unpaired$code), "",
  if (!table_only) {
    c(sprintf("watershed parts: %d, %d with the earlier bytes", ws[["files"]], ws[["same"]]),
      sprintf("fit files: %d, %d with the earlier bytes", fit[["files"]], fit[["same"]]), "")
  },
  "## How far the balance's mean annual flow moved on the segments in the case, % of the earlier flow",
  sprintf("%-28s %7s %9s %9s %9s %9s %9s %9s", "", "n", "quartile", "median", "quartile", ">5 %", ">25 %", "halved"),
  moved_line(moved$pick, "the balance is the default"),
  moved_line(!moved$pick, "routed PCIC is the default"),
  sprintf("with no flow before: %d", sum(moved$was == 0)), "",
  "## The upper Bulkley (blue line 360873822), mean annual flow, m3/s",
  sprintf("  %-9.0f %8.3f -> %8.3f  %s", five$id, five$was, five$now,
          ifelse(five$pick, "default", "routed PCIC is the default")), "",
  "## Checks", sprintf("%s -> %s", names(checks), ifelse(checks, "pass", "FAIL"))
)
writeLines(lines, f_report)
cat(lines, sep = "\n")
stamp("wrote ", f_report)
if (!all(checks)) quit(status = 1L)
