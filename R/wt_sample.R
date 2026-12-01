#' Weighted spatial sampling
#' @description
#' Take a spatial sample based on a weights dataset.
#'
#' @param x A spatial dataset containing either vector data (\code{sf},
#' \code{sfc}, \code{SpatVector}) or raster data (\code{SpatRaster}). This
#' dataset both describes the extent of the sampling area and contains the
#' feature used to weight the sampling.
#' @param size Number of points to sample.
#' @param power Numeric value that scales the impact of weighting.
#' \itemize{
#'  \item{\code{power = 0} draws an unweighted sample}
#'  \item{\code{0 < power < 1} reduces the impact of weighting}
#'  \item{\code{power = 1} draws normal weighted sample}
#'  \item{\code{power > 1} increases the impact of weighting}
#' }
#' @param weights If \code{x} is of class \code{sf}, \code{SpatVector} or
#' \code{SpatRaster}, specifies the column by which to weight the sampling.
#' Can also be \code{NULL} in which case sampling will be based on the first
#' column or layer in the dataset. If \code{x} is of class \code{sfc}, is
#' used to specify the weights vector directly, as \code{sfc} objects contain
#' no information about features.
#' @param method How to generate points from sampled polygons/cells.
#' \itemize{
#'  \item{\code{"centroid"} computes the geographic center.}
#'  \item{\code{"random"} performs random polygon sampling. If \code{x} is a
#'  vector dataset, uses \code{\link[sf:st_sample]{st_sample}(..., type = "random")}.
#'  Can be very slow for larger polygons. If \code{x} is a raster dataset,
#'  generates uniformly distributed raster values within the cell extent using
#' \code{\link{runif}}.}
#'  \item{\code{"random_parallel"} is a parallelized alternative to
#'  \code{"random"}. Only available if \code{x} consists of vector data and
#'  the \code{future.apply} package is installed. This can be very useful
#'  if traditional random spatial sampling is too slow. Only available for
#'  polygon sampling.}
#'  \item{\code{"random_cpp"} is a C++ alternative to \code{"random"}. It
#'  is much faster than both other random methods but I wrote it myself
#'  so there's a reasonable chance it produces junk. Only available for
#'  polygon sampling.}
#'  \item{Can also be a function or a purrr-style lambda taking at least one
#'  argument (the sampled points/polygons) and returning an object that can be
#'  coerced to \code{\link[sf:st_as_sfc]{sfc}}.
#'  If \code{x} is a \code{SpatRaster}, the function can take an additional
#'  argument (the weights raster passed to \code{weights}). Further optional
#'  arguments to these custom functions can be provided using \code{...}.}
#' }
#'
#' Defaults to \code{"centroid"} for raster data and \code{"random"} for
#' vector data. Generally, \code{"centroid"} makes more sense for regular
#' high-resolution data (e.g. grids) while \code{"random"} is more natural for
#' irregular low-resolution data (e.g. administrative divisions).
#' @param replace Passed to the \code{replace} argument in
#' \code{\link{sample}}. If \code{TRUE}, allows the sampling to select the same
#' polygons/cells multiple times. In this case, \code{method} should be set to
#' \code{"random"} or a custom function if sampling identical locations is
#' not desired. Defaults to \code{FALSE} for raster data and \code{TRUE} for
#' vector data. See also the \code{method} argument.
#' @param area_weight Weight scaling applied to compensate for polygon size.
#' If not 0, computes an additional weight based on the polygon area. Smaller
#' polygons are weighted less than larger polygons to avoid a sort of "double
#' weighting" where busy (i.e. economically stronger or more populated) areas
#' are divided into more and smaller divisions. Defaults to 0, i.e. no area
#' weighting. Ignored if \code{x} is a \code{SpatRaster}.
#' @param of_largest_polygon Passed to \code{\link[sf]{st_centroid}}. Ignored
#' if \code{method} is not \code{"centroid"}. If \code{TRUE} and \code{x}
#' consists of multipolygons, computes the centroid only of the largest polygon.
#' Generally, this should be \code{TRUE} to prevent sampling outside of the
#' polygon boundaries.
#' @param ... If \code{x} is of class \code{sf}, further arguments passed to
#' the custom function passed to \code{method} if a function was provided.
#' Otherwise, arguments passed to \code{st_sample.sf}.
#'
#' @returns An object of class \code{sfc} containing the sampled point
#' geometries.
#'
#' @export
#'
#' @examples
#' \donttest{library(ggplot2)
#' library(sf)
#' library(terra)
#'
#' # Retrieve weights data
#' bel_pop <- wp_data("BEL")
#'
#' # Demonstrate different weighting powers
#' samp_0 <- wt_sample(bel_pop, size = 1000, power = 0)
#' samp_5 <- wt_sample(bel_pop, size = 1000, power = 0.5)
#' samp_10 <- wt_sample(bel_pop, size = 1000, power = 1)
#' samp_15 <- wt_sample(bel_pop, size = 1000, power = 1.5)
#' groups <- paste("Weight:", rep(seq(0, 1.5, 0.5), each = length(samp_0)))
#' geom <- c(samp_0, samp_5, samp_10, samp_15)
#'
#' gr_samp <- st_sf(group = groups, geometry = geom)
#' ggplot(gr_samp) +
#'   geom_sf() +
#'   facet_wrap(~group) +
#'   theme_void()
#'
#' # Demonstrate impact of method
#' bel_pop_agg <- aggregate(bel_pop, fact = 30)
#' n <- nrow(as.data.frame(bel_pop_agg))
#' samp_cent <- wt_sample(bel_pop_agg, size = n, method = "centroid")
#' samp_rand <- wt_sample(bel_pop_agg, size = n, method = "random")
#' plot(bel_pop_agg, main = "Red dots = centroid, green dots = random")
#' plot(samp_cent, add = TRUE, pch = 16, col = "red")
#' plot(samp_rand, add = TRUE, pch = 16, col = "green")
#'
#' bel_pop_agg <- project(as.polygons(bel_pop_agg), "EPSG:3035")
#'
#' # Random sampling can be sped up by using parallelization
#' # This only works for polygons
#' if (requireNamespace("future.apply")) {
#'   wt_sample(bel_pop_agg, size = n, method = "random_parallel")
#' }
#' 
#' # ... or by using C++
#' wt_sample(bel_pop_agg, size = n, method = "random_cpp")}
#'
#' \dontrun{
#' library(tidycensus)
#'
#' co_pop <- get_decennial(
#'   geography = "tract",
#'   variables = "P1_001N",
#'   state = "CO",
#'   year = 2020,
#'   geometry = TRUE
#' )
#'
#' # The `area_weight` argument can be useful if polygon sizes are of
#' # drastically different sizes
#' co_unweighted <- wt_sample(co_pop["value"], size = 100, power = 0)
#' co_area_weighted <- wt_sample(co_pop["value"], size = 100, power = 0, area_weight = 1)
#' plot(st_geometry(co_pop))
#' plot(co_unweighted, pch = 16)
#' plot(co_area_weighted, pch = 16)}
wt_sample <- function(x, size, weights, ...) {
  UseMethod("wt_sample")
}


