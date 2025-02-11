gp_data <- function(year = 2020, unit = c("count", "density"), path = NULL) {
  unit <- to_title(match.arg(unit))
  dtype <- ifelse(identical(unit, "Count"), "I32", "F32")
  dataset <- sprintf("GlobPOP_%s_30arc_%s_%s.tiff", unit, year, dtype)
  req <- httr2::request("https://zenodo.org/")
  req <- httr2::req_url_path(req, "records/10088105/files", dataset)
  req <- httr2::req_url_query(req, download = 1)

  if (is.null(path)) {
    terra::rast(req$url)
  } else {
    path <- httr2::req_perform(req, path = path)$body
    unclass(path)
  }
}
