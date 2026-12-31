# Publish the Fraser's scenario flows (#398, #406) to s3://fresh-bc/discharge_scenario/fwa/v1/
# (research/pcic_scenarios.md): mean monthly and annual flow on each segment, for two pathways, six
# climate models and their median, and four periods.
#
#   Rscript scripts/scenario_publish.R                 # BUILD: the local tree, its manifest, the report
#   WET_PUBLISH=1 Rscript scripts/scenario_publish.R   # PUBLISH: upload the built tree, then verify it
#   WET_SP_GROUPS=SALR,CHWK [WET_SP_PLANT=all] Rscript scripts/scenario_publish.R   # a trial, never published
#
# BUILD makes no accumulation and no request to PCIC. It reads the 48 accumulations
# scripts/scenario_output.R kept, each held to its line in data/checks/scenario_output_20260717.txt, gives
# each segment on its polygon's own line that polygon's depths (scripts/scenario_publish_lib.R), and
# writes one part a pathway and model, each row group one watershed group's:
#   <WET_DATA_ROOT>/publish/discharge_scenario/fwa/v1/segment_monthly/scenario=/forcing=/source=/part-100.parquet
#   <WET_DATA_ROOT>/publish/discharge_scenario/fwa/v1/receipt.json, manifest.json
# plus the tracked report data/checks/scenario_publish_20260717.txt, which holds no time, host or path, so a
# rerun at one commit writes it byte for byte. The checks read the parts back from disk and hold them to
# the rule restated (scripts/segment_flow_check_lib.R) from a read of the database and of the province
# run's upstream areas of their own. The manifest is written under another name and moved into place
# only when every check passes.
#
# A trial builds the watershed groups named from a tree that may be dirty, under
# <WET_DATA_ROOT>/logs/406/trial/, and with WET_SP_PLANT (names of sp_plants, or `all`) writes one part
# again with each fault and shows which checks see it. It writes no tracked report.
#
# PUBLISH uploads that tree (each file a single PUT whose Content-MD5 S3 checks, skipping a part whose live
# ETag is already its md5), then the manifest, deletes keys under the prefix the manifest no longer
# names, reads the public manifest anonymously and verifies every file, and rewrites the report's
# live-build line for a commit. It refuses unless the report naming this tree is committed and the files
# the build reads (sp_code_files) are unchanged since the build's commit. Anonymous reads under
# discharge_scenario/* need a bucket-policy change made outside this repo.
#
# Needs arrow, duckdb, crate (the release carrying the schema), fwapg from WET_PG* (with the main-flow
# tree) and WET_FWAPG_COMMIT naming its build, WET_PROVINCE_RUN naming the directory of the province run
# the segment report names (its upstream/100.rds is read), WET_WORKERS processes (3; each holds up to
# about 5 GB), and for PUBLISH the aws CLI with write access to the bucket. BUILD loads one pathway's annual
# default rows into the database under discharge_scenario, compares them and drops the schema; it
# refuses to start where that schema exists.

publish <- identical(Sys.getenv("WET_PUBLISH"), "1")
trial <- setdiff(strsplit(Sys.getenv("WET_SP_GROUPS"), ",")[[1]], "")
plant <- setdiff(strsplit(Sys.getenv("WET_SP_PLANT"), ",")[[1]], "")
if (publish && length(c(trial, plant))) stop("a trial is never published: unset WET_SP_GROUPS and WET_SP_PLANT")
if (length(plant) && !length(trial)) stop("WET_SP_PLANT runs in a trial: name some watershed groups in WET_SP_GROUPS")
message(if (publish) "PUBLISH run" else if (length(trial)) "TRIAL run (no tracked report)" else "BUILD run (no upload)")
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
root <- file.path(data_root, if (length(trial)) file.path("logs", "406", "trial") else "publish",
                  "discharge_scenario", "fwa", "v1")
