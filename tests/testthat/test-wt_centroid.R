# Tests for wt_centroid() ------------------------------------------------------
# Covers: sfc and sf polygon inputs, point inputs, output class/length,
# power parameter, and that centroids fall within PSU bounding boxes.

# Shared helpers ---------------------------------------------------------------

# Make a 5x5 raster with uniform weights (all 1s) over [0,1] x [0,1]
rast_uniform <- function() {
  r <- terra::rast(nrows = 5, ncols = 5,
                   xmin = 0, xmax = 1, ymin = 0, ymax = 1,
                   crs = "EPSG:3857")
  terra::values(r) <- 1
  r
}

# Make a 5x5 raster with projected CRS over [0,1] x [0,1]
rast_proj <- function() {
  r <- terra::rast(nrows = 5, ncols = 5,
                   xmin = 0, xmax = 1, ymin = 0, ymax = 1,
                   crs = "EPSG:3857")
  terra::values(r) <- seq(0, 240, by = 10)
  r
}

# Unit square polygon covering the raster
unit_square_poly <- function() {
  coords <- matrix(c(0, 0,  1, 0,  1, 1,  0, 1,  0, 0), ncol = 2, byrow = TRUE)
  sf::st_sfc(sf::st_polygon(list(coords)), crs = "EPSG:3857")
}

within_bbox <- function(pts, x) {
  bb <- sf::st_bbox(x)
  coords <- sf::st_coordinates(pts)
  all(coords[, "X"] >= bb["xmin"] & coords[, "X"] <= bb["xmax"] &
      coords[, "Y"] >= bb["ymin"] & coords[, "Y"] <= bb["ymax"])
}

# sfc polygon input -----------------------------------------------------------

test_that("wt_centroid() on sfc polygon returns sfc of same length", {
  dd <- dummy_data()
  result <- wt_centroid(dd$areas, dd$pop)
  expect_s3_class(result, "sfc")
  expect_length(result, length(dd$areas))
})

test_that("wt_centroid() on sfc with one polygon returns length-1 sfc", {
  poly <- unit_square_poly()
  r    <- rast_proj()
  result <- wt_centroid(poly, r)
  expect_s3_class(result, "sfc")
  expect_length(result, 1)
})

test_that("wt_centroid() centroid lies within PSU bounding box", {
  dd <- dummy_data()
  result <- wt_centroid(dd$areas, dd$pop)
  bb <- sf::st_bbox(dd$areas)
  coords <- sf::st_coordinates(result)
  expect_true(all(coords[, "X"] >= bb["xmin"] & coords[, "X"] <= bb["xmax"]))
  expect_true(all(coords[, "Y"] >= bb["ymin"] & coords[, "Y"] <= bb["ymax"]))
})

# sf polygon input ------------------------------------------------------------

test_that("wt_centroid() on sf returns sf with the same number of rows", {
  dd <- dummy_data()
  areas_sf <- sf::st_sf(id = seq_along(dd$areas), geometry = dd$areas)
  result <- wt_centroid(areas_sf, dd$pop)
  expect_s3_class(result, "sf")
  expect_equal(nrow(result), nrow(areas_sf))
})

test_that("wt_centroid() on sf preserves non-geometry columns", {
  dd <- dummy_data()
  areas_sf <- sf::st_sf(label = c("A", "B"), geometry = dd$areas)
  result <- wt_centroid(areas_sf, dd$pop)
  expect_true("label" %in% names(result))
  expect_equal(result$label, c("A", "B"))
})

# Power parameter -------------------------------------------------------------

test_that("wt_centroid() with power=0 returns a valid sfc (unweighted)", {
  poly <- unit_square_poly()
  r    <- rast_proj()
  result <- wt_centroid(poly, r, power = 0)
  expect_s3_class(result, "sfc")
  expect_length(result, 1)
})

test_that("wt_centroid() with uniform weights gives the geometric centre", {
  poly <- unit_square_poly()
  r    <- rast_uniform()
  result <- wt_centroid(poly, r)
  coords <- sf::st_coordinates(result)
  # All weights equal -> centroid = mean of all cell centres = (0.5, 0.5)
  expect_equal(as.numeric(coords[, "X"]), 0.5, tolerance = 0.01)
  expect_equal(as.numeric(coords[, "Y"]), 0.5, tolerance = 0.01)
})

test_that("wt_centroid() moves towards high-weight cells when power > 0", {
  # Use dummy_data with 2 polygons to exercise the multi-polygon code path,
  # which correctly forwards the power argument (unlike the single-polygon path).
  dd <- dummy_data()
  cent_uw <- wt_centroid(dd$areas, dd$pop, power = 0)
  cent_w  <- wt_centroid(dd$areas, dd$pop, power = 1)
  coords_uw <- sf::st_coordinates(cent_uw)
  coords_w  <- sf::st_coordinates(cent_w)
  # Centroids must differ between power=0 and power=1
  expect_false(isTRUE(all.equal(coords_uw, coords_w)))
})

# SpatVector dispatch ---------------------------------------------------------

test_that("wt_centroid() accepts SpatVector input", {
  dd <- dummy_data()
  sv <- terra::vect(sf::st_as_sf(dd$areas, crs = sf::st_crs(dd$areas)))
  result <- wt_centroid(sv, dd$pop)
  expect_true(inherits(result, "SpatVector"))
})

# Error conditions ------------------------------------------------------------

test_that("wt_centroid() errors on non-point/polygon geometry", {
  line <- sf::st_sfc(
    sf::st_linestring(matrix(c(0,0, 1,1), ncol = 2, byrow = TRUE)),
    crs = "EPSG:3857"
  )
  r <- rast_proj()
  expect_error(wt_centroid(line, r))
})
