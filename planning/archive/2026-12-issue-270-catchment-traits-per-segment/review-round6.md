# Code-check round 6 (#270): 930a3e36 (comments, one research bullet) and f2a492d3 (the report at 930a3e36)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` ("A guard that fails toward pass" through "One fact derived twice"), `|` rows skipped. None of the standalone rules read.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: no heading read (the diff changes comments, one research bullet and a generated report; no code).

Read: `git diff 06a23448..HEAD -- . ':(exclude)planning'` (4 files), `scripts/segment_traits.R` (header, the build's point query at 216-230, the checks and report at 245-439), `scripts/segment_traits_lib.R` (status rule 116-158, checks 203-311), `research/catchment_traits_segments.md` in full, `data/checks/segment_traits_768876badf.txt` in full, CLAUDE.md's "Catchment traits on segments" paragraph, NEWS.md's first bullet, `planning/active/review-round5.md`, and the planning notes f2a492d3 added. Nothing run that writes.

## The 930a3e36 edits

- `scripts/segment_traits.R:13` "the air tree's SQL with the datum step pinned, trait_point_pipeline": true, the build's query passes `trait_point_pipeline` to `ST_TransformPipeline` (224, 229-230).
- `scripts/segment_traits.R:260-261` "the polygons' codes, shares and area read again from the province run's files": true, `codes_up` (275-279) reads `wscode`, `localcode`, `bc_fraction`, `coverage` and `upstream_area_m2` from each `upstream/<code>.rds`; the status check takes the shares from it (lib 287-289), the pairwise check the codes and area (324-325).
- `research/catchment_traits_segments.md:51`, the `no_value` arm reading the published traits: true (lib 294 reads `r[[k]]`, the parts as read back); "each row's stored shares are held to those files too": true (lib 299, `same(bcf, r$bc_fraction)`, `same(cov, r$coverage)`). Round 5's finding is closed.
- `tests/testthat/test-segment_traits_lib.R:2-3` "the checks that hold them to sources apart from the code that made them": true of the lib's checks (`trait_check_frame()` against the frame, `trait_check_pairwise()` against the caches and upstream codes, `trait_check_status()` against the apart query and upstream files, `trait_orphans()` against the run's polygon ids).
- `scripts/segment_traits.R:14-15` and `:259`: see finding 1.

## The report

- Every check line ends `-> pass`; no line holds `FAIL` (0 matches); every ` -> ` line ends in `pass`.
- Commit line names 930a3e36 (930a3e36a07cfbbcd6ce700484fdf05ebf381f69, equal to `git log -1 --format=%H 930a3e36`); HEAD differs from 930a3e36 only in this report and `planning/`, so no file in `trait_code_files` moved after the build.
- No host name, absolute path, user name, clock time or date (grep for `/Users`, `/home`, `/private`, `/tmp`, the host labels, `HH:MM`, `YYYY-MM-DD`, `local`: no match). The live-build line names only the public manifest URL.
- Numbers quoted elsewhere, each equal to the report: status counts all segments 369,217 / 96,431 / 60,872 / 0 / 4,380,921 and main-flow tree 2,941 / 65,634 / 60,872 / 0 / 4,380,921 (research table); measured-apart 2,941 and 65,634; 209 kept stations, 206 `own` and 3 `other_line` (research, CLAUDE.md, NEWS); 15,084 pairwise values, largest 1.14744e-14 (research 1.1e-14); frame largest 1.09137e-14 (research 1.1e-14); 2,000 points, largest 9.23706e-14 (research 9.2e-14); 246 parts, 4,907,441 rows, 326,710,801 bytes (research 327 MB); 94 polygons above 1, largest glacier 1 + 8.88e-15 (research 8.9e-15); 3,245,453 polygons (research "3.2 million"); 4,510,368 tree segments minus 2,941 = 4,507,427 (research 24).

## Findings

- **[severity: fragile]** `scripts/segment_traits.R:14-15` and `:259` (with the report heading the script writes, `data/checks/segment_traits_768876badf.txt:288`, and `research/catchment_traits_segments.md:46`) — The new header says the build "checks the parts read back from disk against sources apart from the code that made them (research/catchment_traits_segments.md says what each check shares)", the section comment says "the checks, on the parts as read back, against sources apart from the build", and the report heading says the research file "says what each shares with the build". Two of the six report checks have no source apart from the build and are not in the research file at all: "each polygon carries one set of traits over every segment that reads it" (`chk_shared`, 337-339) reads only `back`, a consistency check within the parts; "one segment from every part, through wet_segment_traits()" (`chk_one`, 315-320) holds the reader's output to `back` itself. The research section's opening (46) says every check "compares them with a source apart from the code that made them, except where a bullet says what it shares", and its bullets (48-53) cover the frame, pairwise, row-count, status, point and repeat checks only, so for these two the pointer the heading and header give leads nowhere and the opening's universal is false. Round 5's enumeration listed both as "consistency within the parts" and "reader vs parts" without flagging the research opening. Either add a bullet for the two (what each holds and that neither reads an outside source), or narrow the header, section comment and research opening to the checks that do compare with an outside source.
  - **Rule:** code-check.md, A guard that fails toward pass ("A comment stating a property is an unexecuted claim ... execute it over the population it quantifies over"); code-check.md, A guard's scope, escape hatches, and remedies (a restatement's universal quantifier, executed against each member)

- **[severity: fragile]** `research/catchment_traits_segments.md:5` — The Status line still reads "built for the province at wet d577d6da (twice, byte-identical), every check passing", while the file's own "Produced by" names `data/checks/segment_traits_768876badf.txt`, which f2a492d3 replaced with the report from builds 4 and 5 at 930a3e36 (line 3). A reader following the pointer finds a different commit from the one the Status names. The values did not move (parts md5 `e03da9dd…` both times, per `planning/active/findings.md`'s new section), so only the commit and the build pair are stale. Name 930a3e36 (builds 4 and 5, byte-identical) in the Status.
  - **Rule:** code-check.md, The probe is broken before the world is ("Write the numbers last, against the final tree, and re-measure when a fix lands after the prose"); code-check.md, Written data outlives the fix ("When a derived value changes, enumerate every artifact quoting it")

## Triage (the session)

- Finding 1: fixed in research/catchment_traits_segments.md (a bullet for the two self-consistency checks, so the opening's "except where a bullet says what it shares" holds). The comment at scripts/segment_traits.R:14-15 and :259 and the report heading point to that file for what each check shares, and now resolve; they are accepted as worded, since any edit to scripts/segment_traits.R stales the built tree (it is in trait_code_files) and would need two more builds.
- Finding 2: fixed (Status names 930a3e36).
