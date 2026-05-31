# Tests for wt_strata() --------------------------------------------------------
# Covers: single-stage (no SSU) and two-stage (SSU + schema) geoimputation,
# sfc / sf / SpatVector dispatch, output geometry type, row count, and key
# input-validation errors.
#
# Shared fixture ---------------------------------------------------------------

# Schema that covers the full value range of dummy_data()$pop (50-2500).
# adj_threshold = TRUE so that any PSU whose cells don't match a given
# threshold can still produce a sample without erroring.
make_place_schema <- function() {
  ssu_schema(
    Village = c(0, 700),
    Town    = c(700, 1400),
    Suburb  = c(1400, 2100),
    City    = c(2100, Inf),
    adj_threshold = TRUE
  )
}

# Single-stage geoimputation (no SSU) -----------------------------------------

test_that("wt_strata() on sf points + psu returns sf with correct nrow", {
  set.seed(6173)
  dd <- dummy_data()
  result <- wt_strata(dd$survey, dd$pop, psu = dd$areas)
  expect_s3_class(result, "sf")
  expect_equal(nrow(result), nrow(dd$survey))
})

test_that("wt_strata() single-stage returns only POINT geometries", {
  set.seed(8824)
  dd <- dummy_data()
  result <- wt_strata(dd$survey, dd$pop, psu = dd$areas)
  expect_true(all(sf::st_is(result, "POINT")))
})

test_that("wt_strata() preserves survey columns in output", {
  set.seed(4451)
  dd <- dummy_data()
  result <- wt_strata(dd$survey, dd$pop, psu = dd$areas)
  expect_true("place_type" %in% names(result))
  expect_true("income"     %in% names(result))
})

test_that("wt_strata() on polygon sfc (acts as PSU) returns sfc of same length", {
  set.seed(2299)
  dd <- dummy_data()
  result <- wt_strata(dd$areas, dd$pop)
  expect_s3_class(result, "sfc")
  expect_length(result, length(dd$areas))
})

test_that("wt_strata() on sf polygon input returns sf of same nrow", {
  set.seed(3314)
  dd <- dummy_data()
  areas_sf <- sf::st_sf(id = seq_along(dd$areas), geometry = dd$areas)
  result <- wt_strata(areas_sf, dd$pop)
  expect_s3_class(result, "sf")
  expect_equal(nrow(result), nrow(areas_sf))
})

test_that("wt_strata() single PSU polygon returns one point", {
  set.seed(7701)
  dd   <- dummy_data(n_poly = 1)
  result <- wt_strata(dd$areas, dd$pop)
  expect_length(result, 1L)
})

# Two-stage geoimputation (with SSU + schema) ----------------------------------

test_that("wt_strata() two-stage returns sf with correct nrow", {
  set.seed(5590)
  dd     <- dummy_data()
  schema <- make_place_schema()
  result <- wt_strata(
    dd$survey, dd$pop,
    psu    = dd$areas,
    ssu    = dd$survey$place_type,
    schema = schema
  )
  expect_s3_class(result, "sf")
  expect_equal(nrow(result), nrow(dd$survey))
})

test_that("wt_strata() two-stage returns only POINT geometries", {
  set.seed(6683)
  dd     <- dummy_data()
  schema <- make_place_schema()
  result <- wt_strata(
    dd$survey, dd$pop,
    psu    = dd$areas,
    ssu    = dd$survey$place_type,
    schema = schema
  )
  expect_true(all(sf::st_is(result, "POINT")))
})

test_that("wt_strata() two-stage preserves survey columns", {
  set.seed(1127)
  dd     <- dummy_data()
  schema <- make_place_schema()
  result <- wt_strata(
    dd$survey, dd$pop,
    psu    = dd$areas,
    ssu    = dd$survey$place_type,
    schema = schema
  )
  expect_equal(names(sf::st_drop_geometry(result)),
               names(sf::st_drop_geometry(dd$survey)))
})

test_that("wt_strata() two-stage with reuse_weights=FALSE still returns correct nrow", {
  set.seed(9934)
  dd     <- dummy_data()
  schema <- make_place_schema()
  result <- wt_strata(
    dd$survey, dd$pop,
    psu           = dd$areas,
    ssu           = dd$survey$place_type,
    schema        = schema,
    reuse_weights = FALSE
  )
  expect_equal(nrow(result), nrow(dd$survey))
})

test_that("wt_strata() two-stage with ideal schema succeeds", {
  set.seed(4421)
  dd <- dummy_data()
  schema_ideal <- ssu_schema(
    Village = 350,
    Town    = 1050,
    Suburb  = 1750,
    City    = 2300,
    type    = "ideal"
  )
  result <- wt_strata(
    dd$survey, dd$pop,
    psu    = dd$areas,
    ssu    = dd$survey$place_type,
    schema = schema_ideal
  )
  expect_equal(nrow(result), nrow(dd$survey))
})

# SpatVector dispatch ----------------------------------------------------------

test_that("wt_strata() on SpatVector returns SpatVector", {
  set.seed(3356)
  dd <- dummy_data()
  survey_sv <- terra::vect(dd$survey)
  result <- wt_strata(survey_sv, dd$pop, psu = dd$areas)
  expect_true(inherits(result, "SpatVector"))
  expect_equal(nrow(result), nrow(dd$survey))
})

# Error conditions (these trigger before the sf::st_is bug, so no skip needed)

test_that("wt_strata() errors when points are provided without psu", {
  dd <- dummy_data()
  expect_error(wt_strata(dd$survey, dd$pop))
})

test_that("wt_strata() errors when ssu is provided without schema", {
  dd <- dummy_data()
  expect_error(
    wt_strata(dd$survey, dd$pop,
              psu = dd$areas, ssu = dd$survey$place_type)
  )
})

test_that("wt_strata() errors when ssu contains groups absent from schema", {
  dd <- dummy_data()
  partial_schema <- ssu_schema(Village = c(0, 700))
  expect_error(
    wt_strata(dd$survey, dd$pop,
              psu = dd$areas, ssu = dd$survey$place_type,
              schema = partial_schema)
  )
})
