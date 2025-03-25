check_class <- function(x, cls, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- inherits(x, cls)
  if (!cond) {
    cls_fmt <- paste0("<", cls, ">")
    geoimp_abort(
      sprintf("%s must be of class %s.", name, commas(cls_fmt, "or")),
      extra = sprintf("Got an object of class <%s> instead.", class(x))
    )
  }
}


check_vector <- function(x,
                         ptype = NULL,
                         size = NULL,
                         null = FALSE,
                         name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- is.atomic(x) && identical(mode(x), mode(ptype))
  if (!is.null(ptype) && !cond) {
    geoimp_abort(
      sprintf(
        "%s must be an atomic vector of type %s, not %s.",
        name, mode(ptype), mode(x)
      )
    )
  }

  cond <- length(x) == size
  if (!is.null(size) && !cond) {
    geoimp_abort(
      sprintf("%s must be an object with length %s, not %s.", name, size, length(x))
    )
  }
}


check_length <- function(x, len, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- length(x) == len
  if (!cond) {
    geoimp_abort(
      sprintf("%s must be of length %s.", name, len),
      extra = sprintf("Got an object of length %s instead.", length(x))
    )
  }
}


check_named <- function(x, nms = NULL, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond1 <- !is.null(names(x))
  cond2 <- if (!is.null(nms)) all(nms %in% names(x)) else TRUE
  if (!cond2) {
    var <- deparse(substitute(x))
    geoimp_abort(
      sprintf("%s contain the following names: %s.", name, commas(nms, last = "")),
    )
  }

  if (!cond1) {
    var <- deparse(substitute(x))
    geoimp_abort(sprintf("%s must be named.", name))
  }
}


check_flag <- function(x, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- isTRUE(x) || isFALSE(x)
  if (!cond) {
    var <- deparse(substitute(x))
    geoimp_abort(sprintf("%s must be a flag (TRUE or FALSE).", name))
  }
}


check_geometry_type <- function(x, types, name = deparse(substitute(x))) {
  cond <- sf::st_is(x, types)
  if (!all(cond)) {
    geoimp_abort(
      sprintf(
        "%s must contain geometry type%s %s",
        name,
        ifelse(length(types) > 1, "s", ""),
        commas(types, "or")
      ),
      extra = sprintf("Got geometry type %s instead", geom_type(x))
    )
  }
}


check_loadable <- function(x, use = "perform this action") {
  cond <- loadable(x)
  if (!cond) {
    geoimp_abort(
      sprintf("Package %s is required to %s.", x, use),
      extra = sprintf("Install it using `install.packages(%s)`", x)
    )
  }
}
