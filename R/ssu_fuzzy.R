#' @rdname ssu_fixed
#' @export
ssu_fuzzy <- function(weights, group, schema, reuse_weights = TRUE, ...) {
  new_schema <- thresholds_from_fuzzy(schema)
  apply_fixed_surface(weights, group, new_schema, reuse_weights)
}


thresholds_from_fuzzy <- function(schema) {
  benchmarks <- vapply(
    schema,
    function(x) rnorm(1, x["mean"], x["sd"]),
    numeric(1),
    USE.NAMES = FALSE
  )

  if (is.unsorted(benchmarks)) {
    geoimp_warn(
      c(
        "!" = "Fuzzy schema benchmarks were reordered due to overlapping distributions.",
        "i" = "This can happen when standard deviations are large relative to differences between group means.",
        "i" = "Consider reducing standard deviations in the fuzzy schema or set `allow_reorder = TRUE`."
      ),
      freq = 1,
      freq_id = "fuzzy_overlap"
    )
  }

  benchmarks <- c(-Inf, midpoints(sort(benchmarks)), Inf)
  thresholds <- benchmarks_to_thresholds(benchmarks)
  names(thresholds) <- names(schema)
  args <- attr(schema, "args")
  args <- c(list(fixed_schema, type = "fixed"), args)
  do.call(ssu_schema, args)
}
