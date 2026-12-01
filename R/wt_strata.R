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
#' a schema (using the \code{schema} argument) must be provided as well
#' specifying the combinations of values in \code{ssu} and cell values in
#' \code{weights}. Within each PSU, a location can only be sampled in those
#' grid cells of \code{weights} whose cell values fall within the range of its
#' corresponding category in \code{ssu} as defined in \code{schema}. For
#' example, \code{ssu} could be a vector of place types (village, town, city)
#' and \code{schema} could be a list combining each place type to a
#' corresponding number of people. In this case, a record in \code{x}
#' identified as being located in a village can only be sampled in raster cells
#' with a low population density. If not provided, performs single-stage
#' stratified sampling.
#' @param schema An SSU schema object created by \code{\link{ssu_schema}}.
#' Only necessary if \code{ssu} is provided. A schema "translates" SSUs defined
#' in \code{ssu} to raster cells in \code{weights}. For example, if a SSU
#' "town" is defined, what population values does this unit refer to?
#' @param ids Optional vector used to identify sampling units in \code{x}.
#' Passed down to the \code{f} argument in \code{\link{split}}. If a single ID
#' identifies multiple geometries, they are merged using
#' \code{\link[sf]{st_combine}}. Useful if the boundaries of an administrative
#' unit are dispersed over multiple geometries. If not provided (the default),
#' each row identifies one sampling unit.
#' @param reuse_weights If \code{TRUE} and \code{ssu} is provided, uses the
#' weights dataset defined in the \code{weights} argument both for generating
#' SSUs and as a weights raster for \code{\link{wt_sample}}. This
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
#' Generally, if the assignment of sampling zones using \code{schema} is
#' already detailed and leaves little space within each zone, reusing weights
#' can be superfluous.
#'
#' Only relevant if the schema is threshold-based, i.e., the argument is
#' silently ignored if the schema is of type ideal.
#' @param composition If computing composite weights (see section "Composite
#' weights"), this argument controls the order of composition. If
#' \code{"reductive"} (the default), the provided weights are reduced to
#' a single surface by taking the product of all weights layers. If
#' \code{"sequential"}, the weights are applied in their index order, that is,
#' the second weight is only applied in the cells eligible after applying
#' the first weight, and so on. When combined with relative schemas
#' \code{"sequential"} is the safer option, as it prevents non-overlapping
#' weights. However, \code{"reductive"} is the default because it is usually
#' the expected behavior and does not impose an order on the weights.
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
#' @section Composite weights:
#' You can provide composite weights instead of single weights by providing
#' named lists to \code{weights}, \code{ssu}, and \code{schema}. Whereas
#' single weights determine where geoimputation is allowed to sample based
#' on a single raster, composite weights are defined through multiple
#' combinations of rasters and SSUs. In particular, the geoimputation
#' algorithm is only allowed to sample inside the intersection of the provided
#' rasters. For example, if a population and an income raster are provided,
#' then high-income and rural individuals can only be sampled within
#' neighborhoods that exhibit high population and high income.
#'
#' When providing composite weights, the names of the composite lists act
#' as identifiers for the weights. The arguments \code{weights}, \code{ssu} and
#' \code{schema} must have matching names. If the combination of raster
#' surfaces does not overlap, \code{wt_strata} silently unions the
#' surfaces and enables sampling in ALL weights rasters. See \code{warn_union}.
#'
#' @section Progress:
#' For larger datasets, this function features progress bars. Following the
#' \href{https://progressr.futureverse.org/}{\code{progressr}} framework,
#' you can wrap the function call in \code{with_progress()}, e.g.:
#'
#' \preformatted{
#'   with_progress(wt_strata(...))
#' }
#'
#' The function \code{with_progress()} is re-exported by \code{geoimp}, so
#' there is no need to attach the \code{progressr} package.
#'
#' @export
#'
#' @examples
#' dummy <- dummy_data()
#' set.seed(123)
#'
#' # Single-stage geoimputation
#' # Population-weighted sampling within PSUs
#' ssg <- wt_strata(dummy$survey, dummy$pop, psu = dummy$areas)
#'
#' plot(
#'   ssg["place_type"],
#'   pch = 16,
#'   main = "Single-state geoimputation",
#'   extent = sf::st_geometry(dummy$areas), # Forces the plot to fit the polygon size
#'   reset = FALSE
#' )
#' plot(dummy$areas, add = TRUE)
#'
#' # Two-stage geoimputation
#' # Population- and survey-weighted sampling within PSUs
#' schema <- proto_schema(dummy$pop, dummy$survey$place_type)
#' tsg <- wt_strata(
#'   dummy$survey,
#'   dummy$pop,
#'   psu = dummy$areas,
#'   ssu = dummy$survey$place_type,
#'   schema = schema
#' )
#'
#' plot(
#'   tsg["place_type"],
#'   pch = 16,
#'   main = "Two-state geoimputation",
#'   extent = sf::st_geometry(dummy$areas), # Forces the plot to fit the polygon size
#'   reset = FALSE
#' )
#' plot(dummy$areas, add = TRUE)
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
                          schema = NULL,
                          ids = NULL,
                          reuse_weights = TRUE,
                          composition = "reductive",
                          smooth = FALSE,
                          smooth_opts = list(fun = "mean")) {
  check_flag(smooth)
  clean_condition_context()
  is_composite <- is.list(ssu) && length(ssu) > 1

  if (!is.null(psu)) {
    check_class(psu, vector_obj())
    check_geometry_type(psu, polygons())
    check_geometry_type(x, points())
    check_crs(x, psu)
  }

  if (!is.null(ssu) && is.null(schema)) {
    geoimp_abort(
      "If two-stage sampling is enabled (`ssu != NULL`), an SSU schema must be provided.",
      "Schemas are used to map values in `ssu` to the weights raster.",
      "Create one by running `ssu_schema()`."
    )
  }

  # Validate weights x SSU combinations
  if (!is.null(ssu) && is_composite) {
    ssu <- sf::st_drop_geometry(ssu)
    check_composition(weights, ssu, schema, n = nrow(x))
  } else if (!is.null(ssu)) {
    # Single-weight mode
    check_length(ssu, length(x), null = TRUE)
    check_named(schema, null = TRUE)
    check_class(schema, "ssu_schema")
    if (!all(ssu %in% names(schema))) {
      geoimp_abort(
        "Not all values of `ssu` are present in the schema.",
        "`wt_strata` does not know how to handle the undefined values in `ssu`.",
        "Make sure to include all values in `ssu` in your SSU schema."
      )
    }
  }

  # Validate weights without SSUs
  if (is_composite) {
    weights <- harmonize_weights(weights)
    weights <- lapply(weights, discard_excess_layers)
  } else {
    check_class(weights, c(vector_obj(), raster_obj()))
    if (is_spatial_vector(weights)) {
      check_geometry_type(weights, polygons())
    }
    weights <- discard_excess_layers(weights)
  }

  # Populate PSUs from `x`
  if (is_polygons(x)) {
    psu <- do.call(sf::st_sfc, c(list(unique(x)), list(crs = sf::st_crs(x))))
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
        "i" = "You can try the following:",
        " " = "- Select the nearest PSUs using `sf::st_nearest_feature`",
        " " = "- Compute representative centroids using `sf::st_centroid(of_largest_polygon = TRUE)`"
      )
    }
  }

  # Compute focal statistics
  if (isTRUE(smooth)) {
    weights <- if (is_composite) {
      lapply(weights, apply_focal)
    } else {
      apply_focal(weights)
    }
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
      schema = schema,
      reuse_weights = reuse_weights,
      composition = composition,
      ...
    ),
    progress = TRUE
  )

  do.call(c, imp)[match(rid, unlist(grouped_rid))]
}


