cond_context <- new.env(parent = emptyenv())


clean_condition_context <- function() {
  rm(list = ls(envir = cond_context), envir = cond_context)
}


tally_warning <- function(warn_id) {
  warn <- peek_warning(warn_id)
  assign(warn_id, warn + 1, envir = cond_context)
}


peek_warning <- function(warn_id) {
  get0(warn_id, envir = cond_context, ifnotfound = 0)
}


geoimp_warn <- function(msg,
                        ...,
                        freq = NULL,
                        freq_id = NULL,
                        .env = parent.frame()) {
  if (!is.null(freq)) {
    freq_id <- freq_id %||% string_to_hex(msg)
    n_warn <- peek_warning(freq_id)

    if (n_warn >= freq) {
      return()
    }

    tally_warning(freq_id)
  }

  cli::cli_warn(msg, ..., .envir = .env)
}


geoimp_abort <- function(msg,
                         extra = NULL,
                         ...,
                         .class = NULL,
                         .call = .env,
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
