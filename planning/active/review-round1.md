## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: no section read, 138 headings not read; the diff holds no R code and no index line names a shape it uses.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"; 76 headings not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone"; the openings of "A name is not a key: `GNIS_NAME` matches features all over BC" and "FWA `upstream_route_measure` misses the next segment's start"; 98 headings not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), "Documentation Staleness", the opening of "A link to a repo-hosted artifact must be *tracked*, not merely present"; 23 headings not read.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1628 (batch 63's Touches; the same line in #378) — The Touches line leaves out files batch 63's own text says it may edit. The section says that, if this tree is uploaded when built, "the help pages of both say so": that is the flow readers' help too, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, their two `man/` pages and `research/discharge_publish.md`. None is listed. The edit is needed on that route: `?wet_segment_monthly` (R/wet_segment_monthly.R:28-33) sends the reader to `?wet_segment_traits`, "The recipe", for this very case, and that section changes here. Two consequences are unsaid:
  - `R/wet_segment_monthly.R` is in `trait_code_files` (scripts/segment_traits_lib.R:209), so a help edit made after the BUILD makes PUBLISH refuse with "rerun the build" (scripts/segment_traits.R:87-91). It has to land before the BUILD.
  - Both readers' files are in PR #337's `tf_inputs_code`, so if that PR has merged, batch 63 already stales the cache move 45 reads. The backlog says this of batch 64 only.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1623 and 1636 (batch 63's text and gate; the same in #378) — The option offered to the owner, build this tree now and upload it "just before the flow tables", has a cost the text does not state. PUBLISH compares the build's commit with HEAD over `trait_code_files` and refuses on any change (scripts/segment_traits.R:87-91). Batch 64 edits `R/wet_segment_monthly.R`, which is on that list, so once move 50's edits are in HEAD the held tree cannot be uploaded without another province build. The same follows from any merge in between that touches a listed file. A session that takes this option from the text meets the refusal at the upload. The text should say the held tree is uploaded from a checkout whose listed files are unchanged since the build, before move 50's edits, or is built again.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1635-1637 and batch 64's gate (the same in #378 and #379) — The `v1` or `v2` question is put to the owner without a decision already on record that changes what `v2` costs. `research/discharge_publish.md:48`, the line under the version rule the gate cites, says that when a discharge `v2` is cut for another reason, `pick` is renamed `is_default`, which moves the S3 prefix, the crate schema, the Postgres table and fresh's query. "One answer for both trees" therefore makes a `v2` answer a column rename on the flow tables and a change for a downstream reader. The gate describes `v2` only as keeping the old numbers readable. The Touches lines of both batches also cover the `v1` route alone, with no "only if `v2`" list, though they have such lists for a new column, move 44 and PR #337: the dataset IDs also sit in `R/wet_catalog.R`, `R/wet_db_load.R` and `scripts/discharge_publish_lib.R`, among others.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:281, the 2026-12-24 Verified paragraph ("so each names the lookup and the main-flow tree it read"; the same in the parked patch) — False of the two batch sections and of both filed umbrellas. Batches 63 and 64 say only that the build and its receipt name the main-flow tree by an md5. Neither says to name the lookup, and that md5 does not cover it: `q_tree` in scripts/segment_lut_area.R hashes the tree's sources, areas and polygons, not `fwa_streams_watersheds_lut`. The catchment receipt already carries the lookup's row count in its `fwapg` input; the discharge receipt's inputs (inst/receipt/discharge_fwa_v1.yaml) name nothing of the lookup. The paragraph gives the reason it matters: a rebuilt lookup changes the counts both batches must reproduce. A session building move 50 from its section would not record which lookup it read, so a count that differs could not be traced to it. Add the lookup to both sections and both umbrella bodies, or correct the sentence.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and held

- Every count in the pass that comes from `data/checks/segment_lut_area.txt` matches it, the five frame gauges, the 11 calibration gauges and the two regulation stations among them.
- Every path in the two sections exists. The bodies of #378 and #379 equal the sections' prose, Touches and gates.
- Both live manifests carry the digests the report read; the live discharge tree lists 24 `watershed_monthly` parts.
- `chk_shared`, the 1e-12 tolerance, the crate release-tag check, the area source in the counting script, the exclusion list and its test, and the lookup joins in the four build and publish scripts are as described.
- The article's three Bulkley segments are not in the case (read from fwapg: each polygon carries the segment's own code), and the two article data scripts read only routed parts at the calibration gauges.
- The rebuild costs match the refit's record (13 min, 142 min, 39 GB).
- Moves 44 and 45 wait on PR #337, which is open, conflicting and last updated 2026-12-15. Move 25's branch edits the coverage script and names neither issue.
- The helper, on a copy, lists both moves as open, prints no UNKNOWN lane, and names only #377 as unplaced.
- Files #374 names that batch 64's Touches omits (`data-raw/segment_vignette_map.R`, `scripts/station_regulation.R`, `scripts/pcic_coverage.R`, `scripts/discharge_network_join.R`, `data/checks/temp_baseline_own_line.txt`) are reruns or records in the issue, not edits, so they are not reported.
- Private text: the changed files were searched for home paths, host labels, ports and sizes; nothing to report.
- Not checked: move 25's listing count, the seven-file research check, and the state of the issues the singles wait on.
