# air2stream with discharge (#325): the rule, as pure functions. Scores in, a verdict out. Sourced
# by scripts/temp_flow.R, whose header registers the rule these implement, and tested by
# tests/testthat/test-temp_flow_rule.R. Needs nothing.
#
# Registered in a commit of its own, with that header, before any form was fitted to a real
# station. The threshold is the owner's (2026-12-15), the margin #213's rule used.

tf_margin <- 10     # degC-days: a form beats another when its score is lower by at least this
tf_digits <- 1      # the report's precision; two scores equal at it are a tie

# The forms, by the number of parameters Toffolon and Piccolroaz (2015, Table 2) give them. Those
# without flow, then those with it, each in the order a tie is broken (fewer parameters first).
tf_noflow <- c("a2s_3", "a2s_5")
tf_flow <- c("a2s_4", "a2s_7", "a2s_8")
tf_forms <- c(tf_noflow, tf_flow)
tf_npar <- c(a2s_3 = 3L, a2s_5 = 5L, a2s_4 = 4L, a2s_7 = 7L, a2s_8 = 8L)

# The flow series a flow form runs on. The verdicts read `measured` and `segment_pick`; the
# others are printed beside them and decide nothing.
tf_measured <- "measured"
tf_modelled <- "segment_pick"
tf_inputs <- c("measured", "gauge_normal", "segment_pick", "segment_routed", "segment_balance")

# `scores`: one row per form and input, with `form`, `input` and `gsdd_mae`, the rule's statistic:
# the mean over stations of each station's mean absolute GSDD error over its held-out truth
# years, degC-days. A form without flow has input "none". It must hold both forms without flow
# and every flow form on `measured` and on `segment_pick`, all on one set of station-years; other
# inputs may be there and are carried through.
#
# 1. The best form without flow is the lower of a2s_3 and a2s_5 (a2s_3 on a tie at tf_digits).
# 2. Flow explains (measured flow): some flow form on measured flow beats that best form by at
#    least tf_margin.
# 3. A reach can use it (modelled flow): some flow form on segment_pick flow beats it by at least
#    tf_margin.
# 4. A flow form qualifies when it beats that best form by at least tf_margin on measured flow and
#    on segment_pick flow alike. The reach model starts from the qualifying form with the lowest
#    segment_pick score (fewer parameters on a tie at tf_digits). With none, it starts from the
#    best form without flow, which is a2s_5 only when a2s_5 beats a2s_3 by at least tf_margin.
# 5. A difference exactly on tf_margin counts.
tf_verdict <- function(scores) {
  if (!is.data.frame(scores) || !all(c("form", "input", "gsdd_mae") %in% names(scores))) {
    stop("scores needs form, input and gsdd_mae", call. = FALSE)
  }
  if (!nrow(scores) || anyNA(scores$form) || anyNA(scores$input)) {
    stop("scores has no rows, or a row with no form or input", call. = FALSE)
  }
  if (!all(scores$form %in% tf_forms)) stop("form must be one of: ", paste(tf_forms, collapse = ", "), call. = FALSE)
  if (any(scores$form %in% tf_noflow & scores$input != "none") ||
        any(scores$form %in% tf_flow & !scores$input %in% tf_inputs)) {
    stop("a form without flow takes input \"none\", a flow form one of: ", paste(tf_inputs, collapse = ", "),
         call. = FALSE)
  }
  if (anyDuplicated(scores[c("form", "input")])) stop("a form has two scores on one input", call. = FALSE)
  if (!all(is.finite(scores$gsdd_mae)) || any(scores$gsdd_mae < 0)) {
    stop("every score must be finite and not negative", call. = FALSE)
  }
  key <- paste(scores$form, scores$input)
  get <- function(f, i) scores$gsdd_mae[match(paste(f, i), key)]
  need <- c(paste(tf_noflow, "none"), paste(tf_flow, tf_measured), paste(tf_flow, tf_modelled))
  if (!all(need %in% key)) stop("scores must hold ", paste(setdiff(need, key), collapse = ", "), call. = FALSE)

  r <- function(x) round(x, tf_digits)
  noflow <- stats::setNames(get(tf_noflow, "none"), tf_noflow)
  best <- tf_noflow[order(r(noflow), seq_along(tf_noflow))][1]
  gain <- rbind(measured = noflow[[best]] - get(tf_flow, tf_measured),
                modelled = noflow[[best]] - get(tf_flow, tf_modelled))
  colnames(gain) <- tf_flow
  beats <- gain >= tf_margin
  qualifies <- beats["measured", ] & beats["modelled", ]
  start <- if (any(qualifies)) {
    q <- tf_flow[qualifies]
    q[order(r(get(q, tf_modelled)), match(q, tf_flow))][1]
  } else if (noflow[["a2s_3"]] - noflow[["a2s_5"]] >= tf_margin) {
    "a2s_5"
  } else {
    "a2s_3"
  }
  out <- list(best_noflow = best, gain = gain, beats = beats, flow_explains = any(beats["measured", ]),
              reach_can_use = any(beats["modelled", ]), qualifies = qualifies, start = start,
              seasonal_gain = noflow[["a2s_3"]] - noflow[["a2s_5"]])
  out$text <- tf_verdict_text(out)
  out
}

# The verdict in the rule's own words, for the report.
tf_verdict_text <- function(v) {
  f <- function(x) formatC(x, format = "f", digits = tf_digits)
  yes <- function(x) if (x) "yes" else "no"
  per <- vapply(tf_flow, function(k) {
    sprintf("  %s beats %s by %s on measured flow and %s on modelled flow (segment_pick) degC-days: %s", k,
            v$best_noflow, f(v$gain["measured", k]), f(v$gain["modelled", k]),
            if (v$qualifies[[k]]) "qualifies" else sprintf("does not qualify (needs %d on both)", tf_margin))
  }, character(1), USE.NAMES = FALSE)
  c(sprintf("Best form without flow: %s (a2s_3 less a2s_5: %s degC-days)", v$best_noflow, f(v$seasonal_gain)),
    per,
    sprintf("Flow explains (a flow form on measured flow beats it by %d or more): %s", tf_margin,
            yes(v$flow_explains)),
    sprintf("A reach can use it (a flow form on modelled flow beats it by %d or more): %s", tf_margin,
            yes(v$reach_can_use)),
    sprintf("The reach model starts from: %s", v$start))
}
