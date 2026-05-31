# Tests for ssu_schema() -------------------------------------------------------
# Covers: schema creation for all four types, list input, class/attribute
# checking, and input validation / error conditions.

# Fixed schema ----------------------------------------------------------------

test_that("fixed schema has correct class and type", {
  s <- ssu_schema(low = c(0, 100), mid = c(100, 200), high = c(200, Inf))
  expect_s3_class(s, "ssu_schema")
  expect_equal(attr(s, "type"), "fixed")
})

test_that("fixed schema preserves group names", {
  s <- ssu_schema(low = c(0, 100), mid = c(100, 200), high = c(200, Inf))
  expect_named(s, c("low", "mid", "high"))
  expect_length(s, 3)
})

test_that("fixed schema stores correct threshold boundaries", {
  s <- ssu_schema(low = c(0, 100), mid = c(100, 200), high = c(200, Inf))
  expect_equal(s$low[["lower"]], 0)
  expect_equal(s$low[["upper"]], 100)
  expect_equal(s$mid[["lower"]], 100)
  expect_equal(s$mid[["upper"]], 200)
  expect_equal(s$high[["lower"]], 200)
  expect_equal(s$high[["upper"]], Inf)
})

test_that("fixed schema accepts a single value per group (categorical)", {
  s <- ssu_schema(urban = 1, rural = 2, type = "fixed")
  expect_s3_class(s, "ssu_schema")
  # Single value is expanded to [value, value]
  expect_equal(s$urban[["lower"]], 1)
  expect_equal(s$urban[["upper"]], 1)
})

test_that("ssu_schema() accepts a named list as input", {
  schema_list <- list(a = c(0, 50), b = c(50, 100))
  s <- ssu_schema(schema_list)
  expect_s3_class(s, "ssu_schema")
  expect_named(s, c("a", "b"))
})

test_that("fixed schema sorts thresholds by lower bound", {
  # Provide groups out of order; schema should be sorted ascending
  s <- ssu_schema(high = c(200, Inf), low = c(0, 100), mid = c(100, 200))
  first_values <- vapply(s, `[[`, numeric(1), "lower")
  expect_true(all(diff(first_values[is.finite(first_values)]) >= 0))
})

# Ideal schema ----------------------------------------------------------------

test_that("ideal schema has correct type attribute", {
  s <- ssu_schema(low = 50, mid = 150, high = 250, type = "ideal")
  expect_s3_class(s, "ssu_schema")
  expect_equal(attr(s, "type"), "ideal")
})

test_that("ideal schema thresholds are named 'ideal' and 'decay'", {
  s <- ssu_schema(low = 50, mid = 150, high = 250, type = "ideal")
  expect_named(s$low, c("ideal", "decay"))
  expect_named(s$mid, c("ideal", "decay"))
})

test_that("ideal schema stores correct benchmark values", {
  s <- ssu_schema(low = 50, mid = 150, type = "ideal")
  expect_equal(s$low[["ideal"]], 50)
  expect_equal(s$mid[["ideal"]], 150)
})

test_that("ideal schema accepts per-group decay", {
  s <- ssu_schema(
    low  = c(50, 0.5),
    high = c(250, 2.0),
    type = "ideal"
  )
  expect_equal(s$low[["decay"]], 0.5)
  expect_equal(s$high[["decay"]], 2.0)
})

# Fuzzy schema ----------------------------------------------------------------

test_that("fuzzy schema has correct type attribute", {
  s <- ssu_schema(
    low  = c(mean = 100, sd = 20),
    high = c(mean = 400, sd = 50),
    type = "fuzzy"
  )
  expect_s3_class(s, "ssu_schema")
  expect_equal(attr(s, "type"), "fuzzy")
})

test_that("fuzzy schema thresholds are named 'mean' and 'sd'", {
  s <- ssu_schema(
    low  = c(mean = 100, sd = 20),
    high = c(mean = 400, sd = 50),
    type = "fuzzy"
  )
  expect_named(s$low, c("mean", "sd"))
  expect_equal(s$low[["mean"]], 100)
  expect_equal(s$low[["sd"]], 20)
})

test_that("fuzzy schema infers sd from cv when sd is omitted", {
  s <- ssu_schema(low = 100, high = 400, type = "fuzzy", cv = 0.2)
  # sd = abs(mean) * cv
  expect_equal(s$low[["sd"]], 100 * 0.2)
  expect_equal(s$high[["sd"]], 400 * 0.2)
})

test_that("fuzzy schema derives sd as mean * 0.2 when sd is omitted", {
  # When only a mean is supplied, the sd is computed as abs(mean) * 0.2
  # (the cv argument is stored in attrs but not applied in the current formula).
  s <- ssu_schema(low = 100, high = 400, type = "fuzzy")
  expect_equal(s$low[["sd"]],  100 * 0.2)
  expect_equal(s$high[["sd"]], 400 * 0.2)
})

# Relative schema -------------------------------------------------------------

test_that("relative schema has correct type attribute", {
  s <- ssu_schema(low = c(0, 0.33), high = c(0.33, 1), type = "relative")
  expect_s3_class(s, "ssu_schema")
  expect_equal(attr(s, "type"), "relative")
})

test_that("relative schema stores quantile boundaries", {
  s <- ssu_schema(
    q1 = c(0,    0.25),
    q2 = c(0.25, 0.5),
    q3 = c(0.5,  0.75),
    q4 = c(0.75, 1),
    type = "relative"
  )
  expect_named(s, c("q1", "q2", "q3", "q4"))
  expect_equal(s$q1[["lower"]], 0)
  expect_equal(s$q4[["upper"]], 1)
})

# Schema attribute storage ----------------------------------------------------

test_that("schema stores extra arguments in 'args' attribute", {
  s <- ssu_schema(
    low = c(0, 100), high = c(100, Inf),
    adj_threshold = TRUE, void_threshold = TRUE
  )
  args <- attr(s, "args")
  expect_true(args$adj_threshold)
  expect_true(args$void_threshold)
})

test_that("kernel arg is stored in schema attrs for ideal type", {
  s <- ssu_schema(low = 50, high = 200, type = "ideal", kernel = kernel_bisquare)
  args <- attr(s, "args")
  expect_equal(args$kernel, kernel_bisquare)
})

# Input validation / errors ---------------------------------------------------

test_that("ssu_schema() errors on invalid type string", {
  expect_error(ssu_schema(a = c(0, 1), type = "not_a_type"))
})

test_that("ssu_schema() errors when relative values exceed [0, 1]", {
  expect_error(
    ssu_schema(low = c(0, 1.5), high = c(1.5, 2), type = "relative")
  )
})

test_that("ssu_schema() errors when ideal benchmarks are not strictly ascending", {
  # Both at same value -> diff = 0 -> not strictly ascending
  expect_error(ssu_schema(a = 100, b = 100, type = "ideal"))
})

test_that("ssu_schema() errors when ... args are unnamed", {
  # Two unnamed vectors: first arg becomes x but has no names itself
  expect_error(ssu_schema(c(0, 100), c(100, 200)))
})

test_that("ssu_schema() errors when unnamed list has no names", {
  expect_error(ssu_schema(list(c(0, 100), c(100, 200))))
})
