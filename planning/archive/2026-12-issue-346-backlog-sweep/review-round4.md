# Review round 4 (#346): enumeration over the pass's new text

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading; the diff edits no R code, so no heading's tool, shape or pattern applies; 0 read, all not read.
- `code-check-shell.md`: by heading; read "`gh` CLI" and "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" (the probes below use `gh api`); the rest not read.
- `code-check-spatial.md`: by heading; no heading applies (no spatial code); 0 read.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (tables and evidence blocks skipped), and "Documentation Staleness".
- Index, diff and changed files read from file.

## Enumeration

Built by construction: (1) every sentence the branch added or changed in `planning/backlog.md` (from the diff's `+` lines, grouped into sentences), every sentence of new text in the live #341 and #308 bodies (fetched 2026-12-17), and `findings.md`'s go-section notes; (2) every other place in `planning/backlog.md` or those bodies stating a fact the pass changed (waits on PR #337 / #325, batch order 51/52/56/53, what reads `lake`, which batches rekey the donor cache, moves 42 and 44's members and counts, #339/#344/#345's batch). 70 items. Measured against HEAD 84424b9d, #325's branch (18474e5d), GitHub, and the other repos' code.

### planning/backlog.md, the new `**Verified:**` paragraph (lines 180-198)
1. 56 open at the report, 53 at the go; #276, #294, #312 closed by move 37's PR: TRUE (53 open now; all three closed 2026-12-17T03:50:33-34Z, PR #340 merged 03:50:32Z).
2. Produced by a read of #339, #344, #345, filed since the last report: TRUE (created 12-15 20:56Z, 12-16 15:19Z, 12-16 16:28Z; the 12-15 paragraph says #339 came after its report).
3. #339 premise, `wet_provisional_daily()` returns every day as read: TRUE (`R/wet_station_daily.R:442-460`, filters only `Value IS NOT NULL`; `wet_eccc_daily()` drops no zero).
4. #344 premise: TRUE (`research/discharge_publish.md` line 3 lists #266 then #279; line 172 cites #274).
5. #345 premise, `wet_snap_lake()` ignores `accepted`, set by `wet_snap_pick()`: TRUE (`R/wet_station_snap.R:68-69, 77-118, 146`).
6. wet's analyses read `lake` only on accepted snaps: TRUE (`scripts/wb_stations.R:80`, `scripts/temp_baseline_traits.R:209-249` keep accepted rows only; the departure scripts filter `accepted %in% TRUE`).
7. "the snap-sweep diagnostic prints it for every station": FALSE, see finding 1.
8. #338 and #343 merged before the report, #340 after: TRUE (12-16 14:01Z, 14:36Z; 12-17 03:50Z; report 12-16 18:26Z).
9. PR #337 open; moves 24 and 38 claimed: TRUE (#240, #295 labelled `in-flight`, branches on origin).
10. On #325's branch `R/wet_station_daily.R` keys the inputs cache, so an edit stales the three reports; move 44 waits on PR #337: TRUE (`scripts/temp_flow_lib.R:181-204`, `tf_inputs_read()` refuses other code; `temp_flow.R:114-126` and `temp_flow_recover.R:52` read through it). "the cache move 45 reads": holds by #342's "whose forms and scores batch 54 reuses" (scores are keyed on the inputs id); not executable before move 45's plan.
11. Research check: same seven flagged, `runoff_prior_art.md` by age, #265's in batch 46: TRUE (`research_check.sh` prints 7 FLAG lines; batch 46's section says its PR closes #265).
12. Water temperature archive: one open issue on its discharge parameter, none on zeros or stamps: TRUE (water-temp-bc #39, filed 2026-11-28; the other three open issues are unrelated).
13. knowledge's low-flow work merged 2026-12-17 after the report, reads `lake`, NA where refused; batch 56's choice reaches it harmlessly: TRUE (knowledge PR #450 merged 03:42:40Z; `data-raw/window_low_flow.R:126-133`). Round 3's fix holds: no claim that it reads provisional days (its line 146 reads `sources = "hydat"`).

### Moves table
14. Row 42: batches 48, 57; 3 issues (#302, #249, #344); waits 33-41 as #308 says: TRUE; 7 cells.
15. Row 44: batches 51, 52, 53, 56; 7 issues (#335, #321, #317, #319, #339, #345, #316); `**waiting** on PR #337`; waits 34, 37, 38, 40, 41, 42 as #341 says: TRUE; 7 cells (`prwaits` prints 44 and 45 on PR #337).

### Batches table (all 102 rows 7 cells, as the header)
16. Row 52: members, count 3, gate, why-together (one read; follows PR #337; `R/` edits before the donor rerun): TRUE (`scripts/departure_donors.R:68-74` keys on every `R/*.R`).
17. Row 53 "after batches 52 and 56": TRUE.
18. Row 56: TRUE.
19. Row 57 "a research file on the catchment tree": FALSE as worded, see finding 2.

### Section 52
20. Heading: TRUE.
21. 08MG022, Harrison River below Morris Creek, no HYDAT discharge, 0 on 1,400 days: TRUE (HYDAT 20260717 read-only: name matches, `STN_DATA_RANGE` holds `H` only, no `DLY_FLOWS` rows; the day count is #339's).
22. The count of all-zero stations, drop/flag/document: matches #339's options.
23. #325's inputs script drops such a record: TRUE (`scripts/temp_flow_inputs.R:65-66` on #325's branch).
24. #339 filed by #325's work, which no move carries: consistent with #339's body and the #325 single.
25. The cache key and the three reports: TRUE (as 10; all three are on #325's branch).
26. Follows the merge; reruns the chain or keeps the reports: TRUE.
27. `CLAUDE.md`'s "Station flow after HYDAT" and `research/station_flow_departure.md` describe the provisional source: TRUE (CLAUDE.md line 100; research file line 14).
28. Touches, "each of the last seven": count TRUE (seven after the test file); but incomplete, see finding 3.
29. Gate: matches #341.

### Sections 53, 56, 57; singles; closed
30. 53: "batches 52 and 56, whose `R/` edits rekey the donor test's cache": TRUE.
31. 56: `lake` computed against the refused candidate's upstream area: TRUE (`R/wet_station_snap.R:113-114` divides by `picked$upstream_area_km2`).
32. 56: 08KD001 TRUE, 08EC014 FALSE; knowledge now sets NA: TRUE (#345; knowledge's `data/window_low_flow_gauges.csv` has 08EC014 `snap_accepted` FALSE, `lake` empty).
33. 56: analyses accepted-only; "the snap-sweep diagnostic prints it for every station"; tracked report lists only an accepted one; no wet output moves: first, third and fourth TRUE (`data/checks/station_snap_sweep_20260717.txt:203-205`); second FALSE, finding 1.
34. 56: lands before batch 53's donor rerun: TRUE.
35. 56 Touches: TRUE and complete (all three exist; no code list but the donor key names `R/wet_station_snap.R`; the baseline frame keeps accepted rows only).
36. 56 gate: matches #345.
37. 57: #344 premise: TRUE (as 4).
38. 57: between #266 and #279: TRUE (adjacent in line 3).
39. 57: found in the review of move 34's merge; move 42 writes up the catchment reader: consistent with #344 ("the merge of v0.13.0 into #291's branch") and batch 48.
40. 57 Touches: TRUE.
41. 57 gate none: TRUE.
42. #325 single, "Moves 44 and 45 wait on its merge": TRUE; round 3's fix holds.
43. #294 closed by PR #340, which carried batches 44 and 50: TRUE.
44. #276 by PR #340 (batch 44): TRUE.
45. #312 by PR #340 (batch 50): TRUE.

### #341 body, new text
46. If-we-do clauses for #339 and #345: consistent with the batches.
47. If-never clauses: consistent.
48. Order 51, 52, 56, 53; waits on PR #337 and moves 34, 37, 38, 40, 41, 42: matches the table and sections 53 and 56.
49. Batch 52 additions: TRUE (as 21-27).
50. Batch 52 Touches "the last seven": count TRUE; same gap as finding 3.
51. Batch 52 gate: matches.
52. Batch 52 table adds #339: TRUE.
53. Batch 56 Why here: same false clause, finding 1.
54. Batch 56 Touches, gate, table: TRUE.
55. Batch 53 "after batches 52 and 56": TRUE.

### #308 body, new text
56. If-we-do / never additions: TRUE.
57. Order (48, 57), waits 33, 34, 37-41: matches the table.
58. Batch 57 section and table: TRUE (as 37-41).

### Other copies of changed facts in planning/backlog.md
59. Moves row 45 waiting on PR #337: TRUE.
60. Section 54 "the move waits on PR #337's merge": TRUE.
61. Section 52's older sentence on `R/` edits before the donor rerun: TRUE.
62. Section 51 "the donor test reads the regulation table too": unchanged, consistent.
63. The 2026-12-15 `**Verified:**` paragraph's #339 clause ("left for the next pass"): dated, true at its date.
64. #339, #344, #345 each placed once (52, 57, 56); `unplaced` prints nothing; no new issue placed twice.

### findings.md, the go section
65. 53 vs 56, GO-CLOSED the three, no GO-NEW, no GO-MERGED: TRUE.
66. main's only backlog change since 33f396ea was move 37's tick: TRUE (`git diff 33f396ea origin/main -- planning/backlog.md`: move 37's row and two batch ticks).
67. Lanes print the same 18 CLASH lines: 18 now; the base was not rerun here (the tool needs a repo tree), but no file the pass added to a Touches line is named by another open move's Touches.
68. Round 2 note (water temperature archive issue of 2026-11-28; knowledge merged 03:42 UTC; seven flags): TRUE.
69. Round 3 note: TRUE.
70. Claims at the go, moves 24 and 38: TRUE.

Leak scan: the new backlog text and both bodies name no host, port, local path or private repository; `knowledge` and `water-temp-bc` are public (checked).

## Findings

- **[severity: bug]** planning/backlog.md:189 and :1258, and #341's body (batch 56, "Why here") — "the snap-sweep diagnostic prints it for every station" is false. `scripts/station_snap_sweep.R` compares `lake` before and after at every station (lines 281-287) and prints it only for stations whose snap output changed (`fmt_snap()`, lines 350-353, called at 408-410); the tracked report prints it for one station. The clause came from the plan review's wording (review-plan.md:14) and was carried unchanged; round 3's enumeration paraphrased it as "compares", so the mismatch was not seen. The conclusion (no wet output moves) still holds: an `NA` on both sides of the sweep's comparison counts as no change. Suggested: "the snap-sweep diagnostic compares it at every station and prints it where a snap changed". `findings.md`:120 and :191 hold the same clause but are the park's record (excluded).
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (a claim taken from an account rather than run against the code).

- **[severity: bug]** planning/backlog.md:328 (batches row 57, why-together cell) — "a one-line edit to a research file on the catchment tree" calls `research/discharge_publish.md` a research file on the catchment tree. It is the published-discharge file ("Published discharge: where it lives and how it is named"), which cites the catchment tree's Postgres load in one paragraph. Section 57 and #308 name it correctly ("the discharge file"). A reader of the table could take the edit to be in `research/catchment_traits_segments.md`, which move 42's batch 48 also edits.
  - **Rule:** none.

- **[severity: fragile]** planning/backlog.md:1181 (section 52 Touches) and #341's body (batch 52 Touches) — the gate's option "#325's input chain reruns on the archive as it then stands" rewrites the three `data/checks/temp_flow_*` reports, and on #325's branch `research/station_temperature_fill.md` quotes their numbers (line 161: 133 stations, 0.7 and 5.4 °C-days; its `**Verified:**` dates "discharge forms" 2026-12-15). The Touches lists the reports and the scripts but not that research file, so the move's plan would not see it from the Touches line. Lanes do not change (moves 38 and 45, which touch it, already clash with move 44 on `CLAUDE.md`). Adding `research/station_temperature_fill.md` to the conditional files (then "the last eight") would close it.
  - **Rule:** `code-check.md`, "Written data outlives the fix" (every artifact quoting a value that moves).

Round 3's two fixes hold (items 13 and 42).
