#' Ideal benchmark secondary sampling
#' @description
#' Secondary sampling function to perform sampling based on an "ideal"
#' population. Cells are weighted by how close they are to this ideal. Unlike
#' \code{\link{ssu_soft}}, probabilities are not based on a statistical
#' distribution but on a distance decay function.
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
ssu_ideal <- function(group,
                      size,
                      weights,
                      lookup,
                      ...) {
  browser()
}
