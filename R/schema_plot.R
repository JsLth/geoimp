#' @export
plot.ssu_schema <- function(x, ...) {
  check_loadable("ggplot2", "create plots")
  type <- attr(x, "type")

  switch(
    type,
    fixed = plot_schema_fixed(x, ...),
    ideal = plot_schema_ideal(x, ...),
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


plot_schema_ideal <- function(x, zoom = 1, ...) {
  schema <- as.data.frame(do.call(rbind, x))
  names(schema) <- "ideal"
  schema <- cbind(group = rownames(schema), schema)
  rownames(schema) <- NULL

  args <- attr(x, "args")
  kernel_fn <- args$kernel
  dist_scale <- args$dist_scale

  idx <- seq_len((abs(diff(range(schema$ideal))) * 2) / zoom)
  weights <- lapply(
    schema$group,
    function(g) {
      dists <- abs_diff(idx, x[[g]], scale = dist_scale)
      data.frame(idx = idx, group = g, weight = kernel_fn(dists))
    }
  )
  names(weights) <- names(x)
  weights <- do.call(rbind, c(weights, make.row.names = FALSE))
  #weights <- weights[weights$weight > 1e-10, ]
  max_weight <- max(weights$weight)

  p <- ggplot2::ggplot(weights, ggplot2::aes(x = idx, y = weight, group = group)) +
    ggplot2::geom_area(position = "identity", alpha = 0.5, fill = "lightskyblue2") +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_text(
      data = schema,
      ggplot2::aes(x = ideal, y = max_weight + 0.05, label = group)
    ) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(add = c(0, 0.05))) +
    ggplot2::labs(x = "Reference scale", y = "Weight") +
    ggplot2::theme_classic() +
    ggplot2::theme(axis.line.x = ggplot2::element_line(linewidth = 1))

  switch(
    dist_scale,
    absolute = p + ggplot2::scale_x_continuous(expand = c(0, 0)),
    p + ggplot2::scale_x_log10(expand = c(0, 0))
  )
}
