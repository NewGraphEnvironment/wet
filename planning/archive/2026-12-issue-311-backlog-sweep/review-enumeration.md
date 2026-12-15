# The enumeration that ended the review of #311

Round 4 found a defect inside round 3's fix: round 3 wrote two commit dates in UTC beside the pass's own steps dated in
local time (the read, the Plan review and the park, all at 02:21Z to 02:36Z on 2026-12-13, written 2026-12-12). The
mechanism is a date restated from memory in the writer's zone, not read from its source in UTC. After round 4's fix
the candidate set was taken by construction: every date in the branch's added lines of `planning/backlog.md`,
`task_plan.md`, `findings.md`, `progress.md` and `review-plan.md` (the review-round files are their rounds' records),
extracted from `git diff 27dab75 --` by a regular expression, 48 dates in 25 distinct phrases. Each against its source:

| date | what it dates | source | verdict |
|---|---|---|---|
| 2026-10-03 (4) | `CLAUDE.md`'s archive figures | `CLAUDE.md` "measured 2026-10-03" | holds |
| 2026-10-06 (9) | the research file's first four sections; the two reports | the file's `**Verified:**` header; 488c62a9 and 72daec00, both 2026-10-06 UTC | holds |
| 2026-11-18 (1) | the owner's decision on sweep plans | an attribution, not checkable from this repo; reads as not false (round 3) | stands |
| 2026-11-25 (1) | the owner's PCIC wait | moves 24 and 25's state cells on main | holds |
| 2026-11-27 (1) | research headers verified since | the research files' headers | holds |
| 2026-11-28 (6) | PR #250's merge; 14b698e1 | merged 2026-11-28T01:46Z; committed 2026-11-28T00:49Z | holds |
| 2026-12-05 (5) | `R/wet_temp_daily.R`'s last change | 81c639c0, 2026-12-05T02:57Z | holds |
| 2026-12-07 (3) | the pass that filed #309 | that pass's name, the date its issue #305 was filed (2026-12-07T06:33Z) | holds |
| 2026-12-11 (2), 2026-12-11T23:16Z (1) | the last pass's go; PR #306's merge | e46b5fa2 2026-12-11T23:14Z; merged 23:16:41Z | holds |
| 2026-12-12 (4) | this sweep's name, in the titles | #311 filed 2026-12-12T15:43Z | holds |
| 2026-12-13 (7) | the read, the Plan review, the park | the claim at 02:21Z, baseline 364b5db9 at 02:36Z | holds |
| 2026-12-14 (4) | the resume; #312's filing; Phases 1 and 2 | this session; #312 at 00:12Z; 15599be2 at 02:44Z | holds |

Nothing in the set sits above its source.
