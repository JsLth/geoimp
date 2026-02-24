wt_strata_psu <- function(psu,
                          ssu = NULL,
                          gid,
                          weights,
                          schema = NULL,
                          adj_threshold = FALSE,
                          void_threshold = FALSE,
                          reuse_weights = TRUE,
                          ...) {
  weights <- crop_any(weights, psu)
  schema_type <- attr(schema, "type")

  if (is.null(ssu)) {
    # single-stage sampling
    wt_sample(weights, size = 1, ...)
  } else {
    # two-stage sampling
    n <- table(ssu)
    n <- n[n > 0]
    sid <- unlist(split(gid, ssu)[names(n)])
    ssu_fun <- switch(
      schema_type,
      fixed = ssu_fixed,
      ideal = ssu_ideal,
      fuzzy = ssu_fuzzy,
      soft = ssu_soft,
      relative = ssu_relative
    )

    res <- .mapply(
      ssu_fun,
      dots = list(
        group = names(n),
        size = n
      ),
      MoreArgs = list(
        weights = weights,
        schema = schema,
        adj_threshold = adj_threshold,
        void_threshold = void_threshold,
        reuse_weights = reuse_weights,
        ...
      )
    )

    do.call(c, res)[match(gid, sid)]
  }
}
