"%||%" <- function(x, y) if (is.null(x)) y else x


symbols <- list(
  info = "\u2139",
  dot = "\u2022",
  right = "\u2192"
)


drop_na <- function(x) {
  x[!is.na(x)]
}


as_df <- function(x) {
  if (loadable("tibble")) {
    tibble::as_tibble(x)
  } else {
    as.data.frame(x)
  }
}


loadable <- function(x) {
  requireNamespace(x, quietly = TRUE)
}


geoimp_abort <- function(msg,
                         extra = NULL,
                         ...,
                         .class = NULL,
                         .call = sys.call(1),
                         .env = parent.frame()) {
  msg <- c("!" = msg)

  if (!is.null(extra)) {
    msg <- c(msg, "i" = extra)
  }

  if (...length()) {
    dots <- c(...)
    if (is.null(...names())) {
      names(dots) <- rep("*", ...length())
    }
    msg <- c(msg, dots)
  }

  cli::cli_abort(msg, call = .call, .envir = .env, class = .class)
}


abort <- function(msg, .class = NULL, .call = sys.call(1), .env = parent.frame()) {
  if (identical(.env, globalenv())) {
    .call <- NULL
  }

  cnd <- errorCondition(msg, call = .call, class = .class)
  signalCondition(cnd)

  if (is.null(.call)) {
    msg <- sprintf("Error:\n%s", msg)
  } else {
    msg <- sprintf("Error in %s:\n%s", deparse(.call), msg)
  }

  cat(msg, "\n", file = stderr())
  old_opts <- options(show.error.messages = FALSE)
  on.exit(options(old_opts))
  msg <- NULL
  stop(msg)
}


commas <- function(x, last = "and") {
  if (length(x) <= 1) {
    return(x)
  }

  last <- paste0(ifelse(nzchar(last), " ", ""), last, " ")
  if (length(x) > 2) {
    last <- paste0(",", last)
  }

  first_words <- paste(x[seq(1, length(x) - 1)], collapse = ", ")
  paste(first_words, last(x), sep = last)
}


last <- function(x) {
  x[length(x)]
}


download <- function(url, path) {
  unclass(httr2::req_perform(httr2::request(url), path = path)$body)
}


to_title <- function(x) {
  gsub("\\b([[:alpha:]])([[:alpha:]]+)", "\\U\\1\\L\\2", x, perl = TRUE)
}


between <- function(x, lower, upper) {
  x >= lower & x <= upper
}


pmapply <- function(...,
                    fun,
                    more_args = list(),
                    progress = FALSE,
                    progress_msg = "Computing") {
  args <- list(...)
  fun <- match.fun(fun)
  fun_progress <- function(..., pid = NULL, args) {
    if (!is.null(pid)) cli::cli_progress_update(id = pid)
    do.call(fun, c(list(...), args))
  }

  pid <- if (progress) {
    cli::cli_progress_bar(
      format = paste(progress_msg, pbar_fmt()),
      total = length(args[[1]])
    )
  }

  .mapply(
    fun_progress,
    dots = args,
    MoreArgs = list(pid = pid, args = more_args)
  )
}


is_file_ext <- function(x, ext) {
  grepl(sprintf("\\.%s$", ext), x)
}


is_rlang_fn <- function(x) {
  rlang::is_function(x) || rlang::is_formula(x)
}


pbar_fmt <- function() {
  "{cli::pb_current}/{cli::pb_total} {cli::pb_bar} | {cli::pb_eta_str}"
}


find_neighbors <- function(x, table) {
  lower <- ifelse(x > 1, x - 1, NA_integer_)
  upper <- ifelse(x < length(table), x + 1, NA_integer_)
  c(lower, upper)
}


normalize <- function(x) {
  x / max(x, na.rm = TRUE)
}


amp_normalize <- function(x, power) {
  normalize(normalize(x) ^ power)
}
