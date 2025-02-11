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
#' @param weight_na If points used for weighting fall outside of the grid
#' dataset, i.e., if their value is \code{NA}, specifies whether to weight
#' these points or not. If \code{FALSE}, sets the corresponding weights to 0,
#' otherwise to 1.
#'
#'
#' @export
#'
wt_centroid <- function(x, grid, weight_na = FALSE) {
  UseMethod("wt_centroid")
}


#' @rdname wt_centroid
#' @export
wt_centroid.SpatVector <- function(x, grid, weight_na = FALSE) {
  terra::vect(wt_centroid(sf::st_as_sf(x, grid, weight_na = weight_na)))
}



#' @rdname wt_centroid
#' @export
wt_centroid.sf <- function(x, grid, weight_na = FALSE) {
  x_df <- sf::st_drop_geometry(x)
  sf::st_as_sf(x_df, geometry = wt_centroid(
    sf::st_geometry(x),
    grid,
    weight_na = weight_na
  ))
}


#' @rdname wt_centroid
#' @export
wt_centroid.sfc <- function(x, grid, weight_na = FALSE) {
  geom_type <- geom_type(x)
  if (geom_type %in% c("POINT", "MULTIPOINT")) {
    wt_centroid_single(x, grid, weight_na = weight_na)
  } else if (geom_type %in% c("POLYGON", "MULTIPOLYGON")) {
    x_list <- split(x, seq_len(NROW(x)))
    out <- lapply(x_list, wt_centroid_single, weight_na = weight_na)
    do.call(rbind.data.frame(out), out)
  } else {
    geoimp_abort(
      "Geometry type of `x` must be POINT, MULTIPOINT, POLYGON or MULTIPOLYGON.",
      extra = sprintf("Got geometries of type %s instead.", geom_type)
    )
  }
}


wt_centroid_single <- function(x, grid, weight_na = FALSE) {
  x_terra <- terra::vect(x)
  grid <- terra::crop(grid, x_terra)
  wts <- terra::extract(grid, x_terra)[[2]]
  wt_centroid_impl(x, wts, weight_na = weight_na)
}


wt_centroid_impl <- function(pts, wts = NULL, weight_na = FALSE) {
  coords <- sf::st_coordinates(pts)
  x <- coords[, "X"]
  y <- coords[, "Y"]

  if (is.null(wts)) {
    wts <- 1
    total <- length(x)
  } else {
    wts <- replace(wts, is.na(wts), as.numeric(weight_na))
    total <- sum(wts)
  }

  sf::st_sfc(
    sf::st_point(c(
      sum(x * wts) / total,
      sum(y * wts) / total
    )),
    crs = sf::st_crs(pts)
  )
}
