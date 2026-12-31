# The stations of the whole-station temperature baseline on the stream network, as one SSN object
# (#223, #239): every station's path down the main-flow tree and the segments that flow into it,
# each outlet's tree a network of its own. scripts/temp_kriging_lib.R fits the kriging on it.
#
#   WET_DATA_ROOT=<main checkout>/data WET_PGHOST=127.0.0.1 Rscript scripts/temp_kriging_network.R
#
# Reads the frame data/checks/temp_baseline_frame.txt names, the three off-line gauges' river
# segments from data/checks/temp_baseline_own_line.txt, and, read-only, a database holding the
# main-flow tree's area build (fwapg.mainflow_tree_area) and the Freshwater Atlas. The recipe is the
# fwapg fork's Nechako pilot (extras/mainflow_tree/ssn/ on its newgraph branch), whose tables, where
# the database holds them, check the subset here.
#
# Writes <WET_DATA_ROOT>/temp_kriging/network_<key>/ (lsn/, stations.ssn/, network.rds) and
# data/checks/temp_kriging_network.txt. A network already built under its key is read, not built
# again, and gives the same report. A failed check stops the run with nothing under the key.
# Building needs the SSNbler build below: 1.1.2 on CRAN reports false node errors on these lines.

lib <- "scripts/temp_kriging_network_lib.R"
source(lib)
code <- tkg_md5_files(tkg_network_files)
source("scripts/temp_baseline_lib.R")   # tb_frame_read() alone
suppressMessages(devtools::load_all(quiet = TRUE))   # wet_md5_text(), which it reads the frame by

ssnbler_pin <- "NewGraphEnvironment/SSNbler@1c49549"
afv_tol <- 1e-9    # relative, additive function value against the whole tree's
dist_tol <- 1e-6   # relative, stream distance against the walk by hand
off_end <- 0.01    # a station is kept this share of its segment off either end
snap_m <- 0.001    # metres, SSNbler's snap tolerance
started <- Sys.time()
say <- function(...) cat(sprintf("%6.0f s  ", as.numeric(difftime(Sys.time(), started, units = "secs"))), ..., "\n")

root <- tkg_root()
d <- utils::packageDescription("SSNbler")
ssnbler <- sprintf("%s/%s@%s", d$RemoteUsername, d$RemoteRepo, substr(d$RemoteSha, 1, 7))
if (!identical(ssnbler, ssnbler_pin)) stop("SSNbler is ", d$Version, " ", ssnbler, ", not ", ssnbler_pin, call. = FALSE)

# ---- the stations and their segments ----------------------------------------------------------------
fr <- tb_frame_read(file.path(root, "temp_baseline"))
own <- tkg_own_line()
sites <- fr$stations[c("station_number", "linear_feature_id", "lon", "lat")]
stopifnot(!anyNA(match(names(own), sites$station_number)))
sites$linear_feature_id[match(names(own), sites$station_number)] <- own
if (anyDuplicated(sites$linear_feature_id)) stop("two stations share a segment", call. = FALSE)

pg <- function() {
  conn <- DBI::dbConnect(
    RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10, bigint = "numeric"
  )
  invisible(DBI::dbExecute(conn, "SET default_transaction_read_only = on"))
  conn
}
md5_bin <- function(...) {
  f <- tempfile()
  on.exit(unlink(f))
  con <- file(f, open = "wb")
  for (v in list(...)) writeBin(v, con, endian = "little")
  close(con)
  unname(tools::md5sum(f))
}

