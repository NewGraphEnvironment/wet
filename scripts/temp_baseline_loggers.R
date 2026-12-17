# Water temperature at sites outside the gauge network (#253, move 38): the whole-station
# baseline of scripts/temp_baseline.R read on the small-stream logger sites, which never train.
#
#   Rscript scripts/temp_baseline_loggers.R
#
# The rule, its thresholds and its verdict are scripts/temp_baseline_loggers_rule.R, registered
# at 20845f71, in a commit of its own, before any logger site was predicted or scored.

if (sys.nframe() == 0L) {
  stop("not built: the rule is registered (scripts/temp_baseline_loggers_rule.R) and nothing here scores yet",
       call. = FALSE)
}
