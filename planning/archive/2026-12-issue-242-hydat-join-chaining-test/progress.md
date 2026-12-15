# Progress — Backlog move 26: A newer provincial pin, Hakai's other watersheds, and a HYDAT gauge continued at its site (#242)

## Session 2026-12-13

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `242-backlog-move-26-a-newer-provincial-pin-h` off origin/main
- Scaffolded PWF baseline from issue #242 with the drafted phases
- Next: parked 2026-12-13; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#242 from its parked PWF baseline. Repo ~/Projects/repo/wet, branch `242-backlog-move-26-a-newer-provincial-pin-h`,
parked 2026-12-14 by `/planning-init wet#242 park review`, branched from origin/main at cefa3c0.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/wet && git fetch -q origin
git worktree list | grep -F '[242-backlog-move-26-a-newer-provincial-pin-h]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-242 242-backlog-move-26-a-newer-provincial-pin-h and cd there
git checkout 242-backlog-move-26-a-newer-provincial-pin-h   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- R/wet_station_daily.R R/wet_station_list.R R/wet_station_select.R R/wet_bcenv_daily.R R/wet_hydat.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- man/wet_station_daily.Rd man/wet_station_list.Rd tests/testthat/test-wet_station_daily.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- tests/testthat/test-wet_station_list.R tests/testthat/test-station_regulation_rule.R tests/testthat/helper-hydat.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- tests/testthat/test-station_hydat_join_rule.R scripts/station_hydat_join_rule.R scripts/station_hydat_join.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- scripts/station_regulation_rule.R scripts/station_regulation.R scripts/station_sources_lib.R scripts/wb_fit_lib.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- scripts/departure_donors.R scripts/departure_site.R scripts/departure_pcic.R scripts/station_departure.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- scripts/wb_shape_daily.R data-raw/station_vignette_data.R data-raw/station_sources_snapshot.R   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- vignettes/flow-departure-normal.Rmd inst/extdata/station_sources/bcenv_20261028_hydat.csv   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- inst/extdata/station_sources/regulation_20261028.csv inst/extdata/station_sources/hydat_join_20261028.csv   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- data/checks/departure_donors_20260717_20261028.txt data/checks/station_hydat_join_20261028.txt research/station_sources.md   # plan files that moved on main since the park
git diff --name-only cefa3c0b91a97b5faa36f19726079b8e887a486b origin/main -- CLAUDE.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/242 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-14 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-14 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-14

- Resumed: nothing in the plan's files moved on origin/main since the park; the owner's answers (all three open decisions "a") read from #242's `### Answered at the plan gate, 2026-12-14` and recorded in `task_plan.md`. Member check `--batch 30`: `FREE #227`, `FREE #277`.
- `expect_chained(d, held = NULL)` in `tests/testthat/test-wet_station_daily.R`, an offline whole-chain test on stand-in provisional and real-time records (`chain_held()`, `local_chain_stand_ins()`), and a test that the check fails on a hand-built repeated day, an early start and a skipped held day (and passes a gap the next source does not hold).
- Mutations, each red: the helper's repeat check, its start-after check and its held check removed (the failure test goes red each time); the reader's `wet_daily_after()` with `>=` (both chain tests error on the duplicate refusal) and with `> cut + 1` (the whole-chain test fails 3 expectations).
- The live Buck Creek test rewritten: only a real-time skip carrying "No data exists for this station query" is allowed, `expect_chained()` runs before any skip, and a direct `realtime_ws()` probe decides between skipping (the feed holds nothing) and failing. Run 2026-12-14 17:3x UTC: **passed**, with real-time rows back, chained against the probe, and a day in the last ten.

## Phase 2, 2026-12-14

- Member re-check `--batch 30`: both `FREE`.
- `scripts/station_hydat_join_rule.R` (constants `hj_*`, `hj_candidates()`, `hj_months()`, `hj_pairs()`, `hj_era_values()`, `hj_spans()`, `hj_reference()`, `hj_verdict()`) and `tests/testthat/test-station_hydat_join_rule.R` (48 expectations), under answers 1a and 2a. Mutation table, 14 mutations, each red: regulation ignored (2 failed), baseline ignored (1), stopped on the first day (1), incomplete months counted (2), a zero reference kept (2), every month compared (5), no month minimum (1), no span test in the search (7), no tie break (2), no too-few branch (4), range ends excluded (2), outside joins (2), no reference joins (1), mean for median (2).
- Registering commit `d09d7c72` (the rule and its test alone), pushed.

## Phase 3, 2026-12-14

- `scripts/station_hydat_join.R` (committed before its run), run on m1 with HYDAT 20260717 and the 20261028 snapshot from wet's cache. Logs `data/logs/242/station_hydat_join_20261214T17*` (main checkout).
- Candidates: exactly 08JC0002 → 08JC017 and 08NH0001 → 08NJ168, as #227 measured. Pool: 1,562 BC HYDAT gauges flagged natural.
- 08JC0002 → 08JC017: reference 08JB003 (Nautley River near Fort Fraser, 33.72 km, the sixth nearest read); all 12 months compared; 11 HYDAT years (0.0093 to 0.0242), 5 provincial years, median 0.0140: **joined**.
- 08NH0001 → 08NJ168: reference 08NJ130 (Anderson Creek near Nelson, 4.10 km, the second read); all 12 months; 33 HYDAT years (7.08 to 18.47), 10 provincial years (2016–2025, the reference ends in 2025), median 13.15: **joined**. The provincial years 2021 (35.9) and 2022 (54.8) lie far above every HYDAT year; the median rule does not see them, and the research file says so.
- A rerun wrote both files byte for byte; a rule file with one line added is refused.

