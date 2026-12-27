## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, without their `|` table rows. Under "Rules that stand alone", only the headings, via the index. None of the Security, Spreadsheets or PDFs sections apply to a planning-only diff.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: 0 headings read. Their index lines name no tool, shape or pattern this diff uses, because the diff adds no R, shell or spatial code, only Markdown in `planning/`.
- index, diff and changed files read from file.

## What was checked (all held unless listed under Findings)

- **Parser.** Ran the backlog parser, `backlog_moves.sh`, on `planning/backlog.md` with the read-only verbs:
  - `list` reads move 46 as `open 46 #353 … G 38 fable then opus`, and move 45 as waiting with 46 in its `waits on`.
  - `unplaced` prints nothing.
  - `next` prints `/planning-init #295`.
  - `lanes` prints no `UNKNOWN`. Move 46's four `UNORDERED` clashes (with moves 40, 41, 42 and 44) are the ones `task_plan.md` names. The skill accepts them: a CLASH is no wait.
  - `tick '#353'` on a scratch copy ticked batch 58 and its carry line, rc 0, and the worktree file stayed byte-identical.
  - `prwaits` still opens moves 44 and 45 on PR #337.
- **The new move's text against #353.** #353's body agrees with batch 58's prose, its Touches line and its gate, word for word.
- **The edited `#342` body against the Moves table.** Its `Order:` line matches move 45's new `waits on` (34, 37, 38, 40, 41, 42, 44, 46).
- **Premises, checked against `origin/main` at 4d4a5161 and against `origin/295-backlog-move-38-the-temperature-baseline` (the head of PR #349):**
  - `routed_own_line_sql` is at `scripts/pcic_routed_lib.R:123`. No own-line test appears in `scripts/temp_baseline_traits.R` or `R/wet_station_snap.R`.
  - Move 38's `review-round3.md` finding 2 names 08MH141, 08KH006 and 08NM050.
  - `research/water_balance_method.md:250` lists 08KH006 and 08MH141 as side channels carrying under 20 %.
  - The frame keeps 209 stations (`data/checks/temp_baseline_frame.txt`).
  - On main, the placement file places NHG_01FW014 by leg "nearest" at 78.3 m. On the branch it is unplaced, with its reason.
  - The branch's `scripts/temp_loggers.R` takes `rg_snap_candidates` (5) from `scripts/station_regulation_rule.R`.
  - The series report shows no complete growing season at NHG_01FW014.
  - `tb_displace <- 10`.
  - The logger rule fixes `tbl_series_md5` (placement included) and `tbl_gauge_frame`.
  - `trait_code_files` in `scripts/segment_traits_lib.R` names `scripts/temp_baseline_traits.R` and `data/checks/temp_baseline_frame.txt`.
  - `data/checks/channel_temp_compare.txt` names frame df0de9be8a.
  - PR #350 is merged. PR #337 and PR #349 are open.
  - The frozen set holds 53 issues. Both #348 and #351 cite #295.
- **Touches paths.** All exist on PR #349's branch. Four of them (the logger rule, script, lib test and report) are absent from `origin/main`, but move 46 waits on move 38, which adds them.
- **Private facts.** None in the added lines. fwapg and knowledge are public repos, and no host, port or path appears.

## Findings

- **[severity: fragile]** planning/backlog.md:1240 — Batch 54's section still says move 45 uses "the baseline's frame and holdout as moves 37 and 38 leave them".
  - The same build edited #342's batch 54 "Why here" to "as moves 37, 38 and 46 leave them" (task_plan.md:82). It also added 46 to move 45's `waits on`, because move 46 may change the frame and the logger pool.
  - The backlog's batch section is the text `/planning-init 342` plans from, beside the issue body. The two now name different sets of moves as leaving the frame move 45 scores on.
  - The backlog copy is the stale one. Its sentence explains move 45's waits, and the Moves row it explains now includes 46.
  - Fix: make line 1240 read "as moves 37, 38 and 46 leave them", matching #342.
  - **Rule:** code-check.md "Written data outlives the fix"

/Users/airvine/Projects/repo/wet-352/planning/active/review-round1.md
