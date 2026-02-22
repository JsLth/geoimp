#' SSU mapping generator
#' @description
#' Generate an SSU mapping by deriving class intervals. Wrapper around
#' \code{\link[classInt]{classIntervals}}. SSU mappings are generally used
#' as a reference to partition secondary sampling units in
#' \code{\link{wt_strata}}.
#'
#' For converting a named list or dataframe with threshold intervals, use
#' \code{as_mapping}.
#'
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is later used for \code{\link{wt_strata}}.
#' @param ssu Factor representing the secondary sampling unit (SSU) in
#' \code{\link{wt_strata}}. For reasonable results, the levels should be
#' ordinal and ordered ascending.
#' @param style Method to generate thresholds. Passed to
#' \code{\link[classInt]{classIntervals}}.
#' @param ... Further arguments passed to
#' \code{\link[classInt]{classIntervals}}. For \code{as_mapping}, arguments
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
#' @returns A mapping, i.e. a named list containing a range of values
#' for each name.
#'
#' @export
#'
#' @examples
#' dummy <- dummy_data()
#'
#' # derive mapping from data
#' create_mapping(dummy$pop, dummy$survey$place_type)
#' create_mapping(dummy$pop, dummy$survey$place_type, style = "kmeans")
#'
#' # convert list to mapping
#' mapping_list <- list(
#'   Village = c(0, 300),
#'   Town = c(300, 800),
#'   Suburb = c(800, 1500),
#'   City = c(1500, 2500)
#' )
#' as_mapping(mapping_list)
#'
#' # convert dataframe to mapping table
#' mapping_df <- data.frame(
#'   category = c("Village", "Town", "Suburb", "City"),
#'   lower = c(0, 300, 800, 1500),
#'   upper = c(300, 800, 1500, 2500)
#' )
#' as_mapping(mapping_df)
proto_mapping <- function(weights,
                          ssu,
                          method = "fixed",
                          style = "quantile",
                          closure = "left",
                          ...,
                          rel_sd = 0.1,
                          drop_zero = TRUE) {
  rlang::arg_match(method, c("fixed", "ideal", "fuzzy", "soft"))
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

  groups <- levels(ssu)
  n <- length(unique(ssu))
  weights_mat <- drop_na(as.matrix(weights))
  bins <- classInt::classIntervals(weights_mat, n, style = style, ...)$brks
  bins <- switch(
    method,
    fixed = benchmarks_to_thresholds(bins),
    ideal = as.list(midpoints(bins)),
    fuzzy = lapply(midpoints(bins), function(x) c(mean = x, sd = x * rel_sd)),
    soft = lapply(midpoints(bins), function(x) c(mean = x, sd = x * rel_sd))
  )
  names(bins) <- groups
  mapping <- ssu_mapping(bins, method = method, ...)

  names(mapping) <- groups
  class(mapping) <- "ssu_mapping"
  mapping
}


make_thresholds <- function(i, bins, closure = "left") {
  thresh <- c(bins[i], bins[i + 1])
  thresh[is.na(thresh)] <- Inf
  thresh <- unname(thresh)
  browser()
  as_threshold(thresh, i = i, length(bins), closure = closure)
}


ssu_mapping <- function(...,
                        method = "fixed",
                        closure = "left",
                        decay = 5) {
  if (!is.null(...names())) {
    x <- list(...)
  } else {
    x <- ..1
    check_named(x)
  }

  rlang::arg_match(method, c("fixed", "ideal", "fuzzy", "soft", "relative"))
  .ssu_mapping(
    x,
    method,
    n_bins = length(x) + 1,
    groups = names(x),
    closure = closure,
    decay = decay
  )
}


.ssu_mapping <- function(x, method = "fixed", ...) {
  args <- list(...)
  idx <- switch(method, ideal = names(x), seq_along(x))

  mapping <- .map(
    as_threshold,
    dots = list(x = x, i = idx),
    MoreArgs = c(method = method, args)
  )

  names(mapping) <- names(x)
  class(mapping) <- "ssu_mapping"
  attr(mapping, "method") <- method
  attr(mapping, "args") <- args
  mapping
}


# fixed: list(village = c(0, 100), town = c(100, 300), city = c(300, 1000))
# tum: list(
#   village = c(mean = 100, sd = 50),
#   town = c(mean = 300, sd = 50),
#   city = c(mean = 1000, sd = 50)
# )
# lcm:
# mam: list(
#   village = list(village = 0.9, town = 0.07, city = 0.03),
#   town = list(town = 0.9, village = 0.05, city = 0.05),
#   city = list(city = 0.9, town = 0.07, village = 0.03)
# )


as_threshold <- function(x, i, method = "fixed", ...) {
  threshold <- switch(
    method,
    fixed = as_threshold_fixed(x, i, ...),
    ideal = as_threshold_ideal(x, i, ...),
    fuzzy = as_threshold_dist(x, i, ...),
    soft = as_threshold_dist(x, i, ...),
    relative = as_threshold_quantile(x, i, ...)
  )

  class(threshold) <- "gi_threshold"
  threshold
}


