#' Probabilistic secondary sampling
#' @description
#' Secondary sampling function to perform sampling from a probability
#' distribution over population values. Cells are weighted on their likelihood
#' in the distribution. Unlike in \code{\link{ssu_fixed}}, not thresholds are
#' sampled from a distribution but cells in the weights raster.
#'
#' Dirichlet
#' distribution. Defines stochastic thresholds where cells that align with
#' the survey classification have a higher probability of being sampled. Unlike
#' in \code{\link{ssu_fixed}} and \code{\link{ssu_tum}}, sampling is
#' probabilistic and can happen in any cell.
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
ssu_lcm <- function(group,
                    size,
                    weights,
                    lookup,
                    ...) {

}
