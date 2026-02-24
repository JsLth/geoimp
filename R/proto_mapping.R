#' SSU schema generator
#' @description
#' Generate an SSU schema by deriving class intervals. Wrapper around
#' \code{\link[classInt]{classIntervals}}. SSU schemas are generally used
#' as a reference to partition secondary sampling units in
#' \code{\link{wt_strata}}.
#'
#' For converting a named list or dataframe with threshold intervals, use
#' \code{\link{ssu_schema}}. \code{proto_schema} is particularly for
#' prototyping or generating schemas from data and should only be used for
#' testing purposes.
#'
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is later used for \code{\link{wt_strata}}.
#' @param ssu Factor representing the secondary sampling unit (SSU) in
#' \code{\link{wt_strata}}. For reasonable results, the levels should be
#' ordinal and ordered ascending.
#' @param style Method to generate thresholds. Passed to
#' \code{\link[classInt]{classIntervals}}.
#' @param ... Further arguments passed to
#' \code{\link[classInt]{classIntervals}}. For \code{as_schema}, arguments
#' passed to other methods.
#' @param rel_sd If \code{style} is \code{fuzzy} or \code{prob}, the proportion
#' of each benchmark to assume as standard deviation. For example, if a
#' benchmark of 150 is computed and \code{rel_sd = 0.1}, the standard deviation
#' is assumed to be 15. Defaults to 0.1.
#' @param drop_zero Whether to remove all zeroes from \code{weights}. Can be
#' useful to prevent biases in rasters that are predominantly zero.
#' @param x A named list or dataframe containing interval information.
#' Lists are expected to be named and contain two numeric values per list
#' element (the lower and upper boundaries). Dataframes are expected to
#' contain at least three columns where the first column is the factor value
#' and the other two columns are the lower and upper boundaries.

#'
#' @returns A \link[=ssu_schema]{schema}, i.e. a named list containing
#' thresholds or benchmarks for each name.
#'
#' @export
#'
#' @examples
#' dummy <- dummy_data()
#'
#' # derive schema from data
#' proto_schema(dummy$pop, dummy$survey$place_type)
#' proto_schema(dummy$pop, dummy$survey$place_type, style = "kmeans")
proto_schema <- function(weights,
                          ssu,
                          type = "fixed",
                          style = "quantile",
                          closure = "left",
                          ...,
                          rel_sd = 0.1,
                          drop_zero = TRUE) {
  rlang::arg_match(type, c("fixed", "ideal", "fuzzy", "soft", "relative"))
  style <- match.arg(style, c(
    "fixed", "sd", "equal", "quantile", "kmeans",
    "hclust", "bclust", "fisher", "jenks"
  ))

  if (!is.factor(ssu)) {
    geoimp_abort("Argument `ssu` must be factor with ordered levels.")
  }

  if (drop_zero) {
    weights[weights == 0] <- NA
  }

  if (identical(style, "jenks")) {
    closure <- "right"
  }

  groups <- levels(ssu)
  n <- length(unique(ssu))
  weights_mat <- drop_na(as.matrix(weights))
  bins <- classInt::classIntervals(weights_mat, n, style = style, ...)$brks
  bins <- switch(
    type,
    fixed = benchmarks_to_thresholds(bins),
    ideal = as.list(midpoints(bins)),
    fuzzy = lapply(midpoints(bins), function(x) c(mean = x, sd = x * rel_sd)),
    soft = lapply(midpoints(bins), function(x) c(mean = x, sd = x * rel_sd)),
    relative = {
      probs <- bins / max(bins)
      probs[1] <- 0
      benchmarks_to_thresholds(probs)
    }
  )
  names(bins) <- groups
  ssu_schema(bins, type = type, ...)
}


make_thresholds <- function(i, bins, closure = "left") {
  thresh <- c(bins[i], bins[i + 1])
  thresh[is.na(thresh)] <- Inf
  thresh <- unname(thresh)
  as_threshold(thresh, i = i, length(bins), closure = closure)
}
