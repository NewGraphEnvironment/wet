# The days beside a gap in the water-temperature archive, described (#222).
#
#   Rscript scripts/temp_edge_screen.R
#
# Rule-free: it counts and describes, and decides nothing. For every station
# wet_temp_fill() fits, every run of at least 3 missing days inside its record
# is a gap. The last observed day before it and the first after it are its
# edges. Each edge is tested by its one-day change in departure from open-loop
# air2stream: into the day before a gap (t-1 to t), out of the day after it (t
# to t+1), so both days are observed. A change is set against the station's own
# spread, the scaled MAD of its one-day changes that touch no edge, and against
# the same for its WSC sub-drainage peers observed on both days. The statistics
# come from wet:::wet_fill_edges(), which wet_temp_fill()'s screen uses.
#
# Inputs: scripts/temp_fill_validate.R's caches (fill_inputs(), taken from that
# script by parse()): the archive as read on its fill_read_date by
# wet_temp_daily(), and cd's air at the stations.
# Output: data/checks/temp_edge_screen.txt, byte-identical on a rerun.

pkgload::load_all(".", quiet = TRUE)
options(width = 160)
source("scripts/temp_baseline_lib.R")
v <- new.env()
tb_take("scripts/temp_fill_validate.R", c("fill_read_date", "fill_files", "fill_read", "fill_load", "fill_inputs"), v)
inputs <- v$fill_inputs("data/temp_fill")
water <- inputs$water
air <- inputs$air
pool <- stats::setNames(substr(unique(water$station_number), 1, 3), unique(water$station_number))
prep <- wet_fill_prepare(water, air, pool, NULL, NULL, 365, 0.1^2)
ed <- wet_fill_edges(prep)
e <- ed$edges
o <- ed$other

fmt <- function(d) utils::capture.output(print(d, row.names = FALSE, digits = 3))
cuts <- c(2, 3, 4, 6)
share_over <- function(z) vapply(cuts, function(k) mean(z > k), numeric(1))
dist <- rbind(
  data.frame(days = "not beside a gap", n = nrow(o), t(share_over(o$z))),
  data.frame(days = "before a gap", n = sum(e$side == "before"), t(share_over(e$z[e$side == "before"]))),
  data.frame(days = "after a gap", n = sum(e$side == "after"), t(share_over(e$z[e$side == "after"])))
)
names(dist)[3:6] <- paste0("z>", cuts)

# gaps per station, counted on the record whatever an edge's test needs
n_gaps <- vapply(prep$fit_st, function(s) {
  d <- prep$dep[[s]]
  w <- which(!is.na(d))
  if (length(w) < 2) return(0L)
  r <- rle(!is.na(d[w[1]:w[length(w)]]))
  sum(!r$values & r$lengths >= wet_fill_gap)
}, integer(1))

lines <- c(sprintf("Days beside a gap in the water-temperature archive (#222), archive read %s", v$fill_read_date),
           sprintf("wet %s, cd %s; inputs %s (md5 %s), %s (md5 %s)", utils::packageVersion("wet"),
                   utils::packageVersion("cd"), basename(inputs$files[1]),
                   unname(tools::md5sum(inputs$files[1])), basename(inputs$files[2]),
                   unname(tools::md5sum(inputs$files[2]))),
           sprintf("stations in the archive with air %d; fitted (>= 365 observed days with air) %d",
                   length(prep$stations), length(prep$fit_st)),
           sprintf("gaps of >= %d missing days inside a fitted station's record: %d at %d stations",
                   wet_fill_gap, sum(n_gaps), sum(n_gaps > 0)),
           sprintf("edges with a testable change: %d (%d before a gap, %d after)", nrow(e),
                   sum(e$side == "before"), sum(e$side == "after")), "",
           "z: a one-day change in departure from open-loop air2stream, in the station's own spread",
           "(scaled MAD of its changes that touch no edge). Share of changes beyond each z:", fmt(dist), "")

# the peers on an edge's two days
e$own <- cut(e$z, c(0, 2, 4, 6, Inf), right = FALSE, labels = c("z<2", "2-4", "4-6", "z>=6"))
pr <- do.call(rbind, lapply(split(e, e$own, drop = TRUE), function(d) {
  data.frame(own = as.character(d$own[1]), n = nrow(d), no_peer = sum(d$n_peers == 0),
             peer_median = stats::median(d$peer_z, na.rm = TRUE),
             peers_steady_lt1 = sum(d$n_peers > 0 & d$peer_z < 1, na.rm = TRUE),
             peers_moved_ge1 = sum(d$n_peers > 0 & d$peer_z >= 1, na.rm = TRUE))
}))
lines <- c(lines, "Edges by their own z, and how far the pool's peers moved on the same two days",
           "(peer_median: median over edges of the peers' median z):", fmt(pr), "")

# by pool and by station, edges with z >= 4
big <- e[e$z >= 4, ]
bp <- do.call(rbind, lapply(split(e, substr(e$station_number, 1, 3)), function(d) {
  data.frame(pool = substr(d$station_number[1], 1, 3), stations = length(unique(d$station_number)),
             edges = nrow(d), z_ge4 = sum(d$z >= 4),
             z_ge4_peers_lt1 = sum(d$z >= 4 & d$n_peers > 0 & d$peer_z < 1, na.rm = TRUE),
             z_ge4_no_peer = sum(d$z >= 4 & d$n_peers == 0))
}))
lines <- c(lines, "By WSC sub-drainage:", fmt(bp), "")
bs <- if (nrow(big)) {
  t1 <- as.data.frame(table(station_number = big$station_number), stringsAsFactors = FALSE)
  t1$edges <- as.integer(table(e$station_number)[t1$station_number])
  t1[order(-t1$Freq, t1$station_number), ]
} else {
  data.frame()
}
names(bs)[names(bs) == "Freq"] <- "z_ge4"
lines <- c(lines, sprintf("Stations with an edge at z >= 4: %d of %d with a testable edge; the 15 with most:",
                          nrow(bs), length(unique(e$station_number))),
           fmt(utils::head(bs, 15)), "")

# 08EE012, Simpson Creek at the mouth: the edge #222 was found at
x <- e[e$station_number == "08EE012" & e$date >= as.Date("2020-08-20") & e$date <= as.Date("2020-09-30"),
       c("station_number", "date", "side", "end", "change", "spread", "z", "n_peers", "peer_z")]
w <- water[water$station_number == "08EE012" & water$date >= as.Date("2020-08-21") &
             water$date <= as.Date("2020-08-25"), c("date", "t_mean_c", "t_min_c", "t_max_c", "n_hours")]
lines <- c(lines, "08EE012 (Simpson Creek at the mouth), the gap of 25 August - 22 September 2020:",
           fmt(x), "", "its days as read:", fmt(w), "")
fs::dir_create("data/checks")
writeLines(lines, "data/checks/temp_edge_screen.txt")
cat(lines, sep = "\n")
