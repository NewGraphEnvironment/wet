# Code-check round 5, the merge of main and what followed it, 55f98d74 to 03178d30 (#420)

## Checklist read

- The index: the headings of `code-check.md`, `code-check-r.md`, `code-check-shell.md` and `code-check-spatial.md`, not each rule's text.
- `code-check.md`, in full: "A guard that fails toward pass", "Written data outlives the fix", "One fact derived twice", "Documentation Staleness". The other sections were not read in full.
- index, diff and changed files read from file

## Findings

1. **[severity: bug]** research/discharge_publish.md:30 — "The articles' bundles, and the reports that read the published tables, still stand on that build or an earlier one" ("that build" is the one of 2026-12-27). Main's sentence was true on main. It is false on this branch: `data/checks/side_channel_flow.txt` reads the published tables and now stands on the live build (parts md5 `fad07524...`, built 2027-01-01). The same file cites that report at line 162 for what the tables hold, so a reader who follows line 30 takes those counts for the replaced build's. The sentence needs this report as its exception.
   - **Rule:** code-check.md "Documentation Staleness"
2. **[severity: fragile]** research/water_balance_method.md:13 — "Only the reports the refit wrote describe the shipped fit: those with `20261019` in their name, and `wb_province_run.txt`." The same claim in other words. `side_channel_flow.txt` was made on the tables published from the shipped fit and on HYDAT 20261019, has no release in its name, and is the source of the #420 bullets in this section (lines 279 to 287). By the sentence's test a reader files it with the reports of an earlier day. The paragraph's list of reports on July's fit does not name it, so nothing there says it is one of those; the word "only" is what fails.
   - **Rule:** code-check.md "Documentation Staleness"

## The set

The resolution, each file against both parents and the merge base:

1. Lines either side added since the merge base 8f31e28b and missing from HEAD, over every changed text file but the report: six, each replaced on purpose (the count 26,981 in two files, both sides' README row for the water balance, the script's scenario line, a comma in the publish list). Right.
2. Lines either side removed and present again in HEAD: three code lines and a release pin in two test files main rewrote, all in main's own version too. Right.
3. NEWS.md: this branch's bullet under `# wet (development version)`, above `# wet 0.19.0`; main's entry whole. Right.
4. DESCRIPTION and CITATION.cff: identical to main's. This branch changes no version. Right.
5. research/README.md, water balance row: main's figures (27.4 %, 30.5 %, 315 gauges, #389, #393) with this branch's last clause. Right.
6. research/README.md, catchment row: this branch's, which is main's plus one clause. Right.
7. research/README.md, discharge row: main's. Right.
8. research/discharge_publish.md, first two bullets of "The rule": main's. Right.
9. research/discharge_publish.md:162, the third: main's sentence, then this branch's. Right.
10. research/discharge_publish.md:30, main's sentence on which build reports read: finding 1.
11. research/water_balance_method.md:278, "called the line's own water here until #420": replaces main's "Routed there is the line's own water". Right.
12. research/water_balance_method.md:288, the gauges: main's figures. The sentence on 08KG003, 08MH141 and 08KH006 is gone. Right.
13. research/water_balance_method.md:13, main's sentence on which reports describe the fit: finding 2.
14. scripts/discharge_publish_own.R: parses, 120 files, none twice, all present. Right.
15. CLAUDE.md: main's entries whole, this branch's entry whole, and they do not contradict. Right.

The three gauges, and what is said of side-channel gauges:

16. Text of this branch that still puts the three on a side channel: none outside the plan's own record. Lines 260 and 262 of the water balance file, main's, say they moved. Right.
17. research/station_temperature_fill.md:116 and 308 and the kriging test: the temperature frame's older places, which main's station_snap.md keeps too. Right.
18. "One gauge measures a side channel" (08GE001) against main's station_snap.md, where it stays off its river's line as "a channel by name": agree. Right.

The report at HEAD against the one at 55f98d74, every changed line:

