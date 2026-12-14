# Task: Backlog sweep 2026-12-14 (#315)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be
started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (steps 0 to 4, run in the plan session); the
owner's yes to it is the go, and the build writes `planning/backlog.md`, edits move 37's umbrella body to carry the new
batch, and opens one pull request that closes this issue when it merges.

Sweep: 0 moves, 1 batches, 0 closures, 52/52 placed

## Decided at the gate

- Started for the coordinator's plan gate, as `/planning-init 315 park review`, with no plan gate in this pane; that
  gate never passes a sweep plan, so the owner's yes is the go (the owner's decision of 2026-11-18, and the sweep's own
  rule).
- The one unplaced issue, #312, folds into open move 37 (#294) as a new batch 50, and no new move is made. The sweep's
  rule: an issue joins the open move whose batches touch its files. #312 was filed on 2026-12-14, after the last pass's
  report and before its build filed move 43's umbrella (#313); it names move 43 by its member (#309), whose batch leaves
  `CLAUDE.md` and the research index alone, so it joins a move other than move 43. Move 34 edits both of #312's files
  first (batch 39 the index, batch 40 `CLAUDE.md`), for the water balance, and shares nothing else with it; move 37's
  batch 44 edits both for the water temperature baseline. A move of its own would clash on those two files with moves 33, 34, 37,
  38, 40, 41 and 42 and wait on them all, so it would land no sooner.
- Move 37's `waits on` gains 43, a prerequisite edge: #312 takes the station count from the file move 43 re-reads.
  `lanes` prints moves 37 and 43 `FREE`, so the edge is written by hand. Move 37 already waits on move 34, which waits
  on the owner's upload, so in practice the edge delays nothing.
- Move 37's model stays `opus`: batch 44 is the hardest batch, and batch 50 is a two-line doc edit (the rubric's
  "hardest batch decides"). Batch 50's gate is `—`, so its `headless` cell is `likely`.
- #294 keeps its title (a mechanism decision): no tool reads it, and the Moves row's batches cell names both batches.
- Through move 37's wait on move 34, #312 now waits on the owner's upload of move 28's publish BUILD, though move 43
  will post its figures well before that. That is the sweep's rule (fold where a move fits, and a move of its own would
  wait on the same moves); the owner can regroup at the go.
- Moves 24 and 25's PCIC wait is cleared (the owner, answered at the plan gate on #315, 2026-12-14: decision 1, "Moves 24
  and 25 wait on PCIC's answer": a). Their state cells become `open`, and how PCIC's paths are read is settled when each
  move is planned. The build carries the answer to the places in this file and the umbrellas that write the wait: the
  two state cells, batch 26's and 27's sections, row 27's why cell, batch 40's section (move 34), and umbrellas #240's
  and #241's "Order" lines, #241's batch 27 and #291's batch 40 (each under the same byte-for-byte guard as #294; the
  last three found by code-check round 1). Both still wait on move 34, so neither starts sooner. Members #4 and #205 already say
  "or from about mid-December if it does not" and are left alone.
