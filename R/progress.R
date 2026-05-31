#' Enable progress bars
#' @description
#' Report on progress while evaluating an R expression. This function is
#' a simple wrapper / re-export of
#' \code{\link[progressr]{with_progress}} that sets
#' a more convenient default for a handler.
#'
#' @inheritParams progressr::with_progress
#' @param handlers A progression handler or a list of them. If \code{NULL} or
#' an empty list, progress updates are ignored.  Defaults to a custom version of
#' \code{\link[progressr]{handler_cli}}.
#' @param ... Further arguments passed to \code{\link[progressr]{with_progress}}.
#' @export
#' @inherit progressr::with_progress return
with_progress <- function(expr, handlers = handler_geoimp(), ...) {
  progressr::with_progress(expr, handlers = handlers, ...)
}


progressively <- function(.f, p = NULL) {
  if (is.null(p)) p <- function(...) NULL
  force(.f)

  function(...) {
    on.exit(p())
    .f(...)
  }
}


handler_geoimp <- function(msg = "Computing", ...) {
  progressr::handler_cli(format = paste(msg, pbar_fmt()), ...)
}


pbar_fmt <- function() {
  "{cli::pb_current}/{cli::pb_total} {cli::pb_bar} | {cli::pb_eta_str}"
}


.map <- function(FUN, dots, ..., MoreArgs = list()) {
  .mapply(FUN = FUN, dots = dots, MoreArgs = c(MoreArgs, ...))
}


pmapply <- function(...,
                    fun,
                    more_args = list(),
                    progress = FALSE,
                    parallel = FALSE,
                    popts = list()) {
  rlang::check_dots_used()
  args <- drop_null(list(...))
  fun <- rlang::as_function(fun)
  p <- if (progress) progressr::progressor(along = args[[1]])
  fun <- progressively(fun, p = p)
  map <- if (parallel) future.apply::future_.mapply else .map
  do.call(.map, c(list(fun), list(args), MoreArgs = list(more_args), popts))
}
