#' Secondary sampling
#' @description
#' Internal functions for secondary sampling. Should not be directly; designed
#' for use in \code{\link{wt_strata}}.
#'
#' @param weights A weights raster according to \code{\link{wt_strata}} cropped
#' to the geometry of a primary sampling unit.
#' @param ssu Character vector or factor representing the secondary sampling
#' unit (SSU) according to \code{\link{wt_strata}} of a single primary sampling
#' unit.
#' @param schema An SSU schema created by \code{\link{ssu_schema}}. See
#' \code{\link{wt_strata}}.
#' @inheritParams wt_strata
#'
#' @returns The new sampled points for \code{group}.
#'
#' @export
#'
#' @examples
#' # the use of secondary sampling functions is declared by defining schemas
#' ssu_schema(class1 = c(0, 10), class2 = c(10, 20), type = "fixed")
ssu_fixed <- function(weights, ssu, schema, reuse_weights = TRUE, ...) {
  n <- table(ssu)
  n <- n[n > 0]

  .map(
    ssu_fixed_single,
    dots = list(
      group = names(n),
      size = n
    ),
    MoreArgs = list(
      weights = weights,
      schema = schema,
      reuse_weights = reuse_weights,
      ...
    )
  )
}


apply_fixed_surface <- function(weights, group, schema, reuse_weights = TRUE) {
  threshold <- schema[[group]]
  extra_args <- attr(schema, "args")

  if (extra_args$adj_threshold) {
    threshold <- threshold_adjust(
      weights,
      threshold = threshold,
      schema = schema,
      void_threshold = extra_args$void_threshold
    )
  } else if (!ssu_populated(weights, threshold)) {
    abort_schema_failure()
  }

  if (is_spatial_raster(weights)) {
    within_threshold <- if (is.character(threshold)) {
      weights == threshold
    } else {
      between(
        weights,
        threshold[1],
        threshold[2],
        close_lower = attr(threshold, "close_left"),
        close_upper = attr(threshold, "close_right")
      )
    }
    if (!reuse_weights) weights[] <- 1
    weights[!within_threshold] <- NA
  } else {
    weights <- if (is.character(threshold)) {
      weights[weights[[1]] == threshold, ]
    } else {
      weights[between(weights[[1]], threshold[1], threshold[2])]
    }
    if (!reuse_weights) weights[[1]] <- 1
  }

  weights
}


ssu_fixed_single <- function(group,
                             size,
                             weights,
                             schema,
                             reuse_weights = TRUE,
                             ...) {
  weights <- apply_fixed_surface(weights, group, schema, reuse_weights)

  if (is_spatial_raster(weights)) {
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_raster(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  } else {
    check_weights_overflow(weights, size, ...)
    samp <- wt_sample_vector(
      weights,
      size = size,
      do_weight = TRUE,
      ...
    )
  }

  crop_sample(samp, size)
}


#' Adjusts the threshold based on Neighboring Values
#'
#' This function adjusts a given threshold based on the neighboring values from a
#' schema. If the threshold is invalid within the given spatial data (`weights`),
#' it attempts to find a valid threshold by successively modifying the neighboring threshold
#' values, either increasing or decreasing the bounds. The adjustment continues until a valid
#' threshold is found or until it is determined that no valid threshold exists.
#'
#' If no valid threshold is found and the `void_threshold` argument is set to `TRUE`, the
#' threshold will be set to `(-Inf, Inf)`. If `void_threshold` is `FALSE`, the function will
#' throw an error indicating that no valid threshold exists within the schema.
#' @param weights SpatRaster or sfc
#' @param threshold A range that exists within schema
#' @param schema An SSU schema
#' @param void_threshold Whether to remove the threshold if no cells match
#' any existing thresholds in schema
#' @noRd
threshold_adjust <- function(weights, threshold, schema, void_threshold) {
  if (ssu_populated(weights, threshold)) {
    return(threshold)
  }

  index <- which(schema %in% list(threshold))
  keys <- seq_along(schema)
  nb <- drop_na(find_neighbors(index, schema))

  repeat {
    for (new_idx in nb) {
      # check if new index is within range of schema groups
      # if yes, set as new threshold
      if (between(new_idx, 1, last(keys))) {
        threshold <- schema[[new_idx]]
      } else if (void_threshold) {
        threshold <- c(-Inf, Inf)
      } else {
        abort_schema_failure_adj()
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
  if (is.character(range)) {
    weights[weights == range]
  } else {
    weights[between(weights, range[1], range[2])]
  }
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
      " " = "- Set wider thresholds in the schema"
    )
  }
}


crop_sample <- function(samp, size) {
  if (length(samp) < size) {
    geoimp_abort( # nocov start
      "Sampling did not produce enough points.",
      "This is an internal error. If it occurred, something is off."
    ) # nocov end
  }

  if (length(samp) > size) {
    samp <- samp[1]
  }

  samp
}


abort_schema_failure_adj <- function(.call = sys.call(1)) {
  geoimp_abort(
    "No values in `weights` match any thresholds defined in `schema`.",
    "Extend the schema to match all possible weights or set `void_threshold = TRUE`.",
    "Be advised to avoid the latter.",
    .call = .call
  )
}


abort_schema_failure <- function(.call = sys.call(1)) {
  geoimp_abort(
    "No values in `weights` match the selected threshold defined in `schema`.",
    "You can set `adj_threshold = TRUE` to dynamically adjust the threshold upwards or downwards.",
    .call = .call
  )
}
