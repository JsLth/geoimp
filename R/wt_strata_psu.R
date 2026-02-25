wt_strata_psu <- function(psu,
                          ssu = NULL,
                          gid,
                          weights,
                          schema = NULL,
                          reuse_weights = TRUE,
                          ...) {
  weights <- crop_any(weights, psu)
  schema_type <- attr(schema, "type")

  if (is.null(ssu)) {
    # single-stage sampling
    wt_sample(weights, size = 1, ...)
  } else {
    # two-stage sampling
    groups <- unique(ssu)
    sid <- unlist(split(gid, ssu)[groups])

    ssu_fun <- switch(
      schema_type,
      fixed = ssu_fixed,
      ideal = ssu_ideal,
      fuzzy = ssu_fuzzy,
      soft = ssu_soft,
      relative = ssu_relative
    )

    res <- ssu_fun(weights, ssu, schema, reuse_weights = reuse_weights, ...)
    do.call(c, res)[match(gid, sid)]
  }
}
