#' @rdname ssu_fixed
#' @export
ssu_ideal <- function(weights,
                      ssu,
                      schema,
                      ...) {
  n <- table(ssu)
  n <- n[n > 0]

  .map(
    ssu_ideal_single,
    dots = list(
      group = names(n),
      size = n
    ),
    MoreArgs = list(
      weights = weights,
      schema = schema,
      ...
    )
  )
}


ssu_ideal_single <- function(group,
                             size,
                             weights,
                             schema,
                             ...) {
  ideal <- as.vector(schema[[group]])
  extra_args <- attr(schema, "args")
  kernel_fn <- extra_args$kernel
  dist_scale <- extra_args$dist_scale

  if (is_spatial_raster(weights)) {
    distances <- abs_diff(ideal, weights, scale = dist_scale)
    weights[] <- kernel_fn(distances[])
    weights[weights < 1e-10] <- NA
    check_weights_overflow(weights, size, ...)
    check_zero_weight(weights[])
    check_weight_concentration(weights[])

    samp <- wt_sample_raster(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  } else {
    weight_vals <- weights[[1]]
    distances <- abs_diff(ideal, weight_vals, scale = dist_scale)
    weights <- kernel_fn(distances)
    weights <- weights[weights[[1]] >= 1e-10, ]
    check_weights_overflow(weights, size, ...)
    check_zero_weight(weights)
    check_weight_concentration(weights)

    samp <- wt_sample_vector(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  }

  crop_sample(samp, size)
}


abs_diff <- function(x, y, scale = "log") {
  switch(
    scale,
    absolute = abs(y - x),
    relative = abs(y - x) / x,
    log = abs(log(y) - log(x))
  )
}
