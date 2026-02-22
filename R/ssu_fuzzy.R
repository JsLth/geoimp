#' Threshold uncertainty secondary sampling
#' @description
#' Secondary sampling function to perform sampling using a threshold
#' uncertainty model (TUM). Defines fuzzy thresholds that are sampled from
#' a normal distribution. Unlike in \code{\link{ssu_fixed}}, thresholds are
#' not fixed but can change between imputations.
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
ssu_fuzzy <- function(group,
                      size,
                      weights,
                      lookup,
                      ...,
                      adj_threshold = FALSE,
                      void_threshold = FALSE,
                      reuse_weights = TRUE) {
  benchmarks <- vapply(
    lookup,
    function(x) rnorm(1, x["mean"], x["sd"]),
    numeric(1),
    USE.NAMES = FALSE
  )

  thresholds <- benchmarks_to_thresholds(benchmarks)
  lookup <- ssu_mapping(thresholds, method = "fixed")
  ssu_fixed(group, size, weights, thresholds, ...)
}
