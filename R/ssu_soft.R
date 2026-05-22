#' @rdname ssu_fixed
#' @export
ssu_soft <- function(weights,
                     ssu,
                     schema,
                     ...) {
  n <- table(ssu)
  n <- n[n > 0]

  .map(
    ssu_soft_single,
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


ssu_soft_single <- function(group,
                            size,
                            weights,
                            schema,
                            ...) {
  params <- schema[[group]]
  mean <- params[["mean"]]
  sd <- params[["sd"]]

  if (is_spatial_raster(weights)) {
    lik <- dnorm(weights[], mean = mean, sd = sd)
    max_lik <- dnorm(mean, mean = mean, sd = sd)
    weights[] <- lik / max_lik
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
    lik <- dnorm(weight_vals, mean = mean, sd = sd)
    max_lik <- dnorm(mean, mean = mean, sd = sd)
    weights <- lik / max_lik
    weights[weights[[1]] <= 1e-10] <- NA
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


check_zero_weight <- function(weights) {
  if (all(is.na(weights)) || sum(weights, na.rm = TRUE) < 1e-6) {
    geoimp_abort(
      "All cells have essentially zero weight.",
      "i" = "Consider adjusting the schema benchmarks."
    )
  }
}


check_weight_concentration <- function(weights) {
  weights <- sort(weights[!is.na(weights)], decreasing = TRUE)
  cum_weights <- cumsum(weights) / sum(weights)

  weight_90pct <- which(cum_weights >= 0.9)[1] / length(weights)

  if (weight_90pct < 0.1) {
    cli::cli_warn(c(
      "!" = "Weights are highly concentrated: 90% of weight on <10% of cells.",
      "i" = "Consider adjusting schema for more spread."
    ))
  }
}
