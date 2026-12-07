# Code-check enumeration, Phase 1 (#296), 2026-12-07

Round 4 found two defects inside round 2's fix, and named the mechanism: a check held to a token that the case it must reject also satisfies, never run against both outcomes. So the loop ends on this enumeration, not on a quiet round.

The set, by construction: every refusal the Phase 1 diff adds (`git diff --cached -- scripts/ | grep -E '^\+.*(stop\(|stopifnot\(|air_check_line\()'`, 16 lines), plus `air_check_points()` and the two new tests that guard a property. Each is run once on the input it must refuse and once on one it must pass; the harness ran the compare script's own function definitions, taken from the script by `parse()`, against scratch copies of the set-aside tree (manifest edited, one part replaced; the set-aside itself untouched).

| # | guard | must refuse | must pass | evidence |
|---|---|---|---|---|
| 29 | usage: one existing manifest | no argument: refused | the set-aside manifest | run; harness |
| 39 | `git show` status read | a missing revision: refused | `ee38c4e`'s report | harness |
| 44 | a report with a FAIL line (round 4) | a FAIL line: refused | the committed report (0 FAIL lines) | harness |
| 46 | one `tree parts md5` line | two lines, none: refused | one line | harness |
| 53 | digest equals the report's | another digest: refused | the set-aside, 97d7eeea | harness |
| 56 | the manifest's point label (round 2) | unpinned tree as new; pinned label as set-aside; no label: each refused | set-aside "midpoint"; pinned label as new | harness; and the real run before the rebuild stopped here, writing nothing |
| 59 | a segment_cell part listed | a manifest cut to no segment_cell part: refused | the set-aside | harness |
| 63 | parts verify against the manifest | one part's bytes replaced: refused | 246 of 246 verify | harness |
| 105 | the six columns present | a column dropped: refused | the fixture | harness |
| 106 | ids present and unique | a repeated id, an NA id: refused | the fixture | harness |
| 108 | the same segments | one id changed: refused | rows reordered | harness |
| 111 | no segment changed group | a group changed: refused | rows reordered | harness |
| 113 | no NA point | an NA point: refused | the fixture | harness |
| 273 | sampled geometries are one line | a MULTILINESTRING: refused | LINESTRINGs | harness; round 2: all 2,000 sampled province segments are LINESTRING |
| 276 | one sf point per line | not reachable: `st_line_sample(sample = 0.5)` returns one point per LINESTRING, which 273 has already required; kept as an invariant | 2,000 | round 2's replay |
| 307 | the build's point check line, FAIL stops the build | the unpinned tree's points: 37 of 2,000 differing, largest 1.88e-5 degrees (round 2's replay on the built tree) | the pinned SQL: 3,000 LFRA segments differing 0 (largest 7.8e-14); round 2's 2,000 sample, 8.5e-14 | findings; round 2 |
| lib | `air_check_points()` | a 2.3e-5 move, a missing id, an NA (the NA case first returned NA, fixed): each 1 differing | equal points; a 5e-8 move | `test-air_publish_lib.R`; round 3's mutations (NA arm dropped, x only, y only, loose tolerance) each red |
| test | the SQL parse test | `ST_Transform(`, `st_transform (`, `ST_Transform  (`: matched | `ST_TransformPipeline(`: not matched | regex run on the four strings; round 3 |
| test | the code-list derivation | `scripts/segment_traits_lib.R` absent from `air_code_files` while sourced: the derived set differs | with it: passes | `test-air_publish_lib.R` |

Removed in round 4's fix: the refusal of equal digests, which the point labels already make redundant and which would refuse a correct comparison on a database without the HARN grid (byte-identical parts).

Recorded, not a finding (round 4): the point label holds `trait_point`, the description, not `trait_point_pipeline`; an edit to the pipeline alone keeps the label. The upload guard catches that edit through `air_code_files`, and the new tree is held to HEAD's committed report, which names the build's commit.

Nothing above sits short of its source of truth: the enumeration ends the Phase 1 loop at four rounds.
