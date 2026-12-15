# Code-check round 5: #267 amendment 1 to scripts/runoff_products_rule.R

## Checklist read

- code-check-python.md: read in full. Nothing in it applies, because the diff has no Python.
- code-check.md: the prose of the fourteen H3s under `## Mechanisms`, without the table rows. I read three in full: "A guard that fails toward pass", "Zero-length, empty, and unset are three different things" and "Serialization loses meaning silently". No stand-alone, Security or Spreadsheet section applies.
- code-check-r.md, read by heading (4):
  - "`match()` treats NA as a matchable VALUE…"
  - "`identical(-0, 0)` is TRUE in R…"
  - "`sort()` and `order()` collate by `LC_COLLATE`…"
  - "`as.POSIXct` on a Date pins UTC midnight…"

  About 167 headings were not read.
- code-check-spatial.md, read by heading (2):
  - "`terra::project()` given only a CRS lets GDAL and PROJ choose…"
  - "A GeoPackage is a SQLite database…"

  About 122 headings were not read.
- code-check-shell.md: no heading applies (no shell in the diff).

Probes ran read-only in the repo. No file was edited except this one, and no worktree was needed.
- The staged test file passes: 18 blocks, 0 failed, 0 errors, 0 skipped, run with `NOT_CRAN=true`.
- The a5e867c blob is a byte prefix of the working file (checked with `cmp`).
- I sourced the file with `sys.source()` into `new.env(parent = baseenv())`. Under `codetools::findGlobals()`, every free name of every function resolves there. The amended functions run there too.

## Findings

- **[severity: fragile, conditional]** `scripts/runoff_products_rule.R`, `rp_geo_missing()` (the finite-fill branch), and the prose "a value equal to a finite fill value … is missing" and "every day of 1981-2010 at a checked reach is … not missing by its own fill_value".
  - When the declared fill_value is 0, a real zero flow counts as missing. 0 is zarr-python v2's default fill for a numeric array created without one.
  - Measured: `rp_geo_daily_mean()` on a series with one 0 day in 1981-2010 and `fill = rp_geo_fill(0)` stops with "a reach lacks a day in 1981-2010".
  - The plumbing check reads the smallest matched reach (`rp_geo_plumbing_p` 0). A headwater reach routed by RAPID can hold an exactly zero daily mean in a frozen winter.
  - The fill_value of either store is not yet known. `findings.md` records shapes, chunks, dtype and attributes, not `.zarray`'s fill_value.
  - If this fires, the run stops on a valid store. The only way forward is then an amendment written after discharge values were read, which is the post-data choice registration exists to prevent.
  - Fix: decide it now. For example: "a fill_value of 0 is read as no fill, and 0 is a flow". Or: "the run stops before any Q chunk is read if a store's fill_value is a finite value a flow can take (≥ 0)".
  - **Rule:** code-check.md "Serialization loses meaning silently" (a writer's default for no value is a valid-looking value).

- **[severity: low, mechanism]** The same comparison, `q == fill`, is in double. Q is float32, and `rp_geo_fill()` returns the JSON number as a double.
  - Suppose the fill is written as a decimal that is not exactly a float32 (for example -9999.9). A raw decode of the stored sentinel gives -9999.900390625, which is not equal to the fill. The sentinel then enters the mean as a flow: `rp_depth_mm()` and `rp_error()` accept a negative value, so it is scored.
  - A reader that masks the band's nodata in the band's own type returns NA instead, and the run stops.
  - So the decoder, still unpicked (terra's GDAL Zarr driver is planned, not probed), decides whether the run stops or a sentinel is scored. That is round 3's mechanism, inside round 4's fill fix. It is conditional on such a fill.
  - Fix: register "a finite fill_value that is not exactly a float32 stops the run". In code, that is `fill == readBin(writeBin(fill, raw(), size = 4), "double", size = 4)`. Or register that the comparison is made after rounding the fill to float32.
  - **Rule:** code-check.md "A guard that fails toward pass" (what the guard reads: the value as one reader gives it, not the stored one).

## Enumeration check

Disputed rows:
- **Rows 2 and 22 (fill_value): closed for the parse.** `rp_geo_fill()` closes it: spec strings, null and numbers, any other string refused, and NaN and Inf handled.
  - They are open on the comparison's precision against float32 data (finding 2), and on the zero fill (finding 1, which is registered and deterministic, not a later choice).
- **Row 10 (unit polygons): the margin's wording is closed.** It is one phrase in prose and comment, 0 inside.
  - The join from a unit polygon to its file is a missed place (28, below).

Missed places:
- **28. The unit polygon → `vpu=<n>` key, and a unit read whose streams file is absent.**
  - The prose reads "the processing units of hydrography-global/vpu-boundaries.gpkg …" and then "the lines of hydrography/vpu=<n>/streams_<n>.gpkg in those units". Which field (and, if the file has several, which layer) gives `<n>` is not registered. The file has not been opened (the "as seen" paragraph).
  - Nor is it registered what happens when a unit within the margin has no `streams_<n>.gpkg`. `findings.md` lists 125 units under `hydrography/`, and the boundary file's count is unknown.
  - A script that skips a missing file drops its lines, and the gauges near it become "no candidate". A script that stops, stops. Either way the choice is made after the listing has been seen, and it changes which gauges match.
  - Fix: register the key field ("the run stops unless the layer has exactly one field naming the unit, and every value names a directory under hydrography/"). Also register "a unit read without its streams file stops the run".
- Noted, not material: the daily stamp → Date step (`rp_geo_daily_mean()` takes Dates). A script that converts the UTC stamps in local time shifts each calendar year by one day. The 30-year mean of year means then moves by about (q(2011-01-01) − q(1981-01-01)) / (30 × 365) of the flow, far below `rp_geo_plumbing` (0.5 %). The prose's "stamps are read in UTC" already names the reading.

Rows 1, 3–9, 11–21 and 23–27 hold.
- Row 26: under the registered `sys.source()` into a base-parented environment, every free name of all thirteen functions resolves to base or to the file's own bindings.
- Row 27: standard, gregorian and proleptic_gregorian decode identically after 1940.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Findings 1 and 2 are inside round 4's fix (the fill value).

- A fill of 0 would turn a real zero flow missing; a fill not exact in float32 would escape a double-precision comparison: fixed together. Before any `Q` chunk is read the run stops unless each store's fill value is null, NaN, or a finite negative number float32 holds exactly; `rp_geo_fill()` refuses any other (0, positive, infinite, -9999.9 each tested). Fill values are metadata, so the check runs before any discharge byte.
- Place 28, the unit → `streams_<n>.gpkg` key and a missing file: fixed, the unit number is the one field named VPUCode or vpu; more than one layer, neither or both fields, a repeated number, or a unit in the margin without its streams file stops the run.
- Local-time Dates in the daily mean: noted by the reviewer as not material, and the prose already reads stamps in UTC.

## Enumeration after round 5's fixes

The 27 places of round 4's enumeration plus place 28 (the unit key). Round 5 confirmed rows 1, 3–9, 11–21 and 23–27. Rows 2 and 22 (fill value) now close on parse, comparison precision and zero; row 10 (unit polygons) and row 28 (unit key, missing file) close by registration. 28 places, none open.
