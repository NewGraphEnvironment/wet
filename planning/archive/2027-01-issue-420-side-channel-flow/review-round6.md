# Code-check round 6, the closing round on the round 5 fixes, commit 57a889b4 (#420)

## Checklist read

- The index: searched for the headings this change can meet, not read whole.
- `code-check.md`: "Documentation Staleness" in full; "Written data outlives the fix" and "One fact derived twice", the rules without all their examples.
- index, diff and changed files read from file

## Clean

No finding. Each of the three sentences is true as written, no other sentence searched is made false by the remade report, and the script's added lines are right.

## The set

The three changed sentences:

1. The archive README, "replaced the live flow tables on 2027-01-02, soon after the first report": the first report was committed at 14:28 UTC and the live manifest was written at 15:52 UTC that day. Right. The counts after it (5, 2, one under a tenfold spread) are the differences between the two tracked reports. Right.
2. research/discharge_publish.md:30, every report but `side_channel_flow.txt` stands "on that build or an earlier one": that report's header names parts md5 `fad07524...`, the one `discharge_publish_20261019.txt` gives for the live parts. Beside the build's own report, no other file under data/checks/ names that digest. The release-changes report reads the build before, as the sentence says. Right, and it agrees with the paragraph above it, with line 162 and with #423's list, which does not hold this report. Right.
3. research/water_balance_method.md:13, "made after it, reads the tables published from that fit": the live build is fit 20261019 of run `47d09f623f`, and the report was made from it at 16:38 UTC, after the upload. Right. In the next sentence, "Two it did not rerun", "it" still means the refit; the new sentence stands between the two, and no other reading makes sense, since a report reruns nothing. Not a finding.

Other sentences on which report stands on which build, fit or release:

4. research/discharge_publish.md, line 3 and lines 7 to 32 but 30: on the live build and the one before. Not touched by this report. Right.
5. research/discharge_publish.md:160 to 162: the two bullets that differ between builds say so; 24,184, 72,242 and 96,431 are the same in both reports. Right.
6. research/discharge_publish.md:168, 178, 199, 209 and 219: each names its own build. Right.
7. research/water_balance_method.md:3, "lines drawn on a report not rerun name July's fit or an earlier one": this report was made again, so its lines are not among them. Right.
8. research/water_balance_method.md:11, "unless a line names another source": the #420 bullets name theirs. Right.
9. research/water_balance_method.md:13, the rest: "Every other report ... of its own day" and the list on July's fit, which is "some of them, not all" and does not hold this report. Right.
10. research/water_balance_method.md:279 to 287, the #420 bullets: every count in them that moves with the build reads as in the remade report (26,980 of 36,280; 6,514, 5,284 and 3,515). Right.
11. research/catchment_traits_segments.md:5 and 47: the counts are of the main-flow tree and the lookup, the same in both builds. Right.
12. research/station_snap.md:17 to 25, the table of what the moved gauges reach: 08GE001 is not among them. Right.
13. research/README.md, the balance, snap and discharge rows: they name no build for this report. Right.
14. The other research files found by the search (air temperature, chinook sites, monthly error, the three PCIC files, runoff products, segment group, station sources, station flow departure, station temperature and its alignment file, WALLY): each speaks of its own report. Right.
15. CLAUDE.md:35, "byte-identical on a rerun over the same builds": the builds changed, so the report did. Right.
16. CLAUDE.md:143 to 152, which scripts stay on July's record, and the default release: this script takes the default, and its header reads HYDAT 20261019. The scenario scripts staying on July's is what the script's new comment says. Right.
17. The rest of CLAUDE.md above the synced conventions, searched for builds, releases and fits: nothing that counts or excludes this report. Right.
18. NEWS.md, top bullet: 24,184; 7,313; 5,284 of 6,514; 4.7 %; 1.2 % to 25 %: each as in the remade report. It names no build. Right.
19. README.md and _pkgdown.yml: no sentence on which report stands on which build. Right.

scripts/side_channel_flow.R, the lines added in 55f98d74..HEAD:

20. The comment: the scenario tree's report is of release 20260717 and the balance's of 20261019, and both are held by `live()`. Right.
21. The list and the sort: one file is tracked; with a later release's name added, a run of the same sort puts the later first. Right.
22. The stop on an empty list: an empty vector sorts to an empty vector, and the script stops with its own message. Right.
23. `live("discharge_scenario", scen_report[1])`: the path is relative to the root, as `at_head()` needs, and a digest that is not the live one stops the run. The report's scenario digest is unchanged from the first run. Right.

Total: 23 members, 23 right, 0 findings.
