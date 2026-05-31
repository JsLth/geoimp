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
    fuzzy = plot_schema_fuzzy(x, ...),
    relative = plot_schema_fixed(x, ...)
  )
}


plot_schema_fixed <- function(x, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  schema <- cbind(group = rownames(schema), schema)
  n_groups <- nrow(schema)
  rownames(schema) <- NULL

  lower_open <- is.infinite(schema$lower[1])
  upper_open <- is.infinite(schema$upper[n_groups])
  if (lower_open || upper_open) {
    full <- unique(c(schema$lower, schema$upper))
    full <- full[!is.infinite(full)]
    frange <- range(full)
    overshoot <- (diff(frange) * 0.2) / (0.3 * n_groups)
    schema$lower[is.infinite(schema$lower)] <- frange[1] - overshoot
    schema$upper[is.infinite(schema$upper)] <- frange[2] + overshoot
  }

  schema$group <- factor(schema$group, levels = unique(schema$group))
  schema$y <- as.numeric(schema$group)
  schema$yend1 <- schema$y - 0.1
  schema$yend2 <- schema$yend1
  if (lower_open) {
    schema$yend1[1] <- schema$yend1[1] + 0.1
  }

  if (upper_open) {
    schema$yend2[n_groups] <- schema$yend2[n_groups] + 0.1
  }

  lower <- upper <- group <- y <- yend1 <- yend2 <- NULL
  ggplot2::ggplot(schema) +
    ggplot2::geom_segment(ggplot2::aes(x = lower, xend = upper, y = group)) +
    ggplot2::geom_segment(ggplot2::aes(
      x = lower, xend = lower, y = y, yend = yend1
    )) +
    ggplot2::geom_segment(ggplot2::aes(
      x = upper, xend = upper, y = y, yend = yend2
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

  idx <- seq(
    range[1] %||% global_min,
    range[2] %||% global_max,
    length.out = 10000
  )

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

  weight <- group <- ideal <- NULL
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


plot_schema_fuzzy <- function(x, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  names(schema) <- c("mean", "sd")
  schema <- cbind(group = rownames(schema), schema)
  rownames(schema) <- NULL

  idx <- seq_len(abs(diff(range(schema$mean))) * 2)
  weights <- lapply(
    schema$group,
    function(g) {
      params <- schema[schema$group %in% g, ]
      lik <- stats::dnorm(idx, mean = params$mean, sd = params$sd)
      data.frame(idx = idx, group = g, likelihood = lik)
    }
  )
  names(weights) <- names(x)
  weights <- do.call(rbind, c(weights, make.row.names = FALSE))
  max_weight <- max(weights$likelihood)

  likelihood <- group <- NULL
  ggplot2::ggplot(weights, ggplot2::aes(x = idx, y = likelihood, group = group)) +
    ggplot2::geom_area(position = "identity", alpha = 0.5, fill = "lightskyblue2") +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_text(
      data = schema,
      ggplot2::aes(x = mean, y = max_weight + max_weight * 0.05, label = group)
    ) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = "Reference scale", y = "Likelihood") +
    ggplot2::theme_classic() +
    ggplot2::theme(axis.line.x = ggplot2::element_line(linewidth = 1))
}
