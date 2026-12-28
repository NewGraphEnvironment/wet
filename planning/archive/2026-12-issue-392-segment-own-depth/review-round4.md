## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, tables skipped; also "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it". The other 20 of its 39 H3s: heading or index line only.
- `code-check-r.md` (17 of 139 read, their evidence blocks skipped; the other 122, heading or index line only): "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Numeric routines that err at their edge, and `round()`", "`paste()` with a zero-length argument returns length ONE, not zero", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A range total taken as the difference of two large running totals loses the small ranges", "`on.exit()` at a script's top level never fires", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Never name a durable artifact by a hash the library reserves the right to change", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file", "duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it".
- `code-check-spatial.md` (3 of 103 read; the other 100, heading or index line only): "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone".
- `code-check-shell.md`: no section (the diff holds no shell); headings only.
- index, diff and changed files read from file. The diff was read from git at 89b0ea81, and `segment_depth.R`, its library, the rule, the report and the library's tests in full from the tree.

## Findings

Neither touches the script, the report, the verdict or a published number.

- **[severity: fragile]** CLAUDE.md:34, the `scripts/segment_depth.R` bullet ("before any difference unless the fit at the polygons gives the published monthly rows and, where the shape is there, ADMS's published days"): half of round 3's sixth fix. The check has two conditions, the shape on the machine and a run that holds ADMS (`scripts/segment_depth.R`:350 to 352). The script's header now gives both (lines 21 to 23); this copy gives the first only. With the shape present, `WET_SD_GROUPS=ATNA` makes no days check, and the run goes on. The full run and the trial the bullet names (ADMS, ATNA) both make it. "Where the shape is there and the run holds ADMS, its published days" mends it. **This bullet was changed in earlier rounds, this sentence in the last.**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** Issue #392's body, open question 2, option (b), outside the tree: "`runoff_mm` and flow change on 53,800 segments, by over 10 % on about 1 in 40; more than 5 % of a year's water moves to another month on 749; `coverage` falls under 0.95 on 8 and rises to it on 83; 4 lose their value". It is the sentence round 3's second finding was about, in the copy the owner decides from. It names 53,800 and gives 749, which is over the 52,800 counted; over the 53,800 it is **785** (recomputed). The other figures are right over the 53,800 (1,365 of the 53,796 with both depths are past 10 %, 1 in 39). Write 785, or "749 of the 52,800 counted", as `research/discharge_publish.md` now does. The recommendation does not turn on it.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "Documentation Staleness"

## Round 3's six fixes

| round 3's finding | fix in the tree | verdict |
|---|---|---|
| 1. 14 segments with one depth of zero among the 763 | `k_wet` takes `&`; its comment, the report's "leave out" line, both counts and the research bullet follow | right and complete |
| 2. one sentence over two sets | research bullet 5 names both sets | right in the tree; a sibling left in #392's body (second finding) |
| 3. NEWS described the case as any segment partway up a river | the entry opens on the 53,833 segments (1.2 %) | right and complete |
| 4. "most of the ground" | heading in the script and the report | right and complete; no copy left |
| 5. `key()`'s comment claimed every package function called | "the package's files that read and sum the polygons" | right: the three files hold the functions that do so |
| 6. the days stop given without its condition | header, and the `day` plant refused where it could not stop the run | right in the script; CLAUDE.md has one condition of the two (first finding) |

## Recomputed from the caches

With my own code, on the newest of each cache. The case, the stand-in segments and the shared segments were those round 3 read from the database; I made no database query. The caches fit them: 73,977 rows for 73,977 segments, and the walked area is the tree's on every segment of the case (largest difference 6e-15).

| figure | stated | recomputed |
|---|---|---|
| segments counted with a published depth | 52,800 | 52,800 |
| left out, a depth of zero | 781 | 781 (727 at both, 36 own only, 18 published only) |
| year's water that changes month, over 5 % | 749 | 749 |
| its quartiles | 0.0, 0.0, 0.1 | 0.008, 0.030, 0.125 |
| month's water that changes day, over 5 % | 45 | 45 |
| its quartiles | 0.0, 0.0, 0.0 | 0.004, 0.013, 0.050 (the last prints as 0.0; it was 0.1 before the 54 segments left) |
| polygon at a calibration gauge | 73; 0.0, 0.4, 0.6 against 0.0, 0.0, 0.1 | 73; 0.01, 0.41, 0.62 against 0.01, 0.03, 0.12 |
| with a published depth | 53,800 | 53,800 |
| coverage falling under 0.95, rising to it | 8, 83 | 8, 83 |
| left with no value; gaining one | 4; 0 | 4; 0 |
| largest zone share under one half, of those counted | (round 3) 289 | 289 |

## The published-days path

The refusal's condition, `want` and `day_line` were run as they stand in the file, over the case's own groups, for each state. In the two states that make the days, line 366 then replaces `day_line` with the "made again" line.