## Phase 4, 2026-12-14

- `wet_hydat_joins(snapshot, numbers)`, `wet_hydat_joins_empty()` and `wet_hydat_join_days()` in `R/wet_station_daily.R`; the `"bcenv"` block reads the table only when `"hydat"` and `"bcenv"` are both asked, for the asked HYDAT numbers the federal sources gave a day, and one `wet_bcenv_daily()` call covers own and joined stations. `wet_station_list()` gains `continues_hydat` (after `hydat_km`). Roxygen for both rewritten; Rd regenerated.
- Offline tests in `test-wet_station_daily.R` (stub table through `wet_station_sources_path()`, stub registry and reader) and `test-wet_station_list.R` (column set; the two continuing stations). The live 08NJ168 test ran here and passed: HYDAT to 2015-07-21, the seam warning 2015-07-22 to 2016-07-28, the provincial days under 08NJ168 equal 08NH0001's own.
- Mutations of the reader, each red: join without `"hydat"` (2 failed), no staleness check (3), the check on every row asked or not (4 failed, 1 error, the existing HYDAT-only tests among them), no cut (2 errors, the duplicate refusal), the verdict ignored (2), no duplicate check (2), no federal-row guard in `wet_hydat_join_days()` (2, after a direct test was added: the caller's `intersect()` had held it alone), and the caller passing every federal number (1, after the HYDAT-failing test also asserted the reader is not called).
- Callers: every script reading 08JC017's or 08NJ168's era passes `sources = "hydat"` (`departure_site.R`, `departure_pcic.R`, `wb_shape_daily.R`, `departure_donors.R`'s HYDAT read); `departure_donors.R` reads the outside-HYDAT stations with `c("bcenv", "bcwatertool")`, no `"hydat"`; the default-sources callers (`station_departure.R` by its default, `data-raw/station_vignette_data.R`, `vignettes/flow-departure-normal.Rmd`) read 08EE013 and 08EE003. No tracked report moves.

## Phase 5 and validation, 2026-12-14

- `research/station_sources.md` gains "A HYDAT gauge continued by the provincial station at its site" (header date 2026-12-14); `CLAUDE.md` names the script, rule, table and report; `data-raw/station_sources_snapshot.R`'s header says a registry rewrite stales the join table; `NEWS.md` gains the development heading and bullet. Follow-up for the departure scripts filed as #316 (Open decision 3a), kept out of `planning/backlog.md`.
- `pkgdown::check_pkgdown()`: no problems. Per-file lintr compare against origin/main: one new line-length lint (fixed), an `object_usage` lint on `wet_hydat_joins` (lintr resolves against the installed package, which lacks the new function), and test-file indentation lints in the file's existing mock style. The research file's word flag predates this branch (3,749 words on main).
- Full suite at d7aa222c: 5,192 passed, 0 failed, 5 skipped (snap tests waiting on fwapg#41's migration here). Log `data/logs/242/test_20261214.log` (main checkout).
- `/code-check branch` round 1: four findings, all fixed. A missing cache would have written `joined = FALSE` (the script now calls `wet_bcenv_daily()` and stops on zero days); the stale check missed the read-time day rules (new `wet_bcenv_read_key()`, recorded and checked; the hours became `wet_bcenv_min_hours` after the key read through `formals()` broke under the test stubs); untracked `R/` and `scripts/` files passed the tree check; `scripts/station_sources_lib.R` was not held to the registering commit. The rerun moved only the new key: both verdicts unchanged, byte-identical on a second run, and an untracked `R/` file is refused.
- Rounds 2–5, each finding a defect inside the previous round's fix, all in `scripts/station_hydat_join.R`'s committed-code guard: round 2, the untracked check followed git's `status.showUntrackedFiles` (now `--untracked-files=all`); round 3, an R/ file matched by a git exclude rule still passed while `load_all()` sourced it (now a set built from `tools::list_files_with_type("R", "code")`, held by `git ls-files` and `git diff --name-only HEAD`); round 4, test helpers, NAMESPACE and DESCRIPTION (now `load_all(helpers = FALSE)` and the set built from pkgload 1.5.2's own reads); round 5 enumerated everything `load_all()` and the script's `system.file()` path read and left three members: what makes `load_all()` compile (`inst/include/`, root configure scripts), a repo-root `.Rprofile`/`.Renviron`, and a copied script. All three are refused before `load_all()` runs; a planted configure script no longer runs, and a clean run still writes both outputs byte for byte. The mechanism round 3 named: each guard's coverage was listed by hand from what the author had in mind, not derived from the code path the run takes.
- Rounds 6–10, the same mechanism on the launch path: round 6, a `--file=` after `--args` and a restored `.RData`; round 7, `-f` beside `--file=` and a case variant of `.Renviron.<arch>`; round 8, options that take the next word and `--interactive` (fixed by a closed set of R arguments and a quit for an interactive session); round 9, R decoding the `--file=` path itself (fixed by the literal path) and `quit()` discarding a sourcing session (a sourced run now `stop()`s); round 10, a `.Last` or `quit` planted in the interactive session's own global environment, accepted as the user-environment class (`setHook`, `options`) with the one-token hardening `base::quit(..., runLast = FALSE)` left to the owner. The loop ended on the enumerations: round 3's inputs of the verdict and the reader's join path, round 5's reads of `load_all()` and the `system.file()` path from pkgload 1.5.2's source, and `planning/active/enumeration-startup.md` (R's startup reads from `?Startup`, the front end's inputs from `R --help`, and the closed set).