19. Discharge parts md5 and build time: the live build's, by data/checks/discharge_publish_20261019.txt:74. Right.
20. HYDAT 20261019: the shipped release. Right.
21. Scenario parts md5: unchanged, and the one data/checks/scenario_publish_20260717.txt:72 names. Right.
22. Side channels, 1,009 to 1,004 with none or zero entering, and 2,724 to 2,729 under 0.5: moves together. Right.
23. Waterbody connections, 325 to 323, and 814 to 816: moves together. Right.
24. All, 1,386 to 1,379, and 3,948 to 3,955: the sums. Right.
25. The water entering over the river's flow, its two lowest percentiles: quoted in no text. Right.
26. The spread, 3,215 to 3,216 and 13,772 to 13,771. Right.
27. 08FE002 beside 08FE003, 639 to 647 months: quoted in no text. Right.

The report's numbers in the text, each against HEAD's report:

28. 96,431; 65,634; 24,184; 72,242; 7,313; 61,606. Right.
29. 2.1 % of the segments with a polygon: 96,431 of 4,538,224. Right.
30. 34,545 as 28,774, 5,677, 93 and 1; 30,346; 792; 743; 30,797. Right.
31. 24,184 as 15,723, 2,671, 5,784 and 6. Right.
32. 44,315 as 36,265, 5,370, 2,519 and 161. Right.
33. 31,697 as 28,013, 722, 854 and 2,108. Right.
34. Connectors: 6,514; 5,284; 3,515; 3,956 of 6,566; 1,777; 5,150; 3,008. Right.
35. Widths: 21,432 (34.8 %); 21 % to 43 %; 6 % to 37 %; 0.9994 on 185,157. Right.
36. 26,980 of 36,280: 13,771 and 13,209, of 39,632 less 3,352. Right, in both places that quote it.
37. 26,981 left anywhere: only in the earlier rounds' review files, which are records. Right.
38. 08GE001: 4.7 %, 6.9 %, 1.3 %, 10.6 %, 1.0 %, 1.2 %, 1.4 %, 25 %, 10 %. Right.
39. NEWS.md: "mostly differ by ten times or more where there are two", 26,980 of 39,632; 1.2 % to 25 %. Right.
40. CLAUDE.md's "Found": 34,545, "mostly over twice" (5,284 of 6,514), no estimate near at 08GE001. Right.
41. "The scenario tree has no row for any of them": 0 in the report. Right.

The archive README's new paragraph:

42. "5 side channels and 2 waterbody connections now have a flow above zero entering": the walk run on both builds' kept rows gives those 5 and 2, and none the other way. Right.
43. "one side channel falls under a tenfold spread": the net change in the report. Right.
44. "no other count quoted here moves": each count in the README is the same in both reports but the one it corrects. Right.
45. "replaced the live flow tables on 2027-01-02": the live manifest was written at 15:52 UTC that day. Right.
46. "hours after the first report": about an hour and a half after the commit that first held it. Loose, not a finding.
47. "it now takes the newest tracked one": the script does. Right.

The script:

48. No tracked scenario report: the list is empty and the script stops with its own message. Git failing gives the same empty list and the same stop. Right.
49. Several: sorted by name, newest release first, whatever the locale. Right.
50. The newest does not name the live digest (a build not uploaded, or an upload not committed): `live()` stops and names both. It does not fall back to an older report. Right.
51. A report staged and not committed: the list has it, `git show HEAD:` fails, and the script stops. Right.
52. A report naming a failed check: stops. Right.
53. An older release, build or snap assumed: none in the script, its library or its tests. The release comes from `wb_shipped_release`, and the gauge's segment is held by a check that passes with the present snap. Right.
54. Cache names: the annual rows are keyed on the live digest and the scenario list on its own, so the earlier build's rows are not read. Right.
55. Prose naming `20260717` or 2026-12-27 beside this branch's claims: only the plan's record of its probes. Right.
56. `test-side_channel_flow.R`, `test-worker_exports.R` and `test-publish_own.R` on the merged tree: 19 tests, none failed, none skipped. Right.

Total: 56 members, 53 right, 1 loose, 2 findings.
