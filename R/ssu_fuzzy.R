#' @rdname ssu_fixed
#' @export
ssu_fuzzy <- function(weights,
                      ssu,
                      schema,
                      reuse_weights = TRUE,
                      ...) {
  benchmarks <- vapply(
    schema,
    function(x) rnorm(1, x["mean"], x["sd"]),
    numeric(1),
    USE.NAMES = FALSE
  )

  if (is.unsorted(benchmarks)) {
    cli::cli_warn(
      c(
        "!" = "Fuzzy schema benchmarks were reordered due to overlapping distributions.",
        "i" = "This can happen when standard deviations are large relative to differences between group means.",
        "i" = "Consider reducing standard deviations in the fuzzy schema or set `allow_reorder = TRUE`."
      )
    )
  }

  benchmarks <- c(-Inf, midpoints(sort(benchmarks)), Inf)
  thresholds <- benchmarks_to_thresholds(benchmarks)
  names(thresholds) <- names(schema)
  schema <- ssu_schema(thresholds, type = "fixed")
  ssu_fixed(weights, ssu, schema, reuse_weights = reuse_weights, ...)
}
