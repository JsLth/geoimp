#' (Two-stage) Stratified and weighted sampling
#' @description
#' Samples a single spatial point for each polygon based on an underlying
#' spatial weights dataset. An auxiliary vector can be provided to define a
#' secondary sampling unit and limit where points may be sampled.
#'
#' @param x A spatial object containing vector data (\code{sfc}, \code{sf},
#' or \code{SpatVector}) and either \code{POLYGON}/\code{MULTIPOLYGON}
#' geometries or \code{POINT}/\code{MULTIPOINT} geometries. If polygons are
#' provided, they are interpreted as primary sampling units. If points are
#' provided, polygons must be provided to \code{psu} to be linked to the points
#' in \code{x} through a spatial join. For each row in \code{x}, a spatial
#' point representation is estimated based on the reference data in
#' \code{weights}.
#' @param weights An object of class \code{sf}, \code{sfc}, \code{SpatVector},
#' or \code{SpatRaster} that is used to define spatial weights. For example,
#' this could be a population raster to define weights based on where people
#' live. If raster data is provided, it is masked and vectorized internally.
#' In any case, the polygons are intersected with the outer boundaries of
#' \code{x} such that no points can be sampled outside of its boundaries.
#' @param ... Further arguments passed to \code{\link{wt_sample}}.
#' @param psu Optional spatial vector dataset of class \code{sf}, \code{sfc}, or
#' \code{SpatVector} representing the primary sampling unit (PSU). If not
#' provided (the default), \code{x} is required to consist of polygons (which
#' then act as the PSU). PSUs limit where each location in \code{x} can be
#' sampled.
#' @param ssu Optional character vector or factor with the same length
#' as \code{x} representing the secondary sampling unit (SSU). If provided,
#' a lookup table (using the \code{lookup} argument) must be provided as well
#' specifying the combinations of values in \code{ssu} and cell values in
#' \code{weights}. Within each PSU, a location can only be sampled in those
#' grid cells of \code{weights} whose cell values fall within the range of its
#' corresponding category in \code{ssu} as defined in \code{lookup}. For
#' example, \code{ssu} could be a vector of place types (village, town, city)
#' and \code{lookup} could be a list combining each place type to a
#' corresponding number of people. In this case, a record in \code{x}
#' identified as being located in a village can only be sampled in raster cells
#' with a low population density. If not provided, performs single-stage
#' stratified sampling.
#' @param lookup Named list where each name corresponds to a value in
#' \code{aux} and each value is a vector of length 2 containing a range of
#' values that the values in \code{weights} must lie between to be taken into
#' account for sampling. Only necessary if \code{ssu} is provided. Lookup
#' tables can optionally be created using \code{\link{create_lookup}}.
#' @param ids Optional vector used to identify sampling units in \code{x}.
#' Passed down to the \code{f} argument in \code{\link{split}}. If a single ID
#' identifies multiple geometries, they are merged using
#' \code{\link[sf]{st_combine}}. Useful if the boundaries of an administrative
#' unit are dispersed over multiple geometries. If not provided (the default),
#' each row identifies one sampling unit.
#' @param adj_threshold Whether to allow second-stage sampling to automatically
#' adjust the selected lookup value if no SSUs can be selected. If \code{TRUE}
#' and no values in \code{weights} fit the threshold, the threshold is
#' dynamically adjusted upwards and downwards until sampling is possible.
#'
#' Adjustment successively checks whether the neighboring lookup table indices
#' produce a valid threshold until all indices are consumed. If no valid
#' threshold can be found, either aborts or sets the threshold range to
#' \code{c(-Inf, Inf)} if \code{void_threshold = TRUE}.
#'
#' For example, the selected threshold could be a high population density in a
#' sparsely populated PSU. In this case, no cell or polygon could be selected.
#' By default, this would result in an error. If lookup adjustment is allowed,
#' the lookup index would be adjusted downwards until sampling is possible. The
#' use of this parameter should only be considered if \code{lookup} is sorted
#' in an ascending order and if the corresponding use case is appropriate for
#' such ad-hoc adjustments.
#' @param void_threshold Whether to allow second-stage sampling to sample
#' locations anywhere and effectively void the threshold if threshold
#' adjustment is not successful. If \code{FALSE}, signals an error in this
#' case. Setting this to \code{TRUE} maximizes the error tolerance of the
#' algorithm but eliminates weighting for affected locations. If \code{lookup}
#' covers the entire range of values in \code{weights}, this argument should
#' do nothing. Ignored if \code{adj_threshold} is \code{FALSE}.
#' @param reuse_weights If \code{TRUE} and \code{ssu} is provided, uses the
#' weights dataset defined in the \code{weights} argument both for generating
#' SSUs and as a weights raster for \code{\link{wt_weight}}. This
#' would result in a double weighting where locations can only be sampled in
#' certain regions of \code{weights} and \strong{within} these regions have a
#' certain probability to be sampled in a specific part of the region. If
#' \code{FALSE}, performs random sampling after SSU assignment. Defaults to
#' \code{TRUE} to reduce randomness. Ignored if \code{ssu} is not provided.
#'
#' Set to \code{FALSE} if performance is at a premium or if this behavior is
#' not desired. For example, in high-value regions of a population raster, the
#' probability of people living in regions with lower population densities is
#' still very high and might not be properly represented by weighted sampling.
#' Generally, if the assignment of sampling zones using \code{lookup} is
#' already detailed and leaves little space within each zone, reusing weights
#' can be superfluous.
#' @param smooth If \code{TRUE} and if \code{weights} is an object of class
#' \code{SpatRaster}, computes focal statistics of the raster before entering
#' grid weighting. Arguments to \code{\link[terra]{focal}} can be provided
#' using the \code{smooth_opts} argument. This can be useful if the values
#' in \code{aux} represent spatially contiguous spatial entities like
#' settlements or population centers.
#' @param smooth_opts Arguments passed to \code{\link[terra]{focal}}. Only
#' relevant if \code{smooth} is \code{TRUE} and \code{weights} is a
#' \code{SpatRaster}.
#'
#' @returns The geoimputed point geometries as an \code{sfc}, \code{sf}, or
#' \code{SpatVector} object. If \code{x} is an \code{sf} dataframe or
#' \code{SpatVector} with additional columns, the columns are kept and only
#' the geometry is updated.
#'
#' @export
wt_strata <- function(x, weights, ...) {
  UseMethod("wt_strata")
}


