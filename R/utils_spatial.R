crop_any <- function(x, y, mask = TRUE) {
  if (is_spatraster(x)) {
    terra::crop(x, terra::vect(y), mask = mask)
  } else if (is_stars(x)) {
    x[y]
  } else if (is_sf(x)) {
    cropped <- suppressWarnings(sf::st_intersection(x, sf::st_geometry(y)))
    is_point <- sf::st_is(cropped, "POINT")
    cropped[!is_point, ]
  } else if (is_spatial_vector(x)) {
    if (mask) y <- terra::ext(y)
    terra::crop(x, terra::vect(y))
  } else {
    cls <- class(x)[[1]]
    geoimp_abort(sprintf("Cannot crop an object of class <%s>.", cls))
  }
}


apply_focal <- function(w, smooth_opts = list()) {
  if (!is_spatial_raster(w)) {
    return(w)
  }

  do.call(terra::focal, c(list(x = w), smooth_opts))
}


geom_type <- function(x) {
  if (is_sf(x)) {
    cls <- class(sf::st_geometry(x))[1]
    substr(cls, 5, nchar(cls))
  } else if (is_spatial_vector(x)) {
    geom_type(sf::st_as_sfc(x))
  } else {
    cls <- class(x)[[1]]
    geoimp_abort("Cannot retrieve the geometry type of an object of class %s.", cls)
  }
}


discard_excess_layers <- function(x, lyr = NULL, env = parent.frame()) {
  n_layers <- if (has_spatial_feature(x)) {
    ncol(x) - is_sf(x)
  } else if (is_spatial_raster(x)) {
    terra::nlyr(x)
  } else {
    1
  }

  if (n_layers < 1) {
    geoimp_abort(
      sprintf("No weights data found in %s.", name),
      "Please pass a dataset containing a feature to be used for weighting."
    )
  }

  if (n_layers > 1) {
    x <- x[lyr %||% 1]
    name <- deparse(substitute(x, env))

    if (is.null(lyr)) {
      warning(sprintf(
        "Multiple layers found in `%s`. Only the first one will be used.",
        name
      ))
    }
  }

  x
}


as_spatraster <- function(x) {
  if (!inherits(x, "SpatRaster")) {
    x <- terra::rast(x)
  }

  x
}


df_to_sfc <- function(x, coords = c("x", "y"), crs = NULL) {
  sf::st_geometry(sf::st_as_sf(x, coords = coords, crs = crs))
}


crs <- function(x) {
  if (is_sf(x)) {
    sf::st_crs(x)
  } else {
    terra::crs(x)
  }
}


as_spatvect <- function(x, ...) {
  if (is_sf(x)) {
    x <- terra::vect(x, ...)
  }
  x
}


# lonlat_to_cartesian <- function(x, y) {
#   phi <- ((90 - y) * pi) / 180
#   theta <- (x * pi) / 180
#   list(
#     x = sin(phi) * cos(theta),
#     y = sin(phi) * sin(theta),
#     z = cos(phi)
#   )
# }
#
#
# cartesian_to_lonlat <- function(x, y, z) {
#   lat <- 90 - ((180 * acos(z)) / pi)
#   lon <- ifelse(
#     x > 0,
#     atan(y / x) * (180 / pi),
#     ifelse(
#       y = 0,
#       atan(y / x) * (180 / pi) + 180,
#       atan(y / x) * (180 / pi) - 180
#     )
#   )
#   list(x = lat, y = lon)
# }


is_spatial_raster <- function(x) inherits(x, c("SpatRaster", "stars", "stars_proxy"))
is_spatial_vector <- function(x) inherits(x, c("sf", "sfc", "SpatVector"))
has_spatial_feature <- function(x) inherits(x, c("sf", "SpatVector"))
is_points <- function(x) geom_type(x) %in% points()
is_polygons <- function(x) geom_type(x) %in% polygons()
is_sf <- function(x) inherits(x, c("sf", "sfc"))
is_terra <- function(x) inherits(x, c("SpatRaster", "SpatVector"))
is_stars <- function(x) inherits(x, c("stars", "stars_proxy"))
is_spatraster <- function(x) inherits(x, "SpatRaster")
polygons <- function() c("POLYGON", "MULTIPOLYGON")
points <- function() c("POINT", "MULTIPOINT")
feature_obj <- function() c("sf", "SpatVector")
vector_obj <- function() c("sf", "sfc", "SpatVector")
raster_obj <- function() "SpatRaster"
