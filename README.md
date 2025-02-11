
<!-- README.md is generated from README.Rmd. Please edit that file -->

# geoimp <img src="man/figures/logo.png" align="right" height="139"/>

<!-- badges: start -->
<!-- badges: end -->

The goal of `{geoimp}` is to provide an R framework to geoimpute or
pseudocode spatial point data. The reason you might want to do this is
if your results from geocoding do not (fully) represent true locations.
Geocoding results can be incomplete, inaccurate or aggregated to the
closest areal polygon. Geoimputation is a method to make reasonable
estimates of the true locations of faulty geocoded data by considering
statistical assumptions or auxiliary data. On the other side, you might
want to blur point data, e.g., to protect locations and identities of
survey respondents. This approach is called geographic masking and also
included in `{geoimp}`. The main functions include:

- `imp_incomplete`: Imputes incomplete point data
- `imp_inaccurate`: Imputes inaccurate or centroid point data
- `imp_geomask`: Masks exact geographical locations

## Installation

You can install the development version of geoimp like so:

``` r
remotes::install_github("JsLth/geoimp")
```
