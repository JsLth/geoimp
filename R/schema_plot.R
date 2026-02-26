#' @export
#' @rdname ssu_schema
#' @param x An object of class \code{ssu_schema}.
#' @param ... For future extension, not currently used.
plot.ssu_schema <- function(x, ...) {
  check_loadable("ggplot2", "create plots")
  type <- attr(x, "type")

  switch(
    type,
    fixed = plot_schema_fixed(x, ...),
    ideal = plot_schema_ideal(x, ...),
    soft = plot_schema_dist(x, ...),
    fuzzy = plot_schema_dist(x, ...),
    relative = plot_schema_fixed(x, ...)
  )
}


plot_schema_fixed <- function(x, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  schema <- cbind(group = rownames(schema), schema)
  rownames(schema) <- NULL

  ggplot2::ggplot(schema) +
    ggplot2::geom_segment(ggplot2::aes(x = lower, xend = upper, y = group)) +
    ggplot2::geom_segment(ggplot2::aes(
      x = lower, xend = lower,
      y = as.numeric(as.factor(group)) - 0.1,
      yend = as.numeric(as.factor(group))
    )) +
    ggplot2::geom_segment(ggplot2::aes(
      x = upper, xend = upper,
      y = as.numeric(as.factor(group)) - 0.1,
      yend = as.numeric(as.factor(group))
    )) +
    ggplot2::geom_text(
      ggplot2::aes(
        x = vapply(.map(c, list(lower, upper), NULL), midpoints, numeric(1)),
        y = as.numeric(as.factor(group)) + 0.1,
        label = group
      )
    ) +
    ggplot2::labs(y = NULL, x = "Reference scale") +
    ggplot2::theme_classic() +
    ggplot2::theme(
      axis.line.y = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_blank(),
      axis.ticks.y = ggplot2::element_blank(),
      axis.line.x = ggplot2::element_line(linewidth = 1)
    )
}


plot_schema_ideal <- function(x, range = NULL, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  names(schema) <- c("ideal", "decay")
  schema <- cbind(group = rownames(schema), schema)
  rownames(schema) <- NULL

  args <- attr(x, "args")
  kernel_fn <- args$kernel
  dist_scale <- args$dist_scale

  switch(
    dist_scale,
    absolute = {
      global_min <- schema$ideal[1] - (1 / schema$decay[1])
      global_max <- last(schema$ideal) + (1 / last(schema$decay))
    },
    log = {
      global_min <- schema$ideal[1] * exp(-1 / schema$decay[1])
      global_max <- last(schema$ideal) * exp(1 / last(schema$decay))
    },
    relative = {
      global_min <- schema$ideal[1] * (1 - 1 / schema$decay[1])
      global_max <- last(schema$ideal) * (1 + 1 / last(schema$decay))
    }
  )
  idx <- seq(global_min, global_max, length.out = 10000)

  weights <- lapply(
    schema$group,
    function(g) {
      params <- schema[schema$group %in% g, ]
      dists <- abs_diff(idx, params[["ideal"]], scale = dist_scale)
      data.frame(idx = idx, group = g, weight = kernel_fn(dists, params[["decay"]]))
    }
  )
  names(weights) <- names(x)
  weights <- do.call(rbind, c(weights, make.row.names = FALSE))
  max_weight <- max(weights$weight)

  p <- ggplot2::ggplot(weights, ggplot2::aes(x = idx, y = weight, group = group)) +
    ggplot2::geom_area(position = "identity", alpha = 0.5, fill = "lightskyblue2") +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_text(
      data = schema,
      ggplot2::aes(x = ideal, y = max_weight + 0.05, label = group)
    ) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = "Reference scale", y = "Weight") +
    ggplot2::theme_classic() +
    ggplot2::theme(axis.line.x = ggplot2::element_line(linewidth = 1))

  switch(
    dist_scale,
    absolute = p + ggplot2::scale_x_continuous(expand = c(0, 0)),
    p + ggplot2::scale_x_log10(expand = c(0, 0))
  )
}


plot_schema_dist <- function(x, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  names(schema) <- c("mean", "sd")
  schema <- cbind(group = rownames(schema), schema)
  rownames(schema) <- NULL

  idx <- seq_len(abs(diff(range(schema$ideal))) * 2)
  weights <- lapply(
    schema$group,
    function(g) {
      params <- schema[schema$group %in% g, ]
      lik <- dnorm(idx, mean = params$mean, sd = params$sd)
      data.frame(idx = idx, group = g, likelihood = lik)
    }
  )
  names(weights) <- names(x)
  weights <- do.call(rbind, c(weights, make.row.names = FALSE))
  max_weight <- max(weights$likelihood)

  ggplot2::ggplot(weights, ggplot2::aes(x = idx, y = likelihood, group = group)) +
    ggplot2::geom_area(position = "identity", alpha = 0.5, fill = "lightskyblue2") +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_text(
      data = schema,
      ggplot2::aes(x = mean, y = max_weight + max_weight * 0.05, label = group)
    ) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = "Reference scale", y = "Weight") +
    ggplot2::theme_classic() +
    ggplot2::theme(axis.line.x = ggplot2::element_line(linewidth = 1))
}