#' @rdname wt_strata
#' @export
wt_strata.SpatVector <- function(x, weights, ...) {
  x <- sf::st_as_sf(x)
  args <- as.list(environment())
  args <- c(args, list(...))
  terra::vect(do.call(wt_strata, args))
}


#' @rdname wt_strata
#' @export
wt_strata.sf <- function(x, weights, ...) {
  args <- as.list(environment())
  args <- c(args, list(...))
  x_df <- sf::st_drop_geometry(x)
  args$x <- sf::st_geometry(x)
  sf::st_sf(x_df, geometry = do.call(wt_strata, args))
}


#' @rdname wt_strata
#' @export
wt_strata.sfc <- function(x,
                          weights,
                          ...,
                          psu = NULL,
                          ssu = NULL,
                          lookup = NULL,
                          ids = NULL,
                          adj_threshold = FALSE,
                          void_threshold = FALSE,
                          reuse_weights = TRUE,
                          smooth = FALSE,
                          smooth_opts = list(fun = "mean"),
                          progress = TRUE) {
  check_class(weights, c(vector_obj(), raster_obj()))
  check_length(ssu, length(x), null = TRUE)
  check_named(lookup, null = TRUE)
  check_flag(smooth)
  check_flag(adj_threshold)
  check_flag(void_threshold)

  if (!is.null(psu)) {
    check_class(psu, vector_obj())
    check_geometry_type(psu, polygons())
    check_geometry_type(x, points())
    check_crs(x, psu)
  }

  if (!is.null(ssu) && is.null(lookup)) {
    geoimp_abort(
      "If two-stage sampling is enabled (`ssu != NULL`), a lookup table must be provided.",
      "Lookup tables are used to map values in `ssu` to the weights.",
      "Maybe try `create_lookup()` for a first impression?"
    )
  }

  if (!is.null(ssu) && !all(ssu %in% names(lookup))) {
    geoimp_abort(
      "Not all values of `ssu` are present in the lookup table.",
      "`wt_strata` does not know how to handle the undefined values in `ssu`.",
      "Make sure to include all values in `ssu` in the names of your lookup table."
    )
  }

  if (is_spatial_vector(weights)) {
    check_geometry_type(weights, polygons())
  } else {
    weights <- discard_excess_layers(weights)
  }

  if (is_polygons(x)) {
    psu <- do.call(sf::st_sfc, c(unique(x), list(crs = sf::st_crs(x))))
    gid <- unlist(sf::st_equals(x, psu))
  } else if (is_points(x)) {
    if (is.null(psu)) {
      geoimp_abort(
        paste(
          "If `x` contains point geometries, a polygon dataset `psu`",
          "must be provided that links the point geometries to a",
          "primary sampling unit."
        ),
        paste(
          "`wt_strata` can only work with polygon data because the polygon",
          "boundaries are necessary to know where to sample."
        )
      )
    }

    check_geometry_type(psu, polygons())
    psu <- sf::st_geometry(psu)
    gid <- unlist(t(sf::st_contains(psu, x, sparse = TRUE)))

    if (length(gid) != length(x)) {
      geoimp_abort(
        "Points in `x` are not fully within `psu`.",
        "This means that some points in `x` fall outside of any boundaries in `psu`.",
        "You can try the following:",
        " " = "- Select the nearest PSUs using `sf::st_nearest_feature`?",
        " " = "- Compute representative centroids using `sf::st_centroid(of_largest_polygon = TRUE)`"
      )
    }
  }

  if (isTRUE(smooth) && is_spatial_raster(weights)) {
    weights <- do.call(terra::focal, c(list(x = weights), smooth_opts))
  }

  # rid: row id (identifier of `x`)
  # gid: group id (identifier of `x` in `psu`)
  # grouped_rid: row id grouped by group id
  # sid: secondary gid (identifier of `x` in `ssu`)
  rid <- ids %||% seq_along(x)

  if (is.null(ssu)) {
    psu <- psu[sort(gid)]
    psu <- split(psu, seq_along(psu))
  } else {
    psu <- psu[sort(unique(gid))]
    psu <- split(psu, seq_along(psu))
    ssu <- split(ssu, gid)
  }

  grouped_rid <- split(ids %||% rid, gid)
  imp <- pmapply(
    psu = psu, ssu = ssu, gid = grouped_rid,
    fun = wt_strata_psu,
    more_args = list(
      weights = weights,
      lookup = lookup,
      adj_threshold = adj_threshold,
      void_threshold = void_threshold,
      reuse_weights = reuse_weights
    ),
    ...
  )

  do.call(c, imp)[match(rid, unlist(grouped_rid))]
}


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


