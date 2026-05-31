# SSU schema generator

Generate an SSU schema by deriving class intervals. Wrapper around
[`classIntervals`](https://r-spatial.github.io/classInt/reference/classIntervals.html).
SSU schemas are generally used as a reference to partition secondary
sampling units in
[`wt_strata`](https://jslth.github.io/geoimp/reference/wt_strata.md).

For converting a named list or dataframe with threshold intervals, use
[`ssu_schema`](https://jslth.github.io/geoimp/reference/ssu_schema.md).
`proto_schema` is particularly for prototyping or generating schemas
from data and should only be used for testing purposes.

## Usage

``` r
proto_schema(
  weights,
  ssu,
  type = "fixed",
  style = "quantile",
  closure = "left",
  ...,
  drop_zero = TRUE
)
```

## Arguments

- weights:

  An object of class `sf`, `sfc`, `SpatVector`, or `SpatRaster` that is
  later used for
  [`wt_strata`](https://jslth.github.io/geoimp/reference/wt_strata.md).

- ssu:

  Factor representing the secondary sampling unit (SSU) in
  [`wt_strata`](https://jslth.github.io/geoimp/reference/wt_strata.md).
  For reasonable results, the levels should be ordinal and ordered
  ascending.

- type:

  Type of schema. Must be one of `fixed`, `fuzzy`, `ideal`, or
  `relative`. See Details. Defaults to `fixed`. The following parameters
  must be provided with each group in `...`:

  - `fixed`: A lower and upper threshold, or a single value for
    categorical matching (equivalent to setting lower and upper to the
    same value)

  - `fuzzy`: A mean (optionally, a standard deviation)

  - `ideal` An ideal value (optionally, a decay value that overwrites
    `decay`)

  - `relative`: A lower and upper threshold specified as a proportion (0
    to 1)

- style:

  Method to generate thresholds. Passed to
  [`classIntervals`](https://r-spatial.github.io/classInt/reference/classIntervals.html).

- closure:

  If `type` is `"fixed"`, whether the threshold intervals are closed
  `"left"` or `"right"`. Defaults to `"left"`.

- ...:

  Further arguments passed to
  [`ssu_schema`](https://jslth.github.io/geoimp/reference/ssu_schema.md).

- drop_zero:

  Whether to remove all zeroes from `weights`. Can be useful to prevent
  biases in rasters that are predominantly zero.

## Value

A [schema](https://jslth.github.io/geoimp/reference/ssu_schema.md), i.e.
a named list containing thresholds or benchmarks for each name.

## Examples

``` r
dummy <- dummy_data()

# derive schema from data
proto_schema(dummy$pop, dummy$survey$place_type)
#> SSU schema using fixed thresholds
#> Points are only sampled within these thresholds.
#> 
#> Village = [50, 280)
#> Town    = [280, 500)
#> Suburb  = [500, 1700)
#> City    = [1700, 2500] 
proto_schema(dummy$pop, dummy$survey$place_type, style = "kmeans")
#> SSU schema using fixed thresholds
#> Points are only sampled within these thresholds.
#> 
#> Village = [50, 700)
#> Town    = [700, 1425)
#> Suburb  = [1425, 2025)
#> City    = [2025, 2500] 
```
