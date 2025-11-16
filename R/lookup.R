#' Lookup table generator
#' @description
#' Generate a lookup table by deriving class intervals. Wrapper around
#' \code{\link[classInt]{classIntervals}}. Lookup tables are generally used
#' as a reference to partition secondary sampling units in
#' \code{\link{wt_strata}}.
#'
#' For converting a named list or dataframe with threshold intervals, use
#' \code{as_lookup}.
#'
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is later used for \code{\link{wt_strata}}.
#' @param ssu Factor representing the secondary sampling unit (SSU) in
#' \code{\link{wt_strata}}. For reasonable results, the levels should be
#' ordinal and ordered ascending.
#' @param style Method to generate thresholds. Passed to
#' \code{\link[classInt]{classIntervals}}.
#' @param ... Further arguments passed to
#' \code{\link[classInt]{classIntervals}}. For \code{as_lookup}, arguments
#' passed to other methods.
#' @param drop_zero Whether to remove all zeroes from \code{weights}. Can be
#' useful to prevent biases in rasters that are predominantly zero.
#' @param x A named list or dataframe containing interval information.
#' Lists are expected to be named and contain two numeric values per list
#' element (the lower and upper boundaries). Dataframes are expected to
#' contain at least three columns where the first column is the factor value
#' and the other two columns are the lower and upper boundaries.
#' @param closure Character string specifying whether threshold intervals
#' are closed on the left or the right. Can be \code{"left"} (default) or
#' \code{"right"}. Interval closures are relevant when a cell is tied between
#' two thresholds in \code{\link{wt_strata}}. This argument can become important
#' when working with integers where ties can occur.
#'
#' @returns A lookup table, i.e. a named list containing a range of values
#' for each name.
#'
#' @export
#'
#' @examples
#' dummy <- dummy_data()
#'
#' # derive lookup table from data
#' create_lookup(dummy$pop, dummy$survey$place_type)
#' create_lookup(dummy$pop, dummy$survey$place_type, style = "kmeans")
#'
#' # convert list to lookup table
#' lookup_list <- list(
#'   Village = c(0, 300),
#'   Town = c(300, 800),
#'   Suburb = c(800, 1500),
#'   City = c(1500, 2500)
#' )
#' as_lookup(lookup_list)
#'
#' # convert dataframe to lookup table
#' lookup_df <- data.frame(
#'   category = c("Village", "Town", "Suburb", "City"),
#'   lower = c(0, 300, 800, 1500),
#'   upper = c(300, 800, 1500, 2500)
#' )
#' as_lookup(lookup_df)
create_lookup <- function(weights,
                          ssu,
                          style = "quantile",
                          closure = "left",
                          ...,
                          drop_zero = TRUE) {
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

  n <- length(unique(ssu))
  weights_mat <- drop_na(as.matrix(weights))
  bins <- classInt::classIntervals(weights_mat, n, style = style, ...)
  lookup <- lapply(seq_len(n), make_thresholds, bins$brks, closure = closure)

  names(lookup) <- levels(ssu)
  class(lookup) <- "lookup"
  lookup
}


#' @export
#' @rdname create_lookup
as_lookup <- function(x, ...) {
  UseMethod("as_lookup")
}


#' @export
#' @rdname create_lookup
as_lookup.list <- function(x, ..., closure = "left") {
  check_named(x)
  lookup <- .map(
    as_threshold,
    dots = list(x = x, i = seq_along(x)),
    MoreArgs = list(n_bins = length(x) + 1, closure = closure)
  )
  names(lookup) <- names(x)
  class(lookup) <- "lookup"
  lookup
}


#' @export
#' @rdname create_lookup
as_lookup.data.frame <- function(x, ..., closure = "left") {
  x <- x[1:3]
  names(x) <- c("name", "lower", "upper")
  n_bins <- nrow(x)
  intervals <- .map(c, x[c("lower", "upper")], NULL)
  lookup <- .map(
    as_threshold,
    dots = list(intervals, seq_len(n_bins)),
    MoreArgs = list(n_bins = n_bins, closure = closure)
  )
  names(lookup) <- x$name
  class(lookup) <- "lookup"
  lookup
}


make_thresholds <- function(i, bins, closure = "left") {
  thresh <- c(bins[i], bins[i + 1])
  thresh[is.na(thresh)] <- Inf
  thresh <- unname(thresh)
  as_threshold(thresh, i = i, length(bins), closure = closure)
}


as_threshold <- function(x, i, n_bins, closure = "left") {
  check_vector(x, ptype = numeric(), size = 2)
  attr(x, "close_left") <- i == 1 ||
    identical(closure, "left")
  attr(x, "close_right") <- i == n_bins - 1 ||
    identical(closure, "right")
  class(x) <- "gi_threshold"
  x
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
      "%s%s%s",
      ifelse(isTRUE(attr(field, "close_left")), "[", "("),
      paste(cli::col_red(field), collapse = ", "),
      ifelse(isTRUE(attr(field, "close_right")), "]", ")")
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
