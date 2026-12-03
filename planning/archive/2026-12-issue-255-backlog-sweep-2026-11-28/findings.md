# Findings — Backlog sweep 2026-11-28 (#255)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

The open issues step 4's re-list read on 2026-12-02 (40):

#4
#14
#44
#67
#76
#111
#113
#118
#124
#137
#140
#189
#205
#214
#215
#217
#219
#222
#223
#224
#227
#232
#236
#239
#240
#241
#242
#244
#245
#246
#247
#248
#249
#251
#252
#253
#255
#258
#261
#263

## How the pass read the repo (2026-12-02, main at 1afc90d)

- Step 0: public repo; the sweep's shared scripts read (`gh_rest.sh`, `backlog_moves.sh`, `research_check.sh`).
- Step 1: 40 open issues, 14 unplaced (#263, #261, #258, #255, #253, #252, #251, #249, #248, #247, #246, #245, #244, #44). Every unplaced body and its comments read, and #215, #217, #232, #189, #181, #14, #76.
- The Moves table showed moves 12, 19, 21, 22 and 26 open whose PRs had merged: PR #262 (move 12, four of five files; the owner kept #189 open with #261), PR #256 (move 19), PR #259 (move 21), PR #254 (move 22), PR #250 (move 26, #233 only; #227 builds next, #232 waits on the province). No open pull requests in the repo.
- Claims: #189 claimed by `189-backlog-move-12-research-files-around-th`, a branch no longer on origin; #242 claimed by `242-backlog-move-26-a-newer-provincial-pin-h`, still on origin.
- PR #254 owed a comment on #236 (its build reruns `scripts/temperature_bayesian_alignment_check.R`); #236 has none, so step 7's edit of #236's body carries it.
- Premises: #76's open piece was the fwapg fork's `fwa_indexpoint()` tie-break, closed there 2026-11-19; the owner deferred its effect (08KD006 alone moves; 08EC013 already takes the rule's segment) to the next HYDAT release's refit on 2026-10-27 (#133, `research/station_snap.md`). #247's two files still state the 59.95° N edge. cd's cell-elevation issue (161), which #246 waits on, is open. The fwapg fork's network check (19), which move 23 waits on, is open.
- Other repos: no open work on GEOGLOWS or TDX-Hydro anywhere in the organisation; crate has an open rename of its source family (schema IDs), relevant to batch 37's dataset ID and #246's schema column; fwapg has open `fwa_indexpoint()` follow-ups, none blocking #76.
- #252 is under the owner's review as of 2026-12-02: its wording may change or it may be deleted. So the file and every umbrella name #252 only neutrally, and it stays a single.
- Research: six files flagged (see the report).

## Drafts

- `planning/active/sweep/backlog_draft.md`: `planning/backlog.md` as step 5 would leave it (stand-in umbrellas #9028 to #9032, research issue #9101).
- `planning/active/sweep/umbrella_28.md` to `umbrella_32.md`, `umbrella_r1.md`: title on the first line, body below.
- `lanes` over the draft: four new clashes (12/28, 12/29, 20/31, 23/31), each settled in `waits on`; no UNKNOWN. `backlog_moves.sh unplaced` over the draft and the frozen set: only #255.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A draft edit matched no text (the batch 14 Order row's gate reads "revise-in-place rule") | Matched the row as written |
| The shell's `grep` wrapper counted 0 lines in a `diff` | `command grep`; the diff was git's coloured wrapper |
