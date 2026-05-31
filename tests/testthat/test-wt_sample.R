# Tests for wt_sample() --------------------------------------------------------
# Covers: SpatRaster and sf vector inputs, correct output class and size,
# sampling method variants, and power parameter behaviour.

# Shared fixture: bounding box check
within_bbox <- function(pts, x) {
  bb <- sf::st_bbox(x)
  coords <- sf::st_coordinates(pts)
  all(coords[, "X"] >= bb["xmin"] & coords[, "X"] <= bb["xmax"] &
      coords[, "Y"] >= bb["ymin"] & coords[, "Y"] <= bb["ymax"])
}

# SpatRaster input ------------------------------------------------------------

test_that("wt_sample() on SpatRaster returns an sfc of the requested size", {
  set.seed(4712)
  result <- wt_sample(rast_linear(), size = 15)
  expect_s3_class(result, "sfc")
  expect_length(result, 15)
})

test_that("wt_sample() with method='centroid' returns correct size", {
  set.seed(8823)
  result <- wt_sample(rast_linear(), size = 8, method = "centroid")
  expect_s3_class(result, "sfc")
  expect_length(result, 8)
})

test_that("wt_sample() with power=0 (uniform) still returns sfc of correct size", {
  set.seed(3301)
  result <- wt_sample(rast_linear(), size = 20, power = 0)
  expect_s3_class(result, "sfc")
  expect_length(result, 20)
})

test_that("wt_sample() raster points lie within raster extent", {
  set.seed(1122)
  r <- rast_linear()
  result <- wt_sample(r, size = 50, method = "random")
  expect_true(within_bbox(result, r))
})

test_that("wt_sample() centroid points lie within raster extent", {
  set.seed(5599)
  r <- rast_linear()
  result <- wt_sample(r, size = 25, method = "centroid")
  expect_true(within_bbox(result, r))
})

test_that("wt_sample() respects replace=FALSE (unique cells) for small rasters", {
  set.seed(7788)
  r <- rast_linear()          # 25 cells
  result <- wt_sample(r, size = 10, method = "centroid", replace = FALSE)
  # With centroid method and no replacement the sampled cell centres are unique
  coords <- sf::st_coordinates(result)
  expect_equal(nrow(unique(coords)), 10)
})

# sfc vector input ------------------------------------------------------------

test_that("wt_sample() on sfc returns an sfc of the requested size", {
  set.seed(2244)
  dd <- dummy_data()
  wts <- c(1000, 500)
  result <- wt_sample(dd$areas, size = 10, weights = wts)
  expect_s3_class(result, "sfc")
  expect_length(result, 10)
})

# sf vector input -------------------------------------------------------------

test_that("wt_sample() on sf polygons returns an sfc of the requested size", {
  set.seed(6677)
  dd <- dummy_data()
  areas_sf <- sf::st_sf(pop = c(2000, 1000), geometry = dd$areas)
  result <- wt_sample(areas_sf, size = 12, weights = "pop")
  expect_s3_class(result, "sfc")
  expect_length(result, 12)
})

test_that("wt_sample() on sf with power=0 still samples", {
  set.seed(9900)
  dd <- dummy_data()
  areas_sf <- sf::st_sf(pop = c(2000, 1000), geometry = dd$areas)
  result <- wt_sample(areas_sf, size = 5, weights = "pop", power = 0)
  expect_s3_class(result, "sfc")
  expect_length(result, 5)
})

test_that("wt_sample() sf with method='centroid' returns correct size", {
  set.seed(1357)
  dd <- dummy_data()
  areas_sf <- sf::st_sf(pop = c(2000, 1000), geometry = dd$areas)
  result <- wt_sample(areas_sf, size = 6, weights = "pop", method = "centroid")
  expect_s3_class(result, "sfc")
  expect_length(result, 6)
})

# Power scaling produces different distributions --------------------------------

test_that("wt_sample() with higher power concentrates samples near high-weight cells", {
  # With a strongly right-skewed raster (power=2), samples should fall more
  # often in high-value cells than with power=0 (uniform). We verify this by
  # comparing the mean coordinate: the rast_linear fixture has high values in
  # the bottom-right (high X, low Y), so mean(X) should be larger for power=2.
  set.seed(3579)
  r <- terra::rast(nrows = 5, ncols = 5,
                   xmin = 0, xmax = 1, ymin = 0, ymax = 1,
                   crs = "EPSG:3857")
  terra::values(r) <- seq(0, 240, by = 10)

  samp_uniform <- wt_sample(r, size = 500, power = 0, method = "centroid")
  samp_weighted <- wt_sample(r, size = 500, power = 2, method = "centroid")

  mean_x_uniform  <- mean(sf::st_coordinates(samp_uniform)[, "X"])
  mean_x_weighted <- mean(sf::st_coordinates(samp_weighted)[, "X"])

  # Weighted sampling should pull the mean towards high-value (high-X) cells
  expect_gt(mean_x_weighted, mean_x_uniform)
})

# Error conditions ------------------------------------------------------------

test_that("wt_sample() errors on invalid method string", {
  r <- rast_linear()
  expect_error(wt_sample(r, size = 5, method = "nonsense"))
})
