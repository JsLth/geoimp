#' Weighted grid sampling
#' @description
#' Samples a single spatial point for each polygon based on an underlying
#' spatial weights dataset. An auxiliary vector can be provided to limit
#' where points may be sampled.
#'
#' @param x An object of class \code{sf}, \code{sfc}, or \code{SpatVector}
#' containing geometries of type POLYGON or MULTIPOLYGON. For each polygon,
#' a spatial point representation is estimated based on the reference data
#' in \code{weights}.
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is used to define spatial weights. For example,
#' this could be a population raster to define weights based on where people
#' live. If raster data is provided, it is masked and vectorized internally.
#' In any case, the polygons are intersected with the outer boundaries of
#' \code{x} such that no points can be sampled outside of its boundaries.
#' @param aux Optional character vector or factor with the same length as
#' \code{x} has rows. Used to limit where spatial points can be sampled. If
#' \code{aux} is provided, a lookup table has to be provided as well specifying
#' the combinations of values in \code{aux} and cell values in \code{weights}.
#' For example, \code{aux} could be a vector of place types (village, town,
#' city) and \code{lookup} could be a list combining each place type to the
#' corresponding number of people. In this case, locations in \code{weights} can
#' only be sampled if their values match the value defined in \code{lookup}.
#' @param lookup Named list where each name corresponds to a value in
#' \code{aux} and each value is a vector of length 2 containing a range of
#' values that the values in \code{weights} must lie between to be taken into
#' account for sampling. Only necessary if \code{aux} is provided.
#' @param sampling Character vector specifying the sampling strategy to be
#' applied after grid weighting. In other words, after selecting a polygon from
#' \code{weights}, how should a spatial point be generated? If \code{"centroid"},
#' computes the geographic center of the polygon. If \code{"random"} takes
#' a uniform spatial sample within the polygon using
#' \code{\link[sf]{st_sample}}. Defaults to \code{"centroid"}.
#' @param smooth If \code{TRUE} and if \code{weights} is an object of class
#' \code{SpatRaster}, computes focal statistics of the raster before entering
#' grid weighting. Arguments to \code{\link[terra]{focal}} can be provided
#' using the \code{smooth_opts} argument. This can be useful if the values
#' in \code{aux} represent spatially contiguous spatial entities like
#' settlements or population centers.
#' @param smooth_opts Arguments passed to \code{\link[terra]{focal}}. Only
#' relevant if \code{smooth} is \code{TRUE} and \code{weights} is a
#' \code{SpatRaster}.
#'
#' @returns The geoimputed point geometries as an \code{sfc}, \code{sf}, or
#' \code{SpatVector} object. If \code{x} is an \code{sf} dataframe or
#' \code{SpatVector} with additional columns, the columns are kept and only
#' the geometry is updated.
#'
#' @export
wt_grid <- function(x,
                    weights,
                    aux = NULL,
                    lookup = NULL,
                    sampling = "centroid",
                    smooth = FALSE,
                    smooth_opts = list()) {
  UseMethod("wt_grid")
}


#' @rdname wt_grid
#' @export
wt_grid.SpatRaster <- function(x,
                               weights,
                               aux = NULL,
                               lookup = NULL,
                               sampling = "centroid",
                               smooth = FALSE,
                               smooth_opts = list()) {
  x <- sf::st_as_sf(x)
  args <- environment()
  terra::vect(do.call(wt_grid, args))
}


#' @rdname wt_grid
#' @export
wt_grid.sf <- function(x,
                       weights,
                       aux = NULL,
                       lookup = NULL,
                       sampling = "centroid",
                       smooth = FALSE,
                       smooth_opts = list()) {
  args <- environment()
  x_df <- sf::st_drop_geometry(x)
  args$x <- sf::st_geometry(x)
  sf::st_sf(x_df, geometry = do.call(wt_grid, args))
}


#' @rdname wt_grid
#' @export
wt_grid.sfc <- function(x,
                        weights,
                        aux = NULL,
                        lookup = NULL,
                        sampling = "centroid",
                        smooth = FALSE,
                        smooth_opts = list()) {
  check_geometry_type(x, c("POLYGON", "MULTIPOLYGON"))
  check_class(weights, c("sf", "sfc", "SpatVector", "SpatRaster"))
  check_length(aux, nrow(x), null = TRUE)
  check_named(lookup)
  check_flag(smooth)

  if (!inherits(weights, "SpatRaster")) {
    check_geometry_type(weights, c("POLYGON", "MULTIPOLYGON"))
  }

  if (isTRUE(smooth)) {
    grid <- do.call(terra::focal, c(list(x = weights), smooth_opts))
  }


}
