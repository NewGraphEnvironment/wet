# #292: mean annual discharge on link's minimal network (backlog move 35, batch 42, #279)

## Outcome

wet's annual pick is now documented as joining onto link's minimal network, and onto any network link cuts from the FWA, by `linear_feature_id`. The owner chose this at the plan gate (1a): a documented join plus a check script, no new stored data. The join is exact because link calls fresh's `frs_break_apply()` with `segment_id = "id_segment"`. That call shortens each broken row in place and copies its `linear_feature_id` to the pieces it inserts. The write-up is the subsection "On a network cut from the FWA (link's minimal network)" under `research/discharge_publish.md`'s "Postgres", measured by `scripts/discharge_network_join.R`. The main-stem fill stays in link. As decision 2a, NewGraphEnvironment/link#598 was filed for the minimal-network bundle that reads wet's discharge with the fill, which knowledge's retune needs. Drafting it showed that `default`'s method table puts every group on `cw`, so a bundle that changed only the two keys would fill almost nothing; the issue leaves that choice to the retune. Code review took three rounds. Rounds 2 and 3 each found a defect inside round 1's fix, all in sentences written from a picture of fresh's code rather than from its lines. Two passages found wrong twice were cut: the fresh release the carry dates from, and what `frs_break_apply()` does under its default `segment_id`. Review ended on an enumeration of every sentence the branch wrote.

## Measurement

From `data/checks/discharge_network_join_20260717.txt`, run against a local fwapg holding the 2026-10-24 build (wet b4bbc50, older than the live 2026-11-15 build) and link's minimal build (link 0.78.1, `cut-min`, fresh 0.52.0). Two runs were byte-identical, about 7 min each.

- **Part 1:** the annual pick is 4,532,843 rows, unique on the key. 374,598 of the FWA's 4,907,441 lines have no row, most of them construction lines (207,972 of edge type 1400). Zeros: 7,042 routed rows and 22,453 balance rows.
- **Part 2:** all 4,987,761 minimal segments carry a key that is an FWA line, on their own blue line, within the line's measures ± 1 mm. 8,295 have no row and 31,027 take a 0.
- **Wrong turn:** the first containment bound used the next FWA segment's downstream measure and failed 65,945 segments. Each one was a whole FWA line whose own upstream measure overshoots the next segment's start by about 1 mm. The bound became the higher of the two, and part 1 now measures those seams: of 3,124,152, 136,746 are more than 1 mm apart and one is more than 10 mm apart (a 35.65 m gap). The convention's "upstream measure misses the next start" holds in both directions.

## Evidence

`data/logs/292/discharge_network_join_run*` (main checkout).

## Owed

- Mark #279 done by hand once the owner says so (it was asked for at a plan gate in link, so its closing is the owner's), and edit its body to link the merged subsection.
- Comment on knowledge's retune issue (the open retune of its published flow thresholds on wet's discharge on the minimal network): a link to the merged subsection, the link bundle it needs (decision 2), and that a tuning on the live build is rerun after the blended build uploads.

Closed by: the pull request for branch 292-backlog-move-35-mean-annual-discharge-on
