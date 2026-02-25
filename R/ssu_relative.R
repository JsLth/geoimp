#' @rdname ssu_fixed
#' @export
ssu_relative <- function(weights,
                         ssu,
                         schema,
                         reuse_weights = TRUE,
                         ...) {
  probs <- unique(unlist(schema, use.names = FALSE))
  benchmarks <- quantile(weights, probs = probs, na.rm = TRUE)
  thresholds <- benchmarks_to_thresholds(benchmarks)
  names(thresholds) <- names(schema)
  schema <- ssu_schema(thresholds, type = "fixed")
  ssu_fixed(weights, ssu, schema, reuse_weights = reuse_weights, ...)
}
