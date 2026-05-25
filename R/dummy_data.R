#' Dummy data
#' @description
#' Load dummy data that help understand the methods of `geoimp`.
#'
#' @param res Resolution of the local population raster. Defaults to 1x1 cells.
#' @param n_poly Number of areal polygons. Can either be one or two polygons.
#'
#' @returns A list with three datasets: \itemize{
#'  \item{\code{survey}: A fake survey dataset of class \code{sf} containing
#'  point data and two attribute columns on place types and income.}
#'  \item{\code{areas}: One or two (depending on \code{n_poly}) polygons of
#'  class \code{sfc} that symbolize administrative areas.}
#'  \item{\code{pop}: A fake population raster of class \code{SpatRaster}.}
#'  \item{\code{income}: A fake income raster of class \code{SpatRaster}.}
#' }
#'
#' All datasets have a local CRS with coordinates ranging from 0 to 4.
#'
#' @export
#'
#' @examples
#' dummy_data(res = 0.5)
dummy_data <- function(res = 1, n_poly = 2) {
  local_crs <- "+proj=tmerc +lat_0=0 +lon_0=0 +k=1 +x_0=0 +y_0=0 +ellps=WGS84 +units=m +no_defs"
  pop <- dummy_pop(res = res, crs = local_crs)
  income <- dummy_income(res = res, crs = local_crs)
  points <- dummy_points(crs = local_crs)
  areas <- dummy_poly(n_poly = n_poly, crs = local_crs)
  list(survey = points, areas = areas, pop = pop, income = income)
}


dummy_pop <- function(res = 1, crs = "") {
  pop <- terra::rast(data.frame(
    x = rep(c(0, 1, 2, 3, 4), 5),
    y = rep(c(0, 1, 2, 3, 4), each = 5),
    pop = c(
      2500, 2400, 1850, 950, 350,
      2350, 2150, 1700, 800, 300,
      1900, 1600, 1250, 600, 200,
      500, 450, 380, 150, 100,
      320, 280, 190, 80, 50
    )
  ), crs = crs)

  if (res != 1) {
    template <- pop
    terra::res(template) <- res
    pop <- terra::resample(pop, template)
  }

  pop
}


dummy_income <- function(res = 1, crs = "") {
  pop <- dummy_pop(res = res, crs = crs)
  inc <- (55000 - 0.022 * (pop - 1000) ^ 2) / 12
  # noise <- rnorm(terra::ncell(inc), mean = 0, sd = 4000)
  noise <- c(
    2165, 2738, 3379, -911, -189, -4341, -2797, 1290,
    -2087, 2383, -6502, 1595, 4772, -4252, -4460, 1199,
    -5800, -4319, -1502, -357, -781, 5633, 2687, 993, -869
  ) / 12
  inc_values <- inc[] + noise
  #inc[] <- pmax(inc_values, 500)
  inc
}


dummy_poly <- function(n_poly = 2, res = 1, crs = sf::NA_crs_) {
  half <- res / 2
  if (n_poly == 1) {
    coords <- rbind(
      c(0 - half, 0 - half),
      c(0 - half, 4 + half),
      c(4 + half, 4 + half),
      c(4 + half, 0 - half),
      c(0 - half, 0 - half)
    )
    sf::st_sfc(sf::st_polygon(list(coords)), crs = crs)
  } else {
    coords1 <- rbind(
      c(0 - half, 0 - half),
      c(4 + half, 4 + half),
      c(4 + half, 0 - half),
      c(0 - half, 0 - half)
    )
    coords2 <- rbind(
      c(0 - half, 4 + half),
      c(4 + half, 4 + half),
      c(0 - half, 0 - half),
      c(0 - half, 4 + half)
    )
    sf::st_sfc(
      sf::st_polygon(list(coords1)),
      sf::st_polygon(list(coords2)),
      crs = crs
    )
  }
}


dummy_points <- function(n_poly = 2, crs = sf::NA_crs_) {
  if (n_poly == 1) {
    pts <- rep(list(c(2, 2)), 50)
  } else {
    pts <- c(
      rep(list(c(2.833333, 1.166667)), 25),
      rep(list(c(1.166667, 2.833333)), 25)
    )
  }

  pts <- sf::st_as_sfc(lapply(pts, sf::st_point), crs = crs)
  place_type <- factor(c(
    "Village", "Village", "Village", "City", "Village", "Village", "City", "Town",
    "Village", "City", "Village", "Village", "Town", "Suburb", "City", "Town",
    "Village", "Village", "Village", "Suburb", "City", "Town", "Suburb", "Suburb",
    "City", "Suburb", "City", "Town", "City", "Village", "Suburb", "Town", "Town",
    "Village", "Suburb", "Suburb", "Suburb", "Town", "City", "City", "Town",
    "Suburb", "City", "Village", "Village", "Town", "City", "Town", "City",
    "Village"
  ), levels = c("Village", "Town", "Suburb", "City"))
  income <- factor(c(
    "3001-4000", "3001-4000", "1001-2000", "<=1000", "2001-3000", "<=1000",
    "<=1000", "3001-4000", ">4000", "<=1000", "1001-2000", "2001-3000", "<=1000",
    ">4000", "3001-4000", "2001-3000", "1001-2000", "3001-4000", ">4000", ">4000",
    "1001-2000", "1001-2000", "3001-4000", "1001-2000", "1001-2000", "3001-4000",
    "3001-4000", "3001-4000", ">4000", "3001-4000", "1001-2000", "<=1000",
    "<=1000", "3001-4000", "3001-4000", ">4000", "1001-2000", "2001-3000",
    "2001-3000", ">4000", "2001-3000", "<=1000", "3001-4000", "3001-4000",
    "3001-4000", "3001-4000", "<=1000", ">4000", "<=1000", "3001-4000"
  ), levels = c("<=1000", "1001-2000", "2001-3000", "3001-4000", ">4000"))
  sf::st_sf(place_type = place_type, income = income, geometry = pts)
}
