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
  args <- attr(schema, "args")
  args <- c(list(thresholds, type = "fixed"), args)
  schema <- do.call(ssu_schema, args)
  ssu_fixed(weights, ssu, schema, reuse_weights = reuse_weights, ...)
}