as_threshold_fixed <- function(x, i, n_bins, groups, closure = "left", ...) {
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2)
  names(x) <- c("lower", "upper")
  attr(x, "close_left") <- i == 1 ||
    identical(closure, "left")
  attr(x, "close_right") <- i == n_bins - 1 ||
    identical(closure, "right")
  x
}


as_threshold_ideal <- function(x, i, n_bins, groups, ...) {
  x <- unlist(x[1])
  check_vector(x, ptype = numeric(), size = 1)
  x
}


as_threshold_dist <- function(x, i, groups, ...) {
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2)
  names(x) <- c("mean", "sd")
  x
}


as_threshold_quantile <- function(x, i, groups, ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2, name = name)
  check_range(x, 0, 1, name = name)
  names(x) <- c("lower", "upper")
  x
}


#' @export
format.ssu_mapping <- function(x, ...) {
  method <- attr(x, "method")
  method_fmt <- switch(
    method,
    fixed = "fixed thresholds",
    ideal = "ideal thresholds",
    fuzzy = "fuzzy thresholds",
    soft = "soft thresholds",
    relative = "relative thresholds"
  )
  prefix <- sprintf("SSU mapping using %s", method_fmt)
  prefix <- paste0(
    prefix, "\n",
    switch(
      method,
      fixed = "Points are only sampled within these thresholds.",
      ideal = "Points are sampled based on distance to these benchmarks.",
      fuzzy = "Points are sampled within thresholds around these distributions.",
      soft = "Points have a probability of being sampled within these distributions.",
      relative = "Points are sampled within these quantiles of the respective sampling unit."
    )
  )

  suffix <- switch(
    method,
    ideal = sprintf(
      "\n\nWeight(cell) = exp(-\u03bb \u00d7 |log(weight) - log(benchmark)|\u00b2)\n  where \u03bb = %s",
      attr(x, "decay")
    ),
    soft = "\n\nCells weighted by likelihood under reported groups distribution.",
    relative = "\n\nQuantiles are computed for each sampling unit",
    ""
  )

  paste0(prefix, "\n\n", format_mapping(x, ...), suffix)
}


#' @export
print.ssu_mapping <- function(x, ...) {
  cat(format(x, ...), "\n")
  invisible(x)
}


format_mapping <- function(x, ...) {
  nc <- nchar(names(x))
  max_nc <- max(nc)
  args <- attr(x, "args")
  fmt_fun <- switch(
    attr(x, "method"),
    fixed = format_mapping_fixed,
    ideal = format_mapping_ideal,
    fuzzy = format_mapping_fuzzy,
    soft = format_mapping_soft,
    relative = format_mapping_relative
  )
  fields <- do.call(lapply, c(list(names(x), fmt_fun, x, max_nc = max_nc), args))
  paste(fields, collapse = "\n")
}


format_mapping_fixed <- function(name, mapping, max_nc, ...) {
  field <- mapping[[name]]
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
}


format_mapping_ideal <- function(name, mapping, max_nc, ...) {
  field <- mapping[[name]]
  cur_nc <- nchar(name) - 1
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(cli::col_red(field))
  sprintf(
    "%s%s= %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_mapping_fuzzy <- function(name, mapping, max_nc, dist_fun, ...) {
  field <- mapping[[name]]
  cur_nc <- nchar(name) - 1
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "N(mean = %s, sd = %s)",
    cli::col_red(field[[1]]),
    cli::col_red(field[[2]])
  ))
  sprintf(
    "%s%s~ %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_mapping_soft <- function(name, mapping, max_nc, dist_fun, ...) {
  field <- mapping[[name]]
  cur_nc <- nchar(name) - 1
  ws <- strrep(" ", max_nc - cur_nc)
  dist_name <- switch(dist_fun, normal = "N", lognormal = "ln N", uniform = "U")
  call <- cli::style_bold(sprintf(
    "%s(%s = %s, %s = %s)",
    dist_name,
    switch(dist_fun, uniform = "a", "\u03bc"),
    cli::col_red(field[["mean"]]),
    switch(dist_fun, uniform = "b", "\u03c3"),
    cli::col_red(field[["sd"]])
  ))
  name <- sprintf("P('%s' | weight)", name)
  sprintf(
    "%s%s~ %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_mapping_relative <- function(name, mapping, max_nc, ...) {
  field <- mapping[[name]]
  cur_nc <- nchar(name) - 1
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "Q[%s, %s]",
    cli::col_red(field[["lower"]]),
    cli::col_red(field[["upper"]])
  ))
  sprintf(
    "%s%s= %s",
    cli::style_italic(name),
    ws,
    call
  )
}


benchmarks_to_thresholds <- function(bench) {
  lapply(1:(length(bench) - 1), function(i) bench[i:(i + 1)])
}


midpoints <- function(x) {
  (x[-length(x)] + x[-1]) / 2
}
