# Code-check round 8 (#266): findings

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped), and "Documentation Staleness" under the standalone rules. The other standalone, Security and Spreadsheets/PDF headings not read (no index line names a tool or shape this diff uses).
- code-check-r.md: one heading read, "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words" (the publish description is built with `sprintf("%g")`; not applicable, no SQL). Every other heading not read: no other index line names a tool, shape or pattern the diff uses (the diff is prose plus two `sprintf()` strings and one guard call).
- code-check-shell.md: no heading read (no shell in the diff); all not read.
- code-check-spatial.md: no heading read (no spatial code in the diff); all not read.

Index, diff and changed files read from file.

## The mechanism behind round 7

One fact restated in many places, fixed per instance and not by enumeration. Two facts here:
(a) how blending works (a zone's *weight* is linear and reaches over half the band, outside the zone only; its *share* is weight over sum, not linear, and spans the whole band); and
(b) which fit a not-rerun report describes.
Round 7 corrected the instances it was shown. Where it swapped "share" for "weight", it kept the qualifier that belonged to the share ("over a 20 km band"). And it left one copy of (a) that still says "share falling off linearly".

Where (a) is restated in the five documents and the publish script:
- CLAUDE.md:33: correct.
- CLAUDE.md:44: **wrong** (finding 2).
- NEWS.md:3: **wrong** (finding 1).
- research/water_balance_method.md:38 (item 9): correct.
- research/water_balance_method.md:3, :11 and :216 ("blended over a 20 km band"; this is about the adjustment): correct.
- research/monthly_error.md:35: correct.
- scripts/discharge_publish.R:412-415: correct.
- scripts/discharge_publish.R:506-507 and CLAUDE.md:33: they call `zp<k>` a zone share (finding 3, the same kind of error).

Where (b) is restated:
- research/monthly_error.md:3, :5, :11 and :35 are labelled. Line 3 names the wrong follow-up issue for two of its three reports (finding 4).
- research/water_balance_method.md:115, :137-149, :233 and :352 are labelled.
- research/water_balance_method.md:289-296 and :341-342 sit in "The dry interior", which keeps its own 2026-10-07 date (accepted).
- I found no other line in the five documents that rests on a not-rerun report and still calls it "shipped".

## Findings

- **[severity: bug]** NEWS.md:3: "each zone's weight now falls off gradually over a 20 km band across its edges". In `wet_zone_soft()` the weight is `max(0, 1 - d_k/10)`, and `d_k` is 0 inside the zone. So a zone's weight is 1 everywhere inside it and falls only over the 10 km *outside* its edge. It is the share that changes across the whole 20 km band (1 at 10 km inside, 0.5 on the line, 0 at 10 km outside). Round 7 replaced "share" with "weight" and kept the share's span, so the sentence still describes the share, now under the other noun. CLAUDE.md:33, item 9 and the published description all say it correctly ("to 0 at 10 km outside it, a 20 km transition"). NEWS is the reader-facing copy. **This sits inside round 7's fix (5).**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: a reworded sentence that gained or kept a qualifier is unsupported until checked against the source)

- **[severity: bug]** CLAUDE.md:44 (the `scripts/wb_zone_candidates.R` entry, edited on this branch): "each zone's share falling off linearly over a band at its edges (5, 10, 20 and 40 km; `wet:::wet_zone_soft()`, `zc_zone_soft()` ... until #266". This is the exact claim round 7 found false. `zc_zone_soft()` on origin/main and `wet_zone_soft()` have the same body: weights `1 - d/half`, shares `w / sum(w)`. So the share is not linear, and this branch now ties the false claim to the shipped function. Round 7's commit message says CLAUDE.md was fixed, but only line 33 was. **This is the same mechanism round 7 hit, an instance it missed (fix 5).**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (terminate by enumerating every restatement, not by fixing the instance shown)

- **[severity: bug]** scripts/discharge_publish.R:506-507 (the published `fit/` description) and CLAUDE.md:33. The publish script says "The samples' hydrologic zone shares (z<k>, zp<k>) are blended across zone lines". CLAUDE.md says "the zone columns (`z<k>`, `zp<k>`) are blended shares". But `zp<k>` is not a share: scripts/wb_province.R:242 builds it as `zp <- sh * lay[["p_yr"]]`, the share times annual P. #285's own body says so ("it is now P weighted by the zone's blended share"). The publish string goes out in the manifest to outside readers. This is the same kind of error as round 7's weight/share finding: one quantity named as another. **Outside round 7's fixes. CLAUDE.md:33 is the line round 7 edited, but this clause predates that edit.**
  - **Rule:** code-check.md "One fact derived twice" (a literal inside a printed string is where a wrong claim hides, because nothing consumes it)

- **[severity: fragile]** research/monthly_error.md:3. The Produced-by line covers three reports: the gauge comparison, `wb_small_basin` and `wb_zone_candidates`. Its Inputs line says "the fit before blending ... not rerun on the blended refit, #284". #284 covers the gauge comparison (and the bundles and site reports). The small-basin diagnosis is #285: water_balance_method.md's Follow-ups and :352 say so, and #285's body lists `scripts/wb_small_basin.R` with this file's "By basin size" section. The candidates report is a record. No line in monthly_error.md cites #285, so a reader looking for the small-basin rerun is sent to the wrong issue. **This sits inside round 7's fix (3).**
  - **Rule:** code-check.md "Written data outlives the fix" (when a derived value changes, enumerate every artifact quoting it)

- **[severity: fragile]** research/water_balance_method.md:216 ("Zone steps, removed"): "headwater MAE 30.57 % against 30.72 %, nested 17.80 % against 17.62 %, and that median change 6.27 mm against 147.65 mm over 21,739 pairs (`data/checks/wb_refit_accept_20260717.txt`)". The cited report prints the old fit's headwater (30.72, under R3) and step (147.65), but not its nested 17.62. That figure is only in origin/main's `data/checks/wb_validation_20260717.txt` (or the candidates report). One figure has no source among those the line names. **Outside round 7's fixes. It is the same kind of problem as round 7's (4), a figure quoted with no named source.**
  - **Rule:** code-check.md "Verification that reads its own output" (re-derive each published number from the artifact it names)

## Checked and holding (no finding)

Checked against the new reports (old copies via `git show origin/main:`):
- Headline, leave-one-out, in-sample and transparency rows.
- Gate arms (cfu by the headwater arm; fu35 is the only variant kept by the nested arm).
- AET table, Greata row and zone detail; the MOD16 n = 218 line; the 0.7-point cfu/fu gap.
- Pooled-zone test.
- Donor shares (monthly NSE 0.744/0.821/0.815, peak-other 0.501 to 0.767, freshet 57.3 % and −14.0 %, Liard winter).
- Daily-shape chinook windows.
- Major-river ratios.
- Routed comparison (290/283/178/175/112/25-gauge figures; Prince George gauges).
- Segment pick counts, Nechako, GUIC, edge types and stream order.
- refit_accept and refit_changes figures (80.4 %, 13.44 mm, 10,656 of 4,532,843, 8,622 to routed PCIC).
- The dry-plateau 43.5 % (recomputed from the per-zone MAEs and n, 1739.2/40).
- Tag `zone-candidates-record` exists locally and on origin.
- The `wb_zone_check()` call sits before the description is built, and the script `load_all()`s, so `wet:::wet_zone_band_km` resolves.
- No host, machine, tunnel, port or private-repo reference in the added lines.