f_pending <- file.path(root, "manifest.pending.json")
# a BUILD that goes on to refuse must not leave the last tree publishable
if (!publish) {
  unlink(file.path(root, c("manifest.json", "receipt.json", basename(f_pending))))
  stopifnot(!file.exists(file.path(root, c("manifest.json", "receipt.json"))))
}
devtools::load_all(quiet = TRUE)
options(wet.pcic_base = "http://127.0.0.1:9")   # no request to PCIC: an address that refuses
source("scripts/scenario_publish_lib.R")
source("scripts/segment_flow_check_lib.R")
source("scripts/pcic_routed_lib.R")      # routed_own_line_sql
stopifnot(endsWith(root, sp_id), identical(sp_id, wet_scenario_id))
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
dirty <- git("status", "--porcelain", "--", "R", "scripts", "data/checks", "DESCRIPTION", "inst")
if (length(dirty) && !length(trial)) {
  stop("commit these first, so the manifest's commit can rebuild the tree:\n", paste(dirty, collapse = "\n"))
}
wet_commit <- git("rev-parse", "--short", "HEAD")
wet_commit_full <- git("rev-parse", "HEAD")
f_report <- if (length(trial)) {
  file.path(data_root, "logs", "406", "scenario_publish_trial.txt")
} else {
  file.path("data", "checks", sprintf("scenario_publish_%s.txt", sp_release))
}
live_heading <- "## The live build"

# The live build's catalogue, or the status its address answers where there is none. A bucket that
# allows no listing answers 403 for a file it does not hold, so 403 and 404 both say none can be
# read; any other failure stops the run rather than be reported as no build.
live_read <- function() {
  s <- curl::curl_fetch_memory(sp_url)$status_code
  if (s %in% c(403L, 404L)) return(as.integer(s))
  wet_catalog(sp_url)
}

live_line <- function(cat_local, cat_pub) {
  if (is.integer(cat_pub)) return(sprintf("no published build can be read at %s (HTTP %d)", sp_url, cat_pub))
  same <- sum(cat_local$md5 == cat_pub$md5[match(cat_local$key, cat_pub$key)], na.rm = TRUE)
  sprintf("parts identical to the published build %s: %d of %d here, %d published (%s); live parts md5 %s",
          attr(cat_pub, "provenance")$wet_commit, same, nrow(cat_local), nrow(cat_pub), sp_url,
          wet_catalog_digest(cat_pub))
}
tree_line <- function(cat_local) sprintf("tree parts md5 %s", wet_catalog_digest(cat_local))

