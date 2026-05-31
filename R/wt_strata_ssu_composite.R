#' Composite (multi-weight) secondary sampling
#
#' Applies one schema per weights raster, combines the resulting layers via
#' element-wise product (AND logic), and samples once from the joint surface.
#' @noRd
wt_strata_ssu_composite <- function(weights,
                                    ssu,
                                    schema,
                                    reuse_weights = TRUE,
                                    composition = "reductive",
                                    ...) {
  # Scale weights to make them comparable
  weights <- scale_weights(weights)

  # Group observations by their unique SSU combination across all weights.
  # "\001" is safe to use since it cannot appear in SSU labels.
  ssu_key <- as.character(interaction(ssu, sep = "\001"))
  n <- table(ssu_key)
  n <- n[n > 0]

  ssu_combos <- strsplit(names(n), "\001", fixed = TRUE)
  .map(
    wt_strata_ssu_composite_single,
    dots = list(group = ssu_combos, size = as.integer(n)),
    MoreArgs = list(
      weights = weights,
      schema  = schema,
      reuse_weights = reuse_weights,
      composition = composition,
      ...
    )
  )
}


wt_strata_ssu_composite_single <- function(weights,
                                           group,
                                           size,
                                           schema,
                                           composition = "reductive",
                                           ...) {
  combined <- switch(
    composition,
    reductive = composition_reductive(weights, group, schema = schema, ...),
    sequential = composition_sequential(weights, group, schema = schema, ...)
  )

  wt_sample_flex(combined, size = size, ...)
}


#' Computes the intersection of the provided weights rasters simultaneously,
#' i.e. it reduces all rasters to a single raster.
#' @noRd
composition_reductive <- function(weights,
                                  group,
                                  schema,
                                  reuse_weights = TRUE) {
  nms <- names(schema)
  layers <- mapply(
    apply_schema,
    weights = weights[nms],
    group   = as.list(group),
    schema  = schema[nms],
    MoreArgs = list(reuse_weights = reuse_weights),
    SIMPLIFY = FALSE
  )

  combined <- combine_layers(layers)
  composition_fallback(combined, layers)
}


#' Computes the intersection of the provided weights rasters sequentially,
#' i.e., the first raster is applied first, the second raster is applied
#' within the cells/boundaries of the first one, etc.
#' @noRd
composition_sequential <- function(weights,
                                   ssu,
                                   schema,
                                   reuse_weights = TRUE) {
  layers <- list()
  for (i in seq_along(ssu)) {
    nm <- names(ssu)[i]
    weights_i <- weights[[nm]]

    if (!is.null(layers)) {
      weights_i <- terra::mask(weights_i, layers[[i - 1]])
    }

    layers[[i]] <- apply_schema(
      weights_i,
      ssu[[nm]],
      schema = schema[[nm]],
      reuse_weights = reuse_weights
    )
  }

  combined <- layers[[length(layers)]]
  composition_fallback(combined, layers)
}


#' Takes the product of multiple spatial layers
#' @noRd
combine_layers <- function(layers) {
  if (is_spatial_raster(layers[[1]])) {
    Reduce(`*`, layers)
  } else if (is_sf(layers[[1]])) {
    not_empty <- vapply(layers, nrow, integer(1)) > 0
    intersect <- Reduce(sf::st_intersection, layers[not_empty])
    comb <- Reduce(`*`, sf::st_drop_geometry(intersect))
    sf::st_sf(weight = comb, geometry = sf::st_geometry(intersect))
  }
}


#' Unions multiple rasters to a single one
#' @noRd
combine_layers_union <- function(layers) {
  if (is_spatial_raster(layers[[1]])) {
    terra::app(terra::rast(layers), fun = max, na.rm = TRUE)
  } else if (is_sf(layers[[1]])) {
    intersect <- Reduce(sf::st_union, layers)
    comb <- Reduce(pmax, sf::st_drop_geometry(intersect))
    sf::st_sf(weight = comb, geometry = sf::st_geometry(intersect))
  }
}


#' If no cells survive the intersection, fall back to the union
#' @noRd
composition_fallback <- function(combined, layers) {
  if (has_no_survivors(combined)) {
    geoimp_warn(
      c(
        "!" = paste(
          "Composite weight layers do not overlap for at least one SSU combination.",
          "Falling back to the union of individual layers."
        ),
        "i" = "If this is not the desired behavior, you can try the following:",
        " " = "- Set `composition = \"sequential\"` and use relative schemas",
        " " = "- Broaden the schema thresholds"
      ),
      freq = 1,
      freq_id = "composite_union"
    )

    combined <- combine_layers_union(layers)
  }

  combined
}


scale_weights <- function(weights) {
  if (is_spatraster(weights[[1]])) {
    for (col in names(weights)) {
      weights[[col]][[1]][] <- scale(weights[[col]][[1]], center = FALSE)
    }
  } else {
    for (col in names(weights)) {
      weights[[col]][[1]] <- scale(weights[[col]][[1]], center = FALSE)
    }
  }

  weights
}


has_no_survivors <- function(combined) {
  if (is_spatial_raster(combined)) {
    terra::global(combined, "notNA")[[1]] == 0
  } else {
    nrow(combined) == 0
  }
}
