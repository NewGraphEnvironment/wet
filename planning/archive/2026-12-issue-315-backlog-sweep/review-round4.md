# /code-check round 4 (#315): the delta 175ad5df..HEAD

## Checklist read

- code-check-python.md: in full
- code-check-r.md: by heading (the index), no R code in the delta
- code-check-shell.md: by heading (the index), no shell in the delta
- code-check-spatial.md: by heading (the index), no spatial code in the delta
- code-check.md: by heading, plus the prose of every H3 under `## Mechanisms` (all fourteen; for "A guard that fails toward pass" and "A fixture that cannot reach the failure mode" the evidence tables too)

index, diff and changed files read from file

## What was checked

- The delta (progress.md, review-verdict.md, task_plan.md, backlog.md), then the current `planning/backlog.md`,
  `planning/active/task_plan.md` and `planning/active/progress.md`.
- `backlog_moves.sh` on the merged file: `list` reads all 43 rows (move 43 `done`, PR #318); `next` and `free` name move
  26 (#242) alone, which is right, because move 37 still waits on move 34; `lanes` prints 26 `CLASH` lines (matching
  progress.md) and no `UNKNOWN`; `prwaits` prints none; `unplaced` over the 52-issue frozen set prints only `#315`.
- GitHub: #309 and #313 closed `completed` at 00:48:47–48Z on 2026-12-15, the second after PR #318 merged (00:48:46Z),
  whose body says `Closes #313` and `Closes #309`. So the two `## Closed and transferred` lines are true, and so is "since
  the report". There are 54 open issues: the frozen 52, less #309 and #313, plus #316, #317, #319 and #321, which matches
  the re-list in progress.md.
- Move 43's statements after its merge. Batch 50 ("as move 43 leaves it", "the count move 43 posts on #312") still
  holds: #312's body now carries "Figures from move 43 (PR #318, merged 2026-12-15)", with 344 stations, the read date,
  the tidyhydat version and the two stale sentences. #294's batch 50 section says the same. The `**Verified:**` claims
  clause (move 43's build open as PR #318), the report's "Move 43 (#313), in flight" and "None is closed", and
  progress.md's "`next` and `free` still name moves 26 and 43" are dated records of the go and the report.
- The report's "(the rerun's count, not 344)" (task_plan.md line 74, from the baseline). This is not flagged. It says
  where to take the count from (the rerun, not the duckdb note's figure), not what the count is, and neither
  `planning/backlog.md` nor #294's body carries it.
- The mechanism: the facts this delta changed are move 43 done, #309 and #313 closed, and the open decision resolved.
  Their copies outside records were searched in `planning/backlog.md`, `task_plan.md`, `progress.md`, `findings.md` and
  `review-enumeration.md`. The only `## Open decisions` mentions left are the completed phases' conditional
  instructions. No copy outside a dated record was left stale.
- The recorded decision against the owner's answer. "a separate one-line-each PR rewords the five lines: how PCIC's paths
  are read is settled when move 24 or 25 is planned. No backlog row changes" matches task_plan.md lines 40–46: the same
  five lines, the same wording and "No backlog row changes". The file records the PR as "opened after this one" where
  the owner said "now". That is a sequencing gloss, and nothing contradicts it.
- The public-repo check: the delta names no host, home path or private repository.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:40-46 — The owner's second answer, the separate PR for the five
  PCIC lines, is recorded only in the plan file. #315's body still lists one decision under `## Decisions`
  ("Answered at the plan gate, 2026-12-14", decision 1 only); the body was last updated at 17:02Z on 2026-12-14, before
  the answer. No issue holds the owed PR, and no checkbox in the plan's Phase 3 or Validation tracks opening it. This
  pull request closes #315 and `/planning-archive` moves the plan into the archive. After that, nothing a later session
  reads (the issue body, `planning/backlog.md`, or an open issue or checkbox) carries the owed rewording of those five
  lines, so the work can be lost. Remedy: write the answer into #315's body under its `## Decisions`, and add a
  checkbox for opening the separate PR, or file an issue for it.
  - **Rule:** none (CLAUDE.md, agent-operations §4, "Before a plan exists, a question wants an answer": "When the owner agrees a plan or a scope change about an open issue, write it into #N's body")
