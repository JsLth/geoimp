as_threshold <- function(x, i, type = "fixed", ...) {
  threshold <- switch(
    type,
    fixed = as_threshold_fixed(x, i, ...),
    ideal = as_threshold_ideal(x, i, ...),
    fuzzy = as_threshold_dist(x, i, ...),
    soft = as_threshold_dist(x, i, ...),
    relative = as_threshold_quantile(x, i, ...)
  )

  class(threshold) <- "gi_threshold"
  attr(threshold, "type") <- type
  threshold
}


as_threshold_fixed <- function(x, i, n_bins, groups, closure = "left", ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2, name = name)
  names(x) <- c("lower", "upper")
  attr(x, "close_left") <- i == 1 ||
    identical(closure, "left")
  attr(x, "close_right") <- i == n_bins - 1 ||
    identical(closure, "right")
  attr(x, "name") <- name
  x
}


as_threshold_ideal <- function(x, i, groups, ...) {
  name <- groups[i]
  x <- unlist(x[1])
  check_vector(x, ptype = numeric(), size = 1, name = name)
  attr(x, "name") <- name
  x
}


as_threshold_dist <- function(x, i, groups, ...) {
  name <- groups[i]
  x <- unlist(x[seq(1, min(length(x), 2))])
  check_vector(x, ptype = numeric(), size = 2, name = name)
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