wt_strata_ssu <- function(group,
                          size,
                          weights,
                          lookup,
                          adj_threshold = FALSE,
                          void_threshold = FALSE,
                          reuse_weights = TRUE,
                          ...) {
  threshold <- lookup[[group]]

  if (adj_threshold) {
    threshold <- threshold_adjust(
      weights,
      threshold = threshold,
      lookup = lookup,
      void_threshold = void_threshold
    )
  } else if (!ssu_populated(weights, threshold)) {
    abort_lookup_failure()
  }

  if (is_spatial_raster(weights)) {
    within_threshold <- between(
      weights,
      threshold[1],
      threshold[2],
      close_lower = attr(threshold, "close_left"),
      close_upper = attr(threshold, "close_right")
    )
    weights[!within_threshold] <- NA
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_raster(
      weights,
      size = size,
      do_weight = reuse_weights,
      ...
    )
  } else {
    weights <- weights[between(weights[[1]], threshold[1], threshold[2])]
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_vector(
      weights,
      size = size,
      do_weight = reuse_weights,
      ...
    )
  }

  if (length(samp) < size) {
    geoimp_abort(
      "Sampling did not produce enough points.",
      "This is an internal error. If it occurred, something is off."
    )
  }

  if (length(samp) > size) {
    samp <- samp[1]
  }

  samp
}


