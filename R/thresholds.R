as_threshold <- function(x, i, type = "fixed", ...) {
  threshold <- switch(
    type,
    fixed = as_threshold_fixed(x, i, ...),
    ideal = as_threshold_ideal(x, i, ...),
    fuzzy = as_threshold_fuzzy(x, i, ...),
    relative = as_threshold_quantile(x, i, ...)
  )

  class(threshold) <- "gi_threshold"
  attr(threshold, "type") <- type
  threshold
}


as_threshold_fixed <- function(x, i, n_bins, groups, closure = "left", ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])

  if (is.character(x)) {
    check_vector(x, ptype = "", size = 1, name = name)
  } else {
    check_vector(x, ptype = 0, size = 1:2, name = name)
    if (length(x) == 1) x <- c(x, x)
    names(x) <- c("lower", "upper")
  }

  attr(x, "close_left") <- i == 1 ||
    identical(closure, "left")
  attr(x, "close_right") <- i == n_bins - 1 ||
    identical(closure, "right")
  attr(x, "name") <- name
  x
}


as_threshold_ideal <- function(x, i, groups, decay = NULL, mean_diff = NULL, ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 1:2, name = name)

  if (length(x) != 2) {
    x[2] <- decay
  } else {
    decay <- x[2]
  }

  if (!is.null(mean_diff)) {
    x[2] <- 1 / (mean_diff * 0.5 / decay)
  }

  names(x) <- c("ideal", "decay")
  attr(x, "name") <- name
  x
}


as_threshold_fuzzy <- function(x, i, groups, default_sd = NULL, cv = 0.2, ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 1:2, name = name)

  if (length(x) != 2) {
    x[2] <- default_sd %||% (abs(x[1]) * cv)
  } else {
    decay <- x[2]
  }

  names(x) <- c("mean", "sd")
  attr(x, "name") <- name
  x
}


as_threshold_quantile <- function(x, i, groups, ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2, name = name)
  check_range(x, 0, 1, name = name)
  names(x) <- c("lower", "upper")
  attr(x, "name") <- name
  x
}
