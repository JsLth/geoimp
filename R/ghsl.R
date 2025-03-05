#' Global Human Settlement Layer
#' @description
#' Download gridded population or settlement data from the Global Human
#' Settlement Layer (GHSL) project.
#'
#' @param id An ID string in the format \code{"Ry_Cx"} where \code{y} is the
#' cell number along the y-axis and x is the cell number along the x-axis. The
#' exact IDs can be looked up on the
#' \href{https://human-settlement.emergency.copernicus.eu/download.php}{download page}.
#' @param product Name of the requested data product. Defaults to the GHS
#' population grid.
#' @param year Reference year of the requested population grid. Available years
#' start from 1975 in intervals of roughly 5 years. Not all years are available
#' for all products.
#' @param resolution Raster cell size. Can be one of 2, 10, 100 or 1000 meters.
#' @inheritParams worldpop
#'
#' @returns Either returns a path (if \code{path} is provided) or an object of
#' class \code{\link[terra:rast]{SpatRaster}} containing the exported data.
#'
#' @export
#' @name ghsl
#' @seealso
#' \code{\link{wp_data}} for retrieving data from WorldPop
#'
#' \code{\link[giscoR]{gisco_get_grid}} for retrieving data from Geostat
#'
#' @references \url{https://human-settlement.emergency.copernicus.eu/}
#'
#' @examples
#' \donttest{library(terra)
#'
#' # download population grids of the Easter Island
#' pop <- ghsl_data("R13_C8", resolution = "100")
#' plot(trim(pop))}
ghsl_data <- function(id,
                      product = "GHS_POP",
                      year = 2020,
                      resolution = 1000,
                      path = NULL) {
  dataset <- sprintf("%s_E%s_GLOBE_R2023A_54009_%s", product, year, resolution)
  dataset_tile <- paste0(dataset, "_V1_0_", id, ".zip")
  req <- httr2::request("https://jeodpp.jrc.ec.europa.eu/")
  req <- httr2::req_url_path(req, sprintf("ftp/jrc-opendata/GHSL/%s_GLOBE_R2023A", product))
  req <- httr2::req_url_path_append(req, dataset, "V1-0/tiles", dataset_tile)

  if (isTRUE(getOption("geoimp_debug", FALSE))) {
    message("GET ", req$url)
  }

  tempf <- tempfile(fileext = ".zip")
  zip_path <- httr2::req_perform(req, path = tempf)$body
  files <- utils::unzip(zip_path, list = TRUE)$Name
  tif_file <- files[is_file_ext(files, "tif")]
  tif_file <- utils::unzip(zip_path, files = tif_file, exdir = tempdir())

  if (!is.null(path)) {
    path <- normalizePath(path)
    file.rename(tif_file, path)
    path
  } else {
    terra::rast(tif_file)
  }
}
