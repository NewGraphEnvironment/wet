## Checklist read

- index: in full
- `code-check-python.md`: in full (11 headings)
- `code-check.md`: the prose of all 14 H3 headings under "Mechanisms", table rows skipped; "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present"; the start of "An assertion that matches an interpolated value cannot see the claim around it"; the other rules that stand alone, "Security" and "Spreadsheets and PDFs" by index only
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's" (its evidence block in part); the other 102 headings by index only
- `code-check-r.md` (142 headings), `code-check-shell.md` (79): by index only; the diff adds one Python script and prose, and no R or shell call

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:2035 — batch 70's gate tells the owner "The upload, undone as batch 69's is." Batch 69's gate (line 1995) says "A tree of its own is undone by deleting it". That does not carry over. By the time batch 70 uploads, that tree already holds the Fraser's published flows, and batch 70 itself says "Its upload holds the Fraser's parts too, whichever tree they are in". So under the tree-of-its-own answer, deleting the tree to undo batch 70 also removes what batch 69 published. The manifest is overwritten in place and the bucket keeps no versions (`scripts/discharge_publish.R:31-32`), so the Fraser-only build comes back only from a copy kept first. The owner would approve the upload on a wrong undo, and a session following it would keep no copy.
  - What holds under either answer: the build published before batch 70 comes back only from a copy kept first, in whichever tree it is.
  - Copies: `planning/active/backlog_edits.py:153` and the body of #407. Batch 69's own line is right for batch 69. Not one of the sentences the earlier rounds changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked

The added text of `planning/backlog.md`, split by script into 149 fragments (table cells and gate questions included): one is false, above. Five rest on the branch's own record or an issue body and were not measured again: the 154 stations with a whole 2026 season, the air cube's two-month delay, the province's archive header (no request made to that host), the seven research files the check flags, and the 40 of 209 stations covered in full.

**The round 1 fixes, clause by clause: all hold.**

| clause | source | verdict |
|---|---|---|
| it finds its reference reports by the shipped release | `scripts/scenario_output.R:39-42`; `wb_release()` in `scripts/wb_fit_lib.R` | held |
| the refit's first pull request moves that release | move 53's plan, Phase 4, "The pin, in one commit" | held |
| from then on it is run with `WET_HYDAT_RELEASE=20260717` | the same plan, Phase 6, the `CLAUDE.md` item; July's tracked reports are kept there | held |
| it holds the bundle to the md5 rule 5's report names | `scripts/scenario_output.R:116-117`, `so_hold_bundle()`; the report's `bundle:` line | held |
| the second pull request makes that bundle again | the plan's decision 1 and its split issue, the article bundles | held |
| it refuses a bundle that is not committed | `scripts/scenario_output.R`, the `git status` check over `inst/vignette-data` | held |
| rule 5's report is not made again | the plan keeps the scenario reports as July's records | held |
| 12,248 segments off their polygon's own line, each carrying that line's flow | the scenario report's "off line" column (`!seg$own_line`), the same in all 48 run-periods | held |
| the Order row's gate cell, `task_plan.md`, #398 (item 7, "The gauge bundle") and #406 | read beside the file | agree |

**The rest of the added text, by source.**

- Schema: read at crate's tag v0.28.0. One default row per segment, month and scenario; three scenarios, no RCP pathway; two sources; several periods in a partition; `ensemble` as a forcing.
- Loader and readers: `R/wet_db_load.R:140-145` and `:181-188`; `R/wet_segment_monthly.R:102-118`, `:152`, `:177-183`, `:235-243`, `:269-273`; `R/wet_segment_daily.R`.
- Published tree: `scripts/discharge_publish.R:148-157` (the delete), `:333-337` (the emptied tree, the historical scenario alone); 33.43 GB in `research/discharge_publish.md`; the live digest is named in both Gosnell reports, and `data-raw/chinook_sites_data.R` refuses another.
- Code lists: `scripts/air_publish_lib.R:30-31`, `scripts/segment_traits_lib.R:240`, `scripts/temp_trait_candidates_lib.R:154-155`, `scripts/temp_flow_lib.R:181-183`. No other list names the three reader files.
- Counts: 1,012,101 and 1,011,999 segments, 5,239 and 12,248, 631 and 105 million rows, and 30 years as 60 files, in the scenario report and script; 16 whole runs and 14,577 outlets in rule 4's table.
- Batch 70: the fork's two open issues and its open question on routing, read on GitHub; `scripts/pcic_routed_lib.R:15-20`; 48,688 outlets at 37 a request is 1,316 requests, 3.7 hours of 10 s pauses. The 37 is the pilot's largest request by its log, not its usual one, which changes neither figure.
- Two sentences are looser than their facts, with no consequence for a build: "nothing else outside this repository and the fwapg fork bears on the four" leaves out the floodplain repository's issue #332 waits on, which the same paragraph counts as open; and a last period built early is built again only if batch 69 picks other years.

**The text against itself and the issues.**

- Moves 55 and 56 and Order rows 69 and 70 have the column counts of the rows above them, and their batches, members, gates and waits match the sections. The placed count adds to 30.
- `backlog_edits.py` over `origin/main`'s file, with the two stand-ins replaced, is byte-identical to `planning/backlog.md`.
- The bodies of #406 and #407 hold every line of their batch sections. #398, #399 and #401 contradict nothing in the file.
- Every path on the two Touches lines exists, or is written as new and does not.
- Private text: the diff was searched for home paths, host names, login names and local addresses; none found.