if (publish) {
  # ---- PUBLISH: the tree BUILD wrote, unchanged, from code unchanged since -----------------------
  cat_local <- wet_catalog(file.path(root, "manifest.json"))
  built_at <- attr(cat_local, "provenance")$wet_commit
  if (!is.character(built_at) || length(built_at) != 1L || !grepl("^[0-9a-f]{7,40}$", built_at)) {
    stop("the manifest names no build commit")
  }
  changed <- git("diff", "--name-only", built_at, "HEAD", "--", sp_code_files)
  if (length(changed)) {
    stop("files the build reads changed since the tree was built at ", built_at, " (", paste(changed, collapse = ", "),
         "): rerun the build")
  }
  rep_head <- tryCatch(git("show", paste0("HEAD:", f_report)), error = function(e) character())
  if (!any(startsWith(rep_head, paste0("wet commit ", built_at, " "))) || sum(rep_head == tree_line(cat_local)) != 1L ||
        any(grepl("FAIL", rep_head))) {
    stop("commit the build's report ", f_report, " first; it must name build ", built_at, " and this tree's parts (",
         tree_line(cat_local), ") and fail no check")
  }
  files_local <- wet_catalog_files(cat_local)
  v <- wet_catalog_verify(files_local)
  if (!all(v$ok)) stop("the local tree no longer matches its manifest: ", paste(v$key[!v$ok], collapse = ", "))
  aws <- function(...) {
    x <- suppressWarnings(system2("aws", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(x, "status"))) {
      stop("aws ", paste(c(...)[1:2], collapse = " "), " failed: ", paste(x, collapse = " "))
    }
    x
  }
  md5_b64 <- function(hex) jsonlite::base64_enc(as.raw(strtoi(substring(hex, seq(1, 31, 2), seq(2, 32, 2)), 16L)))
  put <- function(file, key, type, md5, ...) {
    aws("s3api", "put-object", "--bucket", sp_bucket, "--key", key, "--body", file, "--content-md5", md5_b64(md5),
        "--content-type", type, ...)
  }
  live <- files_local
  live$href <- paste(sub("/manifest.json$", "", sp_url), live$key, sep = "/")
  same <- wet_catalog_verify(live)$ok
  stamp(sum(same), " of ", nrow(files_local), " files already live with these bytes")
  for (i in which(!same)) {
    type <- if (endsWith(files_local$key[i], ".json")) "application/json" else "application/vnd.apache.parquet"
    put(files_local$href[i], paste(sp_id, files_local$key[i], sep = "/"), type, files_local$md5[i],
        if (files_local$key[i] == "receipt.json") c("--cache-control", "no-cache"))
    stamp("put ", files_local$key[i])
  }
  f_man <- file.path(root, "manifest.json")
  put(f_man, paste(sp_id, "manifest.json", sep = "/"), "application/json", unname(tools::md5sum(f_man)),
      "--cache-control", "no-cache")
  keys <- aws("s3api", "list-objects-v2", "--bucket", sp_bucket, "--prefix", paste0(sp_id, "/"),
              "--query", "Contents[].Key", "--output", "text")
  keys <- setdiff(unlist(strsplit(keys, "\t")), c("None", ""))
  stale <- setdiff(keys, c(paste(sp_id, files_local$key, sep = "/"), paste(sp_id, "manifest.json", sep = "/")))
  stopifnot(all(startsWith(stale, paste0(sp_id, "/"))))
  for (k in stale) {
    aws("s3api", "delete-object", "--bucket", sp_bucket, "--key", k)
    stamp("deleted stale ", k)
  }
  cat_pub <- wet_catalog(sp_url)
  files_pub <- wet_catalog_files(cat_pub)
  stopifnot(identical(files_pub$key, files_local$key), identical(files_pub$md5, files_local$md5))
  v <- wet_catalog_verify(files_pub)
  if (!all(v$ok)) stop("published files do not verify: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
  if (wet_catalog_digest(cat_pub) != wet_catalog_digest(cat_local)) stop("the published parts are not the local ones")
  lines <- readLines(f_report)
  h <- which(lines == live_heading)
  stopifnot(length(h) == 1L, h < length(lines))
  lines[h + 1L] <- live_line(cat_local, cat_pub)
  writeLines(lines, f_report)
  stamp("published ", nrow(files_pub), " files (", sum(!same), " uploaded), ", length(stale),
        " stale keys deleted; all verify at ", sp_url)
  message("commit ", f_report, ": its live-build line now names this upload")
  quit(save = "no")
}

# ---- BUILD: the inputs, held before any part is written -----------------------------------------
fwapg_commit <- Sys.getenv("WET_FWAPG_COMMIT")
if (!grepl("^[0-9a-f]{7,40}$", fwapg_commit)) stop("set WET_FWAPG_COMMIT to the fwapg commit the database was built at")
workers <- as.integer(Sys.getenv("WET_WORKERS", "3"))
if (!requireNamespace("crate", quietly = TRUE)) stop("install crate (the release carrying the scenario schema)")
crate_version <- as.character(utils::packageVersion("crate"))
installed <- system.file("extdata", "schemas", "nge", paste0(sp_dataset, ".yaml"), package = "crate")
if (!nzchar(installed)) stop("the installed crate ", crate_version, " has no schema for ", sp_dataset)
if (!length(trial)) {
  # the manifest names the schema at the installed crate's release tag, so that tag must hold it
  r <- curl::curl_fetch_memory(sprintf(
    "https://raw.githubusercontent.com/NewGraphEnvironment/crate/v%s/inst/extdata/schemas/nge/%s.yaml", crate_version,
    sp_dataset))
  if (r$status_code != 200L) stop("crate v", crate_version, " has no released schema for ", sp_dataset, " (HTTP ",
                                  r$status_code, "): install the crate release that carries it")
  f_schema <- tempfile()
  writeBin(r$content, f_schema)
  if (!identical(unname(tools::md5sum(installed)), unname(tools::md5sum(f_schema)))) {
    stop("the installed crate's schema for ", sp_dataset, " differs from crate v", crate_version,
         "'s: install that release")
  }
}
checks_dir <- file.path("data", "checks")
read_check <- function(name) readLines(file.path(checks_dir, sprintf("%s_%s.txt", name, sp_release)))
lines_out <- read_check("scenario_output")
lines_seg <- read_check("segment_output")
lines_basis <- read_check("scenario_basis")
rep_out <- sp_report(lines_out)
sp_hold_code(rep_out)
named <- sp_one(lines_seg, "^wet commit [0-9a-f]+; fit [0-9]+, province run ([0-9a-f]+), ")
run_dir <- Sys.getenv("WET_PROVINCE_RUN")
if (!identical(basename(run_dir), named)) stop("set WET_PROVINCE_RUN to the directory of province run ", named)
built_fwapg <- sp_one(lines_seg, "^routed: .*/fwapg at ([0-9a-f]+)$")
if (!identical(fwapg_commit, built_fwapg)) stop("WET_FWAPG_COMMIT is not ", built_fwapg, ", the segment report's")

pg <- function() {
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"), port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"), user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10
  )
}
conn <- pg()
db_schema <- sub("/.*$", "", sp_id)
schema_free <- function() {
  if (DBI::dbGetQuery(conn, "SELECT count(*)::int AS n FROM pg_namespace WHERE nspname = $1",
                      params = list(db_schema))$n) {
    stop("the database already holds a schema ", db_schema, ", which the load check would drop: use another database, ",
         "or drop it yourself")
  }
}
schema_free()
# Read before the parts are made: an address that does not answer stops the run now, not hours on
live <- if (!length(trial)) live_read()
if (length(trial)) {
  rd <- list(seg = do.call(rbind, lapply(sort(trial), function(g) sfl_group_segments(conn, g, routed_own_line_sql))))
  input_lines <- "a trial: the main-flow tree and the lookup are not held"
  polygons <- readRDS(file.path(run_dir, "upstream", "100.rds"))$watershed_feature_id
} else {
  rd <- sfl_segments(pg, routed_own_line_sql, workers)
  input_lines <- so_hold_inputs(rd, lines_seg)
  ws <- wet_ws_fetch(conn, sp_basin)
  irr <- wet_upstream_irregular(conn, sp_basin)
  sp_hold_basin(rep_out, ws, irr)
  polygons <- ws$watershed_feature_id
  rm(ws, irr)
}
in_basin <- rd$seg[rd$seg$watershed_feature_id %in% polygons, ]
if (!length(trial)) stopifnot(nrow(in_basin) == rep_out$n_seg, nrow(in_basin) == so_basin_segments(lines_seg, sp_basin))
kept <- sp_kept(rep_out, file.path(data_root, "scenario_output"))
acc_of <- function(run) {
  k <- kept[kept$run == run, ]
  stats::setNames(lapply(names(so_periods), function(p) {
    sp_read(k$file[k$period == p], k$key[k$period == p], polygons)
  }), names(so_periods))
}
first <- sp_read(kept$file[1], kept$key[1], polygons)
seg <- sp_segments(in_basin, first)
stamp(sp_big(nrow(in_basin)), " segments with a polygon in the Fraser, ", sp_big(nrow(seg)), " of them published, in ",
      length(unique(seg$watershed_group_code)), " watershed groups")

