# The stream network under the kriging of air2stream's parameters (#223, #239): the stations'
# paths down the main-flow tree, the additive function values, stream distances walked by hand,
# and the network's key and reader. Used by scripts/temp_kriging_network.R, which builds the
# network, and by scripts/temp_kriging_lib.R, which reads it. It only defines, needs no package
# loaded and sources nothing. Tested by tests/testthat/test-temp_kriging_network_lib.R.
#
# The network's key is over this file and the build script, so an edit to either means building the
# network again and running again everything that names its key.

# The data root: the main checkout's data/ when this runs from a worktree.
tkg_root <- function() Sys.getenv("WET_DATA_ROOT", "data")

# ---- the tree ---------------------------------------------------------------------------------------
# `tree` holds a row per main-flow segment: linear_feature_id, downstream_id (the segment it flows
# into, NA at an outlet), downstream_method and upstream_area_ha. A step whose method is not `node`
# crosses a gap between two lines, where SSNbler sees no connection, so the network ends there.

# For each row, the row it flows into, NA at an outlet and at a gap.
tkg_down <- function(tree) {
  if (anyDuplicated(tree$linear_feature_id)) stop("the tree holds a segment twice", call. = FALSE)
  at_node <- !is.na(tree$downstream_method) & tree$downstream_method == "node"
  down <- match(ifelse(at_node, tree$downstream_id, NA), tree$linear_feature_id)
  if (any(at_node & is.na(down))) stop("the tree names a downstream segment it does not hold", call. = FALSE)
  down
}

# The segments an SSN object needs for stations on the segments `at`: every station's path down to
# its outlet (role `path`) and the segments that flow into a path edge and are not one (`joining`),
# without which an additive function value would not be the whole tree's. Each with the segment
# below it in the subset (NA at an outlet) and its `outlet`, ordered by id. With `cut`, the network
# ends at that segment, and a station that does not drain through it is left out.
tkg_subset <- function(tree, at, cut = NULL) {
  down <- tkg_down(tree)
  i <- match(at, tree$linear_feature_id)
  if (anyNA(i)) stop("not in the tree: ", paste(at[is.na(i)], collapse = ", "), call. = FALSE)
  if (!is.null(cut)) {
    k <- match(cut, tree$linear_feature_id)
    if (length(k) != 1L || is.na(k)) stop("the segment to cut at is not in the tree", call. = FALSE)
    down[k] <- NA
  }
  on_path <- logical(nrow(tree))
  now <- unique(i)
  while (length(now)) {
    on_path[now] <- TRUE
    now <- unique(down[now])
    now <- now[!is.na(now)]
    now <- now[!on_path[now]]
  }
  keep <- which(on_path | (!is.na(down) & on_path[ifelse(is.na(down), 1L, down)]))
  keep <- keep[order(tree$linear_feature_id[keep])]
  below <- match(down[keep], keep)
  outlet <- keep[tkg_outlet(below)]
  s <- data.frame(linear_feature_id = tree$linear_feature_id[keep],
                  role = ifelse(on_path[keep], "path", "joining"),
                  downstream_id = tree$linear_feature_id[down[keep]],
                  outlet = tree$linear_feature_id[outlet],
                  upstream_area_ha = tree$upstream_area_ha[keep])
  if (!is.null(cut)) s <- s[s$outlet == cut, ]
  rownames(s) <- NULL
  s
}

# The row each row's path ends at, from the row below each (NA at an outlet), by doubling the step.
tkg_outlet <- function(below) {
  to <- ifelse(is.na(below), seq_along(below), below)
  repeat {
    further <- to[to]
    if (identical(further, to)) return(to)
    to <- further
  }
}

# The steps out of or into the subset's path that cross a gap between two lines.
tkg_gaps <- function(tree, subset) {
  path <- subset$linear_feature_id[subset$role == "path"]
  gap <- !is.na(tree$downstream_id) & !(tree$downstream_method %in% "node")
  own <- tree$linear_feature_id %in% path
  g <- tree[gap & (own | tree$downstream_id %in% path), c("linear_feature_id", "downstream_id", "downstream_method")]
  g$on_path <- g$linear_feature_id %in% path
  g <- g[order(g$linear_feature_id), ]
  rownames(g) <- NULL
  g
}

# The additive function value of each row of `subset`: the segment's share of the area flowing into
# the segment below it, counted over the whole tree, multiplied down to 1 at its outlet.
tkg_afv <- function(tree, subset) {
  down <- tkg_down(tree)
  into <- rowsum(tree$upstream_area_ha[!is.na(down)], down[!is.na(down)])
  total <- into[match(match(subset$downstream_id, tree$linear_feature_id), as.integer(rownames(into))), 1]
  at_outlet <- is.na(subset$downstream_id)
  share <- ifelse(at_outlet, 1, subset$upstream_area_ha / total)
  if (!all(is.finite(share)) || any(share <= 0)) {
    stop("no area flows through: ", paste(utils::head(subset$linear_feature_id[!is.finite(share) | share <= 0], 5),
                                          collapse = ", "), call. = FALSE)
  }
  below <- match(subset$downstream_id, subset$linear_feature_id)
  if (any(is.na(below) & !at_outlet)) stop("the subset lacks a segment its path needs", call. = FALSE)
  afv <- ifelse(at_outlet, 1, NA_real_)
  repeat {
    todo <- which(is.na(afv))
    if (!length(todo)) break
    ready <- todo[!is.na(afv[below[todo]])]
    if (!length(ready)) stop("the subset's paths do not end at an outlet", call. = FALSE)
    afv[ready] <- share[ready] * afv[below[ready]]
  }
  afv
}

