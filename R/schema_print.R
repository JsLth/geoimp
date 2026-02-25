#' @export
format.ssu_schema <- function(x, ...) {
  type <- attr(x, "type")
  type_fmt <- switch(
    type,
    fixed = "fixed thresholds",
    ideal = "ideal thresholds",
    fuzzy = "fuzzy thresholds",
    soft = "soft thresholds",
    relative = "relative thresholds"
  )
  prefix <- sprintf("SSU schema using %s", type_fmt)
  prefix <- paste0(
    prefix, "\n",
    switch(
      type,
      fixed = "Points are only sampled within these thresholds.",
      ideal = "Points are sampled based on distance to these benchmarks.",
      fuzzy = "Points are sampled within thresholds around these distributions.",
      soft = "Points have a probability of being sampled within these distributions.",
      relative = "Points are sampled within these quantiles of the respective sampling unit."
    )
  )

  paste0(prefix, "\n\n", format_schema(x, ...))
}


#' @export
print.ssu_schema <- function(x, ...) {
  cat(format(x, ...), "\n")
  invisible(x)
}


format_schema <- function(x, ...) {
  nc <- nchar(names(x))
  max_nc <- max(nc)
  args <- attr(x, "args")
  fields <- do.call(lapply, c(list(x, format, x, max_nc = max_nc), args))
  paste(fields, collapse = "\n")
}