| state | `want` | days made again | `day_line` | `WET_SD_PLANT=day` |
|---|---|---|---|---|
| full run, shape there | 68 | yes | "made again", as the report has it | runs, and must stop at the days |
| trial with ADMS, shape there | 68 | yes | "made again" | runs; the log of the run made after the fix stops there (24,820 rows, 0.5) |
| trial without ADMS, shape there | 0 | no | the trial does not hold ADMS | refused at the start |
| full run, no shape | 68 | no | no daily shape on this machine | refused at the start |
| trial with ADMS, no shape | 68 | no | no daily shape on this machine | refused at the start |
| trial without ADMS, no shape | 0 | no | the trial does not hold ADMS (true; the shape is missing too, and the report's shape line says so) | refused at the start |

`day_group` is set at line 53, before its first use at line 126, and nowhere else. No state reports days that were not made.

## Enumeration

**Size: 40 members**: 18 changed in the script and the report, 7 changed in prose, 15 copies elsewhere of a fact they state. Wrong: 2.

| # | member | checked against | verdict |
|---|---|---|---|
| 1 | header, lines 20 to 23: both stops, with the days' two conditions | lines 230, 332, 344, 350 to 352 | right |
| 2 | `day_group` and its comment, line 53 | every use: 126, 350, 351, 353, 363, 366 | right |
| 3 | the `day` refusal's condition, line 126 | the table above | right |
| 4 | its message, "needs the daily shape and ADMS" | the same | right |
| 5 | comment on `key()`, lines 245 to 246: what a cache is made from | the three files' functions; `sd_code()` | right |
| 6 | the same: an edit to a table's code remakes no sum | the entries reach no table function; the test holds it | right |
| 7 | comment, line 421: water by both depths | D1; the 54 segments | right |
| 8 | `k_wet`, line 422 | recomputed | right |
| 9 | what follows `k_wet`: the month and day shifts, the gauge rows, the count left out | lines 423, 428, 563 to 573, all on `k_wet` | right |
| 10 | the months table stays on `k_all` | line 424; "On the 52,800" above it | right |
| 11 | heading by zone, script and report | `max.col()` | right |
| 12 | report: 781, own or published, no water changes month or day there | recomputed | right |
| 13 | report: 749 and its quartiles | recomputed | right |
| 14 | report: 45 and its quartiles | recomputed | right |
| 15 | report: 73 "of these", quartiles there and on the rest | recomputed | right |
| 16 | report: nothing else moved | compared with the report before the two fixes: only the lines above and the zone heading | right |
| 17 | report: made by the committed code | rule, tree and inputs named; written after 4109c01f, committed in 89b0ea81, tree clean | right |
| 18 | the rule file | byte-identical to 17b12842 | right |
| 19 | CLAUDE.md: the days stop, "where the shape is there" | line 350 | **wrong**: one condition of two |
| 20 | NEWS: the case, 53,833 main-flow segments, 1.2 % | `segment_lut_area.txt`: 1.2 % of 4,510,368 | right |
| 21 | NEWS: the published depth is the one over the basin the polygon drains; the flow assumes it holds | `segment_flow_lib.R`; the report | right |
| 22 | NEWS: 2.2 % of the 19,980 counted, the balance the default | the report; now reads within the case | right |
| 23 | research: 749 of the 52,800 counted | recomputed | right |
| 24 | research: 8, 83 and 4 over all 53,800, those kept apart included | recomputed | right |
| 25 | research: `pick` would not move | the pick is made before the scaling | right |
| 26 | header, line 18: "not measured" without the shape | line 567 | right |
| 27 | header, lines 31 to 35: each plant must stop the run | the logs of all five; `day` now refused where it could not | right |
| 28 | header, lines 25 to 28: the caches' keys | `key()`; see the note below | right |
| 29 | comment, line 348: one group's published days | `day_group` | right |
| 30 | the two "not made again" messages | the table above | right |
| 31 | the "made again" line and the stop's message | 24,820 = 365 x 68 | right |
| 32 | report, line 20: ADMS's days | the same | right |
| 33 | CLAUDE.md: the plants fire each stop | the logs | right |
| 34 | CLAUDE.md: the caches' keys | as 28 | right |
| 35 | research: the lead and bullets 1 to 4 | the report; none rests on `k_wet` | right |
| 36 | research: the last paragraph, 3.8 % against 1.6 %, 15,687 | the report; `segment_lut_area.txt` | right |
| 37 | #388's body | the report's counts; no shift count in it | right |
| 38 | #392's body, option (b) | recomputed: 785 over the set it names | **wrong** |
| 39 | `progress.md`: 817 to 763, 52 to 45, then 14 segments and 749 | the earlier report; recomputed | right, as history |
| 40 | other copies of 763, 727 and the old zone wording outside the review files | searched in the tree, and the two numbers in the bodies of #387, #388, #389 and #392 | none left |

Note on 28 and 34, not a finding: both say the caches are keyed on "the code behind each". `wet_sql_in()`, which only quotes the parts' addresses for the published rows, is still in no key, as round 3 found. Those rows are held to the fit on every run, so no number can rest on it.

## Once more over the whole diff

- The rule file, the walk, the sums, the readers, the fit and the table functions were read in full against their comments. Nothing new.
- The three test files that reach this code pass: 51, 48 and 22 expectations, none failed, in error or skipped. The whole suite was not run.
- Private text in the added lines, outside `planning/`: searched for home paths, addresses, tunnels, machine names and credentials. Nothing beyond the connection defaults the other scripts carry. In `planning/`: searched for home paths, addresses, tunnels and machine names. Nothing found.
- Not checked: the report's byte identity on another rerun, since the script was not to be run.
