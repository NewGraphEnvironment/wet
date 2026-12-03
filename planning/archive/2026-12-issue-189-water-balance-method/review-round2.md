# Review round 2 (#189 / #261): research/water_balance_method.md section 0 rewrite

## Checklist read

- code-check-python.md: in full. The branch's one Python file, `planning/active/numbers_check.py`, runs only git and reads text; none of the rules apply.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "Documentation Staleness". The other 23 stand-alone, Security and Spreadsheets-and-PDFs headings were not read: the diff has no code, config, secret or spreadsheet.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff changes no R, shell or spatial code, and nothing under R/, scripts/, inst/, data/ or data-raw/.

What was checked (read-only; nothing run but git, grep and awk over tracked files):
- Round 1's fixes. Line 22's cache keys match the #19 and #163 READMEs. Line 150 gives 8.4e-15 against `wb_share_snow_20260717.txt` L10 and dates 5e-15 to #16 (#16 README L32). Lines 179, 245, 21 and 27 now name #102, #28, #16 and #43 as sources.
- Kept figures in section 0, read against V, A, G, P, F, S, C, I, U, SS, SD, SH, O, R, SO, T, PP, D and Z (Table 1's letters). They agree, apart from the three findings below. Spot checks include the AET table and the Greata detail, MOD16's 91.5 % (1 − 208815.4/2442250), the gate and the fu35 flips, the pooled test, the skill table (every row), the rivers and 22,041 NA, every number in snow, donor and shape (leaders 17/9/3, gains, Bulkley windows, 0.9091), the routed table (at the 290, the 283, the 178/175/112 and the PG five), the segment counts with their edge-type and order shares, the #45 table and ECCC counts, #50's R and D, #53's table, and the zone candidates at 20 km.
- Facts dropped: every numeric token in the old section 0 is in the new file, an archive README or a findings file. The only exception is `-53`, which is the issue number #53.
- Moved blocks: every non-blank line the branch adds to the 13 archive READMEs is in origin/main's file once leading whitespace is stripped. The only lines that are not are the 13 section headers and 13 intro lines.
- Anchors: `## 0.`, `## 7.` and its items 1–23 (sections 1–7 differ from main only by the added Verified line), "Accepting the next refit", "Reproducing #15 and #18", "The dry interior", "Pooled zones", "Monthly shares", "Skill of the shipped fit" and "By basin size" (monthly_error.md L30) all resolve. Every script, vignette and research citer named in the brief still finds what it cites. For example, pcic_coverage.R:264's "no report of its own" is at line 244, departure_pcic.R:99's unpublished calibration gauges at line 246, and runoff_products_rule.R:103's TerraClimate P beside ours at lines 100 and 305. Two headings name an issue.
- Private facts: no host label or user name appears that origin/main's file lacked. Host-label count: 9 old, 3 new. The new planning files hold none.
- Issue states: #76, #263, #44, #14 and #245 are open, as the follow-ups say (`gh issue view`, 2026-12-03).

## Findings

- **[severity: bug]** research/water_balance_method.md:240 says "Groups with no routed segment at all (48)". The list that follows has 35 Liard groups, the 3 Hay groups (HAYR, KCHL, SHEK), the 7 Yukon headwater groups, KUSR and TATR: 35 + 3 + 7 + 1 + 1 = 47. The shipped `data/checks/segment_output_20260717.txt` ("By watershed group") also gives exactly 47 groups with routed 0 and both 0, and the members are the same. That report gave 47 at every commit since #76 (f99df25f, bc55d301, 40e25e56). The line names no other source, so line 11's claim covers it ("Every figure in this section is read from that fit's tracked reports ... unless a line names another source"). The count is false by its own list.
  The Table 1 row in planning/active/findings.md:270 misreports its source as well. It gives the verdict "not re-read (the report lists gauges, not groups)". But SO, a source in the table's own legend, lists every one of the 246 groups.
  - **Rule:** none

- **[severity: bug]** research/water_balance_method.md:312: "In the valleys climr runs high at Princeton (1.37), Spences Bridge (1.26), Beaverdell North (1.18) and Hedley (1.17)." The shipped `data/checks/wb_term_diagnose_20260717.txt` L118 prints 1.19 for BEAVERDELL NORTH (575.8 / 485.7 = 1.1855). The other three agree with L126, L113 and L125. The 1.18 comes from #45's findings (`planning/archive/2026-10-issue-45-dry-interior-term/findings.md` L181), written before the report's later reruns, but the line does not name that source.
  Table 1 (planning/active/findings.md:290, "valley ratios | T L20–23; #45 findings | agrees / attributed") marks it as agreeing. The line was carried unchanged from main, inside a subsection that keeps its own older Verified date. But the branch's Table 1 says the line was checked against T, and it was not.
  - **Rule:** none

- **[severity: bug]** research/water_balance_method.md:21: "**Snow, for the monthly shares only:**". The shipped daily shape uses the same two layers. Its `donor` and `basis` candidates work in the space of the five static share predictors, `snowmelt_doy_50` and `swe_max` among them: scripts/wb_shape_daily.R L44–45 and L164–179 (`static <- share_static$snow`, `stopifnot(identical(fits$share_spec, "snow"))`). The same file's line 186 says the shape uses "the five static share predictors". The "only" was main's wording from before #70. The rewrite kept it in the present-tense Inputs list for the shipped fit, so the sentence now names a narrower set of uses than the code has.
  - **Rule:** code-check.md "Documentation Staleness"

index, diff and changed files read from file
