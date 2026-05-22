#' Schemas for secondary sampling
#' @description
#' Creates schemas for secondary sampling in \code{\link{wt_strata}}. Schemas
#' provide ways to "translate" between weights rasters and auxiliary survey
#' data. Example: When a survey respondent states they live in a small town,
#' what population values does this correspond to?
#'
#' @param ... Either a single named list or multiple named arguments where
#' the names provide the group names and the values represent thresholds or
#' benchmarks.
#' @param type Type of schema. Must be one of \code{fixed}, \code{fuzzy},
#' \code{prob}, \code{ideal}, or \code{relative}. See Details. Defaults to
#' \code{fixed}. The following parameters must be provided with each group in
#' \code{...}:
#' \itemize{
#'  \item{\code{fixed}: A lower and upper threshold}
#'  \item{\code{fuzzy}: A mean and standard deviation}
#'  \item{\code{soft}: A mean and standard deviation}
#'  \item{\code{ideal} An ideal value (optionally, a decay value that overwrites
#'  the one specified in \code{kernel})}
#'  \item{\code{relative}: A lower and upper threshold specified as a
#'  proportion (0 to 1)}
#' }
#' @param closure If \code{type} is \code{"fixed"}, a character string
#' specifying whether threshold intervals are closed on the left or the right.
#' Can be \code{"left"} (default) or \code{"right"}. Interval closures are
#' relevant when a cell is tied between two thresholds in
#' \code{\link{wt_strata}}. This argument can become important
#' when working with integers where ties can occur.
#' @param adj_threshold If \code{type} is \code{"fixed"} or \code{"fuzzy"},
#' whether to allow second-stage sampling to automatically
#' adjust the selected schema group if no SSUs can be selected. If \code{TRUE}
#' and no values in \code{weights} fit the threshold, the threshold is
#' dynamically adjusted upwards and downwards until sampling is possible.
#'
#' Adjustment successively checks whether the neighboring schema groups
#' produce a valid threshold until all indices are consumed. If no valid
#' threshold can be found, either aborts or sets the threshold range to
#' \code{c(-Inf, Inf)} if \code{void_threshold = TRUE}.
#'
#' For example, the selected threshold could be a high population density in a
#' sparsely populated PSU. In this case, no cell or polygon could be selected.
#' By default, this would result in an error. If schema adjustment is allowed,
#' the schema index would be adjusted downwards until sampling is possible.
#' @param void_threshold If \code{type} is \code{"fixed"} or \code{"fuzzy"},
#' whether to allow second-stage sampling to sample
#' locations anywhere and effectively void the threshold if threshold
#' adjustment is not successful. If \code{FALSE}, signals an error in this
#' case. Setting this to \code{TRUE} maximizes the error tolerance of the
#' algorithm but eliminates weighting for affected locations. If the schema
#' covers the entire range of values in \code{weights}, this argument should
#' do nothing. Ignored if \code{adj_threshold} is \code{FALSE}. Consider this
#' argument a nuclear option, if threshold adjustment is not sufficient.
#' @param warn_reorder If \code{type} is \code{"fuzzy"}, thresholds can
#' sometimes be invalid when standard deviations are too wide and distributions
#' overlap each other. In such cases, benchmarks of a higher group can be
#' smaller than those of lower groups. The algorithm sorts all benchmarks
#' such that thresholds are strictly ascending. This behavior
#' should not be a problem if the overlap of distributions is small. However,
#' if the overlap is large, sorting can lead to unexpected results. If
#' \code{warn_reorder} is \code{TRUE} (default), the geoimpuation algorithm
#' a warning if sorting is necessary.
#' @param default_sd If \code{type} is \code{"fuzzy"} or \code{"soft"},
#' specifies a default standard deviation. Defaults to \code{NULL}, in which
#' case the standard deviation is derived from \code{cv} or specified directly
#' in \code{...}.
#' @param cv If \code{type} is \code{"fuzzy"} or \code{"soft"}, specifies a
#' coefficient of variation to compute a fallback standard deviation. Defaults
#' to 0.2. This value is multiplied with the mean to estimate a reasonable
#' standard deviation.
#' @param kernel If \code{type} is \code{"ideal"}, a
#' \link[=kernel_gauss]{kernel function} that describes the decay around an
#' ideal value. The function needs to accept exactly one argument (a distance
#' vector). Distances are scaled according to the \code{dist_scale} argument.
#' @param dist_scale If \code{type} is \code{"ideal"}, a character string
#' describing the kind of scaling to apply to distances before entering the
#' kernel function. Must be one of \code{"absolute"} (unscaled), \code{"log"}
#' (log difference), or \code{"relative"} (proportional difference). Defaults
#' to \code{"log"}.
#' @param decay If \code{type} is \code{"ideal"}, specifies the default rate
#' of decay from the ideal benchmark. Higher values indicate a higher decay.
#' Note that values around 1 are only sensible for log or relative scales. The
#' optional decay specified in \code{...} overwrites this argument. If
#' \code{dist_scale} is \code{"absolute"}, consider normalizing the decay
#' rate by setting \code{normalize_decay} to \code{TRUE}. Defaults to 1.
#' @param normalize_decay If \code{type} is \code{"ideal"} and \code{dist_scale}
#' is \code{"absolute"}, the decay parameter must correspond to the scale of
#' the data. If \code{normalize_decay} is \code{TRUE}, normalizes the decay
#' parameter based on the mean of the differences of the schema benchmarks.
#' Ignored if \code{dist_scale} is \code{"log"} or \code{"relative"}. Defaults
#' to \code{TRUE}.
#'
#' @returns An SSU schema, i.e. a named list containing
#' thresholds or benchmarks for each name.
#'
#' @export
#'
#' @details
#' Schemas distinguish thresholds and benchmarks. Thresholds are intervals
#' in which points are allowed to be sampled. Benchmarks are "optimal" points
#' around which points are allowed to be sampled, e.g. through a kernel function
#' or statistical distribution.
#'
#' There are five kinds of schema types:
#'
#' \describe{
#'  \item{\code{fixed}}{Fixed schemas define "hard" thresholds that are
#'    known in advance and do not change during sampling. For each group,
#'    a lower and an upper boundary need to be provided.}
#'
#'  \item{\code{fuzzy}}{Fuzzy schemas define benchmarks that are used to
#'    sample fixed thresholds from a normal distribution for each PSU. In
#'    other words, thresholds are not fixed for all PSUs but change to a
#'    certain degree and can account for threshold uncertainty. For each
#'    group, a mean and standard deviation need to be provided.}
#'
#'  \item{\code{soft}}{Soft schemas define benchmarks that are used to
#'    weight raster cells according to their likelihood in a normal
#'    distribution. You may want to use soft schemas, if raster weights
#'    and survey responses have a uncertain or noisy relationship. For each
#'    group, a mean and standard deviation need to be provided.}
#'
#'  \item{\code{ideal}}{Ideal schemas define prototypical benchmarks that are
#'    used to weight raster cells according to their proximity to these ideals
#'    using a kernel function. You may want to use ideal schemas, if you
#'    believe each group has an ideal value and cells should be weighted by
#'    how similar they are to this prototype. For each group, an ideal value
#'    needs to be provided.}
#'
#'  \item{\code{relative}}{Relative schemas define variable thresholds that
#'    are specified as percentiles of the population in each PSU. The exact
#'    thresholds are recomputed for each PSU. You may want to use relative
#'    schemas if PSUs are structurally different and you need to account for
#'    local contexts. For each group, a lower and upper probability need to
#'    be provided.}
#' }
#'
#' @examples
#' # two types of schemas
#' # 1. threshold-based schemas require ranges of values
#' ssu_schema(
#'   village = c(0, 200),
#'   town = c(200, 500),
#'   city = c(500, Inf),
#'   type = "fixed"
#' )
#'
#' # 2. benchmark-based schemas require "prototypical" midpoints
#' ssu_schema(
#'   village = 100,
#'   town = 350,
#'   city = 750,
#'   type = "ideal"
#' )
#'
#' # stochastic schemas must be specified using mean and sd
#' ssu_schema(
#'   village = c(mean = 100, sd = 100),
#'   town = c(mean = 350, sd = 200),
#'   city = c(mean = 750, sd = 1000),
#'   type = "soft"
#' )
#'
#' ssu_schema(
#'   village = c(mean = 100, sd = 100),
#'   town = c(mean = 400, sd = 400),
#'   city = c(mean = 1000, sd = 1000),
#'   type = "fuzzy"
#' )
#'
#' # relative schemas specify probabilities and cannot exceed [0, 1]
#' ssu_schema(
#'   village = c(0, 0.33),
#'   town = c(0.33, 0.66),
#'   city = c(0.66, 1),
#'   type = "relative"
#' )
#'
#' # thresholds or benchmarks can be provided as arguments or as a list
#' schema_list <- list(
#'   village = c(0, 200),
#'   town = c(200, 500),
#'   city = c(500, Inf)
#' )
#' ssu_schema(schema_list)
ssu_schema <- function(...,
                       type = "fixed",
                       closure = "left",
                       adj_threshold = FALSE,
                       void_threshold = FALSE,
                       warn_reorder = TRUE,
                       default_sd = NULL,
                       cv = 0.2,
                       kernel = kernel_bisquare,
                       dist_scale = "log",
                       decay = 1,
                       normalize_decay = TRUE) {
  if (!is.null(...names())) {
    check_dots_named(...)
    x <- list(...)
  } else {
    x <- ..1

    if (is.null(names(x))) {
      cli::cli_abort(
        "When providing unnamed arguments to `...`, the first argument must be a named list.",
      )
    }
  }

  rlang::arg_match(type, c("fixed", "ideal", "fuzzy", "soft", "relative"))

  .ssu_schema(
    x,
    type,
    n_bins = length(x) + 1,
    groups = names(x),
    closure = closure,
    adj_threshold = adj_threshold,
    void_threshold = void_threshold,
    warn_reorder = warn_reorder,
    default_sd = default_sd,
    cv = cv,
    kernel = kernel,
    dist_scale = dist_scale,
    decay = decay,
    normalize_decay = normalize_decay
  )
}


