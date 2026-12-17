# Helpers for scripts/scenario_basis.R (#169). The generic reader (listings, the request log,
# the rule-registration guards and the lock) is scripts/channel_scale_lib.R, sourced here, which
# took them over from this file in #240; what stays is scenario-basis's own. The channel-scale
# pilot (scripts/channel_scale_pilot.R) keeps its own copies, because its tracked report names
# its script's commit.
source("scripts/channel_scale_lib.R")

# PCIC's domain of a sub-basin outlet, from its subid's prefix (the pilot's)
domain_of <- function(subid) {
  p <- subid %/% 1e6
  ifelse(p >= 200, "Peace", ifelse(p <= 4, "Fraser", ifelse(p <= 6, "Columbia", "Coast")))
}

# The channel-scale pilot report's sites table: site id and its "wet acc" column, as printed.
pilot_wet_acc <- function(lines) {
  h <- grep("^site +HYDAT +PCIC raw +routed pub +balance pub +wet acc", lines)
  stopifnot(length(h) == 1L)
  rows <- lines[(h + 1L):(h + 6L)]
  f <- strsplit(trimws(rows), " +")
  stats::setNames(vapply(f, `[`, "", 6L), vapply(f, `[`, "", 1L))
}

# Parity: each site's annual flow, printed at two decimals, must equal the pilot's.
parity_lines <- function(q, lines) {
  want <- pilot_wet_acc(lines)
  if (!all(names(q) %in% names(want))) stop("a parity site is not in the pilot's sites table", call. = FALSE)
  got <- sprintf("%.2f", q)
  bad <- got != want[names(q)]
  if (any(bad)) {
    stop("PNWNAmet's accumulated annual flow is not the pilot's at ",
         paste0(names(q)[bad], " (", got[bad], " against ", want[names(q)][bad], ")", collapse = ", "),
         call. = FALSE)
  }
  sprintf("  %-10s %10s m3/s  pilot's wet acc %10s  equal", names(q), got, want[names(q)])
}

# The pilot report's count of scored gauges with an outlet in a domain (its Domains table).
pilot_with_outlet <- function(lines, domain) {
  h <- grep("^## Domains", lines)
  stopifnot(length(h) == 1L)
  row <- grep(paste0("^", domain, " "), lines[(h + 1L):(h + 6L)], value = TRUE)
  stopifnot(length(row) == 1L)
  as.integer(strsplit(trimws(row), " +")[[1]][3])
}

# Outlet ids and days of a pilot bulk NetCDF (its nc_read(), ids only)
nc_ids <- function(f) {
  nc <- ncdf4::nc_open(f)
  on.exit(ncdf4::nc_close(nc))
  as.integer(trimws(ncdf4::ncvar_get(nc, "basin_name")))
}
