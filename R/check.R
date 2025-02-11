check_class <- function(x, cls, null = FALSE) {
  if (is.null(x) && null) return()
  cond <- inherits(x, cls)
  if (!cond) {
    var <- deparse(substitute(x))
    cls_fmt <- paste0("<", cls, ">")
    geoimp_abort(
      sprintf("%s must be of class %s.", var, commas(cls_fmt, "or")),
      extra = sprintf("Got an object of class <%s> instead.", class(x))
    )
  }
}


check_length <- function(x, len, null = FALSE) {
  if (is.null(x) && null) return()
  cond <- length(x) == len
  if (!cond) {
    var <- deparse(substitute(x))
    geoimp_abort(
      sprintf("%s must be of length %s.", var, len),
      extra = sprintf("Got an object of length %s instead.", length(x))
    )
  }
}


check_named <- function(x, nms = NULL, null = FALSE) {
  if (is.null(x) && null) return()
  cond1 <- !is.null(names(x))
  cond2 <- if (!is.null(nms)) all(nms %in% names(x)) else TRUE
  if (!cond2) {
    var <- deparse(substitute(x))
    geoimp_abort(
      sprintf("%s contain the following names: %s.", var, commas(nms, last = "")),
    )
  }

  if (!cond1) {
    var <- deparse(substitute(x))
    geoimp_abort(sprintf("%s must be named.", var))
  }
}


check_flag <- function(x, null = FALSE) {
  if (is.null(x) && null) return()
  cond <- isTRUE(x) || isFALSE(x)
  if (!cond) {
    var <- deparse(substitute(x))
    geoimp_abort(sprintf("%s must be a flag (TRUE or FALSE).", var))
  }
}


check_geometry_type <- function(x, types) {
  cond <- sf::st_is(x, types)
  if (!all(cond)) {
    var <- deparse(substitute(x))
    geoimp_abort(
      sprintf(
        "%s must contain geometry type%s %s",
        var,
        ifelse(length(types) > 1, "s", ""),
        commas(types, ", or ")
      ),
      extra = sprintf("Got geometry type %s instead", geom_type(x))
    )
  }
}
