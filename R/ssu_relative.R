#' @rdname ssu_fixed
#' @export
ssu_relative <- function(weights, group, schema, reuse_weights = TRUE, ...) {
  new_schema <- thresholds_from_relative(weights, schema)
  apply_fixed_surface(weights, group, new_schema, reuse_weights)
}


thresholds_from_relative <- function(weights, schema) {
  probs <- unique(unlist(schema, use.names = FALSE))
  benchmarks <- quantile(weights, probs = probs, na.rm = TRUE)
  thresholds <- benchmarks_to_thresholds(benchmarks)
  names(thresholds) <- names(schema)
  args <- attr(schema, "args")
  args <- c(list(thresholds, type = "fixed"), args)
  do.call(ssu_schema, args)
}