#' Adjusts the Threshold Based on Neighboring Values
#'
#' This function adjusts a given threshold based on the neighboring values from a
#' lookup table. If the threshold is invalid within the given spatial data (`weights`),
#' it attempts to find a valid threshold by successively modifying the neighboring threshold
#' values, either increasing or decreasing the bounds. The adjustment continues until a valid
#' threshold is found or until it is determined that no valid threshold exists.
#'
#' If no valid threshold is found and the `void_threshold` argument is set to `TRUE`, the
#' threshold will be set to `(-Inf, Inf)`. If `void_threshold` is `FALSE`, the function will
#' throw an error indicating that no valid threshold exists within the lookup table.
#' @param weights SpatRaster or sfc
#' @param threshold A range that exists within lookup
#' @param lookup A lookup table
#' @param void_threshold Whether to remove the threshold if no cells match
#' any existing thresholds in lookup
#' @noRd
threshold_adjust <- function(weights, threshold, lookup, void_threshold) {
  if (ssu_populated(weights, threshold)) {
    return(threshold)
  }

  index <- which(lookup %in% list(threshold))
  keys <- seq_along(lookup)
  nb <- drop_na(find_neighbors(index, lookup))

  repeat {
    for (new_idx in nb) {
      # check if new index is within range of lookup table indices
      # if yes, set as new threshold
      if (between(new_idx, 1, last(keys))) {
        threshold <- lookup[[new_idx]]
      } else if (void_threshold) {
        threshold <- c(-Inf, Inf)
      } else {
        abort_lookup_failure_adj()
      }

      # if new threshold is valid, return it
      if (ssu_populated(weights, threshold)) {
        return(threshold)
      }

      # otherwise, increase it or decrease it, depending on its
      # relation to the original threshold index
      # if the new threshold index is out of bounds, remove the respective
      # position in the neighbor set
      if (new_idx > index) {
        nb[nb == new_idx] <- new_idx + 1
      } else {
        nb[nb == new_idx] <- new_idx - 1
      }

      nb <- nb[nb %in% keys]
    }
  }
}


ssu_match <- function(weights, range) {
  weights[between(weights, range[1], range[2])]
}


ssu_populated <- function(weights, range) {
  as.logical(nrow(ssu_match(weights, range)))
}


check_weights_overflow <- function(weights, size, replace = FALSE, ...) {
  if (is_spatial_raster(weights)) {
    n <- length(drop_na(terra::values(weights)))
    unit <- "cells"
  } else {
    n <- NROW(weights)
    unit <- "geometries"
  }

  if (size > n && !replace) {
    geoimp_abort(
      sprintf("There are less %s than points to sample.", unit),
      "You could try one of the following:",
      " " = "- Set `replace = TRUE` and `method = \"random\"` to enable within-cell sampling",
      " " = "- Disaggregate the weights dataset to a lower resolution",
      " " = "- Set wider thresholds in the lookup table"
    )
  }
}


abort_lookup_failure_adj <- function(.call = sys.call(1)) {
  geoimp_abort(
    "No values in `weights` match any thresholds defined in `lookup`.",
    "Extend the lookup table to match all possible weights or set `void_threshold = TRUE`.",
    "Be advised to avoid the latter.",
    .call = .call
  )
}


abort_lookup_failure <- function(.call = sys.call(1)) {
  geoimp_abort(
    "No values in `weights` match the selected threshold defined in `lookup`.",
    "You can set `adj_threshold = TRUE` to dynamically adjust the threshold upwards or downwards.",
    .call = .call
  )
}
