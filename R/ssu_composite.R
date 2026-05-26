# Composite (multi-weight) secondary sampling
#
# Applies one schema per weights raster, combines the resulting surfaces via
# element-wise product (AND logic), and samples once from the joint surface.
ssu_composite <- function(weights,
                          ssu,
                          schema,
                          reuse_weights = TRUE,
                          composition = "reductive",
                          ...) {
  # Group observations by their unique SSU combination across all weights.
  # Use interaction() to produce a factor of unique tuples; the separator
  # "\001" (ASCII SOH) is safe to use since it cannot appear in SSU labels.
  ssu_key <- as.character(interaction(ssu, sep = "\001"))
  n <- table(ssu_key)
  n <- n[n > 0]

  ssu_combos <- strsplit(names(n), "\001", fixed = TRUE)

  .map(
    ssu_composite_single,
    dots = list(ssu = ssu_combos, size = as.integer(n)),
    MoreArgs = list(
      weights = weights,
      schema  = schema,
      reuse_weights = reuse_weights,
      composition = composition,
      ...
    )
  )
}


ssu_composite_single <- function(ssu,
                                 size,
                                 weights,
                                 schema,
                                 reuse_weights = TRUE,
                                 composition = "reductive",
                                 ...) {
  names(ssu) <- names(schema)

  combined <- switch(
    composition,
    reductive = composition_reductive(
      weights,
      ssu,
      schema = schema,
      reuse_weights = reuse_weights
    ),
    sequential = composition_sequential(
      weights,
      ssu,
      schema = schema,
      reuse_weights = reuse_weights
    )
  )

  check_weights_overflow(combined, size, ...)
  samp <- wt_sample_raster(combined, size = size, do_weight = TRUE, ...)
  crop_sample(samp, size)
}


#' Computes the intersection of the provided weights rasters simultaneously,
#' i.e. it reduces all rasters to a single raster.
#' @noRd
composition_reductive <- function(weights,
                                  ssu,
                                  schema,
                                  reuse_weights = TRUE) {
  nms <- names(ssu)
  surfaces <- mapply(
    apply_schema_surface,
    weights = weights[nms],
    group   = as.list(ssu),
    schema  = schema[nms],
    MoreArgs = list(reuse_weights = reuse_weights),
    SIMPLIFY = FALSE
  )

  combined <- combine_surfaces(surfaces)
  composition_fallback(combined, surfaces)
}


#' Computes the intersection of the provided weights rasters sequentially,
#' i.e., the first raster is applied first, the second raster is applied
#' within the cells/boundaries of the first one, etc.
#' @noRd
composition_sequential <- function(weights, ssu, sche,a) {
  surfaces <- list()
  for (i in seq_along(ssu)) {
    nm <- names(ssu)[i]
    weights_i <- weights[[nm]]

    if (!is.null(surface)) {
      weights_i <- terra::mask(weights_i, surface[[i - 1]])
    }

    surfaces[[i]] <- apply_schema_surface(
      weights_i,
      ssu_values[[nm]],
      schema = schema[[nm]],
      reuse_weights = reuse_weights
    )
  }

  combined <- surfaces[[length(surfaces)]]
  composition_fallback(combined, surfaces)
}


#' Takes the product of multiple rasters
#' @noRd
combine_surfaces <- function(surfaces) {
  Reduce(`*`, surfaces)
}


#' Unions multiple rasters to a single one
#' @noRd
combine_surfaces_union <- function(surfaces) {
  terra::app(terra::rast(surfaces), fun = max, na.rm = TRUE)
}


#' If no cells survive the intersection, fall back to the union
#' @noRd
composition_fallback <- function(combined, surfaces) {
  if (terra::global(combined, "notNA")[[1]] == 0) {
    geoimp_warn(
      c(
        "!" = paste(
          "Composite weight surfaces do not overlap for at least one SSU combination.",
          "Falling back to the union of individual surfaces."
        ),
        "i" = "If this is not the desired behavior, you can try the following:",
        " " = "- Set `composition = \"sequential\"` and use relative schemas",
        " " = "- Broaden the schema thresholds"
      ),
      freq = 1,
      freq_id = "composite_union"
    )

    combined <- combine_surfaces_union(surfaces)
  }

  combined
}


# Dispatches to the appropriate surface-computation function by schema type.
# Returns a modified weights raster (eligible cells scored, ineligible = NA)
# without sampling.
apply_schema_surface <- function(weights, group, schema, reuse_weights = TRUE) {
  switch(
    attr(schema, "type"),
    fixed    = apply_fixed_surface(weights, group, schema, reuse_weights),
    fuzzy    = apply_fuzzy_surface(weights, group, schema, reuse_weights),
    relative = apply_relative_surface(weights, group, schema, reuse_weights),
    ideal    = apply_ideal_surface(weights, group, schema)
  )
}
