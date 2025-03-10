"%||%" <- function(x, y) if (is.null(x)) y else x


symbols <- list(
  info = "\u2139",
  dot = "\u2022",
  right = "\u2192"
)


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
  msg <- paste("!", msg)

  if (!is.null(extra)) {
    msg <- paste0(msg, "\n", symbols$info, " ", extra)
  }

  if (...length()) {
    dots <- c(...)
    dots <- paste(symbols$dot, dots)
    dots <- paste(dots, collapse = "\n")
    msg <- paste(msg, dots, sep = "\n")
  }

  .class <- c(.class, "geoimp_error")
  abort(msg, .class = .class, .call = .call, .env = .env)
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


gapply <- function(x,
                   indices,
                   fun,
                   progress = FALSE,
                   progress_msg = "Computing",
                   ...) {
  fun <- match.fun(fun)
  fun_progress <- function(x, group, pid = NULL, ...) {
    if (!is.null(pid)) cli::cli_progress_update(id = pid)
    fun(x, group, ...)
  }
  args <- list(...)
  indices <- as.factor(indices)
  x <- split(x, indices)
  groups <- levels(indices)

  if (progress) {
    pid <- cli::cli_progress_bar(
      format = paste(progress_msg, pbar_fmt()),
      total = length(x)
    )
    args <- c(args, pid = pid)
  }

  .mapply(fun_progress, dots = list(x, groups), MoreArgs = args)
}


is_file_ext <- function(x, ext) {
  grepl(sprintf("\\.%s$", ext), x)
}


pbar_fmt <- function() {
  "{cli::pb_current}/{cli::pb_total} {cli::pb_bar} | {cli::pb_eta_str}"
}
