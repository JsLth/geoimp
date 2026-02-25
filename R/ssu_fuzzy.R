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

  thresholds <- benchmarks_to_thresholds(benchmarks)
  schema <- ssu_schema(thresholds, type = "fixed")
  ssu_fixed(weights, ssu, schema, reuse_weights = reuse_weights, ...)
}
