## Checklist read

- index: every heading; the first sentences as `CLAUDE.md` prints them, except for the rules it leaves out, whose headings alone were read
- `code-check-python.md`: in full (11 headings)
- `code-check.md`: the prose of all 14 H3 headings under "Mechanisms", table rows skipped; "Documentation Staleness"; the start of "An assertion that matches an interpolated value cannot see the claim around it"; the other rules that stand alone, "Security" and "Spreadsheets and PDFs" by index only
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's" and "A relation between FWA watershed codes is not a place"; the other 101 headings by index only
- `code-check-r.md` (142 headings), `code-check-shell.md` (79): by index only; the diff adds one Python script and prose, and no R or shell call

index, diff and changed files read from file

## Clean

No issues found.

No member of the set is false, under a reachable answer or moment, in a way that would mislead a build or an answer. Five are looser than their facts, one of them half false under one answer; they are listed below with the reason each is not a finding.

## The enumeration

**How the set was built.** A script took every line `git diff origin/main...HEAD -- planning/backlog.md` adds (148 lines), joined wrapped lines, and split them at sentence ends, at the ` · ` marks and at table cells. No word filter; nothing left out. **149 members.** Each was given its source, its gate answers, its moments and, where it counts or names a set, the code's definition. The set was built and checked against its sources before the earlier rounds' findings were read; the verdicts were written down after.

| verdict | members |
|---|---|
| held | 107 |
| held on the branch's own record or an issue, not measured again | 6 |
| loose, no consequence for a build or an answer | 5 |
| label or heading, no claim | 31 |
| false with a consequence | 0 |

67 members depend on a gate answer (45) or a moment (40); some on both.

**The five loose members.**

