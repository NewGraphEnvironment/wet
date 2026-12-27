# The comparisons scripts/wb_run_published.R makes between a province run and
# what is published from it (#370). Sourced by that script, in its own session
# and in each worker, and tested by tests/testthat/test-wb_run_published_lib.R.
#
# A comparison gives one row: item, verdict, rel (the largest relative
# difference, Inf where values cannot be paired) and why ("" when identical).
# The verdicts: `identical` (identical(), bit for bit); `equivalent`, numbers
# apart by no more than wrp_tol relative to the larger and nothing else;
# `different`, everything else, a class or an attribute included.

wrp_tol <- 1e-9
wrp_row <- function(item, verdict, rel = 0, why = "") {
  data.frame(item = item, verdict = verdict, rel = rel, why = why)
}

# The largest relative difference of two numeric vectors; Inf when they are not
# as long as each other, are NA or NaN in other places, or differ at an infinity.
wrp_rel <- function(a, b) {
  if (length(a) != length(b) || !identical(is.na(a), is.na(b)) || !identical(is.nan(a), is.nan(b))) return(Inf)
  i <- which(!is.na(a) & a != b)
  if (!length(i)) return(0)
  if (!all(is.finite(a[i]) & is.finite(b[i]))) return(Inf)
  max(abs(a[i] - b[i]) / pmax(abs(a[i]), abs(b[i])))
}

# Whether two objects carry the same attributes, whatever order they are held in: a data frame read
# from parquet and one from an rds, or one assigned into, hold theirs in other orders
wrp_attr_same <- function(a, b) {
  x <- attributes(a)
  y <- attributes(b)
  if (is.null(x) || is.null(y)) return(is.null(x) && is.null(y))
  setequal(names(x), names(y)) && identical(x[names(y)], y)
}

# One vector against another
wrp_vector <- function(item, a, b, tol = wrp_tol) {
  if (identical(a, b)) return(wrp_row(item, "identical"))
  if (!identical(class(a), class(b)) || typeof(a) != typeof(b)) {
    return(wrp_row(item, "different", Inf, sprintf("%s against %s", typeof(a), typeof(b))))
  }
  if (!wrp_attr_same(a, b)) return(wrp_row(item, "different", Inf, "attributes differ"))
  if (!is.numeric(a)) return(wrp_row(item, "different", Inf, "values differ"))
  rel <- wrp_rel(a, b)
  if (rel == 0) return(wrp_row(item, "different", Inf, "not identical(), with no value apart"))
  wrp_row(item, if (rel <= tol) "equivalent" else "different", rel, "values differ")
}

# Any object, element by element: a row for each leaf that is not identical, or
# one `identical` row for the whole
wrp_object <- function(item, a, b, tol = wrp_tol) {
  if (identical(a, b)) return(wrp_row(item, "identical"))
  if (!is.list(a) || !is.list(b)) return(wrp_vector(item, a, b, tol))
  if (length(a) != length(b) || !wrp_attr_same(a, b)) {
    return(wrp_row(item, "different", Inf, "elements, names or attributes differ"))
  }
  nm <- if (is.null(names(a))) seq_along(a) else names(a)
  out <- do.call(rbind, lapply(seq_along(a), function(i) {
    r <- wrp_object(paste0(item, "$", nm[i]), a[[i]], b[[i]], tol)
    r[r$verdict != "identical", ]
  }))
  if (!nrow(out)) wrp_row(item, "different", Inf, "not identical(), with no element apart") else out
}

# A table: the same columns in the same order, the same rows in the same order
# (`id`), then column by column
wrp_table <- function(item, a, b, id, tol = wrp_tol) {
  if (identical(a, b)) return(wrp_row(item, "identical"))
  if (!identical(names(a), names(b))) {
    off <- c(setdiff(names(a), names(b)), setdiff(names(b), names(a)))
    why <- if (length(off)) paste("columns on one side only:", paste(off, collapse = ", ")) else "column order differs"
    return(wrp_row(item, "different", Inf, why))
  }
  if (!identical(a[[id]], b[[id]])) return(wrp_row(item, "different", Inf, paste("rows differ, by", id)))
  wrp_object(item, a, b, tol)
}

# One basin's balance output against its published watershed_monthly rows, as
# scripts/discharge_publish.R makes the one from the other: `out` holds every
# watershed and month, and a row with no flow is not published. `n_na` is how
# many watersheds of the basin the balance report says have no value.
wrp_output <- function(item, out, pub, n_na, tol = wrp_tol) {
  names(out)[names(out) == "discharge_m3s"] <- "q_m3s"
  gone <- is.na(out$q_m3s)
  if (sum(gone) != 13 * n_na) {
    return(wrp_row(item, "different", Inf, sprintf("%d rows with no flow; the balance report's count gives %d",
                                                   sum(gone), 13 * n_na)))
  }
  out <- out[!gone, ]
  id <- "watershed_feature_id"
  # the published part is sorted by watershed group first, so both go in one order
  out <- out[order(out[[id]], out$month), ]
  pub <- pub[order(pub[[id]], pub$month), ]
  if (!identical(as.numeric(out[[id]]), as.numeric(pub[[id]])) ||
        !identical(as.numeric(out$month), as.numeric(pub$month))) {
    return(wrp_row(item, "different", Inf, sprintf("rows differ: %d here, %d published", nrow(out), nrow(pub))))
  }
  r <- do.call(rbind, lapply(c("runoff_mm", "q_m3s", "coverage", "bc_fraction"), function(k) {
    wrp_vector(paste0(item, "$", k), out[[k]], pub[[k]], tol)
  }))
  if (all(r$verdict == "identical")) wrp_row(item, "identical") else r[r$verdict != "identical", ]
}

# The worst verdict of some rows
wrp_worst <- function(x) {
  lv <- c("identical", "equivalent", "different")
  stopifnot(length(x) > 0, x %in% lv)
  lv[max(match(x, lv))]
}
