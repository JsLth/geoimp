wt_strata_ssu <- function(weights,
                          ssu,
                          schema,
                          reuse_weights = TRUE,
                          ...) {
  n <- table(ssu)
  n <- n[n > 0]

  .map(
    wt_strata_ssu_single,
    dots = list(group = names(n), size = n),
    MoreArgs = list(
      weights = weights,
      schema = schema,
      reuse_weights = reuse_weights,
      ...
    )
  )
}


wt_strata_ssu_single <- function(weights, group, size, schema, ...) {
  weights <- apply_schema(weights, group, schema, ...)
  wt_sample_flex(weights, size, ...)
}


apply_schema <- function(weights, group, schema, ...) {
  ssu_fun <- switch(
    attr(schema, "type"),
    fixed = ssu_fixed,
    ideal = ssu_ideal,
    fuzzy = ssu_fuzzy,
    relative = ssu_relative
  )

  ssu_fun(weights, group, schema, ...)
}


wt_sample_flex <- function(weights, size, ...) {
  if (is_spatial_raster(weights)) {
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_raster(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  } else {
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_vector(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  }

  crop_sample(samp, size)
}


crop_sample <- function(samp, size) {
  if (length(samp) < size) {
    geoimp_abort( # nocov start
      "Sampling did not produce enough points.",
      "This is an internal error. If it occurred, something is off."
    ) # nocov end
  }

  if (length(samp) > size) {
    samp <- samp[1]
  }

  samp
}
