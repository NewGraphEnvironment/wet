## Checklist read

- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped; long sections read to their first 25 to 45 lines, long lines cut); of "Rules that stand alone", 2 read ("Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op"). The other 21 H3 by title.
- `code-check-r.md`: 12 sections read, the opening of each (Tests that silently do not run; testthat counts an uncaught error; A database driver's value; arrow in R; `match()` treats NA; Postgres row order; An `information_schema` lookup; Rscript reads a script as it runs; `sort()` and `order()`; Never name a durable artifact by a hash; `identical()` on two reader results; A library call that dispatches on a global option). The rest by index line.
- `code-check-spatial.md`: 19 sections read, the opening of each (geometry column, `st_as_binary()`, canonicalize geometry, the two GeoPackage ones, partial `st_read()`, the five Freshwater Atlas ones, `pdist`, and seven less related). The rest by index line.
- `code-check-shell.md`, `code-check-python.md`: not read; no shell or Python in this part.
- Index (first part, titles and first sentences), the round 1 fix diff and the changed files read from file. The two network files, their test and `scripts/temp_kriging_lib.R` were read in full from the tree. Also read: the installed source of SSN2 and SSNbler for the functions these files call, and `tb_frame_read()` / `tb_frame_key()`.

## The token: what it is computed from, against what the guarded code reads

The tokens are the report's `network:` (10 hex over `recipe`: code, frame, tree, lines, placement, ssnbler, ssn2) and `content:` (md5 of `net$stations`, `net$total`, `net$connected`).

| read by the guarded code | covered by | covered? |
|---|---|---|
| the two network files | `recipe$code`, checked against disk | yes |
| tree, lines, SSNbler and SSN2 builds | `recipe` | yes |
| frame, own-line report, PROJ's step on the stations' points | `recipe$frame` (longitude and latitude to 6 significant digits only) and `recipe$placement` (1 mm) | yes, through the placement |
| `net$stations`, `net$total`, `net$connected` | `content`; on a cached rerun also held to the tree by `check()` | yes. `check()` does not look at `up_m`, `linear_feature_id` or `network`; no later script reads the first two |
| `distance/obs/*.RData`, their values | `net$files`, and now `net$total` in `tkg_ssn()` | yes |
| `sites.gpkg`: station to `pid` | `tkg_ssn()`'s totals against `net$total` | yes, new in round 1 |
| **`sites.gpkg`: station to `NetworkID`** (names the matrix file SSN2 opens, and orders the stations across networks) | nothing | **no**: the finding below |
| `sites.gpkg` additive function value; `edges.gpkg`; `binaryID.db`; `netID*.dat` | nothing | no, but the tail-down fit takes no value from them |

## Findings

- **[severity: fragile]** scripts/temp_kriging_lib.R:37-40 — `tkg_ssn()`'s new check closes half of round 1's first finding. It matches stations to the matrices by `pid` alone, takes `$one`, and drops the `network` that `tkg_ssn_one_way()` returns beside it. SSN2 pairs them by `NetworkID` as well: `get_dist_object()` orders the stations by `NetworkID`, then `pid`, and `get_distjunc_matlist()` stacks the matrix files in `NetworkID` order. So a station layer whose network numbers differ from the build's passes the check, and the fit then gives stations other stations' distances with no error.
  - **Why it matters:** the comment above the function says it refuses "a layer from another build". By SSNbler's code that is the case it misses: `ssn_assemble()` sets `pid` to 1, 2, 3, ... in the order the stations come in, which is the frame's, so every build on this frame gives the same `pid`. The network number follows the outlets' order in the lines, so it is what a build on another subset would change.
  - **Probe:** on a scratch copy of SSN2's bundled example (45 sites, networks of 13 and 32) I exchanged the two network numbers in the observation layer's `netgeom` and left every `pid` and every matrix as it was. `tkg_ssn_files()` was identical and `tkg_ssn()` accepted the object. The same tail-down fit moved: intercept 48.90 to 68.17, range 55,428 to 2,602 m, log-likelihood -61.4 to -74.4.
  - **Reach:** it needs a `sites.gpkg` from another build beside this build's matrices, so it cannot happen in a run that builds and reads its own directory.
  - **Fix, with no frozen file touched and no rebuild:** in `tkg_ssn()`, keep the whole result (`w <- tkg_ssn_one_way(ssn, ids)`) and also stop unless `identical(w$network, net$stations$network)`. The stored column is under `content`. The new test's `net` then needs a `network` column in its `stations`.
  - **Touches an earlier fix:** yes, `tkg_ssn()`'s check against `net$total` and `tkg_ssn_one_way()`, both from round 1. `tkg_ssn_one_way()` itself is right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No finding in the two frozen files.

## Round 1's fixes, one by one

- SSN2's version in the recipe: closes it. The report prints the recipe's value, so a cached rerun under another SSN2 gets another key.
- `check()` on built and cached networks: closes it. `walked`, `fr$related` and `subset$afv` are made fresh in every run and none comes from the `.rds`; the comparison of `is.na()` also holds the matrices' names. Each condition is an `isTRUE()` or an `identical()`, so an `NA` stops the run.
- `same_code()` before the rename: closes it; the later call is still there for the report.
- The report's line on gaps: closes it; the two kinds are counted apart and add up to the listed lines.
- `tkg_ssn()` against `net$total`: closes the swapped-`pid` case, not the network-number case (above). The exact `identical()` is safe: both sides come from the same serialized matrices.

## Checked, with no finding

- Walked by hand: the subset, cut and roles; the outlets by doubling; the additive function values; the paths, confluences and separate networks in `tkg_distance()`; the line-end snap (it moves only a first vertex and reads only a last one, so the order of the loop does not matter); the `up_m` direction against the reversed edges.
- In SSN2's source, a station alone on its network gets a 1 x 1 matrix of 0, so the diagonal of `net$total` is 0 there as in the walk, and `check()`'s `is.na()` comparison does not trip on the 24 lone stations.
- `tkg_ssn_one_way()`'s `one[i, j]` is how far station j, not i, is above the meeting point (SSN2 fills by column). Its comment can be read the other way. Every present use adds the transpose or tests both sides, so nothing is wrong; a later use of one row alone should know it.
- Tests run: the network lib's file (8 tests, 52 expectations) and the new `tkg_ssn()` test (2 expectations), no failure, error or skip.
- The build now running started after the round 1 commit, so it reads the reviewed code. When last read it had printed its key and was in SSNbler; I have not seen it finish. The pilot comparison had passed by then, since a difference there stops the run before the key.
- Private text in the four files of this part: searched by pattern for host labels, tunnels, home paths, local env files and private repository names; none found.
