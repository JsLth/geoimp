"%||%" <- function(x, y) if (is.null(x)) y else x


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
    msg <- paste0(msg, "\n\u2139 ", extra)
  }

  if (...length()) {
    dots <- c(...)
    dots <- paste("\u2022", dots)
    dots <- paste(dots, collapse = "\n")
    msg <- paste(msg, dots, sep = "\n")
  }

  .subclass <- c(.subclass, "geoimp_error")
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
  with_options(stop(), show.error.messages = FALSE)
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


with_options <- function(code, ...) {
  old <- do.call(options, list(...))
  on.exit(do.call(options, old))
  force(code)
}
