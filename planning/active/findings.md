# Findings — Read logger stamps in Pacific local time from 2026 on (#429)

## Issue context

**If we do it:** temperature loggers stamped in Pacific local time can be read from 2026 on. **If we never do:** each such file stops with an error once it reaches 2026, and its days are left out.

## Problem

`wet_logger_pacific()` holds the daylight time rule in force from 2007 to 2025 and refuses any other year. British Columbia's clocks went forward in March 2026 and stayed there, so a file with local stamps that runs into 2026 cannot be read, though the rule it follows is known.

## Proposed solution

- **Add the rule for 2026 on:** UTC-8 up to the change in March 2026, UTC-7 from then on. It is written out, as the 2007 to 2025 rule is, so a newer time zone database cannot move a reading. Years before 2007 are still refused.
- **Look for a clock that still fell back.** A logger, or the computer it was read on, may not have had the update and gone back an hour in autumn. Such a record holds one hour twice at the old changeover (first Sunday of November).
  - No repeated hour: UTC-7.
  - A repeated hour there: the old rule, UTC-8 from that point until the next spring change.
  - Not able to tell, such as a record with a gap over that hour: UTC-7, marked as an assumed clock wherever the station's clock is listed.
- **Write the assumption down** in the function's comments and beside the clock tables, with what it costs: an hour's shift moves a daily mean by little, and matters for anything that reads the hour of the day.

## Tests

- Stamps on each side of the March 2026 change, and in the winter after it.
- An autumn 2026 record with the repeated hour, one without, and one with a gap there.
- The years 2007 to 2025 read exactly as now.

Relates to #428


## Read while planning (2027-01-02, at 8f31e28b)

- **The rule.** R's time zone database here (2026f) and the system's agree with the issue: America/Vancouver goes to UTC-7 at 2026-03-08 02:00 and stays; 2026-12-15 and 2027-03-14 read UTC-7.
- **Who calls it.** `wet_logger_clock()` is `wet_logger_pacific()`'s one caller in `R/`. `data-raw/temp_loggers_ubr.R` holds a second copy, `ubr_local_offset()`, with no year limit; a test holds the two together over 2016 to 2025 only.
- **Where a repeated hour can be seen.** `wet_logger_read()` refuses two readings at one stamp for a site, and the Upper Bulkley's merged file keeps the first of the two 01:00 readings. Only the raw exports show it.
- **The pin from autumn 2026, as it stands.** `ubr_changes()` would count the November day as a change spanned with no repeat. `ubr_file_clock()` then takes the stated offset, or, for a file that states `(PST/PDT)`, leaves the clock open, and its readings would be dropped.
- **Files from autumn 2026 with a stated offset, run through `ubr_file_clock()` on made-up stamps.** Today, and under this plan's first draft (no change counted from autumn 2026 without a repeated hour):

  | File | States | Today | First draft |
  |---|---|---|---|
  | September 2026 to February 2027, 01:00 held once | `GMT-08:00` | `-8` | open |
  | December 2026 to February 2027 | `GMT-08:00` | `-8` | open |
  | December 2026 to June 2027, 02:00 skipped in March | `GMT-08:00` | `local` | open |
  | the same | `GMT-07:00` | `local` | `-7`, unmarked |
  | September to February, gap over the change | `GMT-07:00` | open | `-7`, unmarked |

  An open file's readings are dropped. The draft was changed for these.
- **A winter file beside a neighbour that fell back.** Made up: one file from October 2026 to February 2027 with 01:00 held twice, and one from 10 December with the same readings that states `GMT-07:00`. Today the second settles at `-8` by its neighbour (1,921 of 1,921 readings equal). With the new rule and today's order it becomes `-7` by its header and its neighbour is never asked. The order was changed for this.
- **`ubr_changes()` counts stamps by the hour,** so a 15-minute record that misses 03:30 to 03:59 on the November day reads as a repeated hour. From November 2026 the winters' verdict replaces it.
- **What an hour costs.** Upper Bulkley readings through the clock table, every instant moved one hour later, days kept both ways, absolute change in the daily mean (°C). About 30 processor seconds.

  | Days | n | Median | 95 % | Largest |
  |---|---|---|---|---|
  | 1 November to 13 March | 11,180 | 0.001 | 0.020 | 0.126 |
  | the rest | 19,515 | 0.016 | 0.067 | 0.274 |
  | all | 30,695 | 0.007 | 0.058 | 0.274 |
- **What an edit stales.** `R/wet_logger_daily.R` is in `tbl_code_files`. That list's md5 today is `07f1fa70782a5a3f331590bab96331a3`, the one in `data/checks/temp_baseline_loggers.txt`. The key of the stored inputs hashes the file too, so the rerun reads water, air and segments afresh. #341's rerun moved three lines and no score; it took about 15 minutes. `scripts/discharge_publish_own.R` lists the file already, and no published tree's code list holds it.
- **Other work on that report.** The plans of #418 and #428 read the stored logger scores and edit nothing in `tbl_code_files`.