# ---- stations on the network ------------------------------------------------------------------------
# `sites`: station_number and linear_feature_id. Each station's path, as rows of `subset`, its own
# segment first and its outlet last.
tkg_paths <- function(subset, sites) {
  below <- match(subset$downstream_id, subset$linear_feature_id)
  start <- match(sites$linear_feature_id, subset$linear_feature_id)
  if (anyNA(start)) stop("a station's segment is not in the subset", call. = FALSE)
  if (anyDuplicated(sites$station_number)) stop("a station is listed twice", call. = FALSE)
  stats::setNames(lapply(start, function(i) {
    p <- integer(nrow(subset))
    n <- 0L
    while (!is.na(i)) {
      n <- n + 1L
      p[n] <- i
      i <- below[i]
    }
    p[seq_len(n)]
  }), sites$station_number)
}

# connected[i, j]: one of the two stations is upstream of the other, or both are on one segment.
tkg_connected <- function(subset, sites, paths = tkg_paths(subset, sites)) {
  first <- vapply(paths, `[`, integer(1), 1L)
  # through[i, j]: station i's path runs through station j's segment
  through <- t(vapply(paths, function(p) first %in% p, logical(length(paths))))
  out <- through | t(through)
  diag(out) <- FALSE
  dimnames(out) <- list(names(paths), names(paths))
  out
}

# Stream distances between stations, walked by hand. `subset` also carries each segment's `length`
# in metres, and `sites` its `up_m`, the station's distance up its segment from the lower end.
# Returns `total`, metres along the stream between each pair (down from one to where the two paths
# meet and up to the other; NA between two networks), and `connected`.
tkg_distance <- function(subset, sites) {
  paths <- tkg_paths(subset, sites)
  n <- length(paths)
  len <- subset$length
  if (any(sites$up_m < 0 | sites$up_m > len[vapply(paths, `[`, integer(1), 1L)])) {
    stop("a station is off its segment", call. = FALSE)
  }
  # metres from the outlet to the top of each segment on a path
  top <- lapply(paths, function(p) rev(cumsum(rev(len[p]))))
  up <- vapply(seq_len(n), function(i) top[[i]][1] - len[paths[[i]][1]] + sites$up_m[i], numeric(1))
  total <- matrix(NA_real_, n, n, dimnames = list(names(paths), names(paths)))
  diag(total) <- 0
  for (i in seq_len(n - 1L)) {
    for (j in (i + 1L):n) {
      k <- match(paths[[j]], paths[[i]], nomatch = 0L)
      k <- k[k > 0L]
      if (!length(k)) next
      # the first shared segment going down: where one station sits on it they are flow-connected,
      # else the two paths meet at its top
      meet <- min(top[[i]][k[1]], up[i], up[j])
      total[i, j] <- total[j, i] <- up[i] + up[j] - 2 * meet
    }
  }
  list(total = total, connected = tkg_connected(subset, sites, paths))
}

# The pairs on which two connection matrices differ, as "A-B".
tkg_pairs_differ <- function(a, b) {
  if (!identical(dimnames(a), dimnames(b))) stop("the two matrices are not in one order", call. = FALSE)
  w <- which(a != b & upper.tri(a), arr.ind = TRUE)
  paste(rownames(a)[w[, 1]], colnames(a)[w[, 2]], sep = "-", recycle0 = TRUE)
}

# The river's own segment of each gauge that sits off its watershed's own line, from the table "The
# river's own segment" of the tracked own-line report. Exactly the three it was measured for.
tkg_own_line_gauges <- c("08KH006", "08MH141", "08NM050")
tkg_own_line <- function(f = file.path("data", "checks", "temp_baseline_own_line.txt")) {
  x <- readLines(f)
  h <- grep("^## The river's own segment", x)
  if (length(h) != 1L) stop(f, " has no table of the river's own segments", call. = FALSE)
  x <- x[-seq_len(h + 1L)]   # the heading and the column names
  x <- strsplit(trimws(x[seq_len(which(c(x, "") == "")[1] - 1L)]), " +")
  id <- vapply(x, `[`, character(1), 1L)
  seg <- vapply(x, `[`, character(1), 2L)
  if (!identical(sort(id, method = "radix"), tkg_own_line_gauges)) {
    stop(f, " names other gauges: ", paste(id, collapse = ", "), call. = FALSE)
  }
  if (!all(grepl("^[0-9]+$", seg))) stop(f, " holds a segment that is not an id", call. = FALSE)
  stats::setNames(as.numeric(seg), id)[tkg_own_line_gauges]
}

