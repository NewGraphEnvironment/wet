## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped, long lines cut at 600 to 900 characters), and "Documentation Staleness". The other 24 H3s not read.
- `code-check-r.md`: 8 of 136 headings read (long lines cut), 128 not. Read: a database driver's value; `vapply(USE.NAMES = FALSE)`; `match()` and NA; `unlist()` prefixes; `tolerance` is relative; `[[` on a named atomic vector; Postgres row order; `ifelse()` with an all-NA test.
- `code-check-shell.md`: none of 77. The diff has no shell.
- `code-check-spatial.md`: 7 of 101 read (a relation between FWA codes is not a place; FWA lookup area; FWA main flow; a name is not a key; a main stem's downstream end; `upstream_route_measure`; a coordinate stored as an attribute), 94 not.

index, diff and changed files read from file (the index by its headings; the staged files and commit 7908565c, which the diff joins, read in the tree)

## Findings
- **[severity: bug]** scripts/temp_loggers.R:51 (`checked`, NHG_01FW014 = 701170730), and with it inst/extdata/temp_loggers/nhg_15053907_placement.csv row `NHG_01FW014`, scripts/temp_loggers.R:11-12, research/station_water_temperature.md:79, and scripts/temp_baseline_loggers_rule.R "What was seen" ("moved ... to the streams they are named for"). The reason given for this correction is false, and the new segment is not the river the site is named for. The Nadina River does have a name on the Freshwater Atlas above Nadina Lake.
  - The named river is blue line 356363472, "Nadina River". It carries the name from its mouth to measure 81,496 m, about 14 km above the head of the lake. It enters the lake at measure 67,173 m (-127.1042, 53.9082), with 118 km2 upstream.
  - The segment chosen is on blue line 356362246, an unnamed tributary of 51 km2 that enters the lake by its own mouth (-127.0915, 53.9016). It is not the Nadina River at any point.
  - Why it was missed: `fwa_indexpoint()` returns the 5 nearest streams, which end at 361 m here. The named river is the 8th, 539 m away, and that nearest point is on its line through the lake. Its first segment above the lake (701166570, edge type 1050, order 5, watershed 9823778, on its own line) is 799 m away. So the name leg never saw the river, and "no name" was read off the five candidates.
  - What is not settled: the coordinates are nearer the tributary (329 m) than the river (799 m), so the atlas alone cannot say which stream the logger is in. The name says the river.
  - What it does: no score or outcome moves. The site has 301 kept days, so it drops as too short and cannot enter the shoulders line either. But `tbl_series_md5` locks the row, the locked text states the move as right, and any later correction is then an amendment. The owner's answer was also given on the 51 km2 figure.
  - Before registering, either place it on the river above the lake, or leave it unplaced with this reason. The first needs `checked` to accept a segment outside the five candidates, and watershed 9823778 added to the cut of upstream means (it is not there now); the rule's counts stay as they are. The second makes the counts 44 of 50 placed and 36 on order 5 to 8. Both move `tbl_series_md5`, the series report, the research line and the "What was seen" sentence. Which one is the owner's to say.
  - Inside an earlier round's fix: yes, the fix of round 3's finding 1. Round 3 itself called this site "the same error" as Glacier Creek without checking the name.
  - **Rule:** code-check-spatial.md "A name is not a key: `GNIS_NAME` matches features all over BC" (its snapping paragraph: compare the free snap with the one pinned to the named line)

No other finding.

## Checked and found right
- **NHG_01FW006 (Glacier Creek) is right.** 701178968 is 24.2 m away, order 5, 128.3 km2, unnamed on the atlas, and enters Nadina Lake; the site's point lies inside that segment's own fundamental watershed (10366167). This is the corrected site that can be scored.
- **The placement file is what the script writes.** `scripts/temp_loggers.R place nhg`, rerun in a scratch worktree against the local fwapg, gave the tracked file byte for byte. The commit moved only the placement lines of the series report; that report was not rerun, since it reads temperatures.
- **`tbl_series_md5`** equals `tbl_series_md5_of()` on the tracked files.
- **The counts under "What was seen"** hold for the file as it stands: 45 of 50 placed; order 3: 3, order 4: 5, order 5: 14, order 6: 15, order 7: 3, order 8: 5 (37 and 8, none on 1 or 2). Both new segments are on their watershed's own line, with both shares 1.
- **The cut of upstream means:** 282 watersheds, none twice, the earlier 280 unchanged, the two added ones present.
- **The reworded "Sites" list** matches `tbl_frame()`, tests and order both. The own-line test is this pool's alone: `scripts/temp_baseline_traits.R` has none, and `wet_station_snap()` accepts a gauge only by its drainage area.
- **The rest of the header against the lib:** inputs, distance, truth, the two pools, the run, the statistic, outcomes 1 to 3 and the lines printed beside them say what the code does. Apart from the sentence in the finding, none reads two ways.
- **Tests:** the rule and lib test files pass in the scratch worktree (35 and 132 results, none failed or skipped).

## Notes, not findings
- `research/temperature_network_model.md:53` still says 2 of the 45 placed sites are on order 1 or 2 and 35 on order 5 to 8. It is dated 2026-12-15, and the plan already revises that paragraph in a later phase.
- `CLAUDE.md` describes the placement as named stream, else nearest within 100 m, with no "checked" leg. The plan's `CLAUDE.md` item does not name that sentence.

## What this round ran that it should not have
A first test run used too wide a filter. It included `tests/testthat/test-wet_logger_daily.R`, whose live test reads one real Upper Bulkley site through `wet_temp_daily()`. I stopped the run when I saw this. Its last printed line is from the file before that one, but I cannot rule out that the live test had started. No temperature was printed or seen, and no logger site was fitted, predicted or scored. The scratch worktree is removed.