.ssu_schema <- function(x, type = "fixed", ...) {
  args <- list(...)

  if (identical(type, "ideal") &&
      identical(args$dist_scale, "absolute") &&
      isTRUE(args$normalize_decay)) {
    try(args$mean_diff <- mean(abs(diff(unlist(x)))))
  }

  schema <- .map(
    as_threshold,
    dots = list(x = x, i = seq_along(x)),
    MoreArgs = c(type = type, args)
  )

  schema <- sort_list(schema)
  validate_schema_order(schema, type)

  args <- args[!names(args) %in% c("n_bins", "groups")]
  names(schema) <- names(x)
  class(schema) <- "ssu_schema"
  attr(schema, "type") <- type
  attr(schema, "args") <- args
  schema
}


benchmarks_to_thresholds <- function(bench) {
  lapply(1:(length(bench) - 1), function(i) bench[i:(i + 1)])
}


midpoints <- function(x) {
  (x[-length(x)] + x[-1]) / 2
}


validate_schema_order <- function(schema, type) {
  switch(
    type,
    #fixed = check_overlap(schema),
    #relative = check_overlap(schema),
    fuzzy = check_ascending(lapply(schema, \(x) x[[1]])),
    soft = check_ascending(lapply(schema, \(x) x[[1]])),
    ideal = check_ascending(lapply(schema, \(x) x[[1]]))
  )
}


sort_list <- function(x) {
  width <- min(lengths(x))
  vals <- lapply(seq_len(width), function(i) {
    vapply(x, `[[`, numeric(1), i)
  })
  x[do.call(order, vals)]
}


check_overlap <- function(schema) {
  if (is_overlapping(schema)) {
    geoimp_abort("Thresholds are not allowed to overlap")
  }
}


check_ascending <- function(schema) {
  if (!is_ascending(schema)) {
    geoimp_abort(c("Benchmarks must be strictly ascending."))
  }
}


is_overlapping <- function(x) {
  mat <- do.call(rbind, x)
  mat <- mat[order(mat[, 1]), , drop = FALSE]

  starts <- mat[-1, 1]
  ends <- mat[-nrow(mat), 2]

  any(starts < ends)
}


is_ascending <- function(x) {
  all(diff(unlist(x)) > 0)
}
