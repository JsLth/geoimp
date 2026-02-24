#' Relative secondary sampling
#' @description
#' Secondary sampling function to perform sampling based on quantiles.
#' Groups map to quantiles, rather than thresholds or benchmarks, that are
#' computed for each PSU. Hence, this function accounts for
#' local context instead of applying the same thresholds for each PSU.
#'
#' Should not be used directly, for use in \code{\link{wt_strata}}.
#'
#' @param group Secondary sampling group. This could, for example, be the
#' place specification a respondent that should be matched with the weights
#' raster.
#' @param size Number of points to sample.
#' @inheritParams wt_strata
#'
#' @returns The new sampled points for \code{group}.
#'
#' @export
ssu_relative <- function(group,
                         size,
                         weights,
                         schema,
                         ...) {
  browser()
}
