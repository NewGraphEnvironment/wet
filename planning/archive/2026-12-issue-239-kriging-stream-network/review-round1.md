## Checklist read

- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped; a few very long lines read to about 700 to 900 characters); of "Rules that stand alone", 2 read ("Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op"), the others by index line.
- `code-check-r.md`: 9 sections read (Tests that silently do not run; A database driver's value is not a base R type; `sort()` and `order()` collate by `LC_COLLATE`; Never name a durable artifact by a hash the library reserves the right to change; `match()` treats NA as a matchable VALUE; Postgres row order is never fixed; An `information_schema` lookup; Rscript reads a script as it runs; A `pkg::` call in a test). The last three may be cut short at the end. The rest by index line.
- `code-check-spatial.md`: 10 sections printed (WKB list, canonicalize geometry, the two GeoPackage ones, geometry column, partial `st_read()`, the four Freshwater Atlas ones), of which I read the start only; the rest by index line.
- `code-check-shell.md`: by heading only (no shell in this part). `code-check-python.md`: not read, no Python in the diff.
- Index, diff and changed files read from file: the index by its headings (not every first sentence); the three files of this part in full from the tree, not from the diff file; also `scripts/temp_kriging_lib.R` in full, and the lines of the two scripts that use the network.

## The token: what it is computed from, against what the guarded code reads

The token is the report's `network:` key (10 hex over `recipe`: code, frame, tree, lines, placement, ssnbler) and its `content:` md5 (`tkg_content()`). `tkg_network_read()` accepts on those two and on `net$files`, the md5s of `distance/obs/*`.

| read by the guarded code | covered by | covered? |
|---|---|---|
| the two network files | `recipe$code`, checked against disk | yes |
| frame, tree columns, lines, station placement, SSNbler build | `recipe` | yes |
| own-line report (three segments) | `recipe$placement` | yes, through the placement |
| `net$stations`; values of `net$total` and `net$connected` | `content` | yes (non-whole numbers to 12 digits) |
| dimnames of `net$total` and `net$connected` | nothing | no (probe below); no reader in the diff relies on them, so not a finding |
| `net$files` itself | nothing in the report; it is read from the same `.rds` it vouches for | no: matrices and `.rds` replaced together pass |
| `net$checks` (printed in the report) | nothing | no; affects only what a cached rerun prints |
| `stations.ssn/distance/obs/*.RData` (SSN2 reads them at every fit) | `net$files` | yes, against the `.rds` |
| **`stations.ssn/sites.gpkg`** (`ssn_import()` reads it; its `netgeom` gives each station's `pid` and `NetworkID`, which pick its row in the matrices) | nothing | **no**: finding 1 |
| `stations.ssn/edges.gpkg`, `binaryID.db`, `netID*.dat` | nothing | no; `ssn_import()` needs edges and the binary table, but the tail-down fit takes no value from them |
| **SSN2's version** (it writes the matrices and the values `net$total` holds) | not in `recipe`; the report prints the version installed at report time | **no**: finding 2 |
| sf, GEOS and PROJ versions | through the placement (to 1 mm) and the lines | enough |

## Findings

- **[severity: fragile]** `scripts/temp_kriging_network_lib.R:235-240` and `264-267` — the reader's check on the `.ssn` covers the distance matrices but not `sites.gpkg`, which says whose row is whose. SSN2 orders the matrices by the `NetworkID` and `pid` in the observation layer's `netgeom` (`SSN2:::get_dist_object()`). If that file differs from the build's (a partial copy between machines, a re-import that rewrites it), the matrices still match, `tkg_ssn()` finds every station number, and the fit pairs stations with other stations' distances, with no error.
  - **Probe:** on a scratch copy of SSN2's bundled example I reversed the `netgeom` values among the 13 sites of network 1 in `sites.gpkg`. `tkg_ssn_files()` stayed identical, and the same tail-down fit moved: range 55,428 to 64,875, intercept 48.90 to 46.90.
  - **Fix:** no frozen file need change. In `tkg_ssn()` (`scripts/temp_kriging_lib.R`), rebuild the total distances from `ssn_get_stream_distmat()` by `pid`, as the build does at lines 206-216, and stop unless they are `net$total`, which `content` covers. Or, before this phase closes, put `pid` in `net$stations` and check it on load.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `scripts/temp_kriging_network.R:145-147` and `264` — SSN2 writes the distance matrices and the values stored in `net$total`, but its version is not in the recipe, and the report takes it from `packageVersion("SSN2")` when the report is written. After an SSN2 update, a rerun from the cache finds the same key, builds nothing, and writes a report naming an SSN2 that did not make the network. The report is then also not the same one, against the header's "gives the same report" and the plan's byte-identical rerun.
  - **Checked:** by reading, not run. The scores' own key does hold SSN2's version (`tkg_code_of()`), so this is false provenance on the network, not a stale score.
  - **Fix:** add SSN2's version to `tkg_recipe_names` and the recipe, or store it in `net` at build time and print the stored value.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `scripts/temp_kriging_network.R:239-241` and `259` — on the cached path the `.rds` is checked for its recipe, its station numbers and its own list of matrix md5s, but not for its content; line 259 then writes `tkg_content(net)` of whatever was read as the report's `content:`. A cached `network.rds` whose `total`, `connected` or `afv` had changed would be written into the tracked report as correct, and `tkg_network_read()` would accept it from then on. The independent values are already in hand on every run: `walked` (line 143), `fr$related` and `subset$afv`.
  - **Checked:** by reading, not run.
  - **Fix:** after line 239, hold `net$total` to `walked$total` at `dist_tol`, `net$connected` to `fr$related`, and `net$stations$afv` to `subset$afv[on]` at `afv_tol`.
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: fragile]** `scripts/temp_kriging_network.R:235-242` — the check that the code did not change during the run comes after `file.rename(part, dir)`. If either file is edited during the run, the script stops but leaves the network under the key taken at the start, against the header's "A failed check stops the run with nothing under the key." The exposed case is an edit before Rscript has read as far as `build()` (the first minute, while the tree is read): the network is then made by the edited function under the old code's key, and once the edit is undone the next run reads it as good.
  - **Checked:** by reading, not run; the window is narrow.
  - **Fix:** make the same comparison between `build(part)` and `file.rename()` as well.
  - **Rule:** code-check-r.md "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

- **[severity: fragile]** `scripts/temp_kriging_network.R:271` — the report line reads "steps across a gap between two lines, where the network ends: N", but `tkg_gaps()` also returns joining segments that only miss the path. By `findings.md` (Build) all six on this data are joining segments and every step on a station's path is `node`, so the tracked report will say the network ends at six gaps when it ends at none. The indented lines below it say the opposite ("a joining segment, left out"). It matters now because the file is frozen after this phase: correcting it later means a new key and a rebuild.
  - **Fix:** count the two kinds apart, `sum(gaps$on_path)` and `sum(!gaps$on_path)`.
  - **Rule:** none

## Checked, with no finding

- Read through for errors: the subset walk, cut and roles; the additive function values; the hand-walked distances (one path, one segment, meeting at a confluence, separate networks); the pair comparison; the own-line parser; the snap of a line's lower end; the direction of `up_m`; the total from SSN2's one-way matrices; the pilot comparison.
- Every string and number the content md5 formats: whole ids to 9 digits and `NA` print distinctly (small probe). Two networks differing only in `files` and in the dimnames of `total` give the same content md5 (small probe).
- The test file was run alone: 8 tests, 52 expectations, no failure, error or skip.
- The installed SSNbler carries the pinned commit in `RemoteSha`. A build with no such field stops the script.
- `ssn_assemble()` stops on more than two edges into one confluence. That is loud, and the running build will answer it; not probed.
- Private text in the three files: a pattern search for host labels, tunnels, home paths, local env files and private repositories found none.
- I did not run the build or query the database. Its log, when last read, stood at the network key, before SSNbler's first step.
