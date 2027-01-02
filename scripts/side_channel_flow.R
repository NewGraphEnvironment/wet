# Which segments off their watershed polygon's own line need a flow, and what anything held here says
# it is (#420, #410): side channels, connectors and waterbody connections, whose lookup polygon is
# another line's, so the balance there is the other line's flow.
#
#   WET_FWAPG_COMMIT=<sha> WET_DATA_ROOT=<data dir> Rscript scripts/side_channel_flow.R
#
# It measures and sets no pass mark: one gauge in HYDAT measures a side channel beside its river
# (08GE001), so no estimate can be passed or failed on gauges. Three estimates are set beside the
# river's flow and each other:
# - routed PCIC's published value on the segment;
# - the water that enters it by the main-flow tree: the published default of each own-line stream
#   draining into it, added down the tree. A floor on a side channel: it holds none of the river's
#   water entering at the top, and not the land between the channels, whose channel is not known
#   (NewGraphEnvironment/fwapg#53);
# - a share of the river's flow by width, measured bank to bank here, at exponents 1 and 2.
# The river beside a side channel is the nearest main-flow segment of its watershed code
# (scf_pair_sql, scripts/side_channel_flow_lib.R, where every definition is).
#
# It reads the live discharge build through its manifest, held to the digest its tracked report names
# at HEAD, and the live scenario build's list of segments the same way. The annual rows are kept under
# <WET_DATA_ROOT>/side_channel_flow/, named by that digest and the query, so only the first run on a
# build reads its parts (1.2 GB); WET_SCF_PARTS may name a directory holding a copy of them, each held
# to the manifest's md5. Each group's widths are kept there too, and measured again when the streams and
# banks they are measured on change; a sample is measured again on every run. The database must be the one the build names, by WET_FWAPG_COMMIT and by
# the md5s of the main-flow tree and the lookup. WET_WORKERS (4) processes, each with one connection.
#
# WET_SCF_GROUPS=KLIN,QUES is a trial: the province's counts, md5s and width mark are not checked, and a
# check with nothing to compare in those groups says so. WET_SCF_PLANT
# puts one fault in, which must stop the run at its check: kind (an edge type changed before the table
# is made; the province only), stream (a stream dropped from the tree), width (the widths scaled before
# they are held to the atlas's) or pair (a river's width swapped for the side channel's). Both report
# under <WET_DATA_ROOT>/logs/420/. Writes data/checks/side_channel_flow.txt, byte-identical on a rerun
# over one database and the same live builds.

suppressMessages(devtools::load_all(quiet = TRUE))
source("scripts/wb_fit_lib.R")
source("scripts/pcic_routed_lib.R")  # routed_own_line_sql
source("scripts/segment_lut_area_lib.R")  # the md5s of the tree and the lookup
source("scripts/side_channel_flow_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
n_ <- function(x) formatC(round(x), format = "d", big.mark = ",")
root <- Sys.getenv("WET_DATA_ROOT", "data")
fwapg_commit <- Sys.getenv("WET_FWAPG_COMMIT")
if (!grepl("^[0-9a-f]{7,40}$", fwapg_commit)) stop("set WET_FWAPG_COMMIT to the fwapg commit the database was built at")
trial <- strsplit(Sys.getenv("WET_SCF_GROUPS"), ",")[[1]]
plant <- Sys.getenv("WET_SCF_PLANT")
if (!plant %in% c("", "kind", "stream", "width", "pair")) stop("WET_SCF_PLANT is kind, stream, width or pair, not ", plant)
if (plant == "kind" && length(trial)) stop("the kind fault is caught by the province's counts: run it without WET_SCF_GROUPS")
workers <- as.integer(Sys.getenv("WET_WORKERS", "4"))
f_report <- if (length(trial) || nzchar(plant)) {
  file.path(root, "logs", "420", sprintf("side_channel_flow_%s.txt", paste(c(plant[nzchar(plant)], trial), collapse = "_")))
} else {
  file.path("data", "checks", "side_channel_flow.txt")
}
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
unlink(f_report)
checks <- character()
# a check that stops the run: its failure is the report
hold <- function(name, ok) {
  if (!isTRUE(ok)) {
    writeLines(c("scripts/side_channel_flow.R stopped", checks, paste("FAIL ", name)), f_report)
    stop("check failed: ", name, call. = FALSE)
  }
  checks <<- c(checks, paste("PASS ", name))
}

# ---- the live builds ---------------------------------------------------------------------------------
at_head <- function(f) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0("HEAD:", f))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show HEAD:", f, " failed: ", paste(x, collapse = " "))
  if (any(grepl("FAIL", x))) stop(f, " names a failed check")
  x
}
live <- function(tree, report) {
  k <- wet_catalog(tree = tree)
  md5 <- wet_catalog_digest(k)
  if (!any(grepl(paste("live parts md5", md5), at_head(report), fixed = TRUE))) {
    stop("the live ", tree, " build's parts md5 is ", md5, ", not the one ", report, " names")
  }
  list(k = k, md5 = md5)
}
flow <- live("discharge", wb_report("discharge_publish", wb_shipped_release))
# The scenario tree has no part in a refit of the balance, so its report can be of an earlier release:
# the newest tracked one, held to the live digest as the discharge tree's is.
scen_report <- sort(system2("git", c("ls-files", shQuote("data/checks/scenario_publish_*.txt")), stdout = TRUE),
                    decreasing = TRUE, method = "radix")
