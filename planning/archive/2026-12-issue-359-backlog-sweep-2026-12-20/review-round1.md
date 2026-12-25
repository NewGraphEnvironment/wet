## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), and in full "A guard's scope, escape hatches, and remedies"; the other headings outside Mechanisms not read (no code, shell, CI or data path in this diff).
- code-check-shell.md: no heading read (the diff adds no shell; the commands in progress.md's resume block are a generated park block, not new code); all headings not read.
- code-check-r.md: no heading read (no R in the diff); all headings not read.
- code-check-spatial.md: no heading read (no spatial code in the diff); all headings not read.

Index, diff and changed files read from file.

## What was checked against its source

- 42 open issues: `gh issue list --state open` gives 42, the same numbers as the frozen set.
- #355: created 2026-12-19T10:35Z, body says found while planning move 40 (#299); open.
- Premise: on origin/main da2d8d91, `scripts/pcic_coverage.R:258` and `data/checks/pcic_coverage_20260717.txt:33` read "GEOGLOWS v2: no report scores it yet".
- Move 25's branch (tip 9be20719): commit 3c4bdbb4 replaces the script line; the report is still unchanged there; its task_plan Phase 4 reruns `pcic_coverage.R` (and the map only if the group table's md5 moves); Decisions record the owner's answers "Answered at the plan gate, 2026-12-19", decision 3: the PR also closes #355.
- Branch's changed files vs origin/main: `CLAUDE.md`, `research/pcic_hydrology.md`, `scripts/pcic_coverage.R`, `scripts/scenario_basis.R`, `scripts/scenario_basis_lib.R`, `tests/testthat/test-scenario_basis_lib.R` (plus planning). All on the new Touches line; Phase 4 also names `research/pcic_scenarios.md`, `research/README.md`, `CLAUDE.md`; `research/pcic_channel_scale.md` still says rules 4 and 5 wait on PCIC at lines 18, 92, 94 on both main and the branch.
- Every backticked Touches path exists on origin/main except `tests/testthat/test-scenario_basis_lib.R`, written as "a new"; NEWS.md is in no Touches line in the file (51 lines), so its absence matches the file's convention.
- PRs: #354 merged 08:20Z, #349 08:46Z, #356 11:28Z, #357 20:00Z, #358 22:20Z, all 2026-12-19; #337 open (last updated 2026-12-15). Move mapping from the Moves table: 38 = #295/PR 349, 40 = #299/PR 356, 41 = #307/PR 357, 42 = #308/PR 358. The 2026-12-19 paragraph listed #349 as open, so "since the last pass's report" holds.
- Moves 44 and 45 read `**waiting** on PR #337`. #241 and #353 carry the `in-flight` label; the move 46 branch's tip is "Initialize PWF baseline for #353 (parked)".
- Research check, run read-only: seven FLAG by words (chinook_sites, discharge_publish, station_sources, station_temperature_fill, station_water_temperature at words=3045, temperature_bayesian_alignment, water_balance_method); `runoff_prior_art.md` OK, verified 2026-12-19. Before move 38's commits (7908565c^) station_water_temperature read 2,972 words; its header is Verified 2026-12-14; move 43 is #313 (PR #318), done. Earlier paragraphs show the last seven were the six plus `runoff_prior_art.md`.
- #113 upstream: `duckdb/duckdb-r#2883` closed COMPLETED 2026-11-19T06:53Z, the maintainer saying "to be released as 2.0.1"; v2.0.1 published 2026-11-25; its release notes cite #2883.
- Org search: open issues/PRs on GEOGLOWS outside wet bear on decoders and terra, not #355; fwapg (public) has open #28 on running Raven routing on the FWA, which is about scenarios.
- Tables: the edited Moves row 25 and Order row 27 have the same cell count as their neighbours (9 split fields); member counts agree: move 23 1, move 25 3, move 44 7 (batches 51, 52, 53, 56), move 45 3, move 46 2 = 16; 5 umbrellas; 20 Singles bullets; +#359 = 42.
- `Members add #355.` matches the sweep's fold form.
- Public scan of the diff: no host, port, tunnel, private repo or client name. The `~/Projects/repo/wet` path in progress.md's resume block has the same form as the park block in 44 files already on main.

## Findings

- **[severity: fragile]** planning/backlog.md:331 — Order row 27 now lists three members (`#4, #205, #355`, issues 3). But its "why here" cell still reads "both read paths PCIC's robots.txt disallows, so one logged session serves both". The diff changed the member count and left this restatement of the population as it was. Read against the row, "both" now refers to a pair the row no longer has. The claim it makes is also false for #355: the coverage rerun makes no PCIC request (`scripts/pcic_coverage.R` reads one cached PNWNAmet day). Nothing machine-read breaks, because the lanes and tick tools do not parse that cell. It is a stale count in the shared-cost reason. A future plan session reading the row could take #355 to need the logged PCIC session. A clause saying #355 rides on the coverage rerun, or "#4 and #205 both read…", would make it true again.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other finding. Each sentence of the 2026-12-20 **Verified:** paragraph, the batch 27 Touches line and fold paragraph, Moves row 25, Order row 27's batch and issues cells, and the #113 Singles line checked out against the sources above.
