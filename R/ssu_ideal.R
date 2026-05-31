#' @rdname ssu_fixed
#' @export
ssu_ideal <- function(weights, group, schema, ...) {
  params <- schema[[group]]
  extra_args <- attr(schema, "args")
  kernel_fn  <- extra_args$kernel
  dist_scale <- extra_args$dist_scale

  if (is_spatial_raster(weights)) {
    distances <- abs_diff(params[["ideal"]], weights, scale = dist_scale)
    weights[] <- kernel_fn(distances[], params[["decay"]])
    weights[weights < 1e-10] <- NA
  } else {
    distances <- abs_diff(params[["ideal"]], weights[[1]], scale = dist_scale)
    weights[[1]] <- kernel_fn(distances, params[["decay"]])
    weights <- weights[weights[[1]] >= 1e-10, ]
  }

  weights
}


abs_diff <- function(x, y, scale = "log") {
  switch(
    scale,
    absolute = abs(y - x),
    relative = abs(y - x) / x,
    log = abs(log(y) - log(x))
  )
}
