# Code check, round 5: the round 4 fix alone (6e4f0110, batch 60's republish reruns)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`; the other H3s not read (25).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the fix adds only planning text and names nothing they cover (136, 77 and 101 not read beyond the index).
- index, diff and changed files read from file

## Enumeration

Readers of the live builds were taken from a search of `R/`, `scripts/`, `data-raw/`, `vignettes/` and `tests/` for `wet_catalog(`, `wet_catalog_digest(`, `wet_catalog_verify(`, `vd_published(`, the segment and air readers, the bucket's address and the loaded table's name, then a second search for what reads the bundles those scripts write.

| clause | verdict | evidence |
|---|---|---|
| Order row 60: "each overwriting a published tree in place and rerunning what reads it" | ok | agrees with the paragraph and the gate; carries no list of its own |
| "A republish reruns what reads the live build: for the discharge tables, what batch 40 lists" | **finding 1** | batch 40's Touches leave out two readers of the live build |
| "the article bundles" | ok | `data-raw/segment_vignette_data.R`, `segment_vignette_map.R`, `monthly_vignette_data.R` (`vd_published()`) and `chinook_sites_data.R`:465 (`wet_catalog()`); all four bundles are in batch 40's Touches |
| "the Gosnell site reports" | ok | `scripts/departure_site.R`:322 reads the live build at an ungauged site only, and Gosnell is the one such row of `scripts/departure_sites.csv`; `data-raw/chinook_sites_data.R`:468 stops on a report from another build |
| "the group, gauge, coverage and channel-scale reports" | ok | `scripts/segment_group.R`:202, `scripts/gauge_monthly_compare.R` through the monthly bundle, `scripts/pcic_coverage.R`:57, `scripts/channel_scale_pilot.R`:696 |
| "each rerun or named as the record of the build it read" | ok, loose | batch 40 offers the record route to the gauge, coverage and channel-scale reports only, and reruns the group rebuilds. The clause points at batch 40, whose gate says which three, so not a finding |
| "for the catchment or the air tree, `scripts/segment_point_trees.R`" | ok | the only script that reads either live tree apart from the two builds. `scripts/air_station_check.R` and `scripts/air_point_compare.R` read a local manifest. An air rebuild made only because the shared lib's text changed leaves its parts, and so its digest, as they are unless the point's constant moves |
| "which expects one catchment report under the checks folder" | ok | `scripts/segment_point_trees.R`:26-29 stops unless `segment_traits_*.txt` matches one file |
| "so a report under a new run's name replaces the old one" | ok | `scripts/segment_traits.R`:67 names the report by the run, so a second one would trip that stop; agrees with "or the report under the rebuilt run's name" in Touches |
| Touches: "the files batch 40 lists for a discharge republish" | **findings 1 and 2** | incomplete as above, and it brings in files move 25 also edits |
| Touches: "`data/checks/segment_point_trees.txt`" | ok | the script's one output; it names both trees' digests |
| Gate: "in this move, with the reruns a republish needs, or as its own issue" | ok as a choice | the owner's; its cost is as complete as the list it leans on (finding 1) |
| #366, batch 60: the same sentence, Touches and gate | same verdicts | the republish sentence is word for word the file's; the Touches and gate additions match. The live issue body equals the copy reviewed |
| #366, introduction: "It shares `CLAUDE.md` with move 25" | **finding 2** | not edited by the fix, but the fix made it incomplete |
| batch 60 against itself | ok | the frame, run and report-name clauses agree with the new sentence |
| batch 60 against batch 59 | ok | batch 59 lands its edit before each tree's next BUILD, or reruns it; a rebuild in batch 60 is that BUILD, in the batch order 59, 60 |
| batch 60 against batch 56 | ok | batch 56 reads the count and leaves the published tables alone; the regulation table's own picker is not moved by it |
| batch 60 against the Moves rows | ok | rows 44 and 45 wait on 47; row 47 waits on none |
| private information | ok | no host, path, credential or private repository in the added text |

## Findings

- **[severity: fragile]** planning/backlog.md, batch 60 ("for the discharge tables, what batch 40 lists") and its Touches ("the files batch 40 lists for a discharge republish"), and the same two places in #366 — batch 40's list is not the full set of what reads the live discharge build, so a session that follows it leaves two outputs on the replaced build.
  - **The station regulation table.** `scripts/station_regulation.R`:221-242 reads the live build's `pick` mean annual flow and calls a station regulated at 10 % of it. It writes the shipped `inst/extdata/station_sources/regulation_20261028.csv` and a report naming the build's digest, and the HYDAT join table records that table's md5. Batch 40 names none of these. Move 34 carried batch 40, found the table outside its members and filed #335 for it, and that report still names the digest of the build before the blended one.
  - **The README.** `man/figures/readme-pick.png` is drawn by `data-raw/readme_figure.R` from `segment_map.rds`, and the README's example prints balance and routed months from the live build. Move 34's pull request (PR #338) changed both files, and batch 40's Touches name neither. The figure draws main-flow rivers of order 5 and up by their `pick`, the kind of segment a double-line rule can change.
  - **What limits it.** If the republish lands in move 47, batch 51 (move 44, which waits on 47) reruns the regulation table and the join on the new build, so only the README is missed. If the owner sends the republish to its own issue, it can land after move 44, and then nothing names the regulation table either.
  - **Fix:** say "what batch 40 lists, the README's figure and example, and the station regulation table with the join that records it, which batch 51 reruns if it comes after"; add `README.md`, `man/figures/readme-pick.png` and "the files batch 51 lists for the regulation rerun" to the conditional Touches, in the file and in #366.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #366, introduction ("It shares `CLAUDE.md` with move 25, and whichever merges second brings main in") against batch 60's new Touches in planning/backlog.md — the fix brings in batch 40's files, and four of them are also in batch 27's Touches (move 25, open and building, with no order between it and move 47): `data/checks/pcic_coverage_20260717.txt`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md` and `research/pcic_coverage.png`.
  - The remedy given, bringing main in, does not hold for the coverage report. It is generated from the live build and names its commit and digest, so a merge of two versions describes no run. `scripts/pcic_coverage.R` also calls `vd_published()`, which stops unless the tracked publish report is the live build's. So once move 47 uploads, move 25 cannot rerun the report until 47's publish report is on its branch.
  - It applies only if the owner chooses the republish in this move. Batch 40 met the same clash, and there moves 24 and 25 were made to wait on it.
  - **Fix:** one clause in #366's introduction and in batch 60's gate: a republish in this move also shares batch 27's coverage report and PCIC research files with move 25, so it goes after move 25 merges, or move 25 reruns the coverage report after it.
  - **Rule:** code-check.md "A shared working tree, and what generators leave in it"

## Checked and not a finding

- `scripts/temp_baseline_own_line.R` and `scripts/discharge_network_join.R` also read a published build. The first is kept as the record of one frame, and the second reads the table loaded in Postgres and names an older load, so neither is a rerun a republish owes.
- `scripts/wally_compare.R` and `scripts/runoff_products_compare.R` read the monthly bundle, not the live build. Both hold its balance to the fit's held-out values, and routed flow does not pass through the lookup, so a new area rule moves neither table; the runoff report's bundle md5 would become the record of the bundle it read.
- PR #337's inputs script reads the live daily build as well. It is unmerged, and batch 52's gate already asks whether that chain reruns.