| line | words | under which answer or moment | why it is not a finding |
|---|---|---|---|
| 2035 | TaiESM1: "Its own rows can be added by a later upload; an ensemble published without it would then change." (**round 3's wording**) | the ensemble alone: the first half is false, since no model's own rows are stored in that form | the second half is the whole consequence there and is stated, so the owner is not told that leaving it out costs nothing. True in full where models and an ensemble are published; the second half is empty where only models are |
| 1936-1938 | "a new source needs a rule per scenario or the historical read breaks" | a dataset beside, or a tree of its own: a rule per dataset does it, since `wet_segment_sources()` is given the dataset | the edit is in the same function either way, and a plan that adds the source meets it |
| 1981 | "631 million rows", "105 million, one row a pathway" (**round 3's wording** in part) | rows off their polygon's own line left out: about 1.2 % fewer | the comparison between the two is unchanged; #398 says the count includes them |
| 1923 | mean flow "on the Fraser's 1,012,101 segments" | none | 102 of them have no value; the Verified paragraph gives 1,011,999 |
| 2064 | #332 "is one more column of the side table" | none | the rule also takes one more name, by a dated amendment, as `CLAUDE.md` says |

**Members that depend on a gate answer.** "Own condition" means the sentence names the answer it holds under.

| line | in a few words | answer | verdict |
|---|---|---|---|
| 412, 2012 | waits on the job run, or the answer not to run it; then back to a pass | the fork's job | held, own condition |
| 489 | the gate cell; one form, one release, one loader and reader change | every one | held: several periods alone need the loader and the reader changed |
| 1924 | no answer needs a request to PCIC; 2071–2099 is one accumulation a run | period, statistic, coverage, change | held: all from kept files; `n_cached == 60L`, two files a year. At once with batch 70, the Fraser still needs none |
| 1927 | the segment step runs once the form is chosen | every one | held |
| 1938 | several models need the reader, and the loader if each has a default | each model or the ensemble | held, own condition |
| 1941 | 33 GB beside them, a new digest, the Gosnell reports run again | in the published tree | held, own condition; 33.43 GB |
| 1943, 1945 | a tree of its own avoids both, and shares nothing with move 53's upload | a tree of its own | held, own condition; the delete lists the published tree's prefix alone |
| 1946, 1947 | move 53's or 54's upload would delete the parts; this one goes after move 53 | in the published tree | held, own condition; at once, lines 1964-1966 place the upload |
| 1955 | the edge counted here, nothing withdrawn later | the edge, either product | held |
| 1957 | each change is within one run | change published or not | held |
| 1964, 1966 | at once: #398 stays open; the years told to the fork | at once; either last period | held, own condition |
| 1969 | Touches | where they go | held: each conditional group names its answer; every path exists or is "a new" and absent |
| 1973-1975 | where the scenarios go, and what each costs (**round 3's wording**) | both | held, own condition |
| 1979 | 2070–2099 shares 2070; 2071–2099 averages 29 years | both stated | held |
| 1981, 1983 | the ensemble alone hides the spread; which statistic (**round 3's wording**) | the ensemble | held, own condition: `so_ensemble()` gives the median, lowest and highest |
| 1984 | which row is the default | models or ensemble | held; a question with one answer if the ensemble is alone |
| 1986 | a column rewrites every historical part and every loaded table | a change as a column of today's dataset | held, own condition: the part writer refuses columns that are not the schema's, and the loader a table with other columns |
| 1989 | 12,248 segments off their polygon's own line (**round 1's wording**) | none | held: a value and `!own_line`, the same in all 48 run-periods |
| 1991 | 5,239 segments, covered depth or total mean | both stated | held: a value and `coverage < 1` |
| 1993 | which product takes the edge | asks it | held; see the count below |
| 1994 | alone, or at once with batch 70 | both stated | held |
| 1996 | the upload's undo | where they go | held, own condition; batch 70's upload has its own line |
| 2011 | a last period built early is built again "if it settles on others" (**round 2's wording**) | the last period | held, own condition |
| 2011 | 1981–2010 is built for every run | change published or not | held: the baseline is needed either way |
| 2014-2018 | the three answers owed in the fork | the fork's own | held: as #399 and the fork's issue give them |
| 2022 | measured before the second half is published | at once: neither is second | held: measuring before either satisfies it |
| 2023 | one fwapg run named, and the stop | the source's name | held: a new published source leaves the fwapg filter at one row |
| 2025 | "Where the Fraser's parts are already published", its upload holds them (**round 3's wording**) | alone or at once, either tree | held, own condition |
| 2034 | TaiESM1 inland, "if the fork made its runs" | the fork's own | held, own condition |
| 2036 | the undo "depends on batch 69's answers" (**round 3's wording**) | every one | held |

**Members that depend on a moment.**

| line | in a few words | moment | verdict |
|---|---|---|---|
| 328-337 | the archive, the air cube, the claims, the forks, the searches | when read | held, dated; the fork has one open pull request, on neither issue |
| 1931-1933 | what the published schema names and asks | before the crate release this batch takes | held at v0.28.0 |
| 1940 | the publish script writes the historical scenario alone | before this batch changes it | held |
| 1945-1947, 1974 | the order with move 53's upload | before it, after it, after move 54 | held; the wait is spent once move 53 has uploaded |
| 1949 | run with `WET_HYDAT_RELEASE=20260717` (**round 1's wording**) | before, between and after the refit's two pull requests | held: `wb_release()` reads the setting first. If the newer release is not accepted the pin stays and the setting changes nothing |
| 1950, 1952 | the bundle made again, and an uncommitted one refused (**round 1's wording**) | after the second pull request, and after move 54, which makes it again too | held; the remedy is the same for both |
| 1953 | rule 5's report is not made again | moves 53 and 54, batch 70 | held: move 53's plan keeps the scenario work on July's record, and no open batch's Touches names it |
| 1924 | the kept accumulations stand | moves 53 and 54 | held: neither edits a file in `so_code_files`, or the polygons |
| 1955, 1993 | the edge's count | before or after move 54 | held: the mend changes a segment's share, not the outlet it has |
| 1966 | the years told to the fork | before it builds a later period | held: the fork's issue says to build none until then |
| 1969 | "the publish report under the release then shipped" | either side of the refit | held, own condition |
| 2004 | the fork "has tried none" | when read | held |
| 2007, 2009 | batch 68's rule; a run built before the mend is built again | before and after the mend | held |
| 2023 | one fwapg run named | after batch 69 | held |
| 2066-2068 | #401's rule before the 2026 air, the scoring after it (**round 3's wording**) | before the end of February 2027 | held |
| 2072 | #330 "once move 23 has scored the network" | move 23 | held, own condition |

**One count worth having at batch 69's gate.** Read today from the stored weights, the lookup and the polygons, with the domain by the sub-basin's number as `domain_of()` gives it: three segments disagree at the Fraser's edge. Two have a polygon in the Fraser's basin and an outlet in another domain; one is outside the basin with an outlet in the Fraser's. The question (line 1993) is true as written and asks for the count.

## The copies

- `backlog_edits.py` over `origin/main`'s file, with the two stand-ins replaced, is byte-identical to `planning/backlog.md`. Run on the finished file it refuses and writes nothing.
- #406 and #407 hold the text of batch sections 69 and 70 byte for byte, compared by script; what else they hold is the umbrella head, the reason, the waits and the member table.
- #398, #399, #401 and the fork's issue on the CMIP6 runs were read in full. No sentence in them contradicts the file.
- `planning/active/task_plan.md`, "For the owner to know", still says a last period built early is built again without "if it settles on others". It is the report as it was parked, and the file and the fork's issue are right, so it is noted and not a finding.
- Private text: the added lines were searched for home paths, machine labels, network addresses and ports, credentials, helper scripts and other repositories' names; nothing to report.

Not measured again: the 154 stations with a whole 2026 season, the air cube's delay, the province's archive header (no request made to that host), the research files the check flags, and the 40 of 209 stations covered in full.
