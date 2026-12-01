#' Weighted centroids
#' @description
#' Computes a weighted centroid of a polygon or a set of points. The location
#' of a weighted centroid depends on the attributes of an underlying spatial
#' weights dataset.
#'
#' @param x A spatial vector dataset (\code{\link[sf:st_as_sf]{sf}},
#' \code{\link[sf:st_sfc]{sfc}}, \code{\link[terra:vect]{SpatVector}})
#' containing \code{POINT}s, \code{MULTIPOINT}s, \code{POLYGON}s or
#' \code{MULTIPOLYGON}s. If point geometries are provided, computes a single
#' centroid for the entire area. If polygons are provided, computes a centroid
#' for each polygon area. In this case, points are generated either from the
#' unweighted centroids of cell centers of \code{weights} or from regular point
#' sampling (see \code{reg_threshold}).
#' @param weights A spatial raster (\code{\link[terra:rast]{SpatRaster}} or
#' \code{\link[stars:st_as_stars]{stars}}) or spatial vector dataset (
#' \code{\link[sf:st_as_sf]{sf}}, \code{\link[terra:vect]{SpatVector}})
#' containing weights to determine the location of weighted centroids. The
#' first layer or column is interpreted as the weight feature. Note that it
#' is recommended to use stars objects to optimize performance.
#' @param power Numeric value that scales the impact of weighting.
#' \itemize{
#'  \item{\code{power = 0} computes unweighted centroids}
#'  \item{\code{0 < power < 1} reduces the impact of weighting}
#'  \item{\code{power = 1} computes normal weighted centroids}
#'  \item{\code{power > 1} increases the impact of weighting}
#' }
#' @param reg_threshold If \code{weights} is a vector dataset, determines the
#' number of data points in \code{weights} (per polygon) below which to replace
#' the existing points with a regularized point grid. This is useful if the
#' polygons are too large to be reasonably represented by a centroid. If
#' 0, disables regularization.
#' @param reg_n If \code{reg_threshold} is greater than 0, specifies
#' approximately how many points the regular grid should consist of.
#' @param of_largest_polygon If \code{TRUE} and \code{x} contains
#' \code{MULTIPOLYGON}s, computes centroids only of the largest polygons.
#' Mirrors the behavior of the same argument in \code{\link[sf]{st_centroid}}.
#' @param parallel Whether to use parallelized centroid computation. If
#' \code{TRUE}, uses the \code{\link[future.apply]{future.apply}} package
#' to compute centroids asynchronously for each geometry. Can be useful for
#' datasets with many (i.e. 500 or more) polygons. Defaults to \code{FALSE}.
#' @param ... Arguments passed down to methods.
#'
#' @returns An object of class \code{sfc} with the same length as \code{x}.
#' If an \code{sf} or \code{SpatVector} object is provided, only replaces the
#' geometries and returns the otherwise original dataset.
#' @export
#'
#' @details
#' The equation used to compute weighted centroids is as follows:
#'
#' \deqn{
#' C_x = \frac{\sum_{i = 1}^{n}{w_{i}^\alpha x_i}}{\sum_{i = 1}^{n} {w_{i}^\alpha}}
#' }
#'
#' \deqn{
#' C_y = \frac{\sum_{i = 1}^{n}{w_{i}^\alpha y_i}}{\sum_{i = 1}^{n} {w_{i}^\alpha}}
#' }
#'
#' where:
#'
#' \itemize{
#'  \item{\eqn{C_x} and \eqn{C_y} are the x and y coordinates of the weighted
#'  centroids}
#'  \item{\eqn{x_i} and \eqn{y_i} are the x and y coordinates of each input
#'  point in a region}
#'  \item{\eqn{w_i} is the weight assigned to each coordinate pair \eqn{x_i, y_i} (\eqn{w_i > 0})}
#'  \item{\eqn{\alpha} is the \code{power} argument (\eqn{\alpha >= 0})}
#'  \item{\eqn{n} is the number of points in a region}
#' }
#'
#' If \code{sf::st_is_longlat(x)}, the centroid is calculated assuming a
#' spherical earth. This approach is taken from the
#' \href{https://ryanzomorrodi.github.io/centr/}{\code{centr}} package, which
#' in turn is analogous to the ArcGIS Pro tool "Mean Center".
#'
#' @section Progress bars:
#' This function implements the \code{\link[progressr]{progressr}} standard
#' for progress bars. You can wrap the call using \code{\link{with_progress}}
#' to show a progress bar. This works for all methods except \code{random_cpp}.
#'
#' @examples
#' \donttest{germany <- giscoR::gisco_get_nuts(country = "DE", nuts_level = 2)
#' popgrid <- wp_data("DEU")
#'
#' cent <- wt_centroid(germany, popgrid)
#' terra::plot(popgrid)
#' plot(sf::st_centroid(germany)$geometry, pch = 16, col = "red", add = TRUE)
#' plot(cent$geometry, pch = 16, col = "green", add = TRUE)}
wt_centroid <- function(x, weights, ...) {
  UseMethod("wt_centroid")
}


#' @rdname wt_centroid
#' @export
wt_centroid.SpatVector <- function(x, weights, ...) {
  terra::vect(wt_centroid(sf::st_as_sf(x), weights, ...))
}



#' @rdname wt_centroid
#' @export
wt_centroid.sf <- function(x, weights, ...) {
  x_df <- sf::st_drop_geometry(x)
  cent <- wt_centroid(sf::st_geometry(x), weights, ...)
  sf::st_as_sf(x_df, geometry = cent)
}