# the rule restated, for the checks: the database read again by other SQL, and the province run's areas
if (length(trial)) {
  apart <- list(apart = do.call(rbind, lapply(sort(trial), function(g) {
    DBI::dbGetQuery(conn, sfc_sql, params = list(g))
  })))
} else {
  apart <- sfc_fetch(pg, workers)
}
rule <- sfc_rule(apart$apart, readRDS(file.path(run_dir, "upstream", "100.rds"))[c("watershed_feature_id", "wscode",
                                                                                  "upstream_area_m2")])
rule <- rule[!is.na(rule$poly_m2), ]
expected <- sp_expected(rule, first)
rm(first)
stamp("the checks' own rule read: ", sp_big(nrow(expected)), " segments expected")

# ---- the parts, one a worker task, each checked as written ------------------------------------------
unlink(file.path(root, sp_unit), recursive = TRUE)
stopifnot(!dir.exists(file.path(root, sp_unit)))
build_model <- function(i) {
  acc <- acc_of(so_runs$run[i])
  f <- file.path(root, sp_part_key(so_runs$rcp[i], so_runs$gcm[i]))
  n <- sp_part_write(lapply(acc, so_segment, seg), seg, f, FALSE)
  list(rows = n, checks = sp_check_part(f, expected, rule, acc, FALSE))
}
build_ensemble <- function(rcp) {
  r <- so_runs[so_runs$rcp == rcp, ]
  values <- stats::setNames(lapply(names(so_periods), function(p) {
    sp_ensemble_values(lapply(r$run, function(run) {
      k <- kept[kept$run == run & kept$period == p, ]
      so_segment(sp_read(k$file, k$key, polygons), seg)
    }))
  }), names(so_periods))
  f <- file.path(root, sp_part_key(rcp, sp_ensemble))
  n <- sp_part_write(values, seg, f, TRUE)
  rm(values)
  gc()
  models <- file.path(root, sp_part_key(rcp, r$gcm))
  list(rows = n, checks = rbind(sp_check_part(f, expected, rule, NULL, TRUE),
                                sp_check_ensemble(f, models, unique(expected$watershed_group_code))))
}
cl <- parallel::makeCluster(workers)
wd <- getwd()
parallel::clusterExport(cl, "wd")
invisible(parallel::clusterEvalQ(cl, {
  setwd(wd)
  suppressMessages(devtools::load_all(quiet = TRUE))
  options(wet.pcic_base = "http://127.0.0.1:9")   # a worker makes no request either
  source("scripts/scenario_publish_lib.R")
  source("scripts/segment_flow_check_lib.R")
}))
parallel::clusterExport(cl, c("root", "seg", "rule", "expected", "kept", "polygons", "acc_of"))
made_models <- parallel::clusterApplyLB(cl, seq_len(nrow(so_runs)), build_model)
stamp("the models' ", nrow(so_runs), " parts written and checked")
made_ensemble <- parallel::clusterApplyLB(cl, so_rcps, build_ensemble)
parallel::stopCluster(cl)
stamp("the ensemble's ", length(so_rcps), " parts written and checked")
n_rows <- sum(vapply(c(made_models, made_ensemble), `[[`, 0, "rows"))
chk_models <- sp_add_checks(lapply(made_models, `[[`, "checks"))
chk_ensemble <- sp_add_checks(lapply(made_ensemble, `[[`, "checks"))