- The Plan review (2026-12-14, `review-plan.md`) raised no blocker and one owner fork (moves 24 and 25's PCIC wait). It
  corrected the claims (moves 26 and 43 are both in flight, each with a parked plan), the filing time of #312, the
  archive repository's wording and the list of moves waiting on move 34; made batch 50 read move 43's handoff on #312;
  rewrote umbrella edits 2 and 3 and added a fifth; added a catch-up with `main` first in the build; and tightened the
  guard on #294's body to a byte-for-byte match.

## Open decisions

1. Lines outside `planning/backlog.md` still say PCIC's disallowed paths wait on PCIC's answer, which decision 1 makes
   stale (the enumeration after code-check round 3, a search of every tracked file outside the archive and every open
   issue body). Covered by a move's Touches: `research/pcic_channel_scale.md` (three lines: the Fraser's fallback, the
   first check, the Fraser) by move 24; `research/pcic_hydrology.md` ("The owner's decision") and
   `research/pcic_scenarios.md` ("Until then nothing is requested") by move 25. In no batch's Touches for this subject:
   `CLAUDE.md`'s "Data Sources", the PCIC `hydro_model_out` bullet ("ask PCIC how it would like bulk reads done before
   any new request there") and the PCIC channel-scale bullet (the move-7 checks' "runs wait on PCIC's answer");
   `research/README.md`'s rows for `pcic_hydrology.md` ("ask PCIC first") and `pcic_scenarios.md` ("their runs waiting
   on PCIC's answer on bulk reads"); and `research/fwapg_mad_method.md`'s note on a rerun from an empty cache ("the
   owner chose to ask PCIC first"). Move 24 is planned first (move 25 waits on it), so it would settle how PCIC's paths
   are read while those lines still say no request is made. This sweep writes only `planning/backlog.md`. Found by
   code-check rounds 1 and 3; not acted on.
    a. A pull request of its own now, rewording the five lines in no batch's Touches to say how PCIC's paths are read
       is settled when move 24 or 25 is planned
    b. Move 24's plan rewords them; the next pass adds `CLAUDE.md`, `research/README.md` and
       `research/fwapg_mad_method.md` to batch 26's Touches, so move 24 also clashes with moves 33, 37, 38, 40, 41 and 42
       (it already waits on move 34)
    c. Leave them as they are until a move reads from PCIC

## The report

### Proposed closures

None. Since the last pass's go only its own pull request (PR #314) merged. Every single and every move stands as that
pass placed them, and no open issue's "if we never do" line reads as nothing today. #312 is not closed: its premise holds
at cefa3c0. `CLAUDE.md`'s "Data Sources" gives the archive 306 stations, measured 2026-10-03. The findings file's duckdb
note read 344 stations over 2002–2025 on 2026-12-03, and its "The archive" section still says 306. The file's row in
`research/README.md` names no logger section.

### Moves and batches

No new move. One new batch, folded into an open move:

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| 37 | #294 | 44, 50: the temperature baseline rerun on the screened fill, the station water temperature pointers (2 issues) | open | G | 34, 36, 39, 43 | opus |

**Batch 50, the station water temperature pointers** (#312). Members: #312. Gate: none for the owner. Why here: two water
temperature pointer lines, the archive's station count and read date in `CLAUDE.md`'s "Data Sources" and the findings
file's row in `research/README.md`, in the files batch 44 edits for the same subject. They take their figures from move
43's merged file and from the count move 43 posts on #312 (the rerun's count, not 344), and cover any other `CLAUDE.md`
sentence on the archive that move 43's pull request names as stale, so move 37 waits on move 43. Moves 38 and 40 edit
`research/README.md` too and wait on move 37, so they rebase on it; #312's body asks only that the edits not collide.

**Touches:** `CLAUDE.md`, `research/README.md`

Four existing rows change: move 37's batches cell gains batch 50 and its `waits on` cell gains 43; moves 24's and 25's
state cells become `open` (decision 1, a); and `## Order` row 27's why cell drops "under PCIC's answer". Batch 26's, 27's
and 40's sections drop the PCIC wait the same way. No model cell and no older Touches line changes.

### Ranked top three

1. **Move 43 (#313), in flight.** Free against every open move, a re-read with no owner gate; its plan is parked on its
   branch. Batch 50 waits on it.
2. **Move 26 (#242), in flight.** The first move not ticked and not waiting (`backlog_moves.sh next` names it), clashing
   with no open move; claimed again on 2026-12-14, its plan parked on its branch.
3. **The owner's uploads, the hub the rest waits on.** Move 34 and the singles #263 and #44 wait on the upload of move
   28's publish BUILD. Moves 24, 25, 33, 37, 40, 41 and 42 wait on move 34 (38 through 37, and now batch 50 with move
   37). Move 42 and the singles #249 and #283 also wait on the catchment and air trees' uploads. No move can start them.
   Moves 24 and 25's PCIC wait is cleared at the gate (above): they now wait on moves alone.

No recurrence promotes anything: no open issue names a failure seen again since the last pass.

### The lanes the pass makes

`lanes` over the draft prints no `LANES-NEW` line and no `UNKNOWN`: the same 26 clashes as the current file. Batch 50's
two files are ones batch 44 already touches, so move 37's clashes are unchanged (with moves 23, 33, 34, 38, 40, 41 and
42), and moves 37 and 43 stay `FREE`. The only `waits on` change is move 37's new 43, a prerequisite edge `lanes`
cannot see. No older Touches line is narrowed.

### Research issues

None. The research check flags the eight files the last pass found, each settled there:
`station_water_temperature.md` by words and age (#309, move 43), `runoff_prior_art.md` by age (#265, batch 46), and six
by words alone, each organised by topic and verified since 2026-11-27.

### The umbrella, as the build edits it

#294 is not filed again. Its body gains batch 50, in five edits to the current body (each old text occurs once in it
today):

1. In the "Order" paragraph, old, then new:

```text
Run `/planning-init <this issue>`: one phase, one PR. Its phases are already written in the member's body under `## Plan`
```

```text
Run `/planning-init <this issue>`: one phase per batch, one PR. Batch 44's phases are already written in its member's body under `## Plan`
```

2. In the same paragraph, old, then new:

```text
It starts once moves 34 and 36 have merged, which edit `CLAUDE.md` and `research/README.md` first.
```

```text
It starts once move 34 has merged, which edits `CLAUDE.md` and `research/README.md` first (moves 36 and 39, which it also waits on, have merged), and once move 43 has merged, whose re-read file batch 50 reads.
```

3. In the "If we do it" line, old, then new:

```text
can be scored against them. **If we never do:**
```

```text
can be scored against them; and the two pointers to the station water temperature findings agree with the findings file. **If we never do:**
```

4. At the end of the "If we never do" line, old, then new:

```text
a fill that no longer ships.
```

```text
a fill that no longer ships. `CLAUDE.md` keeps an archive station count from 2026-10-03 that the findings file has since re-measured.
```

5. After batch 44's members table, a new section:

```markdown
## Batch 50: the station water temperature pointers

**Why here:** two water temperature pointer lines in the files batch 44 edits for the same subject: the archive's station count and its read date in `CLAUDE.md`'s "Data Sources", which gives 306 stations measured 2026-10-03, and the findings file's row in `research/README.md`, which names none of its logger sections. Both are taken from `research/station_water_temperature.md` as move 43 leaves it and from the count move 43 posts on #312, and any other `CLAUDE.md` sentence on the archive that move 43's pull request names as stale is covered too, so this move waits on move 43. Filed on 2026-12-14, after the last backlog pass's report, and naming move 43's member, whose batch leaves both files alone, so it joins a move other than move 43. Moves 38 and 40 edit `research/README.md` too and wait on this move, so they rebase on it.

**Touches:** `CLAUDE.md`, `research/README.md`

**Decided at the gate:** nothing for the owner.

| issue | title |
|---|---|
| #312 | Station water temperature: CLAUDE.md's station count and the research index row lag the findings file |
```

### Placed count

The frozen set is 52 open issues (in `findings.md`). Placed after this pass: 52. Of those, 19 are members of open moves'
batches (#312 placed by this pass; #244, #258 and #265, batch 33's, are carried by batch 46), 12 are the open moves'
umbrellas, and 20 are singles. #315, this sweep's own issue, is named only on the `**Verified:**` line and counted placed,
as every earlier pass counted its own. None is closed, transferred or on a track. None is newly left open in a ticked
batch.

public repo: the file and the umbrella body will be scanned before writing

## Phase 1: Write the pass (sweep steps 0, 5 and 6)

- [x] Catch up first: `git fetch -q origin && git merge origin/main`. Where `planning/backlog.md` changed since cefa3c0
  (move 43 or move 26 merged, a tick, a `#309` closed), apply the draft text to `main`'s file as it now stands, apply each
  `GO-CLOSED` step 5 prints, and re-read the open moves' claims (`gh_claim_get` on each open umbrella), rewriting the
  `**Verified:**` block's claims clause where they changed
- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse
  when that section is missing or empty
- [x] Step 5: re-list against the frozen set (apply each `GO-CLOSED`, leave each `GO-NEW` for the next pass, name each
  `GO-MERGED`), then write the pass into `planning/backlog.md` from the text under `## Draft text` in `findings.md`: the
  `**Verified:**` block, move 37's row, batch 50's `## Order` row and section. Then run the coverage check with
  `SWEEP_ISSUE=315`
- [x] Step 6: after the go stamp, read #294's body to `$GD/base_294.md` (a name the step's `umbrella_*.md` count does not
  read), and draft the whole new body, the five edits above applied to it, to `$GD/umbrella_294.md`, with
  and #240's and #241's bodies to `$GD/base_240.md` and `$GD/base_241.md` with their "Order" sentence rewritten in
  `$GD/umbrella_240.md` and `$GD/umbrella_241.md` (decision 1), with `UMBRELLAS=3`. Run the public scan over `planning/backlog.md` and the draft, and the same masked `public_leak_scan`
  over `planning/active/task_plan.md` and `findings.md` before the push. A body the scan makes you rewrite goes under
  `## Open decisions` for the owner to read again, and is not written to the issue

