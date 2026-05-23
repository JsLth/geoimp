# Imputation methods
# - Centroid (default)
# - Random
# - Centroid in matching block
# - Random in matching block
# - Population-weighted centroid
# - Population-weighted grid sampling
# - Population-weighted grid sampling with auxiliary information



#' Geoimpute incomplete spatial information
#'
#' @description
#' Perform geoimputation for incomplete spatial datasets.
#'
imp_incomplete <- function() {

}

# Incomplete approaches:
# - Random sampling
# - Geographic centroid
# - Population weighted centroid
# - Random areal proportion
# - Maximum areal proportion
#
# Walter, S. R., & Rose, N. (2013). Random property allocation: A novel
# geographic imputation procedure based on a complete geocoded address file.
# Spatial and Spatio-temporal Epidemiology, 6, 7–16.
# doi: 10.1016/j.sste.2013.04.005


imp_inaccurate <- function() {

}

# Helderop, E., Nelson, J. R., & Grubesic, T. H. (2023). ‘Unmasking’ masked
# address data: A medoid geocoding solution. MethodsX, 10, 102090.
# doi: 10.1016/j.mex.2023.102090


imp_aggregated <- function() {

}


imp_geomask <- function() {

}


# Masking approaches:
# - MaskMyXYZ: https://github.com/TheTinHat/MaskMyXYZ/blob/master/assets/js/xyz.js#L143
# - Adaptive Voronoi Masking: https://drops.dagstuhl.de/opus/volltexte/2021/14760/pdf/LIPIcs-GIScience-2021-II-1.pdf