# ---- the receipt and the manifest, under another name until every check passes ----------------------
part_keys <- sort(list.files(root, "\\.parquet$", recursive = TRUE), method = "radix")
stopifnot(setequal(part_keys, c(sp_part_key(so_runs$rcp, so_runs$gcm), sp_part_key(so_rcps, sp_ensemble))),
          file.size(file.path(root, part_keys)) < 5e9)   # S3's limit on one PUT
keys_md5 <- wet_md5_text(kept$key)
built_time <- Sys.time()
wet_version <- as.character(utils::packageVersion("wet"))
receipt <- wet_receipt_write(
  root, sp_id, wet_commit_full, wet_version,
  inputs = list(accumulations = sprintf("md5 %s over %d keys", keys_md5, nrow(kept)),
                polygons = sprintf("md5 %s", rep_out$basin_md5), fwapg = fwapg_commit,
                lookup = sprintf("md5 %s; further down their river md5 %s", rd$lut_md5 %||% "trial",
                                 rd$case_md5 %||% "trial"),
                mainflow_tree = sprintf("md5 %s", rd$tree_md5 %||% "trial"), province_run = named),
  settings = list(crate_version = crate_version, ensemble = "median of six models, each month and the year apart",
                  off_line = "no row"),
  files = part_keys, built = built_time
)
wet_manifest_write(
  root, sp_id, drainage = sp_drainage,
  sources = list(list(source = sp_source, description = sp_source_description, citation = sp_source_citation,
                      provenance = list(runs = so_runs$run, accumulations_md5 = keys_md5, polygons_md5 = rep_out$basin_md5,
                                        mainflow_tree_md5 = rd$tree_md5 %||% "trial",
                                        lookup_md5 = rd$lut_md5 %||% "trial"))),
  provenance = list(wet_version = wet_version, wet_commit = wet_commit, fwapg_commit = fwapg_commit,
                    code = "scripts/scenario_publish.R"),
  crate_version = crate_version, built = built_time, receipt = receipt, path = f_pending
)
cat_local <- wet_catalog(f_pending)
v <- wet_catalog_verify(wet_catalog_files(cat_local))
if (!all(v$ok)) stop("the written tree does not verify against its manifest")
stamp("the manifest written: ", nrow(cat_local), " parts, ", sp_big(sum(cat_local$rows)), " rows")

