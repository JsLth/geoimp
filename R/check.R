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