#' @export
#' @rdname wt_sample
wt_sample.sfc <- function(x, size, weights, ...) {
  check_vector(weights, ptype = numeric(), size = nrow(x))
  wt_sample(
    sf::st_sf(weight = weights, geometry = x, agr = "constant"),
    size = size,
    ...
  )
}


#' @export
#' @rdname wt_sample
wt_sample.SpatVector <- function(x, size, weights = NULL, ...) {
  wt_sample(
    sf::st_as_sf(x),
    size = size,
    ...
  )
}


#' @export
#' @rdname wt_sample
wt_sample.sf <- function(x,
                         size,
                         weights = NULL,
                         power = 1,
                         method = "random",
                         area_weight = 0,
                         replace = TRUE,
                         of_largest_polygon = TRUE,
                         ...) {
  check_vector(weights, ptype = character(), size = 1, null = TRUE)
  x <- discard_excess_layers(x, weights)
  check_vector(x[[1]], ptype = numeric(), size = nrow(x))
  x[[1]] <- ifelse(x[[1]] < 0, NA, x[[1]])
  sf::st_agr(x) <- "constant"

  if (identical(method, "random_parallel")) {
    check_loadable("future.apply", "use method {.val random_parallel}")
  }

  if (identical(method, "random_cpp") && sf::st_is_longlat(x)) {
    geoimp_warn(c(
      "!" = paste(
        "Samples might be inaccurate when `x` contains long/lat coordinates",
        "and `method` is {.val random_cpp}."
      ),
      "i" = "Transform `x` to projected coordinates or choose a different method."
    ))
  }

  wt_sample_vector(
    x,
    size = size,
    power = power,
    area_weight = area_weight,
    method = method,
    replace = replace,
    of_largest_polygon = of_largest_polygon,
    ...
  )
}


#' @export
#' @rdname wt_sample
wt_sample.SpatRaster <- function(x,
                                 size,
                                 weights = NULL,
                                 power = 1,
                                 method = "random",
                                 replace = TRUE,
                                 ...) {
  x <- discard_excess_layers(x, weights)
  x <- terra::classify(x, cbind(-Inf, 0, NA))

  wt_sample_raster(
    x,
    size = size,
    power = power,
    method = method,
    replace = replace,
    ...
  )
}


