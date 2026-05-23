# Composite (multi-weight) secondary sampling
#
# Applies one schema per weights raster, combines the resulting surfaces via
# element-wise product (AND logic), and samples once from the joint surface.
ssu_composite <- function(weights_list, ssu_df, schema_list, reuse_weights = TRUE, ...) {
  # Group observations by their unique SSU combination across all weights.
  # Use interaction() to produce a factor of unique tuples; the separator
  # "\001" (ASCII SOH) is safe to use since it cannot appear in SSU labels.
  ssu_key <- as.character(interaction(ssu_df, sep = "\001"))
  n <- table(ssu_key)
  n <- n[n > 0]

  ssu_combos <- strsplit(names(n), "\001", fixed = TRUE)

  .map(
    ssu_composite_single,
    dots = list(ssu_values = ssu_combos, size = as.integer(n)),
    MoreArgs = list(
      weights_list = weights_list,
      schema_list  = schema_list,
      reuse_weights = reuse_weights,
      ...
    )
  )
}


ssu_composite_single <- function(ssu_values,
                                 size,
                                 weights_list,
                                 schema_list,
                                 reuse_weights = TRUE,
                                 ...) {
  names(ssu_values) <- names(schema_list)

  # Compute one weight surface per (raster, schema, ssu_value) triple
  surfaces <- mapply(
    apply_schema_surface,
    weights = weights_list,
    group   = as.list(ssu_values),
    schema  = schema_list,
    MoreArgs = list(reuse_weights = reuse_weights),
    SIMPLIFY = FALSE
  )

  # AND logic: element-wise product. NA in any surface propagates to combined.
  combined <- combine_surfaces(surfaces)

  check_weights_overflow(combined, size, ...)
  samp <- wt_sample_raster(combined, size = size, do_weight = TRUE, ...)
  crop_sample(samp, size)
}


combine_surfaces <- function(surfaces) {
  Reduce(`*`, surfaces)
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


apply_fuzzy_surface <- function(weights, group, schema, reuse_weights = TRUE) {
  fixed_schema <- thresholds_from_fuzzy(schema)
  args <- attr(schema, "args")
  args <- c(list(fixed_schema, type = "fixed"), args)
  fixed_schema <- do.call(ssu_schema, args)
  apply_fixed_surface(weights, group, fixed_schema, reuse_weights)
}


apply_relative_surface <- function(weights, group, schema, reuse_weights = TRUE) {
  fixed_schema <- thresholds_from_relative(weights, schema)
  apply_fixed_surface(weights, group, fixed_schema, reuse_weights)
}
