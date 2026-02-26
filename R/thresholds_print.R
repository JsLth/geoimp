#' @export
print.gi_threshold <- function(x, ...) {
  cat(format(x, ...))
  invisible(x)
}


#' @export
format.gi_threshold <- function(x, max_nc = NULL, ...) {
  fmt_fun <- switch(
    attr(x, "type"),
    fixed = format_threshold_fixed,
    ideal = format_threshold_ideal,
    fuzzy = format_threshold_fuzzy,
    soft = format_threshold_soft,
    relative = format_threshold_relative
  )

  fmt_fun(x, max_nc = max_nc, ...)
}



format_threshold_fixed <- function(field, max_nc, ...) {
  name <- attr(field, "name")
  cur_nc <- nchar(name) - 1
  max_nc <- max_nc %||% (cur_nc + 1)
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "%s%s%s",
    ifelse(isTRUE(attr(field, "close_left")), "[", "("),
    paste(cli::col_red(field), collapse = ", "),
    ifelse(isTRUE(attr(field, "close_right")), "]", ")")
  ))
  sprintf(
    "%s%s= %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_threshold_ideal <- function(field, max_nc, ...) {
  name <- attr(field, "name")
  cur_nc <- nchar(name) - 1
  max_nc <- max_nc %||% (cur_nc + 1)
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(cli::col_red(field[1]))
  decay <- cli::col_magenta(round(field[2], 3))
  sprintf(
    "%s%s= %s (\u03bb = %s)",
    cli::style_italic(name),
    ws,
    call,
    decay
  )
}


format_threshold_fuzzy <- function(field, max_nc, ...) {
  name <- attr(field, "name")
  cur_nc <- nchar(name) - 1
  max_nc <- max_nc %||% (cur_nc + 1)
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "N(mean = %s, sd = %s)",
    cli::col_red(field[[1]]),
    cli::col_red(field[[2]])
  ))
  sprintf(
    "%s%s~ %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_threshold_soft <- function(field, max_nc, ...) {
  name <- attr(field, "name")
  cur_nc <- nchar(name) - 1
  max_nc <- max_nc %||% (cur_nc + 1)
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "N(mean = %s, sd = %s)",
    cli::col_red(field[["mean"]]),
    cli::col_red(field[["sd"]])
  ))
  name <- sprintf("P('%s' | weight)", name)
  sprintf(
    "%s%s~ %s",
    cli::style_italic(name),
    ws,
    call
  )
}


format_threshold_relative <- function(field, max_nc, ...) {
  name <- attr(field, "name")
  cur_nc <- nchar(name) - 1
  max_nc <- max_nc %||% (cur_nc + 1)
  ws <- strrep(" ", max_nc - cur_nc)
  call <- cli::style_bold(sprintf(
    "Q[%s, %s]",
    cli::col_red(field[["lower"]]),
    cli::col_red(field[["upper"]])
  ))
  sprintf(
    "%s%s= %s",
    cli::style_italic(name),
    ws,
    call
  )
}