#' @rdname wt_centroid
#' @export
wt_centroid.sfc <- function(x,
                            weights,
                            ...,
                            power = 1,
                            reg_threshold = 10,
                            reg_n = 100,
                            of_largest_polygon = TRUE,
                            parallel = FALSE) {
  check_geometry_type(x, c(points(), polygons()))

  if (all(sf::st_is(x, points())) || length(x) == 1) {
    out <- wt_centroid_single(x, weights, power = power)
    out <- sf::st_sfc(rep(out, length(x)))
  } else if (all(sf::st_is(x, polygons()))) {
    if (of_largest_polygon) {
      x <- select_largest_polygon(x)
    }

    rid <- seq_along(x)
    x_dedup <- do.call(sf::st_sfc, c(list(unique(x)), list(crs = sf::st_crs(x))))
    gid <- unlist(sf::st_equals(x, x_dedup))
    x_dedup <- split(x, rid)

    out <- pmapply(
      x_dedup,
      fun = wt_centroid_single,
      more_args = list(
        weights = weights,
        power = power,
        reg_threshold = reg_threshold,
        reg_n = reg_n
      ),
      parallel = parallel
    )
    out <- do.call(c, out)[match(rid, unlist(gid))]
  }

  sf::st_crs(out) <- sf::st_crs(x)
  out
}


wt_centroid_single <- function(x,
                               weights,
                               power = 1,
                               reg_threshold = 10,
                               reg_n = 100) {
  bounds <- x
  if (is_points(x)) {
    bounds <- sf::st_as_sfc(sf::st_bbox(x))
    bounds <- sf::st_buffer(bounds, dist = max(terra::res(weights)))
  }

  weights <- crop_any(weights, bounds)
  longlat <- sf::st_is_longlat(x)

  if (is_spatial_vector(weights) && nrow(weights) < reg_threshold) {
    x <- sf::st_sample(x, size = reg_n, type = "regular")
  }

  if (is_polygons(x)) {
    if (is_spatial_vector(weights)) {
      weights <- sf::st_as_sf(weights)
      pts <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(weights)))
      pts <- as.data.frame(pts)
      names(pts) <- c("x", "y")
      wts <- weights[[1]]
    } else if (is_terra(weights)) {
      pts <- as.data.frame(weights, xy = TRUE)
      wts <- pts[[3]]
      pts[[3]] <- NULL
    } else if (is_stars(weights)) {
      pts <- as.data.frame(sf::st_coordinates(weights))
      wts <- structure(weights[[1]], dim = NULL)
      pts <- pts[!is.na(wts), ]
      wts <- wts[!is.na(wts)]
    }
  } else {
    pts <- as.data.frame(sf::st_coordinates(x))
    wts <- terra::extract(weights, terra::vect(x))[[2]]
  }

  names(pts) <- c("x", "y")
  wt_centroid_impl(pts, wts, power = power, longlat = longlat)
}


wt_centroid_impl <- function(pts, wts = NULL, power = 1, longlat = TRUE) {
  x <- pts$x
  y <- pts$y

  if (longlat) {
    coords <- lonlat_to_cartesian(x, y)
    cent <- do.call(cartesian_centroid, c(coords, wts = list(wts), power = power))
    cent <- do.call(cartesian_to_lonlat, cent)
  } else {
    cent <- planar_centroid(x, y, wts = wts, power = power)
  }

  sf::st_sfc(sf::st_point(unlist(cent)))
}


# centr:::cartesian_mean
cartesian_centroid <- function(x, y, z, wts = NULL, power = 1) {
  if (is.null(wts)) {
    total <- length(x)
    x_mean <- sum(x) / total
    y_mean <- sum(y) / total
    z_mean <- sum(z) / total
  } else if (!sum(wts)) {
    x_mean <- y_mean <- z_mean <- NA
  } else {
    wts <- replace(wts, is.na(wts), 0)
    wts <- wts ^ power
    total <- sum(wts)
    x_mean <- sum(x * wts) / total
    y_mean <- sum(y * wts) / total
    z_mean <- sum(z * wts) / total
  }

  l <- sqrt(sum((c(x_mean, y_mean, z_mean)) ^ 2))
  list(x = x_mean / l, y = y_mean / l, z = z_mean / l)
}


# centr:::planar_mean
planar_centroid <- function(x, y, wts = NULL, power = 1) {
  if (is.null(wts)) {
    total <- length(x)
    x_mean <- sum(x) / total
    y_mean <- sum(y) / total
  } else if (!sum(wts)) {
    x_mean <- y_mean <- NA
  } else {
    wts <- wts ^ power
    total <- sum(wts)
    x_mean <- sum(x * wts) / total
    y_mean <- sum(y * wts) / total
  }

  list(x = x_mean, y = y_mean)
}


cartesian_centroid <- function(x, y, z, wts = NULL, power = 1) {
  cartesian_centroid_cpp(x, y, z, wts = wts %||% double(), power = power)
}


planar_centroid <- function(x, y, wts = NULL, power = 1) {
  planar_centroid_cpp(x, y, wts = wts %||% double(), power = power)
}


# mostly adopted from sf:::st_centroid.sfc
select_largest_polygon <- function(x) {
  idx_multipoly <- which(
    vapply(x, inherits, logical(1), what = "MULTIPOLYGON") &
      lengths(x) > 1
  )

  if (length(idx_multipoly)) {
    x_mp <- x[idx_multipoly]
    poly <- sf::st_cast(x_mp, "POLYGON", warn = FALSE)
    areas <- sf::st_area(poly)
    areas <- split(areas, rep(seq_along(x_mp), attr(poly, "ids")))
    l <- cumsum(lengths(areas))
    l <- c(0, l[seq_len(length(l) - 1)])
    i <- l + vapply(areas, which.max, integer(1))
    x[idx_multipoly] <- sf::st_sfc(poly[i], crs = sf::st_crs(x))
  }

  x
}
