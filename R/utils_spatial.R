crop_and_vectorize <- function(x, psu) {
  if (inherits(x, "SpatRaster")) {
    x <- terra::as.polygons(terra::crop(x, mask = TRUE))
  }

  if (inherits(x, c("sf", "sfc"))) {
    x <- terra::vect(x)
  }

  terra::intersect(x, psu)
}


geom_type <- function(x) {
  cls <- class(sf::st_geometry(x))[1]
  substr(cls, 5, nchar(cls))
}
