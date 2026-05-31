check_class <- function(x, cls, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- inherits(x, cls)
  if (!cond) {
    cls_fmt <- commas(cli::col_blue(paste0("<", cls, ">")), "or")
    geoimp_abort(
      "`{name}` must be of class {cls_fmt}.",
      extra = "Got an object of class {.cls {class(x)}} instead."
    )
  }
}


check_vector <- function(x,
                         ptype = NULL,
                         size = NULL,
                         na = FALSE,
                         null = FALSE,
                         name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  if (!is.null(ptype)) {
    ptypes <- if (is.list(ptype)) ptype else list(ptype)
    valid_modes <- unique(vapply(ptypes, mode, character(1)))
    cond <- is.atomic(x) && mode(x) %in% valid_modes
    if (!cond) {
      mode_str <- paste(valid_modes, collapse = " or ")
      geoimp_abort("`{name}` must be an atomic vector of type {mode_str}, not {mode(x)}.")
    }
  }

  cond <- !any(is.na(x))
  if (!na && !cond) {
    geoimp_abort(
      "`{name}` must not contain missing values."
    )
  }

  cond <- length(x) %in% size
  if (!is.null(size) && !cond) {
    size <- cli::cli_vec(size, style = list(`vec-last` = " or "))
    geoimp_abort("`{name}` must be an object with length {size}, not {length(x)}.")
  }
}


check_length <- function(x, len, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- length(x) == len
  if (!cond) {
    geoimp_abort(
      "`{name}` must be of length {len}",
      extra = "Got an object of length {length(x)} instead."
    )
  }
}


check_dots_named <- function(...) {
  cond <- all(nzchar(...names()))
  if (!cond) {
    geoimp_abort("All argumenst in `...` must be named.")
  }
}


check_named <- function(x, nms = NULL, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond1 <- !is.null(names(x))
  cond2 <- if (!is.null(nms)) all(nms %in% names(x)) else TRUE
  if (!cond2) {
    nms <- commas(nms, last = "")
    geoimp_abort("`{name}` must contain the following names: {nms}")
  }

  if (!cond1) {
    geoimp_abort("`{name}` must be named.")
  }
}


check_flag <- function(x, null = FALSE, name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- isTRUE(x) || isFALSE(x)
  if (!cond) {
    geoimp_abort("`{name}` must be a flag (TRUE or FALSE)")
  }
}


check_range <- function(x,
                        lower,
                        upper,
                        null = FALSE,
                        name = deparse(substitute(x))) {
  if (is.null(x) && null) return()
  cond <- x >= lower & x <= upper
  if (!all(cond)) {
    geoimp_abort("`{name}` must be within a range of [{lower}, {upper}].")
  }
}


check_geometry_type <- function(x, types, ..., name = deparse(substitute(x))) {
  if (is_spatial_raster(x)) return()
  cond <- sf::st_is(x, types)
  if (!all(cond)) {
    types <- commas(types, "or")
    geoimp_abort(
      "`{name}` must contain geometry{cli::qty(length(types))} type{?s} {types}",
      extra = "Got geometry type {geom_type(x)} instead.",
      ...
    )
  }
}


check_crs <- function(x,
                      crs,
                      name = deparse(substitute(x)),
                      name_crs = deparse(substitute(crs))) {
  cond <- sf::st_crs(x) == sf::st_crs(crs)
  if (!all(cond)) {
    geoimp_abort("CRS of `{name}` must match the CRS of `{name_crs}`")
  }
}


check_loadable <- function(x, use = "perform this action") {
  cond <- loadable(x)
  if (!cond) {
    geoimp_abort(
      "Package {.pkg {x}} is required to {use}",
      extra = "Install it using `install.packages(\"{x}\")`."
    )
  }
}
