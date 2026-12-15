## Outcome

The backlog pass of 2026-12-04, built on 2026-12-05 and 06, places every open issue in a move again. It adds seven moves and eight batches and closes nothing:
- move 34 (#291): batches 39 and 40, the diagnostics and the article bundles on the blended build;
- move 35 (#292): batch 42, discharge on link's minimal network;
- move 36 (#293): batch 43, archived planning wording;
- move 37 (#294) and move 38 (#295): batches 44 and 45, the temperature baseline rerun on the screened fill and on the logger pool;
- move 39 (#296): batch 41, the air tree's segment point;
- move 40 (#299): batch 46, GEOGLOWS scored at the gauges, which is move 29's second pull request.

Most of the work came after the go. Four moves merged or went in flight while the pass was open:
- move 32 merged (PR #287);
- move 31 merged (PR #289);
- move 28 merged without its upload (PR #288);
- move 33 was already built (PR #290);
- move 29 split into two pull requests (PR #298, and #297).

Each left members open in a ticked batch, or made one of the pass's folds wrong. The owner placed them, and chose the order of the moves that share `CLAUDE.md` and `research/README.md`: 36, then 34, then 37 and 38, then 40, with move 33 rebasing after all of them.

What was learned is that a pass's text is a snapshot. The pass read the state of other moves once, at the park and the go, and wrote each fact it changed only where it was editing at that moment. The copies of that fact drifted from the live world: sibling batch text, the waiting move's umbrella body, and the waited-on move's list of waiters. One issue body (#280) was edited from a copy fetched hours earlier, which erased the plan-gate decisions that move 33's session had written in between. It was restored from its edit history. A body is now re-read just before each edit.

## Measurement

- **Frozen set:** 47 open issues. All 47 are placed, and the coverage check over the live open list (51 issues) also reports nothing unplaced except this sweep's own issue. #297, filed during the pass, was placed on the owner's word.
- **Members left open in ticked batches:** five frozen issues were left open by moves that merged during the pass (#249, #263, #44, #276, #253); this pass placed them.
- **The code review:** seven rounds. Round 1 and round 2 each found a defect inside an earlier fix. Rounds 3 to 7 rebuilt the set that mechanism reaches by construction: 91, 98, 138, 144 and 178 places. Round 7 was clean, including a simulated tick of #267 (PR #298's merge) that keeps every wait the owner ordered.
- **Public-text scan:** the scan of the backlog file and the umbrella bodies came back clean. Its only hits were in the plan files, where it reads this repository's own check-report file names and branch name as a project slug.

Closed by: the pull request for branch 286-backlog-sweep-2026-12-04
