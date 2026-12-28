# Progress — Backlog move 44 (#341)

## Session 2026-12-27

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `341-backlog-move-44-station-sources-on-the-b` off origin/main
- Scaffolded PWF baseline from issue #341 with the drafted phases
- The Plan review ran before the baseline: 22 findings, `review-plan.md`
- Next: parked 2026-12-27; paste the block under ### Resume into a fresh session

### Resume

```
Continue wet#341 from its parked PWF baseline. In your checkout of wet (its origin names wet), branch `341-backlog-move-44-station-sources-on-the-b`,
parked 2026-12-27 by `/planning-init wet#341 park review`, branched from origin/main at dacbdc5.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[341-backlog-move-44-station-sources-on-the-b]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../wet-341 341-backlog-move-44-station-sources-on-the-b and cd there
git checkout 341-backlog-move-44-station-sources-on-the-b   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- R/wet_bcenv_daily.R R/wet_station_daily.R R/wet_station_snap.R R/wet_temp_daily.R CLAUDE.md data-raw/chinook_sites_data.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- data/checks/departure_donors_20260717_20261028.txt data/checks/station_hydat_join_20261028.txt   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- data/checks/station_regulation_20261028.txt data/checks/temp_baseline_loggers.txt data/checks/temp_baseline_own_line.txt   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- inst/extdata/station_sources/hydat_join_20261028.csv inst/extdata/station_sources/regulation_20261028.csv   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- inst/vignette-data/chinook_sites_values.rds research/chinook_sites.md research/station_flow_departure.md   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- research/station_snap.md research/station_sources.md research/station_temperature_fill.md scripts/air_station_check.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- scripts/departure_donors.R scripts/departure_donors_rule.R scripts/departure_pcic.R scripts/departure_site.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- scripts/departure_site_snow.R scripts/station_hydat_join.R scripts/station_regulation.R scripts/station_regulation_lib.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- scripts/station_sources_bound.R scripts/station_sources_harvest.R scripts/temp_baseline_loggers.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- scripts/temp_baseline_loggers_lib.R scripts/temp_baseline_traits.R scripts/temp_flow_inputs.R scripts/temp_flow_lib.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- scripts/vignette_map_lib.R scripts/wb_output.R tests/testthat/test-departure_donors_rule.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- tests/testthat/test-wet_station_daily.R tests/testthat/test-wet_station_snap.R   # plan files that moved on main since the park
git diff --name-only dacbdc500986a8b5863bb20212a32beecee2b7bb origin/main -- vignettes/articles/flow-change-sparse-gauges.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-341.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/wet/issues/341 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-27 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-27 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #341 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:341-backlog-move-44-station-sources-on-the-b&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:341-backlog-move-44-station-sources-on-the-b&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/wet/pulls/$(gh api 'repos/NewGraphEnvironment/wet/pulls?head=NewGraphEnvironment:341-backlog-move-44-station-sources-on-the-b&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/wet/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/wet/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2026-12-28 (UTC)

