wt_strata_ssu <- function(group,
                          size,
                          weights,
                          lookup,
                          adj_threshold = FALSE,
                          void_threshold = FALSE,
                          reuse_weights = TRUE,
                          ...) {
  threshold <- lookup[[group]]

  if (adj_threshold) {
    threshold <- threshold_adjust(
      weights,
      threshold = threshold,
      lookup = lookup,
      void_threshold = void_threshold
    )
  } else if (!ssu_populated(weights, threshold)) {
    abort_lookup_failure()
  }

  if (is_spatial_raster(weights)) {
    within_threshold <- between(
      weights,
      threshold[1],
      threshold[2],
      close_lower = attr(threshold, "close_left"),
      close_upper = attr(threshold, "close_right")
    )
    weights[!within_threshold] <- NA
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_raster(
      weights,
      size = size,
      do_weight = reuse_weights,
      ...
    )
  } else {
    weights <- weights[between(weights[[1]], threshold[1], threshold[2])]
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_vector(
      weights,
      size = size,
      do_weight = reuse_weights,
      ...
    )
  }

  if (length(samp) < size) {
    geoimp_abort(
      "Sampling did not produce enough points.",
      "This is an internal error. If it occurred, something is off."
    )
  }

  if (length(samp) > size) {
    samp <- samp[1]
  }

  samp
}
