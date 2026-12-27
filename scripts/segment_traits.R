# Publish the eight catchment traits of the whole-station temperature baseline on every
# Freshwater Atlas segment (#249, #270, move 32) to s3://fresh-bc/catchment/fwa/v1/
# (research/catchment_traits_segments.md).
#
#   Rscript scripts/segment_traits.R                 # BUILD: the local tree, its manifest, the report
#   WET_PUBLISH=1 Rscript scripts/segment_traits.R   # PUBLISH: upload the built tree, then verify it
#
# BUILD computes the traits for every fundamental watershed polygon of the province run (the
# station recipe of scripts/temp_baseline_traits.R: the run's upstream means, log10 of its
# upstream area, glacier and lake cover summed over FWA_Upstream by wet_upstream_sums() with each
# basin's irregular pairs), gives every segment of whse_basemapping.fwa_stream_networks_sp the
# polygon fwa_streams_watersheds_lut gives it, the main-flow tree's own area where the segment is on
# that polygon's line and the polygon is coded further down the river (#373; the rule is
# scripts/segment_lut_area_lib.R's, and area_source marks the row), its status
# (scripts/segment_traits_lib.R) and its midpoint (the air tree's SQL with the datum step
# pinned, trait_point_pipeline), conforms every part to its crate schema, checks the
# parts read back from disk against sources apart from the code that made them (research/catchment_traits_segments.md
# says what each check shares), and writes
#   <WET_DATA_ROOT>/publish/catchment/fwa/v1/segment_traits/scenario=/forcing=/source=/part-<GROUP>.parquet
#   <WET_DATA_ROOT>/publish/catchment/fwa/v1/receipt.json, manifest.json
# plus the tracked report data/checks/segment_traits_<province run key>.txt, which holds no time,
# host or path, so a rerun on the same inputs writes it byte for byte. The manifest is written
# under another name and moved into place only when every check passes.
#
# Inputs under WET_DATA_ROOT (the main checkout's data/ when the run is from a worktree; default
# data/): the one complete province run under wb/; the holdout frame the tracked
# data/checks/temp_baseline_frame.txt names, under temp_baseline/; the glacier cache under
# wb_small_basin/ and the lake cache under temp_baseline/, both the ones the frame names (the
# build does not run the province-wide intersections).
#
# PUBLISH uploads that tree (each file a single PUT whose Content-MD5 S3 checks, skipping a part
# whose live ETag is already its md5), then the manifest, deletes keys under the prefix the
# manifest no longer names, reads the public manifest anonymously and verifies every file, and
# rewrites the report's live-build line for a commit. It refuses unless the report naming this
# tree is committed and the files the build reads (trait_code_files) are unchanged since the
# build's commit. Anonymous reads under catchment/* need a bucket-policy change made outside
# this repo.
#
# Needs arrow, duckdb, sf, crate (the release carrying the segment_traits schema), fwapg from
# WET_PG* (with the main-flow tree's tables) and WET_FWAPG_COMMIT naming its build, and for PUBLISH
# the aws CLI with write access to the bucket. That commit names neither the main-flow tree nor the
# lookup's content, so the report, the receipt and the manifest name each by an md5 of what is read.
# BUILD reads the database on four more connections for the checks.

publish <- identical(Sys.getenv("WET_PUBLISH"), "1")
message(if (publish) "PUBLISH run" else "BUILD run (no upload)")
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
root <- file.path(data_root, "publish", "catchment", "fwa", "v1")
f_pending <- file.path(root, "manifest.pending.json")
# a BUILD that goes on to refuse must not leave the last tree publishable
if (!publish) {
  unlink(file.path(root, c("manifest.json", "receipt.json", basename(f_pending))))
  stopifnot(!file.exists(file.path(root, c("manifest.json", "receipt.json"))))
}
devtools::load_all(quiet = TRUE)
source("scripts/temp_baseline_lib.R")
source("scripts/segment_traits_lib.R")
source("scripts/segment_lut_area_lib.R")
stopifnot(identical(root, file.path(data_root, "publish", trait_id)))
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
dirty <- git("status", "--porcelain", "--", "R", "scripts", "data/checks", "DESCRIPTION", "inst/receipt")
if (length(dirty)) stop("commit these first, so the manifest's commit can rebuild the tree:\n",
                        paste(dirty, collapse = "\n"))