- Resumed: `origin/main` merged (32368ad2); of the plan's files only `CLAUDE.md` had moved, and its text already serves decision 3. All seven decisions answered (a) in the issue; recorded at d6b47f53.
- **Phase 1** (a83a39ff, 1649a1bb, 89607565). #335: no status moves of 261, from the same snapshot (checksums equal before and after). #321: the high days measure 2021-01-02 to 2023-04-25 (828 days), inside the owner's months, and are left out by `wet_bcenv_faults`; both pairs still join (Five Mile Creek's provincial median 11.16 over 8 years, was 13.15 over 10). The bound script reads the days before the faulty ones are left out, so its counts did not move, against the plan.
- **Phase 2** (15e9ad17). No label is a day off at the 267 stations with 60 days to compare; 08MG022 is the only all-zero record of 298. The rule sits in `wet_station_daily()`, not in the provisional reader, because it also covers the real-time days. `R/wet_temp_fill.R`'s help still says "the Peace and parts of the Kootenays": an edit there would stale the temperature baseline's recovery report, so it is left.
- **Phase 3** (0630b8d5). The 29 agreed gauges move and no other. The snap's output columns are unchanged; `vm_catchments()` takes the measure on the segment, equal at the six gauges the articles draw.
- **Phase 4**, under way: the two amendments alone at ee10de5c, before any score; the scripts after it. The donor test runs both rule versions in blocks on several processes.
  - Written and tested (9f22b079): the site script reads a joined gauge in its box as one record, and a failed provincial read stops it; the donor script scores both rule versions in one run and stops on a station-day held twice.
  - The air station check, rerun on the changed snap, is byte-identical.
  - In flight at this entry: review round 1 over Phases 1 to 3 (`planning/active/review-round1.md` when it is in; no verdict yet), and the Naver and Swift site and snow runs (logs `data/logs/341/site_*.log`, `snow_*.log`; the series as they were before are in `data/logs/341/departure_before/`).
  - Next, in order: fix round 1's findings; rerun `scripts/temp_baseline_loggers.R`; Maxan's and Gosnell's site and snow runs; the donor script (it reads Swift's and Naver's reports); then the article's bundle. A fix under `R/`, to `scripts/departure_site.R` or to its lib after a run means running it again.
  - Review round 1 (03:10 UTC): 7 findings, all reproduced and fixed at d36e75db, none a wrong published number; the amendments' wording corrected alone at 08aa950d before any donor score. Round 2, spawned 03:18 UTC, covers the fixes and the Phase 4 scripts (`planning/active/review-round2.md`).
  - The Naver and Swift runs started at 9f22b079 are an early check only: `scripts/departure_site.R`'s md5 has changed since, so all seven site and snow runs are made again once the review settles.
  - Review round 2: 3 findings, none inside round 1's fixes, fixed in the commit that carries `review-round2.md`. A site series now carries the provincial record its joined gauges were read from, and its readers refuse another. The early Naver and Swift runs predate this and are not used.
  - Review round 3: 4 findings, all inside round 2's fixes, so the loop now ends only by an enumeration. Fixed: a series records its joined record when it is read, a snow series names the site series it was fitted to, and two sentences say what the code reads. The site runs start again from this commit: Naver and Swift, then Maxan and Gosnell, then the donor script.
  - Review round 4, an enumeration: 182 statements and 32 guards walked; no code defect, 4 false statements (one inside round 1's fix to each amendment, one inside round 1's fix to `research/station_snap.md`, two in `CLAUDE.md`), corrected. The site runs, 14 minutes in, start again from here.
  - The logger baseline rerun moved exactly the three lines foreseen (code, key, inputs file); the inputs' water, air and segments and every score are `identical()` to the old run's. It needs the province run's upstream means cut to the logger sites' watersheds.
  - All seven site and snow runs (b9a599df): Maxan, Gosnell and Swift move in one count only, the PCIC sub-basins read; Maxan's parity holds. Naver: `covariance_pick` still ships; its lowest seven-day flow in the Cottonwood migration window goes from +65 % (+7..+151) to +43 % (-5..+119), so it no longer clearly rises. Its snow report moves because 08KH006's watershed is now the river's (11,621 against 11,571 km2).
  - The article's data and map rebuilt; its text is word for word the same but for one added source sentence; `research/chinook_sites.md` follows (b569c3d7). `pkgdown::check_pkgdown()` passes.
  - Left, in order: read the donor test's report (log `data/logs/341/departure_donors.log`; the report before it is `data/logs/341/departure_donors_before.txt`), attribute its changes, and update "Natural stations outside HYDAT as donors" in `research/chinook_sites.md`, `research/station_sources.md` and `CLAUDE.md`; the test suite's result; lints new against `origin/main`; `R CMD check`; a NEWS bullet under the development heading; review round 5 over everything since 1577c165, then the verdict (rounds 5, inside-a-fix yes, ended by enumeration); logs and `data/departure/` to the main checkout; archive; pull request with a `Bump:` line.
  - The donor test (97 minutes on a loaded machine): stays HYDAT-only under both versions. Old report to the registered rule on new inputs moves only the gauges 08NH0001 stood behind (+0.032 to +0.028, +0.015 to +0.013); registered to amended drops them and adds 08JC017 (+0.040, +0.032); over the gauges both score the medians are equal.
  - Phase 5: 105 test files, 6,214 checks, 0 failed, 5 skipped (this database predates a pending fwapg migration); `R CMD check` OK; `check_pkgdown()` clean; 78 new lints, line length and indentation in scripts. `origin/main` merged.
  - Review round 5, an enumeration of everything since round 4 (100 statements, 13 reports and bundles, 2 code members): no code defect, 4 false statements, none inside an earlier fix, corrected.
  - Review verdict written at abd1c6be: five rounds, ended by enumeration. Left: the donor script's rerun from its cache (byte for byte, `data/logs/341/departure_donors_rerun.log`), `/planning-archive`, `/gh-pr-push` (body: `Closes #341`, `Bump: minor`), the logs and `data/departure/` series to the main checkout, then the checks on the pull request.
