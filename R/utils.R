"%||%" <- function(x, y) if (is.null(x)) y else x


symbols <- list(
  info = "\u2139",
  dot = "\u2022",
  right = "\u2192"
)


drop_na <- function(x) {
  x[!is.na(x)]
}


drop_null <- function(x) {
  x[!vapply(x, is.null, logical(1))]
}


is_box <- function(x) {
  is.list(x) && !is.data.frame(x) && length(x) == 1
}


unbox <- function(x) {
  if (is_box(x)) x <- x[[1]]
  x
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


string_to_hex <- function(text) {
  paste(charToRaw(text), collapse = "")
}


between <- function(x, lower, upper, close_lower = TRUE, close_upper = TRUE) {
  lower <- if (close_lower) {
    x >= lower
  } else {
    x > lower
  }

  upper <- if (close_upper) {
    x <= upper
  } else {
    x < upper
  }

  lower & upper
}


is_file_ext <- function(x, ext) {
  grepl(sprintf("\\.%s$", ext), x)
}


is_rlang_fn <- function(x) {
  rlang::is_function(x) || rlang::is_formula(x)
}


find_neighbors <- function(x, table) {
  lower <- ifelse(x > 1, x - 1, NA_integer_)
  upper <- ifelse(x < length(table), x + 1, NA_integer_)
  c(lower, upper)
}


case_switch <- function(..., .default = NULL) {
  formulas <- list(...)
  for (fm in formulas) {
    cond <- as.logical(eval(fm[[2]]))
    value <- fm[[3]]

    if (is.na(cond)) {
      cond_expr <- deparse(fm[[2]])
      cli::cli_warn("Expression `{cond_expr}` does not evaluate to a logical.")
      next
    }

    if (isTRUE(cond)) {
      return(eval(value))
    }
  }

  .default
}


normalize <- function(x) {
  x <- abs(x)
  x / max(x, na.rm = TRUE)
}