if (!length(scen_report)) stop("no scenario publish report is tracked")
scen <- live("discharge_scenario", scen_report[1])
prov <- attr(flow$k, "source_provenance")
if (!identical(sub("^.*fwapg at ([0-9a-f]+)$", "\\1", prov$pcic_routed$routed), fwapg_commit)) {
  stop("WET_FWAPG_COMMIT is ", fwapg_commit, "; the live build names ", prov$pcic_routed$routed)
}
parts <- flow$k[flow$k$dataset == "discharge/fwa/v1/segment_monthly" & flow$k$scenario == "historical", ]
copy <- Sys.getenv("WET_SCF_PARTS")
parts$read <- if (nzchar(copy)) file.path(normalizePath(copy, mustWork = TRUE), parts$key) else parts$href
if (nzchar(copy) && !all(file.exists(parts$read))) stop("WET_SCF_PARTS lacks ", sum(!file.exists(parts$read)), " of the parts")
annual_sql <- "SELECT linear_feature_id AS id, q_m3s AS q, pick, '%s' AS source
  FROM read_parquet('%s', hive_partitioning = false) WHERE month = 0"
f_annual <- file.path(root, "side_channel_flow", sprintf("annual_%s.parquet", substr(wet:::wet_md5_text(c(flow$md5, annual_sql)), 1, 10)))
dir.create(dirname(f_annual), recursive = TRUE, showWarnings = FALSE)
cached <- file.exists(f_annual)
verified <- function(parts) {
  v <- wet_catalog_verify(parts)
  if (!all(v$ok)) stop("published parts do not match their manifest: ", paste(v$key[!v$ok], collapse = ", "))
}
if (!cached) verified(parts)

# ---- the reads, side by side --------------------------------------------------------------------------
pg <- function(read_only = TRUE) {
  conn <- DBI::dbConnect(
    RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10, bigint = "numeric"
  )
  if (read_only) DBI::dbExecute(conn, "SET default_transaction_read_only = on")
  conn
}
duck <- function(threads) {
  d <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  DBI::dbExecute(d, sprintf("INSTALL httpfs; LOAD httpfs; SET threads = %d", threads))
  d
}
scratch <- tempfile("scf_")
dir.create(scratch)
# the widths of a group are kept too, named by an md5 of the lines they are measured on, read on every run
measured <- file.path(normalizePath(root), "side_channel_flow", "measured")
dir.create(measured, showWarnings = FALSE)
digest_of <- function(x) {
  f <- tempfile()
  on.exit(unlink(f))
  writeLines(x, f)
  unname(tools::md5sum(f))
}
ids <- function(x) paste0("{", paste(sprintf("%.0f", x), collapse = ","), "}")
counts_only <- plant == "kind"  # its check comes before anything else is used
read_group <- function(wsg) {
  conn <- .GlobalEnv$worker_conn
  get <- function(sql, ...) DBI::dbGetQuery(conn, sql, params = list(wsg, ...))
  off <- get(scf_off_sql(routed_own_line_sql))
  if (counts_only) return(list(off = off))
  side <- off[scf_kind(off$edge_type) == "side channel", ]
  md5 <- c(tree = get(sla_tree_sql)$md5, lut = get(sla_lut_sql)$md5, down = get(scf_down_sql)$md5)
  in_river <- ids(side$id[side$waterbody == "river"])
  f <- file.path(measured, sprintf("%s_%s.rds", wsg, substr(digest_of(c(get(scf_line_sql)$md5, scf_width_sql, in_river)), 1, 10)))
  if (!file.exists(f)) {
    saveRDS(get(scf_width_sql, in_river), paste0(f, ".", Sys.getpid()))
    file.rename(paste0(f, ".", Sys.getpid()), f)
  }
  width <- readRDS(f)
  atlas <- get(scf_atlas_sql)
  width$atlas <- atlas$atlas[match(width$id, atlas$id)]
  list(off = off, none = get(scf_none_sql), md5 = md5, pair = get(scf_pair_sql(routed_own_line_sql), ids(side$id)), width = width)
}
# one published part's annual rows, kept as a file here
read_part <- function(p) {
  if (copied && !identical(unname(tools::md5sum(p$read)), p$md5)) stop(p$read, " is not the manifest's part")
  d <- duck(2)
  on.exit(DBI::dbDisconnect(d, shutdown = TRUE))
  f <- file.path(scratch, paste0(p$source, "_", p$code, ".parquet"))
  DBI::dbExecute(d, sprintf("COPY (%s) TO '%s' (FORMAT parquet)", sprintf(annual_sql, p$source, p$read), f))
  f
}
job <- function(j) {
  if (j$what == "part") return(read_part(j$part))
  if (is.null(.GlobalEnv$worker_conn)) assign("worker_conn", pg(), envir = .GlobalEnv)
  if (j$what == "tree") return(DBI::dbGetQuery(.GlobalEnv$worker_conn, scf_tree_sql(routed_own_line_sql)))
  read_group(j$wsg)
}
conn <- pg()
groups <- DBI::dbGetQuery(conn, sla_groups_sql)
if (length(trial)) {
  if (!all(trial %in% groups$wsg)) stop("no such watershed group: ", paste(setdiff(trial, groups$wsg), collapse = ", "))
  groups <- groups[groups$wsg %in% trial, ]
}
copied <- nzchar(copy)
cl <- parallel::makeCluster(workers)
wd <- getwd()
parallel::clusterExport(cl, c("wd", "pg", "duck", "scratch", "counts_only", "copied", "annual_sql", "ids", "read_group", "read_part",
                              "routed_own_line_sql", "measured", "digest_of"))
