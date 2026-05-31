# Using multiple weights

``` r

library(geoimp)
```

``` r

dummy <- dummy_data()

schema_pop <- proto_schema(dummy$pop, dummy$survey$place_type, type = "ideal")
schema_inc <- ssu_schema(
  "<=1000" = c(-Inf, 1000),
  "1001-2000" = c(1001, 2000),
  "2001-3000" = c(2001, 3000),
  "3001-4000" = c(3001, 4000),
  ">4000" = c(4001, Inf),
  adj_threshold = TRUE
)

wt_strata(
  dummy$survey,
  weights = list(
    place_type = dummy$pop,
    income = dummy$income
  ),
  psu = dummy$areas,
  ssu = dummy$survey[c("place_type", "income")],
  schema = list(
    place_type = schema_pop,
    income = schema_inc
  )
)
#> Warning: ! Composite weight layers do not overlap for at least one SSU combination.
#>   Falling back to the union of individual layers.
#> ℹ If this is not the desired behavior, you can try the following:
#>   - Set `composition = "sequential"` and use relative schemas
#>   - Broaden the schema thresholds
#> Simple feature collection with 50 features and 2 fields
#> Geometry type: POINT
#> Dimension:     XY
#> Bounding box:  xmin: -0.141033 ymin: -0.4485537 xmax: 4.409441 ymax: 4.420006
#> Projected CRS: WGS 84 / Pseudo-Mercator
#> First 10 features:
#>    place_type    income                      geometry
#> 1     Village 3001-4000    POINT (0.7785972 0.528061)
#> 2     Village 3001-4000    POINT (1.946702 0.9659872)
#> 3     Village 1001-2000     POINT (2.993637 2.213397)
#> 4        City    <=1000 POINT (2.657208 -0.002222611)
#> 5     Village 2001-3000     POINT (4.070045 3.096263)
#> 6     Village    <=1000     POINT (4.160284 1.596024)
#> 7        City    <=1000     POINT (3.507399 2.789767)
#> 8        Town 3001-4000     POINT (2.180163 1.998846)
#> 9     Village     >4000     POINT (3.490712 2.889183)
#> 10       City    <=1000     POINT (3.966393 2.232882)
```
