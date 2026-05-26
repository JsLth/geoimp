wt_strata_psu <- function(psu,
                          ssu = NULL,
                          gid,
                          weights,
                          schema = NULL,
                          reuse_weights = TRUE,
                          composition = "reductive",
                          ...) {
  multi_weights <- is.list(weights)

  weights <- if (multi_weights) {
    lapply(weights, crop_any, psu)
  } else {
    crop_any(weights, psu)
  }

  if (is.null(ssu)) {
    # Single-stage
    combined <- if (multi_weights) combine_surfaces(weights) else weights
    wt_sample(combined, size = 1, ...)
  } else if (multi_weights) {
    # Two-stage composite
    ssu <- sf::st_drop_geometry(ssu)
    ssu_key <- as.character(interaction(ssu, sep = "\001"))
    sid <- unlist(split(gid, ssu_key))
    res <- ssu_composite(
      weights,
      ssu,
      schema,
      reuse_weights = reuse_weights,
      composition = composition,
      ...
    )
    do.call(c, res)[order(sid)]
  } else {
    # Two-stage single-weight
    sid <- unlist(split(gid, ssu))
    ssu_fun <- switch(
      attr(schema, "type"),
      fixed    = ssu_fixed,
      ideal    = ssu_ideal,
      fuzzy    = ssu_fuzzy,
      relative = ssu_relative
    )
    res <- ssu_fun(weights, ssu, schema, reuse_weights = reuse_weights, ...)
    do.call(c, res)[order(sid)]
  }
}
