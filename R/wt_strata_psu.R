wt_strata_psu <- function(psu,
                          ssu = NULL,
                          gid,
                          weights,
                          lookup = NULL,
                          adj_threshold = FALSE,
                          void_threshold = FALSE,
                          reuse_weights = TRUE,
                          ...) {
  weights <- crop_any(weights, psu)

  if (is.null(ssu)) {
    # single-stage sampling
    wt_sample(weights, size = 1, ...)
  } else {
    # two-stage sampling
    n <- table(ssu)
    n <- n[n > 0]
    sid <- unlist(split(gid, ssu)[names(n)])
    res <- .mapply(
      wt_strata_ssu,
      dots = list(
        group = names(n),
        size = n
      ),
      MoreArgs = list(
        weights = weights,
        lookup = lookup,
        adj_threshold = adj_threshold,
        void_threshold = void_threshold,
        reuse_weights = reuse_weights,
        ...
      )
    )

    do.call(c, res)[match(gid, sid)]
  }
}
