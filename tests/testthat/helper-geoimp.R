# Shared test fixtures --------------------------------------------------

# 5x5 raster, values 0-240 in steps of 10
rast_linear <- function() {
  r <- terra::rast(
    nrows = 5, ncols = 5,
    xmin = 0, xmax = 1, ymin = 0, ymax = 1
  )
  terra::values(r) <- seq(0, 240, by = 10)
  r
}

# 2x2 raster useful for combining surfaces / NA propagation tests
rast_small <- function(values) {
  r <- terra::rast(
    nrows = 2, ncols = 2,
    xmin = 0, xmax = 1, ymin = 0, ymax = 1
  )
  terra::values(r) <- values
  r
}

# Fixed schema that matches rast_linear values
schema_fixed_linear <- function() {
  ssu_schema(low = c(0, 100), mid = c(100, 200), high = c(200, Inf))
}

# Ideal schema for rast_linear
schema_ideal_linear <- function() {
  ssu_schema(
    low  = 50,
    mid  = 150,
    high = 220,
    type = "ideal",
    kernel = kernel_gauss,
    dist_scale = "absolute",
    decay = 0.05
  )
}