conn <- pg()
tree <- DBI::dbGetQuery(conn, "SELECT linear_feature_id, downstream_id, downstream_method, upstream_area_ha
                               FROM fwapg.mainflow_tree_area")
tree <- tree[order(tree$linear_feature_id), ]
rownames(tree) <- NULL
methods <- c("node", "junction", "line")
if (!all(tree$downstream_method %in% c(methods, NA))) stop("the tree holds a downstream_method not known here", call. = FALSE)
tree_md5 <- md5_bin(tree$linear_feature_id, ifelse(is.na(tree$downstream_id), -1, tree$downstream_id),
                    match(tree$downstream_method, methods, nomatch = 0L), tree$upstream_area_ha)
say("tree read:", nrow(tree), "segments")

subset <- tkg_subset(tree, sites$linear_feature_id)
gaps <- tkg_gaps(tree, subset)
connected <- tkg_connected(subset, sites)
differ <- tkg_pairs_differ(connected, fr$related)
if (length(differ)) {
  stop("flow connection on the tree is not the frame's related stations: ", paste(differ, collapse = ", "), call. = FALSE)
}
subset$afv <- tkg_afv(tree, subset)
say("subset:", nrow(subset), "segments,", length(unique(subset$outlet)), "outlets,", sum(connected) / 2, "connected pairs")

# ---- the subset rule against the fork's pilot, which joins lines by their ends ------------------------
pilot <- "not checked (the database does not hold the pilot's tables)"
has <- DBI::dbGetQuery(conn, "SELECT count(*) AS n FROM information_schema.tables WHERE table_schema = 'fwapg'
                              AND table_name IN ('mainflow_tree_ssn_sites', 'mainflow_tree_ssn_edges')")$n
if (has == 2) {
  pe <- DBI::dbGetQuery(conn, "SELECT linear_feature_id, role, downstream_id, afv_tree
                               FROM fwapg.mainflow_tree_ssn_edges ORDER BY linear_feature_id")
  ps <- DBI::dbGetQuery(conn, "SELECT linear_feature_id FROM fwapg.mainflow_tree_ssn_sites
                               WHERE linear_feature_id IS NOT NULL ORDER BY station_number")$linear_feature_id
  mouth <- pe$linear_feature_id[is.na(pe$downstream_id)]
  cut <- tkg_subset(tree, ps, cut = mouth)
  whole <- tkg_subset(tree, ps)
  value <- tkg_afv(tree, whole)
  value <- value[match(pe$linear_feature_id, whole$linear_feature_id)] / value[match(mouth, whole$linear_feature_id)]
  same <- identical(cut$linear_feature_id, pe$linear_feature_id) && identical(cut$downstream_id, pe$downstream_id) &&
    identical(cut$role == "path", pe$role == "path")
  off <- max(abs(value / pe$afv_tree - 1))
  if (!same || !isTRUE(off <= afv_tol)) stop("the subset rule does not give the fork's pilot edges or values", call. = FALSE)
  pilot <- sprintf("the same %d edges, roles and steps; largest relative difference in value under %.0e", nrow(pe), afv_tol)
}

# ---- the lines, and each station on its own segment ---------------------------------------------------
lines <- sf::st_read(conn, quiet = TRUE, query = sprintf(
  "SELECT linear_feature_id, ST_Force2D(geom) AS geom FROM whse_basemapping.fwa_stream_networks_sp
   WHERE linear_feature_id = ANY('{%s}'::bigint[]) ORDER BY linear_feature_id",
  paste(sprintf("%.0f", subset$linear_feature_id), collapse = ",")
))
DBI::dbDisconnect(conn)
rm(tree)
lines <- sf::st_cast(lines, "LINESTRING", warn = FALSE)
if (!identical(as.numeric(lines$linear_feature_id), subset$linear_feature_id)) {
  stop("the lines read are not one single line per segment", call. = FALSE)
}
lines_md5 <- md5_bin(unlist(sf::st_as_binary(sf::st_geometry(lines), endian = "little")))
# A line's lower end that sits off the top of the segment it flows into by no more than the snap
# tolerance is put on it. The Freshwater Atlas holds a few such ends, and SSNbler joins them, but
# reads the two lines' crossing beside the node as an intersection without one.
xy <- lapply(sf::st_geometry(lines), unclass)
below <- match(subset$downstream_id, subset$linear_feature_id)
gap <- vapply(seq_along(xy), function(i) {
  if (is.na(below[i])) return(0)
  top <- xy[[below[i]]]
  sqrt(sum((xy[[i]][1, ] - top[nrow(top), ])^2))
}, numeric(1))
snapped <- which(gap > 0 & gap <= snap_m)
for (i in snapped) {
  top <- xy[[below[i]]]
  xy[[i]][1, ] <- top[nrow(top), ]
}
sf::st_geometry(lines) <- sf::st_sfc(lapply(xy, sf::st_linestring), crs = sf::st_crs(lines))
subset$length <- as.numeric(sf::st_length(lines))

# up the segment from its lower end, where the Freshwater Atlas starts drawing it
at <- sf::st_transform(sf::st_as_sf(sites, coords = c("lon", "lat"), crs = 4326), sf::st_crs(lines))
on <- match(sites$linear_feature_id, subset$linear_feature_id)
line_at <- sf::st_geometry(lines)[on]
sites$up_m <- as.numeric(sf::st_line_project(line_at, sf::st_geometry(at)))
sites$up_m <- round(pmin(pmax(sites$up_m, off_end * subset$length[on]), (1 - off_end) * subset$length[on]), 3)
walked <- tkg_distance(subset, sites)

recipe <- list(code = code, frame = fr$key, tree = tree_md5, lines = lines_md5,
               placement = tkg_md5_text(sprintf("%s %.0f %.3f", sites$station_number, sites$linear_feature_id, sites$up_m)),
               ssnbler = ssnbler, ssn2 = as.character(utils::packageVersion("SSN2")))
key <- tkg_network_key(recipe)
dir <- file.path(root, "temp_kriging", paste0("network_", key))
say("network:", key)

# ---- SSNbler ------------------------------------------------------------------------------------------
build <- function(dir) {
  fail <- function(...) stop("SSNbler: ", ..., call. = FALSE)
  lsn <- file.path(dir, "lsn")
  dir.create(lsn, recursive = TRUE)
  edges <- lines
  edges$upstream_area_ha <- subset$upstream_area_ha
  edges$afv_tree <- subset$afv
  sf::st_geometry(edges) <- sf::st_reverse(sf::st_geometry(edges))   # SSNbler wants the direction of flow
  obs <- sites[c("station_number", "linear_feature_id")]
  obs <- sf::st_sf(obs, geometry = sf::st_line_interpolate(line_at, sites$up_m))
  n <- nrow(edges)
  # a line's end is matched to every other's: past 46,340 lines only the parallel path can
  edges <- SSNbler::lines_to_lsn(edges, lsn_path = lsn, check_topology = TRUE, snap_tolerance = snap_m,
                                 topo_tolerance = 1, overwrite = TRUE, use_parallel = TRUE, no_cores = 4,
                                 verbose = FALSE)
  say("lines_to_lsn done")
  if (file.exists(file.path(lsn, "node_errors.gpkg"))) fail("node errors, see ", file.path(lsn, "node_errors.gpkg"))
  nodes <- sf::st_read(file.path(lsn, "nodes.gpkg"), quiet = TRUE)
  outlets <- subset$linear_feature_id[is.na(subset$downstream_id)]
  low <- sf::st_line_interpolate(sf::st_geometry(lines)[match(outlets, subset$linear_feature_id)], 0)
  near <- sf::st_distance(low, nodes[nodes$nodecat == "Outlet", ])
  if (sum(nodes$nodecat == "Outlet") != length(outlets) || max(apply(near, 1, min)) > 0.01) {
    fail(sum(nodes$nodecat == "Outlet"), " outlets, not the subset's ", length(outlets))
  }
  rel <- utils::read.csv(file.path(lsn, "relationships.csv"))
  rel <- data.frame(from = edges$linear_feature_id[match(rel$fromedge, edges$rid)],
                    to = edges$linear_feature_id[match(rel$toedge, edges$rid)])
  rel <- rel[order(rel$from), ]
  want <- subset[!is.na(subset$downstream_id), ]
  if (!identical(as.numeric(rel$from), want$linear_feature_id) || !identical(as.numeric(rel$to), want$downstream_id)) {
    fail("edge relationships are not the tree's, one per edge less the outlets")
  }
  obs <- SSNbler::sites_to_lsn(obs, edges, snap_tolerance = 1, save_local = TRUE, lsn_path = lsn, file_name = "obs",
                               overwrite = TRUE, verbose = FALSE)
  landed <- edges$linear_feature_id[match(obs$rid, edges$rid)]
  if (nrow(obs) != nrow(sites) || !identical(landed, obs$linear_feature_id)) fail("a station is off its own segment")
  edges <- SSNbler::updist_edges(edges, lsn_path = lsn, calc_length = TRUE, save_local = TRUE, overwrite = TRUE,
                                 verbose = FALSE)
  obs <- SSNbler::updist_sites(list(obs = obs), edges, length_col = "Length", lsn_path = lsn, save_local = TRUE,
                               overwrite = TRUE)$obs
  edges <- SSNbler::afv_edges(edges, lsn_path = lsn, infl_col = "upstream_area_ha", segpi_col = "areaPI",
                              afv_col = "afvArea", save_local = TRUE, overwrite = TRUE)
  afv_off <- max(abs(edges$afvArea / edges$afv_tree - 1))
  if (!isTRUE(afv_off <= afv_tol)) fail("an additive function value is not the whole tree's: ", afv_off)
  obs <- SSNbler::afv_sites(list(obs = obs), edges, afv_col = "afvArea", lsn_path = lsn, save_local = TRUE,
                            overwrite = TRUE)$obs
  say("distances and additive function values done")
  path <- file.path(dir, "stations.ssn")
  ssn <- SSNbler::ssn_assemble(edges = edges, lsn_path = lsn, obs_sites = obs, ssn_path = path, import = TRUE,
                               check = FALSE, afv_col = "afvArea", overwrite = TRUE, verbose = FALSE)
  if (!isTRUE(SSNbler::ssn_check(ssn, check_obs = TRUE, verbose = FALSE))) fail("ssn_check found a problem")
  say("ssn_assemble done:", nrow(ssn$edges), "of", n, "edges")
  SSN2::ssn_create_distmat(ssn, overwrite = TRUE)
  w <- tkg_ssn_one_way(ssn, sites$station_number)
  fc <- !is.na(w$one) & (w$one == 0 | t(w$one) == 0)
  diag(fc) <- FALSE
  net <- list(key = key, recipe = recipe,
              stations = data.frame(station_number = sites$station_number, linear_feature_id = sites$linear_feature_id,
                                    up_m = sites$up_m, outlet = subset$outlet[on],
                                    network = w$network,
                                    afv = ssn$obs$afvArea[match(sites$station_number, ssn$obs$station_number)]),
              total = w$one + t(w$one), connected = fc, files = tkg_ssn_files(path),
              checks = list(afv = afv_off, afv_range = range(edges$afvArea)))
  saveRDS(net, file.path(dir, "network.rds"))
}
# What a network holds against the tree, whether it was built now or read from the cache: every
# station's additive function value, the stream distances, and flow connection. Returns the largest
# relative difference in distance.
check <- function(net) {
  fail <- function(...) stop("the network is not the tree's: ", ..., call. = FALSE)
  if (!identical(net$recipe, recipe) || !identical(net$stations$station_number, sites$station_number)) fail("its recipe")
  if (!isTRUE(max(abs(net$stations$afv / subset$afv[on] - 1)) <= afv_tol)) fail("an additive function value")
  if (!identical(net$stations$outlet, subset$outlet[on]) || !identical(is.na(net$total), is.na(walked$total))) fail("its networks")
  off <- max(abs(net$total / walked$total - 1)[upper.tri(net$total) & !is.na(net$total)])
  if (!isTRUE(off <= dist_tol)) fail("a stream distance: ", off)
  if (length(tkg_pairs_differ(net$connected, fr$related))) fail("flow connection is not the frame's related stations")
  off
}
same_code <- function() {
  if (!identical(tkg_md5_files(tkg_network_files), code)) stop("the code changed while this ran: run it again", call. = FALSE)
}

if (!file.exists(file.path(dir, "network.rds"))) {
  part <- paste0(dir, ".part")
  unlink(part, recursive = TRUE)
  build(part)
  check(readRDS(file.path(part, "network.rds")))
  same_code()
  if (!file.rename(part, dir)) stop("could not move the built network to ", dir, call. = FALSE)
  say("built")
}
net <- readRDS(file.path(dir, "network.rds"))
dist_off <- check(net)
stopifnot(identical(tkg_ssn_files(file.path(dir, "stations.ssn")), net$files))
same_code()

# ---- the report ---------------------------------------------------------------------------------------
st <- net$stations
per <- table(st$outlet)
alone <- per[as.character(st$outlet)] == 1
upper <- upper.tri(net$total)
nearest <- apply(replace(net$total, cbind(seq_along(alone), seq_along(alone)), NA)[!alone, ], 1, min, na.rm = TRUE)
q <- stats::quantile(nearest / 1000, c(0, 0.25, 0.5, 0.75, 1), names = FALSE)
sizes <- table(as.integer(per))
gap_lines <- if (nrow(gaps)) {
  sprintf("  %.0f into %.0f (%s), %s", gaps$linear_feature_id, gaps$downstream_id, gaps$downstream_method,
          ifelse(gaps$on_path, "on a path", "into a path"))
}
out <- c(
  "The whole-station temperature baseline's stations on the stream network, one SSN object (#223, #239)",
  paste("network:", key),
  paste("content:", tkg_content(net)),
  paste("frame:", fr$key),
  sprintf("tree: fwapg.mainflow_tree_area, %d segments on or joining the stations' paths; md5 of the tree as read %s",
          nrow(subset), tree_md5),
  sprintf("lines md5 %s; placement md5 %s; network code %s", lines_md5, recipe$placement, code),
  sprintf("SSNbler %s (%s), SSN2 %s", d$Version, ssnbler, recipe$ssn2),
  "",
  "## The network",
  sprintf("lines %d: %d on a station's path, %d joining", nrow(subset), sum(subset$role == "path"),
          sum(subset$role == "joining")),
  sprintf("line ends moved onto the node they flow into, off it by %g mm or less: %d (largest %.3f mm)", 1000 * snap_m,
          length(snapped), 1000 * max(0, gap[snapped])),
  sprintf("steps across a gap between two lines: %d on a station's path, where the network ends; %d into a path, left out",
          sum(gaps$on_path), sum(!gaps$on_path)), gap_lines,
  sprintf("outlets %d; stations %d, no two on one segment; alone on their network %d, with another on it %d",
          length(per), nrow(st), sum(alone), sum(!alone)),
  sprintf("  networks by stations: %s", paste(sprintf("%d with %s", as.integer(sizes), names(sizes)), collapse = ", ")),
  sprintf("  stations moved to the river's own segment: %s", paste(sprintf("%s on %.0f", names(own), own), collapse = ", ")),
  "",
  "## Checks (each stops the build)",
  "SSNbler's topology check: no node error; its outlets and edge relationships are the tree's",
  sprintf("additive function values %.3g to %.3g; largest relative difference from the whole tree's %.1g",
          net$checks$afv_range[1], net$checks$afv_range[2], net$checks$afv),
  sprintf("stream distances: largest relative difference between SSN2's and the walk by hand %.1g", dist_off),
  "flow connection on the tree and on the object: the frame's related stations, pair for pair",
  paste("the subset rule on the fwapg fork's Nechako pilot:", pilot),
  "",
  "## Pairs of stations",
  sprintf("flow-connected %d; one network, not connected %d; different networks %d", sum(net$connected & upper),
          sum(!is.na(net$total) & !net$connected & upper), sum(is.na(net$total) & upper)),
  sprintf("nearest other station along the stream, the %d stations that have one, km:", length(nearest)),
  sprintf("  min %.3f, quartiles %.3f / %.3f / %.3f, max %.3f", q[1], q[2], q[3], q[4], q[5])
)
writeLines(out, tkg_network_report)
say("report written")
