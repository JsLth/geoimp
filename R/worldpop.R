#' WorldPop
#' @description
#' Retrieve gridded population data from the WorldPop API.
#'
#' \itemize{
#'  \item{Select which data to download using \code{wp_categories},
#'  \code{wp_projects}}, and \code{wp_datasets}
#'  \item{Retrieve metadata about datasets using \code{wp_meta}}
#'  \item{Download gridded data using \code{wp_data}}
#' }
#'
#' @param category Alias of a dataset returned by \code{worldpop_datasets}.
#' Defaults to \code{"pop"} (population counts).
#' @param project Alias of a dataset returned by \code{worldpop_projects}.
#' Defaults to \code{"wpic1km"} (unconstrained individual countries at a
#' 1km resolution).
#' @param country ISO-3 country code as returned by \code{worldpop_levels}.
#' Used to download the gridded data for a specific country.
#' @param year Reference year of the requested population grid as returned by
#' \code{worldpop_levels}.
#' @param id ID of a dataset as returned by \code{worldpop_levels}. Can be used
#' to identify a single dataset.
#' @param path Path that the selected tif file should be downloaded to. If
#' \code{NULL}, the raster data is handled directly by \code{\link[terra]{rast}}
#' and stored in a temporary directory.
#'
#' @returns \itemize{
#'  \item{\code{wp_categories} and \code{wp_projects} return dataframes of data
#'  categories and projects within these categories, respectively, including
#'  their names, descriptions, and aliases.}
#'  \item{\code{wp_datasets} returns a dataframe containing all datasets
#'  of a project including their IDs, titles, years and ISO-3 country codes.}
#'  \item{\code{wp_meta} returns a dataframe containing metadata about
#'  selected datasets.}
#'  \item{\code{wp_data} either returns a path (if \code{path} is provided)
#'  or an object of class \code{\link[terra:rast]{SpatRaster}} containing the exported data.}
#' }
#'
#' @export
#' @name worldpop
#' @seealso
#' \code{\link{ghsl_data}} for retrieving data from Global Human Settlement Layer
#'
#' \code{\link[giscoR]{gisco_get_grid}} for retrieving data from Geostat
#'
#' @references \url{https://www.worldpop.org/}
#'
#' @examples
#' \donttest{# inspect categories
#' wp_categories()
#'
#' # inspect projects within the "pop" category
#' wp_projects("pop")
#'
#' # inspect datasets within the "wpic1km" project
#' wp_datasets("pop", project = "wpic1km")
#'
#' # retrieve metadata about the population grids in Samoa
#' wp_meta(country = "WSM")
#'
#' # download the population grid of Samoa in 2020
#' sam <- wp_data(country = "WSM", year = 2020)
#'
#' library(terra)
#' plot(sam)}
wp_categories <- function() {
  wp_request()
}


#' @rdname worldpop
#' @export
wp_projects <- function(category = "pop") {
  wp_request(category)
}


#' @rdname worldpop
#' @export
wp_datasets <- function(category = "pop", project = "wpic1km") {
  wp_request(category, project)
}


#' @rdname worldpop
#' @export
wp_meta <- function(id = NULL,
                    country = NULL,
                    year = NULL,
                    category = "pop",
                    project = "wpic1km") {
  meta <- wp_request(
    category = category,
    project = project,
    iso3 = country,
    id = id
  )

  if (!nrow(meta)) {
    geoimp_abort("The requested query does not identify any Worldpop dataset.")
  }

  if (identical(year, "latest")) {
    year <- max(as.numeric(meta$popyear))
  }

  if (!is.null(year)) {
    year <- as.character(year)

    if (!any(year %in% meta$popyear)) {
      geoimp_abort(sprintf("Year %s not available for project %s", year, project))
    }

    meta <- meta[meta$popyear == year, ]
  }

  meta
}


#' @rdname worldpop
#' @export
wp_data <- function(country = NULL,
                    year = "latest",
                    id = NULL,
                    category = "pop",
                    project = "wpic1km",
                    path = NULL) {
  assert_iso3(country, null = TRUE)

  meta <- wp_meta(
    id = id,
    country = country,
    year = year,
    category = category,
    project = project
  )

  # Worldpop offers multiple formats. This condition makes sure that
  # only the tif file is downloaded as the other possible formats are harder
  # to handle
  if (nrow(meta) > 1 && anyDuplicated(meta$id) == nrow(meta)) {
    meta <- meta[is_file_ext(meta$files, "tif"), ]
    file <- meta$files
  } else if (nrow(meta) == 1) {
    file <- meta$files[[1]]
    file <- file[is_file_ext(file, "tif")]
  } else if (nrow(meta) > 1) {
    geoimp_abort(
      "More than one dataset selected.",
      "Try passing a specific `id` instead."
    )
  } else {
    geoimp_abort(
      "The requested filters do not identify any .tif files.",
      "Maybe try a different category or project."
    )
  }

  if (is.null(path)) {
    terra::rast(file)
  } else {
    download(file, path = path)
  }
}


wp_request <- function(category = NULL,
                       project = NULL,
                       ...,
                       file = NULL,
                       path = NULL,
                       subdomain = "hub") {
  req <- httr2::request(sprintf("https://%s.worldpop.org/rest/data", subdomain))

  if (!is.null(file)) {
    req <- httr2::req_url_path(req, file)
  } else {
    req <- httr2::req_url_path(req, "rest/data")
  }

  if (!is.null(category)) {
    req <- httr2::req_url_path_append(req, category)
  }

  if (!is.null(project)) {
    req <- httr2::req_url_path_append(req, project)
  }

  req <- httr2::req_url_query(req, ...)
  req <- httr2::req_error(req, body = function(resp) {
    tryCatch(
      {
        msg <- httr2::resp_body_json(resp, check_type = FALSE)
        sprintf("Error code %s: %s", msg$error_code, msg$error)
      },
      error = function(e) NULL
    )
  })

  if (isTRUE(getOption("geoimp_debug", FALSE))) {
    message("GET ", req$url)
  }

  resp <- httr2::req_perform(req, path = path)
  as_df(httr2::resp_body_json(resp, simplifyVector = TRUE)$data)
}


assert_iso3 <- function(x, null = FALSE) {
  if (null && is.null(x)) return()

  cond <- grepl("^[A-Z]{3}$", x)
  if (!cond) {
    var <- deparse(substitute(x))
    geoimp_abort(
      sprintf("%s must be a valid ISO-3 country code.", var),
      extra = "Check out `wp_datasets()` to learn about available country codes."
    )
  }
}