wet_commit <- git("rev-parse", "--short", "HEAD")
wet_commit_full <- git("rev-parse", "HEAD")
run_dir <- trait_run_dir(file.path(data_root, "wb"))
run_key <- basename(run_dir)
f_report <- file.path("data", "checks", sprintf("segment_traits_%s.txt", run_key))
live_heading <- "## The live build"
cnt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

live_line <- function(cat_local, cat_pub) {
  if (is.null(cat_pub)) return(sprintf("could not read %s", trait_url))
  same <- sum(cat_local$md5 == cat_pub$md5[match(cat_local$key, cat_pub$key)], na.rm = TRUE)
  sprintf("parts identical to the published build %s: %d of %d here, %d published (%s); live parts md5 %s",
          attr(cat_pub, "provenance")$wet_commit, same, nrow(cat_local), nrow(cat_pub), trait_url,
          wet:::wet_catalog_digest(cat_pub))
}
tree_line <- function(cat_local) sprintf("tree parts md5 %s", wet:::wet_catalog_digest(cat_local))

if (publish) {
  # ---- PUBLISH: the tree BUILD wrote, unchanged, from code unchanged since -----------------------
  cat_local <- wet_catalog(file.path(root, "manifest.json"))
  built_at <- attr(cat_local, "provenance")$wet_commit
  if (!is.character(built_at) || length(built_at) != 1L || !grepl("^[0-9a-f]{7,40}$", built_at)) {
    stop("the manifest names no build commit")
  }
  changed <- git("diff", "--name-only", built_at, "HEAD", "--", trait_code_files)
  if (length(changed)) {
    stop("files the build reads changed since the tree was built at ", built_at, " (",
         paste(changed, collapse = ", "), "): rerun the build")
  }
  rep_head <- tryCatch(git("show", paste0("HEAD:", f_report)), error = function(e) character())
  if (!any(startsWith(rep_head, paste0("wet commit ", built_at, " "))) ||
        sum(rep_head == tree_line(cat_local)) != 1L || any(grepl("FAIL", rep_head))) {
    stop("commit the build's report ", f_report, " first; it must name build ", built_at, " and this tree's parts (",
         tree_line(cat_local), ") and fail no check")
  }
  files_local <- wet:::wet_catalog_files(cat_local)
  v <- wet:::wet_catalog_verify(files_local)
  if (!all(v$ok)) stop("the local tree no longer matches its manifest: ", paste(v$key[!v$ok], collapse = ", "))
  aws <- function(...) {
    x <- suppressWarnings(system2("aws", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(x, "status"))) stop("aws ", paste(c(...)[1:2], collapse = " "), " failed: ", paste(x, collapse = " "))
    x
  }
  md5_b64 <- function(hex) jsonlite::base64_enc(as.raw(strtoi(substring(hex, seq(1, 31, 2), seq(2, 32, 2)), 16L)))
  put <- function(file, key, type, md5, ...) {
    aws("s3api", "put-object", "--bucket", trait_bucket, "--key", key, "--body", file,
        "--content-md5", md5_b64(md5), "--content-type", type, ...)
  }
  live <- files_local
  live$href <- paste(sub("/manifest.json$", "", trait_url), live$key, sep = "/")
  same <- wet:::wet_catalog_verify(live)$ok
  stamp(sum(same), " of ", nrow(files_local), " files already live with these bytes")
  for (i in which(!same)) {
    type <- if (endsWith(files_local$key[i], ".json")) "application/json" else "application/vnd.apache.parquet"
    put(files_local$href[i], paste(trait_id, files_local$key[i], sep = "/"), type, files_local$md5[i],
        if (files_local$key[i] == "receipt.json") c("--cache-control", "no-cache"))
    stamp("put ", files_local$key[i])
  }
  f_man <- file.path(root, "manifest.json")
  put(f_man, paste(trait_id, "manifest.json", sep = "/"), "application/json", unname(tools::md5sum(f_man)),
      "--cache-control", "no-cache")
  keys <- aws("s3api", "list-objects-v2", "--bucket", trait_bucket, "--prefix", paste0(trait_id, "/"),
              "--query", "Contents[].Key", "--output", "text")
  keys <- setdiff(unlist(strsplit(keys, "\t")), c("None", ""))
  stale <- setdiff(keys, c(paste(trait_id, files_local$key, sep = "/"), paste(trait_id, "manifest.json", sep = "/")))
  stopifnot(all(startsWith(stale, paste0(trait_id, "/"))))
  for (k in stale) {
    aws("s3api", "delete-object", "--bucket", trait_bucket, "--key", k)
    stamp("deleted stale ", k)
  }
  cat_pub <- wet_catalog(trait_url)
  files_pub <- wet:::wet_catalog_files(cat_pub)
  stopifnot(identical(files_pub$key, files_local$key), identical(files_pub$md5, files_local$md5))
  v <- wet:::wet_catalog_verify(files_pub)
  if (!all(v$ok)) stop("published files do not verify: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
  if (wet:::wet_catalog_digest(cat_pub) != wet:::wet_catalog_digest(cat_local)) stop("the published parts are not the local ones")
  lines <- readLines(f_report)
  h <- which(lines == live_heading)
  stopifnot(length(h) == 1L, h < length(lines))
  out <- lines
  out[h + 1L] <- live_line(cat_local, cat_pub)
  writeLines(out, f_report)
  stamp("published ", nrow(files_pub), " files (", sum(!same), " uploaded), ", length(stale),
        " stale keys deleted; all verify at ", trait_url)
  message("commit ", f_report, ": its live-build line now names this upload")
  quit(save = "no")
}

# ---- BUILD: the inputs, held before any part is written -----------------------------------------
fwapg_commit <- Sys.getenv("WET_FWAPG_COMMIT")
if (!grepl("^[0-9a-f]{7,40}$", fwapg_commit)) stop("set WET_FWAPG_COMMIT to the fwapg commit the database was built at")
if (!requireNamespace("crate", quietly = TRUE)) stop("install crate (the release carrying the segment_traits schema)")
crate_version <- as.character(utils::packageVersion("crate"))
# the manifest names the schema at the installed crate's release tag, so that tag must hold it
url <- sprintf("https://raw.githubusercontent.com/NewGraphEnvironment/crate/v%s/inst/extdata/schemas/nge/%s.yaml",
               crate_version, trait_dataset)
r <- curl::curl_fetch_memory(url)
if (r$status_code != 200L) stop("crate v", crate_version, " has no released schema for ", trait_dataset, " (HTTP ",
                                r$status_code, "): install the crate release that carries it")
f_schema <- tempfile()
writeBin(r$content, f_schema)
installed <- system.file("extdata", "schemas", "nge", paste0(trait_dataset, ".yaml"), package = "crate")
if (!identical(unname(tools::md5sum(installed)), unname(tools::md5sum(f_schema)))) {
  stop("the installed crate's schema for ", trait_dataset, " differs from crate v", crate_version, "'s: install that release")
}

frame <- tb_frame_read(dir = file.path(data_root, "temp_baseline"))
pg <- function() {
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"), port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"), user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10
  )
}
conn <- pg()
k <- trait_caches(conn, data_root)
if (!identical(basename(k$f_gl), frame$provenance$glacier) || !identical(basename(k$f_lk), frame$provenance$lake)) {
  stop("this database's glacier and lake caches (", basename(k$f_gl), ", ", basename(k$f_lk), ") are not the frame's (",
       frame$provenance$glacier, ", ", frame$provenance$lake, "): another FWA build")
}
if (!all(file.exists(k$f_gl, k$f_lk))) {
  stop("copy the frame's caches under ", data_root, " first: ", paste(c(k$f_gl, k$f_lk)[!file.exists(k$f_gl, k$f_lk)],
                                                                         collapse = ", "))
}
gl <- readRDS(k$f_gl)
lk <- readRDS(k$f_lk)
n_table <- DBI::dbGetQuery(conn, "SELECT count(*)::double precision AS n FROM whse_basemapping.fwa_stream_networks_sp")$n
n_lut <- DBI::dbGetQuery(conn, "SELECT count(*)::double precision AS n FROM whse_basemapping.fwa_streams_watersheds_lut")$n
tree <- DBI::dbGetQuery(conn, "SELECT linear_feature_id::double precision AS id, source
                               FROM whse_basemapping.fwa_stream_networks_mainflow_tree")
grp <- DBI::dbGetQuery(conn, "SELECT watershed_group_code AS code, watershed_group_name AS name
                              FROM whse_basemapping.fwa_watershed_groups_poly ORDER BY watershed_group_code")
stopifnot(!anyDuplicated(grp$code), !anyDuplicated(tree$id))
stamp("fwapg: ", cnt(n_table), " segments, ", cnt(n_lut), " lookup rows, ", cnt(nrow(tree)), " main-flow tree segments")

# ---- the traits of every polygon, one basin of the province run at a time --------------------------
codes <- readLines(file.path(run_dir, "upstream", "_complete"))
stopifnot(length(codes) > 0L, !anyDuplicated(codes))
poly <- vector("list", length(codes))
pairs <- vector("list", length(codes))
for (i in seq_along(codes)) {
  up <- readRDS(file.path(run_dir, "upstream", paste0(codes[i], ".rds")))
  pairs[[i]] <- wet_upstream_irregular(conn, codes[i])
  poly[[i]] <- trait_ws(up, gl, lk, pairs[[i]])
  poly[[i]]$basin <- codes[i]
}
names(pairs) <- codes
poly <- do.call(rbind, poly)
if (anyDuplicated(poly$watershed_feature_id)) stop("a polygon is in two basins of the province run")
stamp("traits for ", cnt(nrow(poly)), " polygons in ", length(codes), " basins")
orph_gl <- trait_orphans(gl, "glacier_m2", poly$watershed_feature_id)
orph_lk <- trait_orphans(lk, "lake_m2", poly$watershed_feature_id)

# ---- the segments, one watershed group at a time ---------------------------------------------------
# One row per segment, its lookup polygon, the own-line rule, what the area rule reads (both local
# codes, their order by ltree, the main-flow tree's area in km2) and the midpoint along the line in BC
# Albers, then to degrees by the pinned datum step (trait_point_pipeline). Ordered by the key's
# index, with no other sort or aggregate in the database (its temporary space has run out on one before).
q_seg <- sprintf("
  SELECT s.linear_feature_id::double precision AS linear_feature_id, s.watershed_group_code,
         l.watershed_feature_id::double precision AS watershed_feature_id,
         %s AS own_line, s.localcode_ltree::text AS sl, w.localcode_ltree::text AS pl,
         w.localcode_ltree < s.localcode_ltree AS poly_lower, (t.upstream_area_ha / 100)::double precision AS a_tree,
         s.geom IS NULL OR ST_IsEmpty(s.geom) AS empty,
         ST_X(ST_TransformPipeline(ST_LineInterpolatePoint(ST_Force2D(s.geom), 0.5), %s, 4326)) AS point_x,
         ST_Y(ST_TransformPipeline(ST_LineInterpolatePoint(ST_Force2D(s.geom), 0.5), %s, 4326)) AS point_y
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l ON l.linear_feature_id = s.linear_feature_id
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t ON t.linear_feature_id = s.linear_feature_id
  WHERE s.watershed_group_code = $1
  ORDER BY s.linear_feature_id", k$routed_own_line_sql, DBI::dbQuoteString(conn, trait_point_pipeline),
  DBI::dbQuoteString(conn, trait_point_pipeline))
unlink(file.path(root, trait_unit), recursive = TRUE)
stopifnot(!dir.exists(file.path(root, trait_unit)))
built <- vector("list", nrow(grp))
for (i in seq_len(nrow(grp))) {
  g <- grp$code[i]
  s <- DBI::dbGetQuery(conn, q_seg, params = list(g))
  if (!nrow(s)) next
  if (anyDuplicated(s$linear_feature_id)) stop(g, ": a segment has two lookup rows")
  if (any(s$empty) || anyNA(s[c("point_x", "point_y")])) stop(g, ": a segment has no geometry")
  x <- trait_conform(trait_rows(s, poly))
  trait_part_write(x, root, g)
  built[[i]] <- x
  if (i %% 25L == 0L) stamp("segments: ", i, " of ", nrow(grp), " groups")
}
built <- do.call(rbind, built)
# every check from here reads the parts as written, not the frames handed to the writer
part_groups <- unique(built$watershed_group_code)
back <- do.call(rbind, lapply(part_groups, function(g) {
  as.data.frame(arrow::read_parquet(file.path(root, trait_part_key(g))))
}))
back$linear_feature_id <- as.integer(back$linear_feature_id)
back$watershed_feature_id <- as.integer(back$watershed_feature_id)
if (!isTRUE(all.equal(back, built, check.attributes = FALSE, tolerance = 0))) {
  stop("the parts do not read back as written")
}
rm(built)
stamp("segments: ", cnt(nrow(back)), " in ", length(part_groups), " groups")

# ---- the checks, on the parts as read back, against sources apart from the build -------------------
# the segments' own columns, their lookup polygon, whether it is coded below them (as C-order text,
# where the build compares ltree) and the main-flow tree's area, fetched apart from the build's
# query, and the polygons' codes, shares and area read again from the province run's files; with
# them, what names the main-flow tree and the lookup
q_apart <- "
  SELECT s.linear_feature_id::double precision AS linear_feature_id, s.watershed_group_code,
         l.watershed_feature_id::double precision AS lut_watershed_feature_id,
         s.blue_line_key::double precision AS blue_line_key, s.watershed_key::double precision AS watershed_key,
         s.wscode_ltree::text AS wscode,
         (w.localcode_ltree::text COLLATE \"C\") < (s.localcode_ltree::text COLLATE \"C\") AS code_below,
         t.upstream_area_ha::double precision AS tree_ha
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l ON l.linear_feature_id = s.linear_feature_id
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t ON t.linear_feature_id = s.linear_feature_id
  WHERE s.watershed_group_code = $1
  ORDER BY s.linear_feature_id"
cl <- parallel::makeCluster(4)
parallel::clusterExport(cl, c("pg", "q_apart", "sla_tree_sql", "sla_lut_sql"))
invisible(parallel::clusterEvalQ(cl, worker_conn <- pg()))
fetched <- parallel::clusterApplyLB(cl, part_groups, function(g) {
  get1 <- function(q) DBI::dbGetQuery(worker_conn, q, params = list(g))
  list(rows = get1(q_apart), tree = get1(sla_tree_sql)$md5, lut = get1(sla_lut_sql)$md5)
})
parallel::stopCluster(cl)
apart <- do.call(rbind, lapply(fetched, `[[`, "rows"))
tree_md5 <- sla_md5_all(part_groups, vapply(fetched, `[[`, "", "tree"))
lut_md5 <- sla_md5_all(part_groups, vapply(fetched, `[[`, "", "lut"))
rm(fetched)
stamp("the checks' own columns read; main-flow tree md5 ", tree_md5, ", lookup md5 ", lut_md5)
# the polygons' codes, shares and upstream area read again from the province run's files, not
# taken from the in-memory polygon table the parts were made from
codes_up <- do.call(rbind, lapply(codes, function(cd) {
  u <- readRDS(file.path(run_dir, "upstream", paste0(cd, ".rds")))
  data.frame(u[c("watershed_feature_id", "wscode", "localcode", "upstream_area_m2", "bc_fraction", "coverage")],
             basin = cd, stringsAsFactors = FALSE)
}))
chk_status <- trait_check_status(back, apart, codes_up)
want <- trait_area_want(apart, codes_up)
chk_area <- trait_check_area(back, want)

# the receipt and the manifest, written under another name until every check passes
part_keys <- sort(list.files(root, "\\.parquet$", recursive = TRUE), method = "radix")
built_time <- Sys.time()
receipt <- wet:::wet_receipt_write(
  root, trait_id, wet_commit_full, as.character(utils::packageVersion("wet")),
  inputs = list(province_run = run_key,
                fwapg = sprintf("%s (fwa_stream_networks_sp %d rows, fwa_streams_watersheds_lut %d rows)",
                                fwapg_commit, as.integer(n_table), as.integer(n_lut)),
                lookup = sprintf("md5 %s", lut_md5), mainflow_tree = sprintf("md5 %s", tree_md5),
                glacier = basename(k$f_gl), lake = basename(k$f_lk)),
  settings = list(crate_version = crate_version, point = "midpoint", min_frac = trait_min_frac),
  files = part_keys, built = built_time
)
wet:::wet_manifest_write(
  root, trait_id, drainage = stats::setNames(grp$name, grp$code)[part_groups],
  sources = list(list(
    source = trait_source, description = trait_source_description, citation = trait_source_citation,
    provenance = list(province_run = run_key, mainflow_tree_md5 = tree_md5, lookup_md5 = lut_md5,
                      glacier = basename(k$f_gl), lake = basename(k$f_lk),
                      frame = frame$key, point = trait_point, min_frac = trait_min_frac)
  )),
  provenance = list(wet_version = as.character(utils::packageVersion("wet")), wet_commit = wet_commit,
                    fwapg_commit = fwapg_commit, code = "scripts/segment_traits.R"),
  crate_version = crate_version, built = built_time, receipt = receipt, path = f_pending
)
cat_local <- wet_catalog(f_pending)
v <- wet:::wet_catalog_verify(wet:::wet_catalog_files(cat_local))
if (!all(v$ok)) stop("the written tree does not verify against its manifest")

# the frame's kept stations, read through the reader with every group passed
st <- frame$stations
via <- wet_segment_traits(st$linear_feature_id, groups = part_groups, catalog = cat_local)
chk_frame <- trait_check_frame(st, via, want)
at_five <- match(trait_area_gauges, st$station_number)
if (anyNA(at_five)) stop("a gauge named in trait_area_gauges is not one of the frame's kept stations")
frame_status <- table(factor(via$trait_status, trait_statuses), useNA = "ifany")
# one segment read from every part, through the reader, against the part as read back
first <- back[!duplicated(back$watershed_group_code), ]
one <- wet_segment_traits(first$linear_feature_id, groups = part_groups, catalog = cat_local)
chk_one <- list(compared = nrow(first),
                differing = sum(vapply(seq_len(nrow(first)), function(i) {
                  !isTRUE(all.equal(one[i, ], first[i, ], check.attributes = FALSE, tolerance = 0))
                }, logical(1))))
# cover by the stations' pairwise sum in every basin, at polygons read back from the parts, over
# the upstream files' codes and area; the irregular polygons sampled are those the build's pairs name
read_poly <- back[!is.na(back$watershed_feature_id), c("watershed_feature_id", "glacier", "lake_cover")]
read_poly <- read_poly[!duplicated(read_poly$watershed_feature_id), ]
read_poly <- merge(read_poly, codes_up[c("watershed_feature_id", "wscode", "localcode", "upstream_area_m2", "basin")],
                   by = "watershed_feature_id")
pw <- lapply(codes, function(cd) {
  x <- read_poly[read_poly$basin == cd, ]
  if (!nrow(x)) return(list(compared = 0L, differing = 0L, largest = 0))
  # a polygon's upstream set lies under its own basin's code, so only that basin's cache rows count
  inb <- function(w) w[!is.na(w$wscode) & (w$wscode == cd | startsWith(w$wscode, paste0(cd, "."))), ]
  trait_check_pairwise(x, inb(gl), inb(lk), pairs[[cd]])
})
chk_pair <- list(compared = sum(vapply(pw, `[[`, 0L, "compared")), differing = sum(vapply(pw, `[[`, 0L, "differing")),
                 largest = max(vapply(pw, `[[`, 0, "largest")))
# a polygon read by two segments carries one set of traits, the area aside on the rows that carry the tree's
chk_shared <- trait_check_shared(back)
# the point recomputed with sf at a seeded sample of segments
pt_ids <- withr::with_seed(trait_pair_seed, sort(back$linear_feature_id[sample.int(nrow(back), 2000L)]))
geo <- DBI::dbGetQuery(conn, sprintf(
  "SELECT linear_feature_id::double precision AS linear_feature_id, ST_AsBinary(ST_Force2D(geom)) AS wkb
   FROM whse_basemapping.fwa_stream_networks_sp WHERE linear_feature_id IN (%s) ORDER BY linear_feature_id",
  paste(pt_ids, collapse = ", ")))
DBI::dbDisconnect(conn)
sfc <- sf::st_as_sfc(structure(geo$wkb, class = "WKB"), crs = 3005)
if (!all(sf::st_geometry_type(sfc) == "LINESTRING")) stop("a sampled segment is not one line")
mid <- sf::st_coordinates(sf::st_transform(sf::st_line_sample(sfc, sample = 0.5), "EPSG:4326",
                                            pipeline = trait_point_pipeline))
stopifnot(nrow(mid) == length(sfc))
# the stored rows of the sampled ids, held to the points made again; an id the database did not return
# is a missing row, one difference (trait_check_points())
chk_point <- trait_check_points(
  back[match(pt_ids, back$linear_feature_id), c("linear_feature_id", "point_x", "point_y")],
  data.frame(linear_feature_id = geo$linear_feature_id, point_x = mid[, "X"], point_y = mid[, "Y"]))

# every segment accounted for, and the main-flow tree's counts held to the ones measured apart
# from the build (planning/archive/2026-12-issue-270-*/findings.md) when the tree table is that build
tree_status <- back$trait_status[match(tree$id, back$linear_feature_id)]
tree_measured <- c(no_watershed = 2941, other_line = 65634)
tree_have <- c(no_watershed = sum(tree_status %in% "no_watershed"), other_line = sum(tree_status %in% "other_line"))
tree_same_build <- nrow(tree) == 4510368
# the rows with the main-flow tree's area, held to the count's (data/checks/segment_lut_area.txt,
# 2026-12-22, scripts/segment_lut_area.R) when the tree and the lookup are the ones it counted
on_tree_area <- back$trait_status[back$area_source %in% "mainflow_tree"]
case_have <- c(rows = length(on_tree_area), own = sum(on_tree_area == "own"), partial = sum(on_tree_area == "partial"))
case_measured <- c(rows = 53833, own = 52280, partial = 1553)
case_same_inputs <- tree_md5 == "178f5c304b0db6c6f289eb91bcd3b1a9" && lut_md5 == "1b725daa5a92306c20615d4275861e60"
over1 <- poly[poly$glacier > 1 | poly$lake_cover > 1, ]

# ---- the report -------------------------------------------------------------------------------------
pf <- function(ok) if (ok) "pass" else "FAIL"
st_all <- table(factor(back$trait_status, trait_statuses))
by_group <- table(back$watershed_group_code, factor(back$trait_status, trait_statuses))
tree_tab <- table(factor(tree$source), factor(tree_status, trait_statuses), useNA = "ifany")
rep <- c(
  sprintf("# Catchment traits on Freshwater Atlas segments (%s), built by scripts/segment_traits.R", trait_id),
  "",
  sprintf("wet commit %s (%s); crate %s; fwapg %s", wet_commit, wet_commit_full, crate_version, fwapg_commit),
  sprintf("province run %s; the frame's %s -> %s", run_key, frame$provenance$run, pf(run_key == frame$provenance$run)),
  sprintf("frame %s (%d kept stations); glacier cache %s; lake cache %s (the frame's)", frame$key, nrow(st),
          basename(k$f_gl), basename(k$f_lk)),
  sprintf(paste("main-flow tree md5 %s over the sources, areas and polygons read;",
                "lookup md5 %s over the segments and their polygons"), tree_md5, lut_md5),
  sprintf("point: %s; partial under %s of the upstream area inside BC or on the analysis mask", trait_point,
          trait_min_frac),
  "",
  "## Polygons",
  sprintf("polygons with traits: %s in %d basins of the province run", cnt(nrow(poly)), length(codes)),
  sprintf("irregular pairs fetched: %s", cnt(sum(vapply(pairs, nrow, 0L)))),
  sprintf("polygons with glacier or lake cover above 1: %d; largest glacier 1 + %s, largest lake cover 1 + %s",
          nrow(over1), format(signif(max(poly$glacier, na.rm = TRUE) - 1, 3)),
          format(signif(max(poly$lake_cover, na.rm = TRUE) - 1, 3))),
  trait_check_line("glacier cache rows with area on a polygon in no basin of the run", orph_gl),
  trait_check_line("lake cache rows with area on a polygon in no basin of the run", orph_lk),
  "",
  "## Segments",
  sprintf("segments read: %s; fwa_stream_networks_sp count(*): %s; none twice -> %s", cnt(nrow(back)), cnt(n_table),
          pf(nrow(back) == n_table && !anyDuplicated(back$linear_feature_id))),
  sprintf("main-flow tree segments with a row: %s of %s in fwa_stream_networks_mainflow_tree -> %s",
          cnt(sum(!is.na(tree_status))), cnt(nrow(tree)), pf(!anyNA(tree_status))),
  if (tree_same_build) {
    sprintf("main-flow tree no_watershed %s and other_line %s, measured apart %s and %s -> %s",
            cnt(tree_have[[1]]), cnt(tree_have[[2]]), cnt(tree_measured[[1]]), cnt(tree_measured[[2]]),
            pf(all(tree_have == tree_measured)))
  } else {
    sprintf("main-flow tree holds %s rows, not the 4,510,368 measured apart: no_watershed %s (measured %s), other_line %s (measured %s)",
            cnt(nrow(tree)), cnt(tree_have[[1]]), cnt(tree_measured[[1]]), cnt(tree_have[[2]]), cnt(tree_measured[[2]]))
  },
  if (case_same_inputs) {
    sprintf("rows with the main-flow tree's area %s: own %s, partial %s; counted apart %s, %s and %s -> %s",
            cnt(case_have[[1]]), cnt(case_have[[2]]), cnt(case_have[[3]]), cnt(case_measured[[1]]),
            cnt(case_measured[[2]]), cnt(case_measured[[3]]), pf(all(case_have == case_measured)))
  } else {
    sprintf(paste("rows with the main-flow tree's area %s: own %s, partial %s;",
                  "not counted apart on this tree and lookup (%s on others)"),
            cnt(case_have[[1]]), cnt(case_have[[2]]), cnt(case_have[[3]]), cnt(case_measured[[1]]))
  },
  "",
  "status          all segments   main-flow tree",
  sprintf("%-14s %13s %16s", trait_statuses, cnt(as.vector(st_all)),
          cnt(as.vector(table(factor(tree_status, trait_statuses))))),
  "",
  "## Main-flow tree segments by the tree's source class",
  sprintf("%-12s %s", "", paste(sprintf("%13s", trait_statuses), collapse = "")),
  sprintf("%-12s %s", rownames(tree_tab), apply(tree_tab[, trait_statuses, drop = FALSE], 1, function(r) {
    paste(sprintf("%13s", cnt(r)), collapse = "")
  })),
  "",
  sprintf("## Segments by watershed group (%s)", paste(trait_statuses, collapse = ", ")),
  sprintf("%s %s", rownames(by_group), apply(by_group, 1, function(r) paste(cnt(r), collapse = " "))),
  "",
  "## The frame's kept stations by status",
  sprintf("%-14s %d", names(frame_status), as.vector(frame_status)),
  "",
  paste("## The frame's kept stations with the main-flow tree's area",
        "(log10 km2: the frame's, at the polygon's outlet; published)"),
  sprintf("%s %.6f %.6f %s", trait_area_gauges, st$log_area[at_five], via$log_area[at_five], via$area_source[at_five]),
  "",
  "## Checks (each reads the written parts; research/catchment_traits_segments.md says what each shares with the build)",
  trait_check_line(paste("frame stations: polygon, eight traits and area source read through wet_segment_traits(),",
                         "at trait_tol, the area at the five above held to the main-flow tree's"), chk_frame),
  trait_check_line("status and shares of every row, by the rule restated, from the lookup and the upstream files", chk_status),
  trait_check_line(paste("log_area and area_source of every row, by the area rule restated, from the lookup, the codes",
                         "and both areas"), chk_area),
  trait_check_line("glacier and lake cover by the stations' pairwise sum, seeded sample in every basin", chk_pair),
  trait_check_line("each polygon carries one set of traits over every segment that reads it, the tree's areas aside",
                   chk_shared),
  trait_check_line("one segment from every part, through wet_segment_traits()", chk_one),
  trait_check_line("midpoint recomputed with sf at a seeded sample, within 1e-7 degrees", chk_point),
  "",
  sprintf("%s: %s parts, %s rows, %s bytes", trait_dataset, cnt(nrow(cat_local)), cnt(sum(cat_local$rows)),
          cnt(sum(cat_local$bytes))),
  tree_line(cat_local),
  "",
  live_heading,
  live_line(cat_local, tryCatch(wet_catalog(trait_url), error = function(e) NULL))
)
writeLines(rep, f_report)
n_fail <- sum(grepl("FAIL", rep))
stamp("wrote ", f_report, "; ", n_fail, " failed lines")
if (n_fail) stop("a check failed: see ", f_report, "; the manifest stays at ", f_pending)
if (!file.rename(f_pending, file.path(root, "manifest.json"))) stop("could not move the manifest into place")
stamp("manifest in place: ", file.path(root, "manifest.json"))
