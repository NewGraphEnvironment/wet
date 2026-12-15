# Code-check round 3 (#292)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under "## Mechanisms" (14; table rows skipped), and "An assertion that matches an interpolated value cannot see the claim around it". The other H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" were not read (21), as none names a tool or shape this diff uses.
- code-check-r.md: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "A database driver's value is not a base R type — and it fails twice"; "`on.exit()` at a script's top level never fires"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names"; "A range total taken as the difference of two large running totals loses the small ranges". 6 read, the rest not.
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start"; "FWA main flow is not edge type 1000 alone"; "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place". 4 read, the rest not.
- code-check-shell.md: none (the diff has no shell).

## Mechanism

The sentences that went wrong in rounds 1 and 2 were written from the author's model of fresh, link and the FWA, or of what the check is meant to show, and not from the cited code line or report field read beside the sentence. Each round's fix replaced one unchecked compression with another that also read as right. Places it reaches, each checked against its source:

| place | source checked | verdict |
|---|---|---|
| header line (Verified 2026-12-07 ... #292; Issues + #279, #292; Produced by) | report; `gh issue view` 279, 292 | holds |
| italic Verified line (2026-10-24 build, b4bbc50; live 2026-11-15, a0318b7) | report's table comment; `discharge_publish_20260717.txt` line 54; research line 7 | holds |
| "fresh's `frs_break_apply()` (`R/frs_break.R`, since fresh 0.3.1)" | fresh NEWS 0.3.0, commit 299a7afe "Release v0.3.0" | **wrong release** (finding 1) |
| "carries from it every column but the segment-id column it is given, the two measures and the geometry" | fresh v0.52.0 `R/frs_break.R` 680-689 | **quantifier too wide** (finding 3) |
| "link's pipeline calls it with `segment_id = "id_segment"` (`R/lnk_pipeline_break.R`) for its full and minimal networks" | link v0.78.1 and main, line 130-133; no other `frs_break_apply` call in link's R/ | holds |
| "so each piece lies inside one FWA line and keeps that line's `linear_feature_id`" | fresh step 2 (parent shortened in place) and step 3 (carry); link makes the measures generated (`lnk_pipeline_prepare.R:875`) | holds |
| "Under fresh's default ... each piece gets a new id instead, and the join does not hold" | fresh v0.52.0 `R/frs_break.R` 650-701; fresh NEWS (main) line 154 | **wrong** (finding 2) |
| "link 0.78.1, cut token `cut-min`, fresh 0.52.0; 4,987,761 segments in 241 watershed groups" | report run log row, "all groups (241)" total | holds |
| "Every segment's key is an FWA line, on the segment's own blue line" | PASS = key_null + key_not_fwa + other_blue_line = 0 | holds |
| "starts no lower than that line's downstream measure and ends no higher than the line's top, within 1 mm"; definition of top | `below_start`, `above_end`, `greatest(urm, coalesce(lead(drm), urm))` + 0.001 | holds |
| "3,124,152 such seams, 136,746 more than 1 mm apart, in either direction, and one more than 10 mm ... 35.65 m above the line's upstream measure" | seam query: count, `abs()` > 0.001, > 0.01 = 1, max above 35.6501, max below 0.0093 (so the one is the above one; both directions occur above 1 mm) | holds |
| "`cut-min` was retired at link 0.93.0 for `cut-min-2`" | link NEWS line 153, under 0.93.0 | holds |
| Coverage: 4,907,441 / 374,598; 1400, 1450, 1350, 1100, 1000 counts; "most of them are construction lines"; 4,979,466 + 8,295 | report edge-type table (construction types sum 320,138 of 374,598) | holds |
| Zeros: 7,042 of 3,154,131; 22,453 of 1,378,712; 31,027; build named | report | holds |
| "`nullif(q_m3s, 0)` in `R/lnk_discharge.R`" | link v0.78.1 and main line 236 | holds |
| Fill: link 0.58.0, `discharge_fill: true`, edge 1250; 0.70.0 `q-wet-fill`; `.lnk_discharge_fill_applied()`; link#598 | link NEWS 0.58.0 and 0.70.0; `R/lnk_discharge.R` 288; link#598 title, public | holds |
| "moves the month-0 `pick` at 10,656 segments" | `wb_refit_changes_20260717.txt` line 21 (old run is the live build's) | holds |
| script header lines 3-8 (carry, default) | as above | **finding 2** repeats here |
| script header Part 1, Part 2, "every query is ordered on a unique key" | the queries: every multi-row query ends on a unique key; single-row aggregates are integer sums or max | holds |
| CLAUDE.md Scripts line | script | holds |
| PASS lines: part 1 (count and distinct), part 2 (sum of five exception columns) | what the prose and CLAUDE.md say each shows | each covers its claim |

## Findings

- **[severity: bug]** research/discharge_publish.md:166 — "fresh's `frs_break_apply()` (`R/frs_break.R`, since fresh 0.3.1)". fresh's NEWS lists the `frs_break()` family ("`find`, `validate`, `apply`, wrapper", #38) under **fresh 0.3.0**, and the release commit for 0.3.0 (299a7afe, "Release v0.3.0", untagged) already holds `frs_break_apply(segment_id = "linear_feature_id")` and its `cols_carry <- setdiff(cols_writable, cols_split_all)` (line 494). 0.3.1 is only the first *tag* holding it. R1's correction (0.8.0 → 0.3.1) went from the tag list, not the NEWS or the release commit. Write "since fresh 0.3.0".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a historical claim about another system is settled by its own account: NEWS, then `git log`)

- **[severity: bug]** research/discharge_publish.md:166 and scripts/discharge_network_join.R:6-7 — "Under fresh's default, `segment_id = "linear_feature_id"`, each piece gets a new id instead, and the join does not hold" (script: "the pieces get new ids"). fresh's step 2 (`R/frs_break.R` v0.52.0, lines 650-674) shortens the original row in place and updates only `geom`, so that row (the downstream piece) keeps its segment-id value; only the pieces inserted in step 3 take `max(<segment_id>) + row_number()` (lines 695-701). Under the default, the bottom piece of every broken line, and every unbroken line, keeps its `linear_feature_id` and joins; only the inserted upper pieces get ids no FWA line holds. fresh's own NEWS (main, line 154) says the same: unbroken segments take their `linear_feature_id`, only sub-segments get new ids. R1's fix swapped "every piece keeps the key" for the opposite universal. Say that the pieces above each break get new ids, so the join misses them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: a sentence that gained a quantifier is unsupported until its source is checked)

- **[severity: fragile]** research/discharge_publish.md:166 — "carries from it every column but the segment-id column it is given, the two measures and the geometry". fresh carries only *writable* columns (`.frs_table_columns(conn, table, exclude_generated = TRUE)`, v0.52.0 line 680), so generated columns are not carried either; they are recomputed from the new geometry. link makes the gradient, measures and length generated (`fresh::frs_col_generate()` at `R/lnk_pipeline_prepare.R:875`, v0.78.1), so on link's networks "every column but" those three is wider than the code. It does not change the join (`linear_feature_id` is not generated), but the quantifier does not hold as written: "every column it can write but ...".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