## Phase 2: Edit the umbrella (sweep step 7)

- [x] Re-read #294 first. If it carries an `in-flight` claim, change nothing on it and write that under
  `## Open decisions`. If its body is not byte for byte `$GD/base_294.md`, redraft from the body as it now is and scan
  again. Then write the drafted body with `gh issue edit 294 --body-file "$GD/umbrella_294.md"`, and
  `gh api repos/NewGraphEnvironment/wet/issues/294 --jq .body | bash "$T/skills/_shared/members_check.sh" --list --repo NewGraphEnvironment/wet`
  prints exactly two lines, `#276` under 44 and `#312` under 50
- [x] The same re-read, claim check and byte-for-byte guard for #240 and #241, then `gh issue edit` each with its draft
- [x] The tick check on a copy, then `lanes` over the file: the same 26 clashes, move 37 `FREE` against move 43, its
  `waits on` `34, 36, 39, 43`; then the model check
- [x] No closure to comment, and no claim to release

## Phase 3: Commit, review, archive, pull request (sweep step 8)

- [x] Step 8 on this branch, never the default branch: `prwaits` and `unwait`, then commit `planning/backlog.md` alone
  ("Backlog pass: 0 moves, 1 batch, 0 closures (#315)"); no answer ledger in this repo
- [x] `/code-check` after the last edit to `planning/backlog.md`; a fix it makes to #294's text is scanned again and
  written under the same byte-for-byte guard
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #315` outside any code span

## Validation

- [x] Tests pass (no code changes; the coverage, tick, lanes and model checks are this pass's tests)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check places all 52 frozen issues bar #315; the tick check ticks every open move
on a copy, move 37 included (batches 44 and 50 both carry its line); `lanes` prints the same 26 clashes and move 37
`FREE` against move 43; the public scan reads the file and #294's new body clean; `members_check.sh` reads #312 under
batch 50 of #294's body; `backlog_moves.sh list` reads move 37's `waits on` as `34, 36, 39, 43`.