invisible(parallel::clusterEvalQ(cl, {
  setwd(wd)
  source("scripts/segment_lut_area_lib.R")
  source("scripts/side_channel_flow_lib.R")
}))
jobs <- lapply(groups$wsg, function(g) list(what = "group", wsg = g))
if (!counts_only) {
  from <- if (!cached) lapply(order(-parts$bytes), function(i) list(what = "part", part = parts[i, ]))
  jobs <- c(list(list(what = "tree")), from, jobs)
}
stamp("reading ", length(jobs), " jobs on ", workers, " workers")
r <- parallel::clusterApplyLB(cl, jobs, job)
parallel::stopCluster(cl)
stamp("read")
what <- vapply(jobs, `[[`, "", "what")
by_group <- r[what == "group"]
bind <- function(k) do.call(rbind, lapply(by_group, `[[`, k))
x <- bind("off")
x <- x[order(x$id), ]
rownames(x) <- NULL
if (!nrow(x)) stop("no segment of these groups is off its polygon's line: nothing to measure")
stopifnot(!anyDuplicated(x$id), !anyNA(x$same_code))

# ---- which they are ------------------------------------------------------------------------------------
if (plant == "kind") x$edge_type[which(x$edge_type == 1100)[1]] <- 1450
x$kind <- scf_kind(x$edge_type)
cells <- scf_cells(x)
research <- scf_split_research(cells)
backlog <- scf_split_backlog(cells)
stopifnot(identical(unname(scf_kind_totals(cells)), as.integer(table(x$kind))), sum(cells$n) == nrow(x))
if (!length(trial)) {
  hold("96,431 segments are off their line, 65,634 of them on the main-flow tree",
       nrow(x) == 96431L && sum(x$on_tree) == 65634L)
  hold("split as at #57: 58,705 side channels, 8,126 in another code's watershed, 29,600 waterbody connections",
       identical(unname(research), c(58705L, 8126L, 29600L)))
  hold("split on the tree as the backlog's: 41,774 side channels, 13,514 connections, 7,245 connectors, 3,101 others",
       identical(unname(backlog), c(41774L, 13514L, 7245L, 3101L)))
}
md5 <- vapply(c(tree = "tree", lut = "lut", down = "down"), function(k) {
  sla_md5_all(groups$wsg, vapply(by_group, function(g) g$md5[[k]], ""))
}, "")
if (!length(trial)) {
  hold("the main-flow tree and the lookup are the ones the live build names",
       identical(unname(md5[c("tree", "lut")]), c(prov$wet_balance$mainflow_tree_md5, prov$wet_balance$lookup_md5)))
}

