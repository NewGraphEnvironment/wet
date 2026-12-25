## Checklist read

- index: R and shell parts read from the index file, in full; python part in full; spatial and general parts from the project instructions' copy of the same index
- code-check-python.md: not opened (no Python in the diff)
- code-check.md: prose of 13 of the 14 H3 under "## Mechanisms", each from its start to about 30 to 60 lines, table rows skipped, some cut by the output limit ("Zero-length, empty, and unset" only its opening; "Written data outlives the fix", "Serialization loses meaning silently" and "One fact derived twice" reached by heading or first line only); every other H3 by heading only
- code-check-r.md, first 15 to 45 lines each: a database driver's value; `sort()` and `order()` collate; `match()` treats NA; `expect_false(identical())`; Postgres row order; `clusterApply()` returns NULL; `ifelse()` with an all-NA test. The rest by heading only
- code-check-spatial.md: main flow edge types; lookup area follows codes; codes are not a place. The rest by heading only
- code-check-shell.md: by heading only (no shell in the diff)
- index, diff and changed files read from file (index: in part, as above)

## What was run

- `trait_check_frame()` on three made-up stations (one in the case, one of the same polygon outside it, one off its line). Right rows: differing 0. `area_source` as polygon, NA or junk at the listed gauge: 1 each. mainflow_tree or NA at another: 1 each. The column absent: 3 (every station). A row absent, or all NA as the reader returns a missing segment: 10, every field.
- Tests, one file at a time: segment_traits_lib 165, segment_area_compare_lib 29, wet_segment_traits 34 assertions; no failure, error or skip.
- Read only: the build script, the count script's diff, the compare script and its lib, the loader, the reader, the crate 0.27.0 schema as installed, the help, research, NEWS and CLAUDE.md changes. No build, database query or count rerun.

## The last two commits

- The new comparison can fail on a wrong published mark and does not fail on the right build: `via$area_source` is character (the reader coerces it), `want$case` is a plain logical with no NA, and the three `other_line` stations read `polygon` in the build and are outside the case in the check. It and the case check count once together, so 10 comparisons a station still holds.
- The report label ("polygon, eight traits and area source") is now true of what the check reads.
- The three rewordings of the flow caveat (NEWS.md, research/discharge_publish.md, the count script's report header) agree with the count report: the balance's flow, and routed PCIC's runoff_mm, use the polygon's area; routed flow does not.
- The other changes in the two commits are line wraps, and `wet_db_load()`'s sentence, which matches the code: it stops inside the transaction before any delete.

## The mechanism, walked (a statement or guard wider than what it rests on)

Checked again: the help's shares (two thirds, one in seven), 4,053 / 1,773 / 362 / 812, the 53,833 / 52,280 / 1,553 line and its two md5s, the research file's 15 and 377, 788, and the two narrower rules' counts, against the tracked count report and findings.md. All hold. The shared-polygon check leaves out only `log_area`, only on marked rows, and the area check covers those. The compare script trusts the mark for which rows may move, and says so; the area check is what holds the mark. No place found that it still reaches.

## Findings

## Clean

No issues found.
