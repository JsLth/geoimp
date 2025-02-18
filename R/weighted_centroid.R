#' Weighted centroids
#' @description
#' Computes a weighted centroid of a polygon or a set of points. The location
#' of a weighted centroid depends on the attributes of an underlying grid
#' dataset.
#'
#' @param x A \code{sf} dataframe containing POINTs, MULTIPOINTs, POLYGONs
#' or MULTIPOLYGONs.
#' @param grid A \code{\link[terra:rast]{SpatRaster}} containing weights to
#' determine the location of weighted centroids.
#' @param power Numeric value that scales the impact of weighting. If
#' \code{power = 0}, computes unweighted centroids. If \code{power = 1}
#' (the default), computes normal weighted centroids. Otherwise, the
#' pull force towards high values in \code{grid} is increased or decreased.
#' @param of_largest_polygon If \code{TRUE} and \code{x} contains
#' \code{MULTIPOLYGON}s, computes centroids only of the largest polygons.
#' Mirrors the behavior of the same argument in \code{\link[sf]{st_centroid}}.
#' @param weight_na If points used for weighting are \code{NA}, specifies
#' whether to use them for weighting or not. If \code{FALSE}, sets the
#' corresponding weights to 0, otherwise to 1.
#'
#' @returns An object of class \code{sfc} with the same length as \code{x}.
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
#'  \item{\eqn{w_i} is the weight assigned to each coordinate pair \eqn{(x_i, y_i)} (\eqn{w_i > 0})}
#'  \item{\eqn{\alpha} is the \code{power} argument (\eqn{\alpha >= 0})}
#'  \item{\eqn{n} is the number of points in a region}
#' }
#'
wt_centroid <- function(x,
                        grid,
                        power = 1,
                        of_largest_polygon = TRUE,
                        weight_na = FALSE) {
  UseMethod("wt_centroid")
}


#' @rdname wt_centroid
#' @export
wt_centroid.SpatVector <- function(x,
                                   grid,
                                   power = 1,
                                   of_largest_polygon = TRUE,
                                   weight_na = FALSE) {
  terra::vect(wt_centroid(
    sf::st_as_sf(x),
    grid,
    power = power,
    of_largest_polygon = of_largest_polygon,
    weight_na = weight_na
  ))
}



#' @rdname wt_centroid
#' @export
wt_centroid.sf <- function(x,
                           grid,
                           power = 1,
                           of_largest_polygon = TRUE,
                           weight_na = FALSE) {
  x_df <- sf::st_drop_geometry(x)
  cent <- wt_centroid(
    sf::st_geometry(x),
    grid,
    power = power,
    of_largest_polygon = of_largest_polygon,
    weight_na = weight_na
  )
  sf::st_as_sf(x_df, geometry = cent)
}


#' @rdname wt_centroid
#' @export
wt_centroid.sfc <- function(x,
                            grid,
                            power = 1,
                            of_largest_polygon = TRUE,
                            weight_na = FALSE) {
  check_geometry_type(x, c(points(), polygons()))

  if (of_largest_polygon) {
    x <- select_largest_polygon(x)
  }

  if (all(sf::st_is(x, points()))) {
    wt_centroid_single(x, grid, weight_na = weight_na)
  } else if (all(sf::st_is(x, polygons()))) {
    x_list <- split(x, seq_len(NROW(x)))
    out <- lapply(
      x_list,
      wt_centroid_single,
      grid = grid,
      power = power,
      weight_na = weight_na
    )
    do.call(c, out)
  }
}


wt_centroid_single <- function(x, grid, power = power, weight_na = FALSE) {
  x_terra <- terra::vect(x)
  grid <- terra::crop(grid, x_terra, mask = TRUE)

  if (all(sf::st_is(x, polygons()))) {
    cells <- as.data.frame(grid, xy = TRUE)
    cells <- sf::st_as_sf(cells, coords = c("x", "y"), crs = terra::crs(grid))
    pts <- sf::st_geometry(cells)
    wts <- cells[[1]]
  } else {
    pts <- x
    wts <- terra::extract(grid, x_terra)[[2]]
  }

  wt_centroid_impl(pts, wts, power = power, weight_na = weight_na)
}


wt_centroid_impl <- function(pts, wts = NULL, power = 1, weight_na = FALSE) {
  coords <- sf::st_coordinates(pts)
  x <- coords[, "X"]
  y <- coords[, "Y"]

  if (is.null(wts)) {
    wts <- 1
    total <- length(x)
  } else {
    wts <- replace(wts, is.na(wts), as.numeric(weight_na))
    total <- sum(wts ^ power)
  }

  sf::st_sfc(
    sf::st_point(c(
      sum(x * wts ^ power) / total,
      sum(y * wts ^ power) / total
    )),
    crs = sf::st_crs(pts)
  )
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