# ---- the key and the reader ---------------------------------------------------------------------------
tkg_network_files <- c("scripts/temp_kriging_network_lib.R", "scripts/temp_kriging_network.R")
tkg_network_report <- file.path("data", "checks", "temp_kriging_network.txt")

tkg_md5_text <- function(x) {
  f <- tempfile()
  on.exit(unlink(f))
  con <- file(f, open = "wb")
  writeLines(enc2utf8(as.character(x)), con, sep = "\n", useBytes = TRUE)
  close(con)
  unname(tools::md5sum(f))
}
tkg_md5_files <- function(f) {
  if (!all(file.exists(f))) stop("missing: ", paste(f[!file.exists(f)], collapse = ", "), call. = FALSE)
  tkg_md5_text(paste(basename(f), unname(tools::md5sum(f))))
}

# What the network is made from, one value each: the two files above, the frame, the tree and the
# lines as read, the stations' placement and the SSNbler and SSN2 builds. The key is 10 hex over them.
tkg_recipe_names <- c("code", "frame", "tree", "lines", "placement", "ssnbler", "ssn2")
tkg_network_key <- function(recipe) {
  if (!identical(names(recipe), tkg_recipe_names) || !all(lengths(recipe) == 1L)) {
    stop("the recipe holds ", paste(tkg_recipe_names, collapse = ", "), ", one value each", call. = FALSE)
  }
  substr(tkg_md5_text(paste(names(recipe), unlist(recipe))), 1, 10)
}

# One md5 over what the network holds for its readers: the station table and the two matrices, a
# whole number exactly and any other at 12 significant digits.
tkg_content <- function(net) {
  txt <- function(v) {
    if (!is.numeric(v)) return(as.character(v))
    formatC(v, digits = 12, format = "g")
  }
  s <- net$stations
  tkg_md5_text(c(paste(names(s), collapse = "|"), do.call(paste, c(lapply(s, txt), sep = "|")),
                 txt(net$total), txt(net$connected)))
}

# From an SSN object on disk, as a fit reads it: `one`, per station (`ids`, in that order) the metres it
# is above where its path meets each other station's, NA between networks; and each station's
# `network`. SSN2 names a matrix's rows by the `pid` in the object's own station layer, so this holds
# only when that layer and the matrices are one build's.
tkg_ssn_one_way <- function(ssn, ids) {
  o <- match(ids, ssn$obs$station_number)
  if (anyNA(o) || nrow(ssn$obs) != length(ids)) stop("the SSN object does not hold the network's stations", call. = FALSE)
  ng <- SSN2::ssn_get_netgeom(ssn$obs[o, ], c("pid", "NetworkID"), reformat = TRUE)
  one <- matrix(NA_real_, length(ids), length(ids), dimnames = list(ids, ids))
  for (m in SSN2::ssn_get_stream_distmat(ssn)) {
    i <- match(as.numeric(rownames(m)), as.numeric(ng$pid))
    j <- match(as.numeric(colnames(m)), as.numeric(ng$pid))
    if (anyNA(c(i, j))) stop("a distance matrix holds a station not in the SSN object", call. = FALSE)
    one[i, j] <- m
  }
  list(one = one, network = as.integer(as.character(ng$NetworkID)))
}

# The md5 of each distance matrix SSN2 wrote, which a fit reads from disk.
tkg_ssn_files <- function(ssn) {
  d <- file.path(ssn, "distance", "obs")
  f <- sort(list.files(d), method = "radix")
  stats::setNames(unname(tools::md5sum(file.path(d, f))), f)
}

# The network the tracked report names, or a stop: its key made again from what it was built from,
# the two files as they stand, its content and its distance matrices.
tkg_network_read <- function(root = tkg_root(), report = tkg_network_report, code_files = tkg_network_files) {
  if (!file.exists(report)) stop(report, " is missing: run scripts/temp_kriging_network.R", call. = FALSE)
  named <- function(tag) {
    x <- readLines(report)
    x <- sub(paste0("^", tag, ": "), "", grep(paste0("^", tag, ": "), x, value = TRUE))
    if (length(x) != 1L) stop(report, " names no ", tag, call. = FALSE)
    x
  }
  key <- named("network")
  dir <- file.path(root, "temp_kriging", paste0("network_", key))
  f <- file.path(dir, "network.rds")
  if (!file.exists(f)) stop("the network the report names is not here: ", f, call. = FALSE)
  net <- readRDS(f)
  if (!identical(net$key, key) || !identical(tkg_network_key(net$recipe), key) ||
        !identical(tkg_content(net), named("content"))) {
    stop(f, " no longer holds the network the report names", call. = FALSE)
  }
  if (!identical(tkg_md5_files(code_files), net$recipe$code)) {
    stop("the network's code changed since it was built: run scripts/temp_kriging_network.R again", call. = FALSE)
  }
  net$ssn <- file.path(dir, "stations.ssn")
  if (!length(net$files) || !identical(tkg_ssn_files(net$ssn), net$files)) {
    stop("the distance matrices in ", net$ssn, " are not the ones the network was built with", call. = FALSE)
  }
  net
}
