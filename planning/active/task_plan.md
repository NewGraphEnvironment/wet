# Task: Backlog sweep 2026-11-28 (#255)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). This plan is the sweep's report (steps 0 to 4, read 2026-12-02 against main at 1afc90d). The owner's yes to it is the go; the build then writes `planning/backlog.md`, files the umbrellas and the research issue, and opens one pull request that closes #255.

Sweep: 5 moves, 6 batches, 0 closures, 40/40 placed

## Decided at the gate

No plan gate in this pane: a park for the coordinator's plan gate, which never passes a sweep plan; the owner's yes is the go. Mechanism decided here, each with why:

- **The draft lives in the PWF directory.** `planning/active/sweep/backlog_draft.md` is `planning/backlog.md` as step 5 leaves it, and `planning/active/sweep/umbrella_*.md` are the six bodies step 7 files, so a build on either Mac starts from the files the owner read.
- **Moves 19, 21 and 22 are ticked by this pass.** Their PRs merged (PR #256, PR #259, PR #254) and `/gh-pr-merge` step 9c left the rows open; the draft ticks them with `backlog_moves.sh tick`.
- **Batch 29 is ticked by hand, move 26 carries batch 30 alone.** PR #250 did #233; #232 waits on the province (the owner's decision in #242), so it leaves move 26 for Singles and #242's body loses its row.
- **#261 stays in move 12**, against the sweep's rule that a split issue joins another move: the owner decided on 2026-11-28 (#189's body) that #189 stays open with #261 as its one member.
- **#76 stays a single.** Its one open piece waited on the fwapg fork's tie-break, closed there on 2026-11-19, but the owner deferred its one effect (08KD006's new snap) to the next HYDAT release's refit on 2026-10-27 (#133, `research/station_snap.md`). Riding move 28's same-release refit instead is open decision 4.
- **#247 joins move 20**, whose batch already edits both files it corrects.
- **The research issue on `research/runoff_prior_art.md` is placed in batch 33** (beside #244, which reads the same products) rather than left for the next pass, so no session counts it as unplaced.
- **#189's stranded claim is released** at step 7: it names a branch deleted when PR #262 merged, and a session starting #261 would otherwise refuse on it. #242's claim is left: its branch is still on origin, and PR #250 says batch 30 builds next under that plan.

## The report

### Proposed closures

None. Every issue read has an ask still open, or waits on a named check. #137 was weighed (its single said it might close once the Maxan article was unlisted) and stays: the article is unlisted but linked from the comparison article since PR #204, and the issue waits on knowledge's per-stream records table.

### What changed since the last pass, as facts

- **Merged and ticked here:** move 19 (#235, PR #256), move 21 (#237, PR #259), move 22 (#238, PR #254).
- **Merged in part:** move 12 (PR #262) did four of its five files; #181 closed as superseded; #189 stays open with #261 (the owner, 2026-11-28). Move 26 (PR #250) did #233; #232 waits on the province republishing its 2019–2021 archive; batch 30 (#227) builds next.
- **Left open in a ticked batch, placed this pass:** #44 (batch 18), #215 (batch 21), #217 (batch 24), #232 (batch 29).

### The moves and their batches

Existing moves keep their rows; the changes to them are listed under "Existing rows that change".

**Move 28, new umbrella: Ship zone-line blending, the refit and republish.** Model `fable then opus` (a plan for high-stakes work: a refit on the same release has no acceptance path yet, and it ends in a republish of stored data; the build is the known chain). Lane D, waits on move 12.
- Batch 32: #263, #44. Gate: how a refit on the same HYDAT release is accepted; the band (20 km named, 5 and 10 km passed); how move 16's registered record stays reproducible once its helpers leave the library that keys its caches; the chinook sites bundle and reports rebuilt or left on the old build; the upload is the owner's. Why here: one province run, rescore, refit, outputs and publish ships what move 16's rule passed. Headless: —.

**Move 29, new umbrella: GEOGLOWS at the gauges, the terra wording, and the prior-art file re-read.** Model `opus` (multi-file code with real design choices: a crosswalk rule and a new reader). Lane L, waits on moves 12 and 28 (the runoff products report reads the shipped fit, which move 28 replaces).
- Batch 33: #244, #258, and the new research issue (stand-in #9101). Gate: the crosswalk's eligibility rule and tests, registered before any flow is read as a dated amendment to the registered rule; GEOGLOWS in the existing script or its own; attribution. Why here: one runoff products report, rebuilt once on the fit move 28 ships (#258's comment change moves the report's code line). Headless: —.

**Move 30, new umbrella: The Maxan article's test said plainly.** Model `sonnet` (a well-specified doc edit with its guards in place). Lane M.
- Batch 34: #248. Gate: —. Why here: one article edit, no rerun. Headless: likely.

**Move 31, new umbrella: The Upper Bulkley logger series, and the baseline on the logger pool.** Model `fable then opus` (a rule registered before any score, as moves 11 and 18 had). Lane G, waits on move 20.
- Batch 35: #251. Gate: the owner runs the one fetch by hand; the site ids. Why here: reuses move 19's manifest, registry, QA and placement. Headless: —.
- Batch 36: #253. Gate: the rule, registered before any score; which sites enter; how a seasonal record is scored; the Nechako alone or with the Upper Bulkley sites. Why here: scores the pool batch 35 completes on the fits move 20 changes, with one recovery rerun. Headless: —.

**Move 32, new umbrella: Catchment traits per segment.** Model `fable then opus` (stored-data design: a new published dataset). Lane N.
- Batch 37: #249. Gate (stored data, the owner's): the dataset's ID, keys and schema, with crate's open rename of its source family in view; the prediction point. Why here: the station recipe run once over every segment, checked at the stations. Headless: —.

**Folded into existing moves:** #247 into move 20 (batch 22). #261 is move 12's one member.

**Singles added:** #215 (stays open for the series not yet read), #217 (until an outside reader has read the file), #232 (waits on the province's archive), #245 (waits on the Province's release), #246 (waits on cd's cell elevation, cd's issue 161), #252 (held until the owner settles the issue's wording and scope). **Single kept, its text revised:** #76 (the fork's fix is closed; it rides the next HYDAT release's refit, as the owner decided).

### Existing rows that change

- Move 12: batches cell now names the one file left (1 issue); model `sonnet` → `opus`, since #261's body says it needs a stronger builder than the four files had. Batch 14's Touches narrowed to `research/water_balance_method.md`, `research/README.md`, `CLAUDE.md`, `planning/archive/`; its `## Order` gate `—`, headless `likely`.
- Move 20: 3 issues (adds #247); batch 22's Touches gain `research/temperature_bayesian_alignment.md`, and its text says the build reruns `scripts/temperature_bayesian_alignment_check.R` (PR #254's owed note to #236, never posted).
- Move 23 (waiting on the fwapg fork's network check): `waits on` 20 → 20, 31, since move 31 edits `scripts/temp_baseline.R` and move 23 waits outside the backlog anyway.
- Move 26: batches cell now batch 30 alone (1 issue); batch 29 ticked by hand.
- Batch 27 (move 25) gains a line that `scripts/scenario_basis.R` reads the shipped fit, so it runs on whichever fit has shipped.
- Batch 22 gains a line that a defect #224 finds in `wet_station_daily()` is filed as its own issue (that file is batch 30's).
- #137's and #215's single lines are aligned with the report.
- The `## Order` table gains the `headless` column on every row (`—` on every older row but 14).

### Ranked top three

1. **Move 12 (#261)**: open and free now; moves 28 and 29 wait on it.
2. **Move 20 (#236)**: free since move 19 merged; moves 31 and 23 wait on it, and it carries #247.
3. **Move 28 (#263)**: ships what move 16's rule passed, and move 29 waits on it.

Moves 12 and 20 clash with each other in nothing, and no free move waits on either's files, so they can run at once.

### The lanes the pass makes

`lanes` over the draft: four new clashes, each settled in `waits on`, and one wait `lanes` cannot see (it reads only edited files): move 29 waits on 28, whose fit its report reads.
- 12 and 28 on `research/water_balance_method.md`: 28 waits on 12.
- 12 and 29 on `research/README.md`, `CLAUDE.md`: 29 waits on 12.
- 20 and 31 on three temperature research files: 31 waits on 20.
- 23 and 31 on `scripts/temp_baseline.R`, `research/station_temperature_fill.md`: 23 waits on 31 (an existing row's change, above).

No `UNKNOWN`; no older batch's Touches needed narrowing beyond batch 14's.

### Research files

`research_check.sh`, read 2026-12-02, flags six:
- `water_balance_method.md` (words, sections): #261's.
- `runoff_prior_art.md` (age, Verified 2026-09-26): a new issue, "Re-verify research/runoff_prior_art.md against the products and inputs as they stand" (`planning/active/sweep/umbrella_r1.md`), placed in batch 33.
- `chinook_sites.md`, `discharge_publish.md`, `station_sources.md` (words alone): **no issue proposed**. Each was consolidated between 2026-11-26 and 2026-11-28 (moves 17 and 12), and the method move 12 recorded keeps known facts over the 3,000-word line.
- `temperature_bayesian_alignment.md` (words alone): **no issue proposed**. It is one row per modelling choice, written 2026-11-27, and a check script holds each row to its line; it is not a log grown by issue.

### Umbrella titles and bodies

As step 7 will file them, in `planning/active/sweep/`: `umbrella_28.md` to `umbrella_32.md`, and `umbrella_r1.md` for the research issue. Each file's first line is its title.

### Existing umbrellas edited at step 7

- #236: a row for #247, and a line that the build reruns `scripts/temperature_bayesian_alignment_check.R`.
- #239: waits on move 31 too; #223's line on a basin with more than one outlet names #249, which PR #254 owed.
- #242: #232's row out (waits on the province, under Singles); #233 done in PR #250.

### Placed count

Frozen set: 40 open issues. 17 batched in open moves (#261; #224, #222, #247; #223; #219; #4, #205; #227; #263, #44; #244, #258; #248; #251, #253; #249), 6 open umbrellas (#189, #236, #239, #240, #241, #242), 16 singles (#14, #67, #76, #111, #113, #118, #124, #137, #140, #214, #215, #217, #232, #245, #246, #252), 0 closed or transferred, 0 on a track, and #255, this sweep, on the `**Verified:**` line. Left open in a ticked batch and placed this pass: #44, #215, #217, #232.

public repo: the file and the umbrella bodies will be scanned before writing.

## Open decisions

1. Hold #252 as a single until you settle its wording and scope, rather than in move 31 beside #251? (Recommended: hold. A move's umbrella copies a member's title.)
2. File no consolidate issue for `chinook_sites.md`, `discharge_publish.md`, `station_sources.md` and `temperature_bayesian_alignment.md`, flagged only for words? (Recommended: none; reasons above.)
3. Move 12's model from `sonnet` to `opus`, and move 23 waiting on move 31 as well? (Recommended: yes to both.)
4. #76: keep your 2026-10-27 deferral (08KD006's new snap waits for the next HYDAT release's refit), or let it ride move 28's same-release refit? Riding needs the database migrated first, which moves a snap wherever two segments tie for every caller, moves 26 and 31 included. (Recommended: keep the deferral; #76 stays a single.)
5. #253 inside move 31, after #251's hand fetch, or its own move that waits only on move 20 and scores the Nechako sites alone? (Recommended: inside move 31, so the pool holds both series; its gate keeps the choice.)

## Phase 1: Write the pass (`/backlog-sweep` steps 0, 5, 6)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s frozen set to `$GD/backlog_frozen.txt` when that file is absent
- [ ] Step 5's re-list (`GO-CLOSED`, `GO-NEW`, `GO-MERGED` applied as the step says), then write `planning/backlog.md` from `planning/active/sweep/backlog_draft.md` with those facts and the owner's answers to the open decisions applied; coverage check with `SWEEP_ISSUE=255`
- [ ] Step 6: copy the six bodies into `$GD` as `umbrella_*.md` after the go stamp, `UMBRELLAS=6` (five umbrellas and the research issue), then the scan over `planning/backlog.md` and every draft

## Phase 2: File and tick (`/backlog-sweep` step 7)

- [ ] File the research issue first, then the five umbrellas, each title from its file's first line, body from the rest, through `--body-file`; replace the stand-ins (#9101, #9028 to #9032) in `planning/backlog.md` and in umbrella 29's members table (edit its body after filing)
- [ ] Edit the bodies of #236, #239 and #242 as listed above; release #189's stranded claim (`gh api -X DELETE repos/NewGraphEnvironment/wet/issues/189/labels/in-flight`)
- [ ] Tick check on a copy, `lanes`, the model check; no closures this pass

## Phase 3: Commit, review, PR

- [ ] Step 8 on this branch, never main: `prwaits` and `unwait`, commit "Backlog pass: 5 moves, 6 batches, 0 closures"
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #255` outside any code span

## What the Plan review changed

See `planning/active/review-plan.md`: #76 back to Singles (the owner's 2026-10-27 deferral) and open decision 4; move 29 waits on 28; no private repository named; Touches widened in batches 32, 33, 35, 36 and 37; open decision 5 (#253).

## Validation

- [ ] Coverage: every frozen issue placed (step 5's block)
- [ ] Scan clean over the file and the six bodies (step 6)
- [ ] Every open move ticks cleanly on a copy (step 7)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