wt_sample_vector <- function(x,
                             size,
                             power = 1,
                             method = "random",
                             replace = TRUE,
                             area_weight = 0,
                             of_largest_polygon = TRUE,
                             do_weight = TRUE,
                             ...) {
  weights <- if (do_weight) {
    val <- sf::st_drop_geometry(as.data.frame(x))[[1]]
    normalize(val) ^ power
  }

  if (area_weight != 0) {
    area_weights <- as.vector(sf::st_area(x))
    area_weights <- normalize(area_weights) ^ area_weight
    if (do_weight && power != 0) {
      weights <- weights * area_weights
    } else {
      weights <- area_weights
    }
  }

  n <- nrow(x)
  idx <- wt_sample_impl(n, size, weights = weights, replace = replace)
  sel <- x[idx, ]

  if (identical(method, "centroid")) {
    sel <- sf::st_centroid(sel, of_largest_polygon = of_largest_polygon)
    sf::st_geometry(sel)
  } else if (method %in% c("random", "random_parallel", "random_cpp")) {
    switch(
      method,
      random = st_multi_sample(sel, ...),
      random_parallel = st_multi_sample(sel, backend = "future", ...),
      random_cpp = st_multi_sample(sel, backend = "cpp", ...)
    )
  } else if (is_rlang_fn(method)) {
    method <- rlang::as_function(method)
    method(sel, ...)
  } else {
    abort_wt_sample_method()
  }
}


wt_sample_raster <- function(x,
                             size,
                             power = 1,
                             method = "random",
                             replace = TRUE,
                             do_weight = TRUE,
                             ...) {
  cells <- as.data.frame(x, cells = FALSE, xy = TRUE)
  weights <- if (do_weight) cells[[3]] ^ power
  n <- nrow(cells)
  idx <- wt_sample_impl(n, size, weights = weights, replace = replace)
  pts <- cells[idx, , drop = FALSE]

  if (identical(method, "random")) {
    # https://gis.stackexchange.com/questions/224321/randomly-generate-points-using-weights-from-raster
    hw <- terra::res(x) / 2
    pts$x <- stats::runif(nrow(pts), pts$x - hw[1], pts$x + hw[1])
    pts$y <- stats::runif(nrow(pts), pts$y - hw[2], pts$y + hw[2])
    df_to_sfc(pts, crs = sf::st_crs(x))
  } else if (is_rlang_fn(method)) {
    method <- rlang::as_function(method)
    args <- list(pts)
    if (length(formals(method)) > 1) {
      args <- c(args, x, ...)
    }
    sf::st_as_sfc(do.call(method, args), crs = sf::st_crs(x))
  } else if (identical(method, "centroid")) {
    df_to_sfc(pts, crs = sf::st_crs(x))
  } else {
    abort_wt_sample_method()
  }
}


#' Helper function taking a vector of possibly duplicated polygons sampling
#' a single point for each polygon but trying to keep performance high by
#' deduplicating polygons.
#' @param x An sf object containing polygons.
#' @param parallel Whether to use parallel processing using futures.
#' @noRd
st_multi_sample <- function(x, backend = "default", ...) {
  crs <- sf::st_crs(x)
  usel <- sf::st_sfc(unique(sf::st_geometry(x)), crs = crs)
  equals <- sf::st_equals(usel, x)
  sizes <- lengths(equals)

  switch(
    backend,
    default = st_sample_poly(usel, sizes, crs, ...),
    future = st_sample_parallel(usel, sizes, crs, ...),
    cpp = st_sample_cpp(usel, sizes, crs, ...)
  )
}


st_sample_poly <- function(x, size, crs = sf::st_crs(x), ...) {
  smp <- pmapply(x, size, fun = sf::st_sample, more_args = list(...))
  sf::st_set_crs(do.call(c, smp), crs)
}


st_sample_parallel <- function(x, size, crs = sf::st_crs(x), ...) {
  smp <- pmapply(
    x, size,
    fun = sf::st_sample,
    more_args = list(...),
    popts = list(future.seed = TRUE)
  )
  sf::st_set_crs(do.call(c, smp), crs)
}


st_sample_cpp <- function(x, size, crs = sf::st_crs(x), ...) {
  size <- as.integer(size)
  poly_coords <- sfc_to_list(x)
  smp <- sample_polygons_cpp(poly_coords, size)
  smp <- lapply(smp, sf::st_multipoint)
  sf::st_cast(sf::st_sfc(smp, crs = crs), "POINT")
}


sfc_to_list <- function(sfc) {
  lapply(sf::st_geometry(sfc), function(geometry) {
    coords <- as.data.frame(sf::st_coordinates(geometry))
    coords$L1 <- as.integer(coords$L1)
    coords$L2 <- as.integer(coords$L2)
    if ("L3" %in% names(coords)) {
      coords$L3 <- as.integer(coords$L3)
    }
    coords
  })
}



#' Simple wrapper around sample.int
#' @noRd
wt_sample_impl <- function(x, size, weights, replace = FALSE, ...) {
  sample.int(x, size, prob = weights, replace = replace, ...)
}


abort_wt_sample_method <- function(.call = sys.call(1)) {
  geoimp_abort(
    paste(
      "The `method` argument must be one of \"centroid\" or \"random\",",
      "or a custom function."
    ),
    extra = "See `?wt_sample` for details.",
    .call = .call
  )
}