check_composition <- function(weights, ssu, schema, n) {
  is_composite <- is.list(weights) && length(weights) > 1

  if (is_composite) {
    if (!is.list(ssu)) {
      geoimp_abort(
        "Composite weights were provided but `ssu` is not a list or dataframe.",
        "i" = "For composite geoimputation, expects a named list or dataframe."
      )
    }

    if (inherits(schema, "ssu_schema")) {
      geoimp_abort(
        "Composite weights were provided but `schema` is not a list.",
        "i" = "For composite geoimputation, expects a named list of schemas."
      )
    }

    comp_vars <- names(ssu)
    check_named(weights, nms = comp_vars)
    check_named(schema, nms = comp_vars)

    weights_vars <- names(weights)
    excess_weights <- weights_vars[!weights_vars %in% comp_vars]
    if (length(excess_weights)) {
      geoimp_warn(paste(
        "The following weights are not included in `ssu`",
        "and will be dropped: {excess_weights}"
      ))
    }

    schema_vars <- names(schema)
    exess_weights <- schema_vars[!schema_vars %in% comp_vars]
    if (length(excess_weights)) {
      geoimp_warn(paste(
        "The following schemas are not included in `ssu`",
        "and will be dropped: {excess_weights}"
      ))
    }

    for (nm in comp_vars) {
      ssu_col <- ssu[[nm]]
      if (!all(ssu_col %in% names(schema[[nm]]))) {
        geoimp_abort(
          sprintf(
            "Not all values of `ssu[[\"%s\"]]` are present in `schema[[\"%s\"]]`.",
            nm, nm
          )
        )
      }
    }

    ssu_lens <- vapply(ssu, length, numeric(1))
    wrong_len <- ssu_lens[ssu_lens != n]
    if (length(wrong_len)) {
      geoimp_abort(
        "All vectors in `ssu` must have the same length as `x` has rows.",
        "The following SSUs have non-matching lengths: {names(wrong_len)}"
      )
    }
  } else {
    if (is.list(ssu) || is.data.frame(ssu)) {
      geoimp_abort(
        "`weights` is a list but no composite SSUs are provided.",
        "i" = "For simple geoimputation, `weights` is expected to be a single weight."
      )
    }

    if (!inherits(schema, "ssu_schema")) {
      geoimp_abort(
        "`schema` is a list but no composite SSUs are provided.",
        "i" = "For simple geoimputation, `schema` is expected to be a single schema."
      )
    }
  }
}


harmonize_weights <- function(weights) {
  is_vector <- vapply(weights, inherits, logical(1), feature_obj())
  is_raster <- vapply(weights, inherits, logical(1), raster_obj())
  both <- any(is_vector) && any(is_raster)
  if (both) {
    geoimp_abort(
      "`weights` is a list of raster and vector objects.",
      "Composite weights must be of the same spatial type.",
      "Maybe try to polygonize or rasterize weights?"
    )
  }

  none <- !any(is_vector) && !any(is_raster)
  if (none) {
    pos <- which(!is_vector & !is_raster)
    cls <- c(feature_obj(), raster_obj())
    cls_fmt <- commas(cli::col_blue(paste0("<", cls, ">")), "or")
    geoimp_abort(
      "`weights` must consist of classes {cls_fmt}.",
      "The following positions in `weights` are invalid: {pos}."
    )
  }

  if (all(is_vector)) {
    weights <- lapply(weights, sf::st_as_sf)
    lapply(weights, check_geometry_type, polygons())
    weights
  } else {
    lapply(weights, as_spatraster)
  }
}
