#' Lookup table generator
#' @description
#' Generate a lookup table by deriving class intervals. Wrapper around
#' \code{\link[classInt]{classIntervals}}. Lookup tables are generally used
#' as a reference to partition secondary sampling units in
#' \code{\link{wt_strata}}.
#'
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is later used for \code{\link{wt_strata}}.
#' @param ssu Factor representing the secondary sampling unit (SSU) in
#' \code{\link{wt_strata}}. For reasonable results, the levels should be
#' ordinal and ordered ascending.
#' @param style Method to generate thresholds. Passed to
#' \code{\link[classInt]{classIntervals}}.
#' @param ... Further arguments passed to
#' \code{\link[classInt]{classIntervals}}.
#' @param drop_zero Whether to remove all zeroes from \code{weights}. Can be
#' useful to prevent biases in rasters that are predominantly zero.
#'
#' @returns A lookup table, i.e. a named list containing a range of values
#' for each name.
#'
#' @export
create_lookup <- function(weights,
                          ssu,
                          style = "quantile",
                          ...,
                          drop_zero = TRUE) {
  style <- match.arg(style, c(
    "fixed", "sd", "equal", "quantile", "kmeans",
    "hclust", "bclust", "fisher", "jenks"
  ))

  if (!is.factor(ssu)) {
    geoimp_abort(
      "If no lookup table is provided, `ssu` must be factor with ordered levels.",
    )
  }

  if (drop_zero) {
    weights[weights == 0] <- NA
  }

  n <- length(unique(ssu))
  weights_mat <- drop_na(as.matrix(weights))
  bins <- classInt::classIntervals(weights_mat, n, style = style, ...)
  lookup <- lapply(seq_len(n), make_thresholds, bins$brks)

  names(lookup) <- levels(ssu)
  class(lookup) <- "lookup"
  lookup
}


bin_equal <- function(x, n) {
  n_ssu <- length(unique(ssu))
  range <- unlist(global(x, fun = "range", na.rm = TRUE))
  bins <- seq(range[1], range[2], length.out = n_ssu)
  lapply(seq_along(bins), make_thresholds, bins)
}


bin_quantile <- function(x, n) {
  n_ssu <- length(unique(ssu))
  probs <- seq(0, 1, length.out = n_ssu)
  bins <- global(x, fun = quantile, na.rm = TRUE, probs = probs)
  bins <- unlist(bins)
  bins[1] <- 0
  lapply(seq_along(bins), make_thresholds, bins)
}


bin_sd <- function(x, n) {
  mean <- unlist(global(x, fun = "mean", na.rm = TRUE))
  sd <- unlist(global(x, fun = "sd", na.rm = TRUE))
  sds <- seq(-2, 2, length.out = n_ssu)
  bins <- sort(mean + sds * sd)
  lapply(seq_along(bins), make_thresholds, bins)
}


bin_kmeans <- function(x, n) {
  n_ssu <- length(unique(ssu))
  clusters <- stats::kmeans(x[!is.na(x)], n_ssu)
  bins <- sort(clusters$centers)
  lapply(seq_along(bins), make_thresholds, bins)
}


bin_hist <- function(x, n) {
  browser()
  bins <- hist(x, breaks = n, plot = FALSE)$breaks
  lapply(seq_along(bins), make_thresholds, bins)
}


make_thresholds <- function(i, bins) {
  thresh <- c(bins[i], bins[i + 1])
  thresh[is.na(thresh)] <- Inf
  unname(thresh)
}


#' @export
print.lookup <- function(x, ...) {
  nc <- nchar(names(x))
  max_nc <- max(nc)
  fields <- lapply(names(x), function(name) {
    field <- x[[name]]
    cur_nc <- nchar(name) - 1
    ws <- strrep(" ", max_nc - cur_nc)
    call <- cli::style_bold(sprintf(
      "c(%s)",
      paste(cli::col_red(field), collapse = ", ")
    ))
    sprintf(
      "%s%s= %s",
      cli::style_italic(name),
      ws,
      call
    )
  })
  msg <- paste(fields, collapse = "\n")
  cat(msg, sep = "\n")
  invisible(x)
}