# ---- the flows -----------------------------------------------------------------------------------------
tree <- r[[1]]
pair <- bind("pair")
width <- bind("width")
none <- bind("none")
d <- duck(workers)
if (!cached) {
  verified(parts)
  f_new <- paste0(f_annual, ".", Sys.getpid())
  DBI::dbExecute(d, sprintf("COPY (SELECT * FROM read_parquet([%s]) ORDER BY source, id) TO '%s' (FORMAT parquet)",
                            wet:::wet_sql_in(d, unlist(r[what == "part"])), f_new))
  invisible(file.rename(f_new, f_annual))
}
want <- sort(unique(c(x$id, tree$id, pair$river)))
duckdb::duckdb_register(d, "want", data.frame(id = as.integer(want)))
q <- DBI::dbGetQuery(d, sprintf("SELECT id::DOUBLE AS id, q, pick, source FROM read_parquet('%s')
  WHERE id IN (SELECT id FROM want) ORDER BY source, id", f_annual))
# the scenarios' segments: their default forcing, both pathways
sp <- scen$k[scen$k$forcing == "ensemble", ]
hold("the scenario build has an ensemble part a pathway", setequal(sp$scenario, c("rcp45", "rcp85")) && nrow(sp) == 2L)
duckdb::duckdb_register(d, "off_line", data.frame(id = as.integer(x$id)))
scen_sql <- "SELECT DISTINCT linear_feature_id AS id FROM read_parquet([%s], hive_partitioning = false) ORDER BY 1"
f_scen <- file.path(root, "side_channel_flow", sprintf("scenario_segments_%s.parquet",
                                                       substr(wet:::wet_md5_text(c(scen$md5, scen_sql, sp$key)), 1, 10)))
if (!file.exists(f_scen)) {
  verified(sp)
  f_new <- paste0(f_scen, ".", Sys.getpid())
  DBI::dbExecute(d, sprintf("COPY (%s) TO '%s' (FORMAT parquet)", sprintf(scen_sql, wet:::wet_sql_in(d, sp$href)), f_new))
  verified(sp)
  invisible(file.rename(f_new, f_scen))
}
n_scen <- DBI::dbGetQuery(d, sprintf("SELECT count(*) AS n, count(*) FILTER (id IN (SELECT id FROM off_line)) AS off
  FROM read_parquet('%s')", f_scen))
DBI::dbDisconnect(d, shutdown = TRUE)
unlink(scratch, recursive = TRUE)
rm(r, by_group)
stamp("flows read")
by_source <- split(q, q$source)
stopifnot(setequal(names(by_source), c("pcic_routed", "wet_balance")), !any(vapply(by_source, function(k) anyDuplicated(k$id) > 0, NA)))
picked <- q[q$pick, ]
stopifnot(!anyDuplicated(picked$id))
value <- function(k, id) k$q[match(id, k$id)]
q_default <- function(id) value(picked, id)
q_routed <- function(id) value(by_source$pcic_routed, id)
x$q_default <- q_default(x$id)
x$q_routed <- q_routed(x$id)
x$source <- picked$source[match(x$id, picked$id)]

# ---- the water that enters by the tree -------------------------------------------------------------------
if (plant == "stream") {
  enters <- which(tree$line == "own" & tree$dn %in% x$id)
  tree <- tree[-enters[1], ]
}
walk <- scf_walk(tree, cbind(q_default = q_default(tree$id), q_routed = q_routed(tree$id), up = tree$up))
gap <- abs(scf_area_gap(walk, tree))
hold("the tree's area at the streams that enter, with the land passed through and the segment's own, is its area there to 0.01 ha",
     all(gap <= 0.01))
i <- match(x$id, walk$id)
stopifnot(identical(!is.na(i), x$on_tree))
x$enters <- scf_enters(x$id, walk)
x$streams <- walk$streams[i]
x$in_default <- walk$q_default[i]
x$in_routed <- walk$q_routed[i]
x$in_km2 <- walk$up[i] / 100

# ---- the river beside each side channel, and the widths -----------------------------------------------------
if (plant == "width") width$width <- width$width * 1.1
atlas <- width[!is.na(width$atlas) & width$atlas > 0, ]
over <- atlas$width / atlas$atlas
width_stat <- c(n = length(over), median = stats::median(over), within = mean(abs(over - 1) <= 0.2))
if (!length(trial) || plant == "width") {
  hold("main-flow widths measured here: the median is within 2 % of the atlas's mapped width, and nine in ten within 20 %",
       abs(width_stat[["median"]] - 1) <= 0.02 && width_stat[["within"]] >= 0.9)
}
side <- x[x$kind == "side channel", ]
j <- match(side$id, pair$id)
stopifnot(!anyNA(j), nrow(pair) == nrow(side))
side$river <- pair$river[j]
side$river_edge <- pair$river_edge[j]
side$dist <- pair$dist[j]
at_width <- function(id) width$width[match(id, width$id)]
side$w <- at_width(side$id)
side$w_river <- at_width(side$river)
if (plant == "pair") side$w_river <- at_width(side$id)
# both widths of a pair, measured again from the database with no cache and no group, at 200 pairs spread over the ids
both <- which(!is.na(side$w) & !is.na(side$w_river))
if (length(both) || !length(trial) || plant == "pair") {
  if (!length(both)) hold("there are pairs with both widths to measure again", FALSE)
  again_at <- unique(both[round(seq(1, length(both), length.out = min(200, length(both))))])
  again <- DBI::dbGetQuery(conn, scf_width_of_sql, params = list(ids(unique(c(side$id[again_at], side$river[again_at])))))
  off_by <- abs(c(again$width[match(side$id[again_at], again$id)] - side$w[again_at],
                  again$width[match(side$river[again_at], again$id)] - side$w_river[again_at]))
  hold(sprintf("both widths of %d pairs, measured again segment by segment, are the ones used", length(again_at)),
       !anyNA(off_by) && all(off_by <= 1e-6))
} else {
  checks <- c(checks, "NONE   no side channel here has both widths, so none is measured again")
}
side$q_river <- q_default(side$river)
side$q_river_routed <- q_routed(side$river)
side$share1 <- scf_width_share(side$w, side$w_river, 1)
side$share2 <- scf_width_share(side$w, side$w_river, 2)
side$class <- scf_class(side$q_routed, side$q_river_routed, side$in_routed, side$streams)
ratio <- function(a, b) ifelse(!is.na(b) & b > 0, a / b, NA_real_)
est <- cbind(routed = ratio(side$q_routed, side$q_river_routed),
             entering = ifelse(side$streams > 0, ratio(side$in_default, side$q_river), NA),
             width1 = side$share1, width2 = side$share2)

# ---- the gauges --------------------------------------------------------------------------------------------
stamp("gauges")
hy <- DBI::dbConnect(RSQLite::SQLite(), wb_hydat(wb_shipped_release), flags = RSQLite::SQLITE_RO)
st <- DBI::dbGetQuery(hy, "SELECT s.STATION_NUMBER AS station_number, s.STATION_NAME AS name, s.LATITUDE AS lat,
  s.LONGITUDE AS lon, s.DRAINAGE_AREA_GROSS AS drainage_area_gross_km2 FROM STATIONS s WHERE s.PROV_TERR_STATE_LOC = 'BC' ORDER BY 1")
mo <- DBI::dbGetQuery(hy, "SELECT d.STATION_NUMBER AS station_number, d.YEAR AS year, d.MONTH AS month, d.MONTHLY_MEAN AS q,
  d.FULL_MONTH AS full FROM DLY_FLOWS d JOIN STATIONS s USING (STATION_NUMBER) WHERE s.PROV_TERR_STATE_LOC = 'BC' ORDER BY 1, 2, 3")
DBI::dbDisconnect(hy)
years <- tapply(mo$year, mo$station_number, function(y) paste(min(y), max(y), sep = "-"))
named <- st[scf_name_match(st$name), ]
named$years <- unname(years[named$station_number])
others <- wet_station_list()
others <- others[scf_name_match(others$name), ]
# two flow gauges within 5 km of each other whose drainage areas agree to 1 %: the same river, or its two channels
fl <- st[st$station_number %in% mo$station_number & !is.na(st$drainage_area_gross_km2), ]
xy <- sf::st_coordinates(sf::st_transform(sf::st_as_sf(fl, coords = c("lon", "lat"), crs = 4269), 3005))
p2 <- which(as.matrix(stats::dist(xy)) <= 5000 & upper.tri(diag(nrow(xy))), arr.ind = TRUE)
a <- fl$drainage_area_gross_km2
p2 <- p2[abs(a[p2[, 1]] - a[p2[, 2]]) <= 0.01 * pmax(a[p2[, 1]], a[p2[, 2]]), , drop = FALSE]
twins <- do.call(rbind, lapply(seq_len(nrow(p2)), function(k) {
  s <- fl$station_number[p2[k, ]]
  m <- scf_gauge_share(mo[mo$station_number == s[1], ], mo[mo$station_number == s[2], ])$months
  data.frame(a = s[1], b = s[2], months = nrow(m), share = sum(m$q_side) / sum(m$q_side + m$q_main))
}))
twins <- twins[order(twins$a, twins$b), ]
low <- twins[twins$months >= 12 & pmin(twins$share, 1 - twins$share) < 0.4, ]
# the one that measures a side channel
west <- "08GE001"
east <- "08GE002"
g <- scf_gauge_share(mo[mo$station_number == west, ], mo[mo$station_number == east, ])
own <- pg(read_only = FALSE)  # the snap keeps its candidates in a temporary table
snapped <- wet_station_snap(own, st[st$station_number == west, ])
DBI::dbDisconnect(own)
near <- DBI::dbGetQuery(conn, "
  SELECT s.linear_feature_id::float8 AS id, s.edge_type::float8 AS edge_type, l.watershed_feature_id IS NOT NULL AS has_row,
         ST_Distance(s.geom, ST_Transform(ST_SetSRID(ST_MakePoint($1, $2), 4269), 3005)) AS dist
  FROM whse_basemapping.fwa_stream_networks_sp s LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  WHERE ST_DWithin(s.geom, ST_Transform(ST_SetSRID(ST_MakePoint($1, $2), 4269), 3005), 300) ORDER BY 4, 1",
  params = list(st$lon[st$station_number == west], st$lat[st$station_number == west]))
DBI::dbDisconnect(conn)
at_snap <- snapped$linear_feature_id
hold("08GE001 sits on segment 86106629, and the line nearest it, 86106616, has no lookup row",
     identical(as.numeric(at_snap), 86106629) && near$id[1] == 86106616 && !near$has_row[1])

# ---- the report ---------------------------------------------------------------------------------------------
stamp("report")
tab <- function(m, label = "") {
  m <- as.matrix(m)
  w0 <- max(nchar(c(label, rownames(m))))
  w <- pmax(nchar(colnames(m)), apply(nchar(m), 2, max))
  row <- function(l, v) sub(" +$", "", paste(c(sprintf("%-*s", w0, l), sprintf("%*s", w, v)), collapse = "  "))
  c(row(label, colnames(m)), vapply(seq_len(nrow(m)), function(k) row(rownames(m)[k], m[k, ]), ""))
}
count <- function(f, by) {
  m <- unclass(table(by, f))
  m <- rbind(m, all = colSums(m))
  matrix(n_(m), nrow(m), dimnames = list(rownames(m), colnames(m)))
}
quart <- function(v, f = function(z) sprintf("%.3g", z)) {
  v <- v[!is.na(v)]
  if (!length(v)) return("none")
  paste(f(stats::quantile(v, c(.1, .25, .5, .75, .9), names = FALSE)), collapse = ", ")
}
pct <- function(a, b) sprintf("%.1f %%", 100 * a / b)
times <- c("not on the tree", "none entering", "none or zero in", "no default", "under 0.5", "0.5 to 0.9", "0.9 to 1.1", "1.1 to 2", "2 to 10", "10 and over")
over_in <- function(v, enters, streams, on_tree) {
  r <- ratio(v, enters)
  out <- as.character(cut(r, c(-Inf, .5, .9, 1.1, 2, 10, Inf), times[5:10], right = FALSE))
  out[is.na(v)] <- "no default"
  out[is.na(enters) | (enters == 0 & is.na(out))] <- "none or zero in"
  out[!(streams > 0) %in% TRUE] <- "none entering"
  out[!on_tree] <- "not on the tree"
  factor(out, times)
}
e_row <- function(k) sprintf("%.0f %s", k, scf_edge_name[as.character(k)])
cell_tab <- data.frame(`own code` = ifelse(cells$same_code, "yes", "no"), `on the tree` = ifelse(cells$on_tree, "yes", "no"),
                       segments = n_(cells$n), km = n_(cells$km), kind = as.character(scf_kind(cells$edge_type)), check.names = FALSE)
cell_lines <- tab(cell_tab, "")
cell_lines <- paste0(sprintf("%-42s", c("edge type", e_row(cells$edge_type))), sub("^[0-9]+ *", "", sub("^ +", "", cell_lines)))
km_by <- function(by, f) {
  m <- tapply(x$len / 1000, list(by, f), sum)
  m[is.na(m)] <- 0
  m <- rbind(m, all = colSums(m))
  matrix(n_(m), nrow(m), dimnames = list(rownames(m), colnames(m)))
}
size <- cut(x$in_km2, c(-Inf, 1, 10, Inf), c("under 1 km2", "1 to 10", "over 10"), right = TRUE)
fed <- x$enters == "a stream"
passed <- x$enters == "only passed on"
through <- ratio(x$q_default, x$in_default)[x$kind == "connector"]  # NA where nothing enters
# connectors with a stream anywhere above: the land passed through over the tree's area there, and the same
# ratio with that land given the streams' depth of runoff
k <- match(x$id[x$kind == "connector"], walk$id)
land <- (walk$passed / tree$up[match(walk$id, tree$id)])[k][(walk$streams[k] > 0) %in% TRUE]
whole <- through * (walk$up / (walk$up + walk$passed))[k]
default <- factor(ifelse(is.na(x$source), "no value", x$source), c("pcic_routed", "wet_balance", "no value"))
edge_side <- factor(e_row(side$edge_type), e_row(sort(unique(side$edge_type))))
paired <- !is.na(side$river)
both_w <- !is.na(side$share1)
abreast <- tapply(side$blk[both_w], side$river[both_w], function(k) length(unique(k)))  # channels, not their pieces
spread <- scf_spread(est, c("routed", "entering", "width", "width"))
two <- spread$n >= 2
finite <- two & is.finite(spread$ratio)
big <- cut(spread$ratio[finite], c(0, 2, 5, 10, 100, Inf), c("under 2", "2 to 5", "5 to 10", "10 to 100", "100 and over"), right = FALSE)
combos <- apply(!is.na(est), 1, function(v) paste(c("routed", "entering", "width")[c(v[1], v[2], v[3])], collapse = ", "))
combos[combos == ""] <- "none"
# the gauge's segment
s1 <- side[match(at_snap, side$id), ]
val <- function(v, f = "%.3g") if (length(v) != 1 || is.na(v)) "none" else sprintf(f, v)
at_gauge <- if (is.na(s1$id)) {
  "Its segment is in none of the groups measured."
} else {
  c(
    "The estimates there, over the river's flow at segment",
    sprintf("  %s, %s m3/s by default and %s routed:", val(s1$river, "%.0f"), val(s1$q_river), val(s1$q_river_routed)),
    sprintf("  routed PCIC %s m3/s, %s of the river's; entering by the tree: %s", val(s1$q_routed), val(ratio(s1$q_routed, s1$q_river_routed)),
            if (!s1$on_tree) "not on the tree" else if (s1$streams == 0) "nothing" else paste(val(s1$in_default), "m3/s")),
    sprintf("  by width: %s m beside %s m, a share of %s, or %s with width squared", val(s1$w), val(s1$w_river), val(s1$share1), val(s1$share2))
  )
}
clim <- function(v) sprintf("%6.1f", v)
none_side <- none[none$edge_type %in% scf_secondary, ]
none_all <- stats::aggregate(none["n"], none["on_tree"], sum)

lines <- c(
  "Segments off their watershed polygon's own line (#420, #410), by scripts/side_channel_flow.R",
  "",
  if (length(trial)) paste("TRIAL, groups", paste(trial, collapse = ", "), "- the province's counts and md5s are not checked"),
  sprintf("discharge tree: live parts md5 %s, built %s", flow$md5, attr(flow$k, "built")),
  sprintf("scenario tree: live parts md5 %s, built %s", scen$md5, attr(scen$k, "built")),
  sprintf("fwapg %s, the commit the discharge build names", fwapg_commit),
  sprintf("main-flow tree: md5 %s over its sources, areas and polygons; %s over which segment each drains into", md5[["tree"]], md5[["down"]]),
  sprintf("lookup: md5 %s; HYDAT %s", md5[["lut"]], wb_shipped_release),
  "",
  "Off its line: the lookup gives the segment a polygon that is another line's, so the balance there is that line's flow.",
  "Flows are published mean annual flow, 1981 to 2010. This measures; it sets no pass mark and changes no published table.",
  "Five numbers in a row are the 10th, 25th, 50th, 75th and 90th percentiles.",
  "",
  sprintf("## The segments, by edge type: %s, %s km", n_(nrow(x)), n_(sum(x$len) / 1000)),
  cell_lines,
  "",
  "Both earlier splits are sums of these rows:",
  sprintf("  research/water_balance_method.md: %s", paste(n_(research), names(research), collapse = ", ")),
  sprintf("  the backlog, on the tree: %s", paste(n_(backlog), names(backlog), collapse = ", ")),
  sprintf("Outside them, %s more segments have no lookup row and read as missing: %s of the five secondary-flow types (%s on the tree).",
          n_(sum(none$n)), n_(sum(none_side$n)), n_(sum(none_side$n[none_side$on_tree]))),
  "",
  "## Which need a flow: what enters each by the main-flow tree",
  "segments",
  tab(count(x$enters, x$kind)),
  "km",
  tab(km_by(x$kind, x$enters)),
  "",
  "A stream: a stream on its own line drains straight into it. A temperature model on this network has the segment, and some",
  "of its water is known. Only passed on: what drains into it is off its own line too, or has no lookup row, so no stream's",
  "water is new there. Nothing: it starts.",
  "Not on the tree: no model on this network has it, and a flow there serves a reader or a habitat model only.",
  sprintf("Of the %s only passed on, %s carry streams that enter further up, and at %s two or more such segments join.",
          n_(sum(passed)), n_(sum(passed & x$streams > 0)), n_(sum(passed & walk$above[match(x$id, walk$id)] > 1))),
  sprintf("Waterbody connections get no estimate of their own: a stream drains straight into %s of %s. Another %s pass on the flow",
          n_(sum(fed & x$kind == "waterbody connection")), n_(sum(x$kind == "waterbody connection")),
          n_(sum(passed & x$kind == "waterbody connection"))),
  "above them, which a network model carries without a value there; nearly all the rest are on no such network.",
  "No size of stream decides it here. Where a stream enters, the area above it, all streams together:",
  tab(count(size[fed], droplevels(x$kind[fed]))),
  "",
  "The waterbody each sits in:",
  tab(count(factor(x$waterbody, c("river", "lake", "wetland", "other", "none")), x$kind)),
  "",
  "## What each reads today",
  "the published default (pick):",
  tab(count(default, x$kind)),
  sprintf("With no value from routed PCIC the default is the balance, the flow of the line the polygon belongs to: %s segments.",
          n_(sum(default == "wet_balance"))),
  sprintf("The scenario tree holds %s segments, and %s of these (RCP 4.5 and RCP 8.5, the default models).", n_(n_scen$n), n_(n_scen$off)),
  "",
  "## Routed PCIC as published",
  "on side channels, against routed PCIC at the river's segment:",
  tab(count(scf_against(side$q_routed, side$q_river_routed), edge_side)),
  "and against the routed flow that enters by the tree:",
  tab(count(scf_against(side$q_routed, side$in_routed, side$streams > 0), edge_side)),
  "both at once (not comparable: no river's value, a stream with none, or nothing entering):",
  tab(count(side$class, edge_side)),
  sprintf("routed PCIC over the river's: %s", quart(est[, "routed"])),
  "None of this says whether the value is right: a side channel's own flow could be any of them, and the nearest river segment",
  "can lie above a stream that joins through the side channel.",
  "on the other kinds, against the routed flow that enters by the tree:",
  tab(count(scf_against(x$q_routed, x$in_routed, x$streams > 0)[x$kind != "side channel"], droplevels(x$kind[x$kind != "side channel"]))),
  "",
  "## The water that enters by the tree",
  "the published default over the default flow of the streams that enter:",
  tab(count(over_in(x$q_default, x$in_default, x$streams, x$on_tree), x$kind)),
  sprintf("connectors, that ratio by the default's source: routed PCIC %s; the balance %s",
          quart(through[x$source[x$kind == "connector"] %in% "pcic_routed"]),
          quart(through[x$source[x$kind == "connector"] %in% "wet_balance"])),
  "That flow is the streams' published one. It leaves out the land the tree gives to the segments passed through, which has none:",
  sprintf("over 5 %% of the tree's area there at %s of the %s connectors with a stream anywhere above, over half at %s. With that land at",
          n_(sum(land > 0.05)), n_(length(land)), n_(sum(land > 0.5))),
  sprintf("the streams' depth of runoff the default is at least twice the flow at %s of %s, and at least ten times at %s (%s and %s without).",
          n_(sum(whole >= 2, na.rm = TRUE)), n_(sum(!is.na(whole))), n_(sum(whole >= 10, na.rm = TRUE)),
          n_(sum(through >= 2, na.rm = TRUE)), n_(sum(through >= 10, na.rm = TRUE))),
  sprintf("side channels, the water entering over the river's flow, where a stream enters anywhere above: %s", quart(est[, "entering"])),
  "A floor on a side channel: it holds none of the river's water entering at the top, and not the land between the channels,",
  "which NewGraphEnvironment/fwapg#53 has yet to give to one of them, so the water from the channel's own side is not measured.",
  "The flow of a stream partway up its own polygon carries routed PCIC's known fault, a share taken further down the river",
  "(NewGraphEnvironment/fwapg#68).",
  "",
  "## A share by width",
  sprintf("The river beside a side channel: the nearest main-flow segment (1000 or 1250) of its watershed code within %d km.", scf_pair_m / 1000),
  sprintf("  %s of %s side channels have one, %s of them a double-line river; %s have none", n_(sum(paired)), n_(nrow(side)),
          n_(sum(side$river_edge %in% 1250)), n_(sum(!paired))),
  sprintf("  distance to it, m: %s", quart(side$dist, function(z) sprintf("%.0f", z))),
  sprintf("Side channels in no river polygon, so with no mapped width: %s (%s)", n_(sum(side$waterbody != "river")),
          pct(sum(side$waterbody != "river"), nrow(side))),
  sprintf("With a width on both channels: %s (%s). Widths, m: side channel %s; river %s", n_(sum(both_w)), pct(sum(both_w), nrow(side)),
          quart(side$w[both_w]), quart(side$w_river[both_w])),
  sprintf("  the share with flow as width:            %s", quart(side$share1)),
  sprintf("  the share with flow as width squared:    %s", quart(side$share2)),
  sprintf("It reads high where several run abreast: %s of the %s river segments are paired with more than one side channel's line.",
          n_(sum(abreast > 1)), n_(length(abreast))),
  if (length(over)) {
    sprintf("The method, on %s main-flow segments with a mapped atlas width: median %.4f of the atlas's, %.1f %% within 20 %%",
            n_(width_stat[["n"]]), width_stat[["median"]], 100 * width_stat[["within"]])
  } else {
    "The method: no main-flow segment here has a mapped atlas width to hold it to."
  },
  "",
  "## The spread: each estimate over the river's flow",
  "side channels by the estimates they have:",
  tab(count(factor(combos, names(sort(table(combos), decreasing = TRUE))), edge_side)),
  sprintf("with two or more (a width is one, at either exponent): %s; the smallest is zero at %s. Elsewhere the largest over the smallest:", n_(sum(two)), n_(sum(two & !finite))),
  tab(count(big, rep("side channels", sum(finite)))[1, , drop = FALSE]),
  sprintf("  %s", quart(spread$ratio[finite])),
  "",
  "## The gauges",
  sprintf("HYDAT's BC stations named for part of a river, %d, and the three other networks', %d (flow years, or level only):", nrow(named), nrow(others)),
  sprintf("  %-9s %-56s %10s km2  %s", named$station_number, named$name,
          ifelse(is.na(named$drainage_area_gross_km2), "-", sprintf("%.1f", named$drainage_area_gross_km2)),
          ifelse(is.na(named$years), "level only", named$years)),
  sprintf("  %-9s %-56s %s, %s", others$station_number, others$name, others$source, others$regulation),
  sprintf("Pairs of flow gauges within 5 km whose drainage areas agree to 1 %%: %d. With 12 months or more together and one under 40 %% of", nrow(twins)),
  sprintf("the two's sum: %d", nrow(low)),
  sprintf("  %s %s beside %s %s: %d months, %.1f %% of the sum", low$a, st$name[match(low$a, st$station_number)], low$b,
          st$name[match(low$b, st$station_number)], low$months, 100 * low$share),
  "The other pairs are diversions, intakes, power tailraces or two creeks. Of the names, the rest with flow are creeks' own",
  "branches, sloughs with small basins of their own, a spring, a diversion, or named for a road or a channel near them.",
  sprintf("One measures a side channel beside its river: %s, beside %s on the main channel.", west, east),
  sprintf("Its share of the two together, by month, over the %d months complete at both (%s):", nrow(g$months),
          paste(range(g$months$year), collapse = " to ")),
  sprintf("  month        %s", paste(sprintf("%6s", month.abb), collapse = "")),
  sprintf("  years        %s", paste(sprintf("%6d", g$by_month$n), collapse = "")),
  sprintf("  West, m3/s   %s", paste(clim(g$by_month$q_side), collapse = "")),
  sprintf("  East, m3/s   %s", paste(clim(g$by_month$q_main), collapse = "")),
  sprintf("  share, %%     %s", paste(clim(100 * g$by_month$share), collapse = "")),
  sprintf("  by whole year: %s", paste(sprintf("%d %.1f %%", g$by_year$year, 100 * g$by_year$share), collapse = ", ")),
  sprintf("  August: %s", with(g$months[g$months$month == 8, ], paste(sprintf("%d %.1f %%", year, 100 * share), collapse = ", "))),
  sprintf("  mean of the twelve months: %.1f m3/s West, %.1f East, a share of %.1f %%", mean(g$by_month$q_side), mean(g$by_month$q_main),
          100 * mean(g$by_month$q_side) / mean(g$by_month$q_side + g$by_month$q_main)),
  sprintf("The snap puts it on segment %.0f (edge type %.0f), %.0f m away. The line nearest the gauge, %.0f (%.0f m, edge type %.0f), has",
          at_snap, near$edge_type[match(at_snap, near$id)], near$dist[match(at_snap, near$id)], near$id[1], near$dist[1], near$edge_type[1]),
  "no lookup row and no value of any kind.",
  at_gauge,
  "One case. The gauge ran while its share was falling, and the estimates are for 1981 to 2010.",
  "",
  "## Checks",
  checks
)
writeLines(lines, f_report)
stamp("wrote ", f_report)
