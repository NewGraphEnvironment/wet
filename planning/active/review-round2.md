# Code-check round 2, branch diff at 1bf4f8fc (#420)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check-r.md`: read "A database driver's value is not a base R type — and it fails twice"; "RPostgres can commit nothing and still return TRUE"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A CTE used once can re-run for every outer row"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are". 10 headings; the rest not read.
- `code-check-shell.md`: no section read (the diff adds no shell).
- `code-check-spatial.md`: read "A point on a polygon edge can test outside on arm64 and inside on amd64"; "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence"; "FWA `upstream_route_measure` misses the next segment's start"; "FWA main flow is not edge type 1000 alone"; "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place". 6 headings; the rest not read.
- `code-check.md`: the prose of all 14 headings under Mechanisms, tables and evidence blocks skipped, and "Documentation Staleness"; the other sections not read.
- index, diff and changed files read from file

## What each cache's token covers

| cache | token is made from | what the guarded code reads that it leaves out |
|---|---|---|
| `annual_<10>.parquet` | the discharge tree's parts digest and the query | nothing that can go stale: the parts are verified on both sides of the read |
| `scenario_segments_<10>.parquet` | the scenario tree's parts digest, the query and the keys of the parts read | nothing that can go stale: verified on both sides of the read |
| `measured/<group>_<10>.rds` | the group's streams in a river polygon and those polygons' banks (id, edge type, waterbody key, geometry), the query, the side channels asked for | 15 segments of type 1250 whose waterbody is not in the river polygon table. The query measures them and the md5 does not hold them. One of the 15 (706794296, DUNC) has banks and so a width in the cache. One main-flow segment; not listed as a finding |

## Findings

1. **[severity: bug]** scripts/side_channel_flow.R:408-413 and 490-492, data/checks/side_channel_flow.txt:125-126, and its copies: research/water_balance_method.md:268, research/discharge_publish.md:154, CLAUDE.md:35, NEWS.md:3, planning/active/findings.md:64. Inside round 1's fix (the `whole` count and its sentences). "Cannot be the channel's own flow" is not true of every segment counted, because the river's flow is not always a ceiling. `whole` counts a side channel whose routed flow is as much as, or more than, that of the nearest main-flow segment of its code. That segment can sit above the place where a stream joins through the side channel, or kilometres away, and the side channel then rightly carries more than it. I recomputed the province from the database and the kept annual rows, and got the report's 7,889, 854, 8,691 and 52 exactly. Of the 7,889:
   - 373 have streams entering whose routed flow is already as much as the river's or more, so the stated floor is at or above the stated ceiling. 321 of them are counted only because of `whole`. Their river segment is a median 669 m away, and up to 3 km at the 90th percentile.
   - 53 read, within 1 %, exactly what enters them. Segment 702885401 (SETN) reads 17.285 m3/s and 17.285 enters it, but it is counted as impossible because the nearest main-flow segment reads 16.597.
   - Of the 2,519 above the river's flow, 368 are no more than the river's and the entering water together.
   So the 8,691 and the 19 % are too high by at least 321, and the word "cannot" is wrong for those. Count `whole` only where the entering flow is known to be under the river's, or hold routed to the river's plus what enters, and restate each copy.
   - **Rule:** code-check.md "A proxy is not the property" ; code-check-spatial.md "A relation between FWA watershed codes is not a place"

2. **[severity: bug]** research/water_balance_method.md:268. Inside round 1's fix. "On the rest nothing here can tell: a right value lies between the two, and so do these." The rest is 37,190 segments, and the sentence is not true of all of them. 1,555 have no routed value at a river's segment, so there is no upper figure to lie under. 11,202 have no stream entering, or none with a known flow, so there is no lower one. 22,387 lie between two known flows, and 1,978 more are zero where zero enters. The first half fails too where the entering water is more than the river's flow (finding 1): no value lies between them there. Say how many lie between, and that the others have nothing to be held to.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** research/catchment_traits_segments.md:47. "Those are the ones where new water joins. Another 30,346 have only the segment above, whose flow they pass on." At 792 of the 30,346 (547 side channels, 245 connectors) two segments drain straight in, both off their line, so two flows join there and neither segment's flow is simply passed on. `scf_enters()` puts any `above > 0` in this class, whatever the number. A reader using this to decide where a network model needs a flow is told that no water joins at 792 junctions. The report's own wording (line 64, "it only carries on what is above it") holds; its column name, "only the segment above", reads as one.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** scripts/side_channel_flow.R:425 and 560. A trial without KLIN stops with an error after all its work and writes no report. The gauge's segment is looked up in the groups measured, so `s1` is a row of `NA` and `if (!s1$on_tree)` fails: "missing value where TRUE/FALSE needed". Run here with `WET_SCF_GROUPS=QUES`: every check passed, then it died in the report section after 2 min 25 s. The header and CLAUDE.md offer `WET_SCF_GROUPS` for any groups and say only that the province's counts and md5s are skipped. Print the gauge's estimates only where its segment is among those read, or refuse a trial without KLIN at the start.
   - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

## Checked and found right

- The tracked report is the one this code writes: its fixed text matches line by line, and a separate recomputation gives the same routed counts and the same split of the tree (34,545, 30,346 and 743).
- Round 1's other fixes hold: the "both zero" column, a width counted once (39,632, 3,352 and 36,280 agree with the table of estimates), the verified scenario read, and the widths of 200 pairs measured again from the database.
- Every other number the diff adds to the research files, NEWS, README and CLAUDE.md traces to a report line, sums and percentages recomputed: 2.1 %, 24,184 and its four parts, 72,242, 5,284 of 6,514, 3,515, 34.8 %, the width quartiles, 26,981 of 36,280, and the gauge's 4.7, 6.9, 1.3, 10.6, 1.0, 1.2, 1.4, 25 and 10 %.
- The lookup has one row a segment, so no join repeats one.
- `test-side_channel_flow.R`, `test-worker_exports.R` and `test-publish_own.R` pass from the source tree.
- Searched the added lines for home paths, host names, private repository names, session links and credentials: none, but for the database's default login, which the neighbouring scripts carry too.
