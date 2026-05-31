
<!-- README.md is generated from README.Rmd. Please edit that file -->

# geoimp <img src="man/figures/logo.png" align="right" height="139"/>

<!-- badges: start -->

[![R-CMD-check](https://github.com/jslth/geoimp/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jslth/geoimp/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/geoimp)](https://CRAN.R-project.org/package=geoimp)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/geoimp)](https://cran.r-project.org/package=geoimp)
[![Codecov test
coverage](https://codecov.io/gh/jslth/geoimp/branch/main/graph/badge.svg)](https://codecov.io/gh/jslth/geoimp?branch=main)
[![CodeFactor](https://www.codefactor.io/repository/github/jslth/geoimp/badge/main)](https://www.codefactor.io/repository/github/jslth/geoimp/overview/main)
<!-- badges: end -->

The goal of `{geoimp}` is to provide an R framework to geoimpute or
pseudocode spatial point data. The reason you might want to do this is
if your results from geocoding do not (fully) represent true locations.
Geocoding results can be incomplete, inaccurate or aggregated to the
closest areal polygon. Geoimputation is a method to make reasonable
estimates of the true locations of faulty geocoded data by considering
statistical assumptions or auxiliary data. The main functions include:

- `wt_strata`: Weighted two-stage stratified random spatial sampling
- `wt_sample`: Weighted spatial random sampling
- `wt_centroid`: Weighted centroids

## Installation

You can install the development version of geoimp like so:

``` r
# install.packages("pak")
pak::pkg_install("JsLth/geoimp")
```

## Resources

See the following vignettes for details on how to use the package:

- [Introduction](https://jslth.github.io/geoimp/articles/introduction.html)
- [Multiple
  geoimputation](https://jslth.github.io/geoimp/articles/geoimp-mi.html)
- [Composite
  geoimputation](https://jslth.github.io/geoimp/articles/multiple_weights.html)
- [Weighted
  sampling](https://jslth.github.io/geoimp/articles/wt_sample.html)