# ---- through the readers: the gauges against the scenario report ------------------------------------
bundle_md5 <- sp_one(lines_basis, "^bundle: inst/vignette-data/monthly_values.rds md5 ([0-9a-f]{32})$")
gauges <- so_gauges(lines_basis)
at <- readRDS(sp_bundle(bundle_md5))$gauges
gauges$id <- at$linear_feature_id[match(gauges$station_number, at$station_number)]
stopifnot(!anyNA(gauges$id))
want <- sp_gauge_rows(lines_out)
stopifnot(setequal(want$station_number, gauges$station_number), nrow(want) == 6L * nrow(gauges))
gauges <- gauges[gauges$id %in% expected$linear_feature_id, ]
gauge_groups <- unique(expected$watershed_group_code[match(gauges$id, expected$linear_feature_id)])
read_gauges <- function(rcp, period, forcing = NULL) {
  x <- wet_segment_monthly(NULL, gauges$id, scenario = rcp, period = period, forcing = forcing, groups = gauge_groups,
                           catalog = cat_local)
  x <- x[x$month == 0L, ]
  x$q_m3s[match(gauges$id, x$linear_feature_id)]
}
chk_gauges <- c(compared = 0, differing = 0)
chk_default <- c(compared = 0, differing = 0)
if (nrow(gauges)) {
  reads <- expand.grid(rcp = so_rcps, forcing = c(names(so_cmip5), sp_ensemble), period = names(so_periods),
                       stringsAsFactors = FALSE)
  q <- do.call(rbind, lapply(seq_len(nrow(reads)), function(i) {
    data.frame(station_number = gauges$station_number, reads[i, ], row.names = NULL,
               q_m3s = read_gauges(reads$rcp[i], reads$period[i], reads$forcing[i]))
  }))
  want <- want[want$station_number %in% gauges$station_number, ]
  got <- sp_gauge_made(q, want)
  bad <- !(vapply(seq_len(nrow(want)), function(i) identical(unname(unlist(got[i, ])), unname(unlist(want[i, ]))), NA))
  chk_gauges <- c(compared = nrow(want), differing = sum(bad))
  # a read that names no forcing is the ensemble's
  for (p in names(so_periods)) for (r in so_rcps) {
    d <- read_gauges(r, p)
    e <- q$q_m3s[q$rcp == r & q$period == p & q$forcing == sp_ensemble]
    chk_default <- chk_default + c(length(d), sum(!(d == e) %in% TRUE))
  }
}
stamp("the gauges read through wet_segment_monthly()")

