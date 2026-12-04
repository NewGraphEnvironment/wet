# Code check, Phase 6 documents: enumeration after round 8 (#266)

Round 8 found two defects inside round 7's fixes (NEWS's "weight ... over a 20 km band", and CLAUDE.md:44's "share falling off linearly", the same mechanism one copy over), so the loop ends on an enumeration. The mechanism (round 8's naming): one fact restated in many places and fixed one copy at a time. Two facts, each taken by construction from a grep of the tracked text, not a word filter on the documents alone.

## Fact 1: how the blend works, and what `z<k>` and `zp<k>` hold

Source of truth: `R/wet_zone_soft.R` (`w_k = max(0, 1 - d_k / (band / 2))`, `d_k` 0 inside zone k; shares `w / sum(w)`; band 20 km) and `scripts/wb_province.R:242` (`zp <- sh * p_yr`). Population: `git grep -iE "fall(s|ing)? off|band [0-9%]|[0-9]+ km band|km wide|zone shares? \(|zp<k>"` over CLAUDE.md, NEWS.md, README.md, research/, scripts/, R/, vignettes/, inst/receipt, tests/, plus every "blend" line in the six documents; the hits about raster bands, cd and plateau elevation bands are another sense of the word and are left out (7 hits).

| # | Place | States | Verdict |
|---|---|---|---|
| 1 | CLAUDE.md:33 | weight falls linearly to 0 at 10 km outside, 20 km transition, shares the weights over their sum; `z<k>` the share, `zp<k>` share times annual P | true (fixed rounds 7, 8) |
| 2 | CLAUDE.md:44 | weight to 0 at half the band beyond the edge, share the weight over the sum | true (fixed round 8) |
| 3 | NEWS.md:3 | the adjustment fades into its neighbour's across a 20 km band centred on the line | true: the shares, so the adjustment, change over the 20 km centred on the line (fixed round 8) |
| 4 | NEWS.md:17 (0.7.2 bullet) | blending each zone's adjustment across a 20 km band | true of the adjustment; a released bullet |
| 5 | water_balance_method.md:3 (Status) | adjustment blended across zone lines over a 20 km band | true of the adjustment |
| 6 | water_balance_method.md:11 | the same | true |
| 7 | water_balance_method.md:38 (item 9) | weight 1 inside, 0 at 10 km outside, 20 km transition, share the weight over the sum | true (fixed round 7) |
| 8 | water_balance_method.md:216 | blends the coefficients across a 20 km band | true of the coefficients' effect |
| 9 | monthly_error.md:35 | the adjustment across a 20 km band at zone lines | true |
| 10 | scripts/discharge_publish.R:412-416 (published) | weight 1 at the edge to 0 at 10 km beyond, 20 km transition, share the weight over the sum | true (fixed round 7) |
| 11 | scripts/discharge_publish.R:506-508 (published) | `z<k>` shares and `zp<k>` shares times annual P, blended across a 20 km band | true (fixed round 8) |
| 12 | scripts/segment_group.R:261 | "blended zone shares" | true |
| 13 | scripts/wb_province.R:232 | "blended zone shares" | true |
| 14 | scripts/wb_province.R:13 | "share falls off linearly" | false; the file's md5 keys the province run, so not edited here: #285 |
| 15 | R/wet_zone_soft.R:4 | "share now falls off linearly" | false; same reason: #285 |
| 16 | R/wet_wb_fit.R:24 | `zp<k>` "upstream mean of zone-masked annual P" | inexact; a scoring file: #285 |
| 17 | scripts/wb_refit_accept_rule.R:14 | "zone shares (`z<k>`, `zp<k>`)" | loose for `zp`; the registered rule, held line for line to 0d696b28, so not edited |
| 18 | scripts/wb_refit_accept.R:13 | "columns are the shares move 16 scored" | loose for `zp`; a script off `publish_own`, so an edit would stale the segment tables; left |

## Fact 2: which fit a report not rerun describes

Population: every line of section 0 of `research/water_balance_method.md` (lines 9-385) and of `research/monthly_error.md` naming a report the refit did not rerun (the 12 names in round 8's brief, plus `gauge_monthly_compare`).

| Line | Report | Verdict |
|---|---|---|
| wbm 11 | the not-rerun list | names them as the fit before blending; plateau reads no fit |
| wbm 17 | climr_eccc | an input check; blending moves no input |
| wbm 113 | wb_gate_main_stems (the rule) | the rule; its raw P − AET ratios are unchanged by blending |
| wbm 115 | wb_gate_main_stems (the flips) | "when the rule was written ... not rerun", the fit before blending |
| wbm 134-146 | wb_share_snow | "every figure in this table and the bullets under it is that fit's"; column "fit before blending" |
| wbm 150 | wb_share_snow | "On the fit before blending" |
| wbm 216 | wb_zone_candidates | the shipped fit's 17.62 % named as from it (round 8) |
| wbm 287 | #45, #50, #53 | own Verified date 2026-10-07: a record (accepted) |
| wbm 347 | wb_small_basin | "On the fit before blending (... not rerun, #285)" |
| me 3 | gauge_monthly_compare, wb_small_basin | "the fit before blending ... #284, ... #285" (round 8) |
| me 5 | gauge_monthly_compare | "as it shipped before blending ... #284" |
| me 35 | wb_small_basin | "Every other figure in this bullet and the two above is the fit before blending" |

Nothing sits above its source of truth: every row is true, or false in a file this branch cannot edit without rerunning what it keys (rows 14-18), each filed in #285 or held by a registered rule.
