## Outcome

Move 60 of the backlog, batch 77 (#410): what the 96,431 segments off their watershed polygon's own line carry, and whether anything held here says what their flow is. No published table changed. `scripts/side_channel_flow.R` measures it, and the finding is in `research/water_balance_method.md` §0, "What a segment off its own line carries".

On side channels the answer is no: routed PCIC, the streams that enter by the main-flow tree and a share by channel width mostly disagree by ten times or more, and none is near the one gauge that measures a side channel. On the 7,313 connectors drawn across another stream's polygon most of the flow can be worked out, and the published default is mostly at least twice it. The owner's question is #433, and the connectors are #434. The same fault in routed PCIC's shares was added to NewGraphEnvironment/fwapg#68.

## Measurement

- 34,545 of the 65,634 such segments on the main-flow tree have a stream draining straight into them: 28,774 side channels, 5,677 connectors, 93 waterbody connections and 1 other.
- The default is the other line's whole flow on 24,184 of the 96,431.
- Connectors: of the 6,514 that can be compared, the default is at least twice the flow of the streams above on 5,284, and on 5,150 once the land passed through is given their depth of runoff.
- Side channels with two or more estimates, none zero: the largest is at least ten times the smallest on 26,980 of 36,280.
- 08GE001, the Klinaklini's West Channel, 1977 to 1984: 4.7 % of the two channels' flow. Routed PCIC there is 1.2 % of the river's, the streams entering 1.4 %, the width shares 25 % and 10 %.
- Widths measured bank to bank at 5 points a segment: a median of 0.9994 of the atlas database's on 185,157 main-flow segments.

**Wrong turns, each caught in review.** "Within 1 % of the water entering" first counted 2,108 pairs of zeros as agreement, among 2,830. One width at two exponents was counted as two estimates. Routed PCIC on side channels was called "not the channel's own", then "cannot be the channel's own on 8,691": neither follows, since the nearest river segment is no ceiling where a stream joins through the side channel, and both claims were cut. A connector's flow was called known, though the land on segments passed through is in no flow that enters it. "Connectors" was written for the 8 % of them that are off their polygon's line.

**Made again on the next build.** The refit on HYDAT 2026-10-19 (#426) replaced the live flow tables on 2027-01-02, hours after the first report. On the new build 7 segments leave the "none or zero" column of the connectors' and side channels' table, one side channel falls under a tenfold spread, and no other count quoted here moves. The script had looked for the scenario tree's report under the balance's release; the two trees are released apart, and it now takes the newest tracked one.

## Evidence

`data/checks/side_channel_flow.txt`, the same bytes on a second run. Trials and planted faults: `data/logs/420/side_channel_flow_*`.

Closed by: the pull request for branch 420-backlog-move-60-flow-on-side-channels-an