# ---- through the loader: one pathway's annual default rows ------------------------------------------
# With them, the same rows through wet_segment_monthly() at the gauges, held to the part to the last digit
load_check <- function(rcp) {
  # Made here, not by the loader, which takes one that is there: CREATE SCHEMA fails on one somebody else
  # made since the start, so what is dropped is this run's
  DBI::dbExecute(conn, paste("CREATE SCHEMA", db_schema))
  on.exit(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", db_schema)), add = TRUE)
  suppressMessages(wet_db_load(conn, cat_local, sp_dataset, scenario = rcp, months = 0, pick_only = TRUE,
                               forcing = sp_ensemble, cache_dir = tempfile("load")))
  db <- DBI::dbGetQuery(conn, sprintf(
    "SELECT linear_feature_id::int AS linear_feature_id, period, forcing, pick, q_m3s
     FROM %s.fwa_v1_%s WHERE scenario = $1", db_schema, sp_unit), params = list(rcp))
  x <- as.data.frame(arrow::read_parquet(file.path(root, sp_part_key(rcp, sp_ensemble)),
                                         col_select = c("linear_feature_id", "period", "month", "q_m3s")))
  x <- x[x$month == 0L, ]
  key <- function(d) d$linear_feature_id * 10 + match(d$period, names(so_periods))
  i <- match(key(x), key(db))
  bad <- !(db$q_m3s[i] == x$q_m3s & db$pick[i] & db$forcing[i] == sp_ensemble) %in% TRUE
  read <- unlist(lapply(names(so_periods), function(p) if (nrow(gauges)) read_gauges(rcp, p)))
  part <- x$q_m3s[match(as.vector(outer(gauges$id * 10, seq_along(so_periods), `+`)), key(x))]
  list(load = c(compared = nrow(x), differing = sum(bad) + abs(nrow(db) - nrow(x))),
       read = c(compared = length(part), differing = sum(!(read == part) %in% TRUE)))
}
chk <- load_check(so_rcps[1])
chk_load <- chk$load
DBI::dbDisconnect(conn)
stamp("one pathway's annual defaults loaded, compared and dropped")

# ---- the report -------------------------------------------------------------------------------------
pf <- function(ok) if (isTRUE(ok)) "pass" else "FAIL"
two <- function(label, k) {
  sprintf("%s: compared %s, differing %s -> %s", label, sp_big(k[["compared"]]), sp_big(k[["differing"]]),
          pf(k[["compared"]] > 0 && k[["differing"]] == 0))
}
rows_want <- nrow(expected) * 13 * length(so_periods) * length(part_keys)
# the scenario report's segments with a value, less those off their polygon's own line
counted <- unique(rep_out$runs$value - rep_out$runs$off)
line_rows <- function(label, a, b) sprintf("%s: %s, %s expected -> %s", label, sp_big(a), sp_big(b), pf(a == b))
off <- sum(!in_basin$own_line)
no_value <- sum(in_basin$own_line) - nrow(seg)
report <- c(
  sprintf("# The Fraser's scenario flows (%s), built by scripts/scenario_publish.R", sp_id),
  "",
  sprintf("wet commit %s (%s); crate %s; fwapg %s", wet_commit, wet_commit_full, crate_version, fwapg_commit),
  if (length(trial)) sprintf("A TRIAL over %s: not a build of the tree", paste(sort(trial), collapse = ", ")),
  input_lines,
  sprintf("polygons and irregular pairs: md5 %s", rep_out$basin_md5),
  sprintf("accumulations: %d kept by scripts/scenario_output.R, each its report's; md5 %s over their keys", nrow(kept),
          keys_md5),
  sprintf("province run %s, for the checks' areas", named),
  "",
  "## Segments",
  sprintf("with a polygon in the Fraser: %s", sp_big(nrow(in_basin))),
  sprintf("off their polygon's own line, no row: %s", sp_big(off)),
  sprintf("on it with no value: %s", sp_big(no_value)),
  sprintf("published: %s in %d watershed groups, %s of them over the main-flow tree's area", sp_big(nrow(seg)),
          length(unique(seg$watershed_group_code)), sp_big(sum(seg$case))),
  line_rows("published, by the rule restated", nrow(seg), nrow(expected)),
  if (!length(trial)) line_rows("published, by the scenario report's counts", nrow(seg), counted),
  "",
  "## Parts",
  line_rows("rows written", n_rows, rows_want),
  line_rows("rows in the manifest", sum(cat_local$rows), rows_want),
  sprintf("%s  %s rows  %s bytes  md5 %s", cat_local$key, sp_big(cat_local$rows),
          sp_big(file.size(file.path(root, cat_local$key))), cat_local$md5),
  "",
  sprintf("## The %d models' parts, read back", nrow(so_runs)),
  sp_check_line(chk_models),
  "",
  "## The ensemble's parts, read back",
  sp_check_line(chk_ensemble),
  "",
  "## Through the readers",
  sprintf("gauge bundle md5 %s, rule 5's; %d gauges in %d watershed groups", bundle_md5, nrow(gauges),
          length(gauge_groups)),
  if (length(trial) && !nrow(gauges)) "a trial with no gauge in its watershed groups: none read" else c(
    two("scenario report's gauge lines (the median 1981-2010 flow, and the six models' changes) made again",
        chk_gauges),
    two("a read that names no forcing, the ensemble's", chk_default),
    two(sprintf("%s's default years at the gauges, the part's to the last digit", so_rcps[1]), chk$read)
  ),
  two(sprintf("%s's annual default rows loaded by wet_db_load()", so_rcps[1]), chk_load),
  "",
  "## The tree",
  tree_line(cat_local),
  "",
  live_heading,
  if (length(trial)) "a trial" else live_line(cat_local, live)
)

# ---- a trial's plants: one model's part and the checks that see each fault ------------------------------
if (length(plant)) {
  if (identical(plant, "all")) plant <- sp_plants
  acc <- acc_of(so_runs$run[1])
  values <- lapply(acc, so_segment, seg)
  f <- tempfile(fileext = ".parquet")
  report <- c(report, "", "## Plants", vapply(plant, function(p) {
    sp_part_write(values, seg, f, FALSE, p)
    k <- sp_check_part(f, expected, rule, acc, FALSE)
    k <- k$check[k$differing > 0]
    sprintf("%s: %s", p, if (length(k)) paste("seen by", paste(k, collapse = "; ")) else "NOT SEEN")
  }, "", USE.NAMES = FALSE))
}
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
writeLines(report, f_report)
n_fail <- sum(grepl("FAIL|NOT SEEN", report))
stamp("wrote ", f_report, "; ", n_fail, " failed checks")
if (n_fail) stop("a check failed: see ", f_report, "; the manifest stays at ", f_pending)
if (length(trial)) quit(save = "no")
if (!file.rename(f_pending, file.path(root, "manifest.json"))) stop("could not move the manifest into place")
stamp("built ", root, ": commit ", f_report, ", then WET_PUBLISH=1")
