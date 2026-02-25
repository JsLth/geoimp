#' Kernel functions
#' @description
#' Kernel functions to use with SSU schemas of type \code{ideal}
#' (see \code{\link{ssu_schema}}).
#'
#' @param decay A numeric scalar specifying the rate of decay. Higher values
#' lead to a lower probability of being sampled far away from the ideal
#' benchmark.
#'
#' @returns A function that takes one argument \code{distance}.
#'
#' @rdname kernels
#'
#' @details
#' Given a distance to the ideal \eqn{d} and a decay rate \eqn{\lambda}, the
#' following kernels can be computed:
#'
#' \describe{
#'  \item{\strong{Gaussian}}{\eqn{K(d, \lambda) = exp \left( -\frac{\lambda ^2 d^2}{2} \right)}}
#'
#'  \item{\strong{Epanechnikov}}{\eqn{K(d, \lambda) = \begin{cases}
#'    0.75 \left( 1 - \left( d\lambda \right)^2 \right) & \text{if } |d\lambda| \le 1 \\
#'    0 & \text{if } |d\lambda| > 1
#'    \end{cases}}}
#'
#'  \item{\strong{Bisquare}}{\eqn{K(d, \lambda) = \begin{cases}
#'    \left( 1 - d\lambda ^2 \right) ^2 & \text{if } |d\lambda| \le 1 \\
#'    0 & \text{if } |d\lambda| > 1
#'    \end{cases}}}
#'
#'  \item{\strong{Tricube}}{\eqn{K(d, \lambda) = \begin{cases}
#'    \left( 1 - d\lambda ^2 \right) ^3 & \text{if } |d\lambda| \le 1 \\
#'    0 & \text{if } |d\lambda| > 1
#'    \end{cases}}}
#'
#'  \item{\strong{Triangular}}{\eqn{K(d, \lambda) = \begin{cases}
#'    1 - |d\lambda| & \text{if } |d\lambda| \le 1 \\
#'    0 & \text{if } |d\lambda| > 1
#'    \end{cases}}}
#'
#'  \item{\strong{Boxcar}}{\eqn{K(d, \lambda) = \begin{cases}
#'    1 & \text{if } |d\lambda| \le 1 \\
#'    0 & \text{if } |d\lambda| > 1
#'    \end{cases}}}
#' }
#'
#' @examples
#' k <- kernel_gauss()
#'
#' k(log(1000) - log(100))
#' k(log(1000) - log(500))
#' k(log(1000) - log(900))
kernel_gauss <- function(decay = 2) {
  function(distance) {
    exp(-0.5 * (distance * decay) ^ 2)
  }
}


#' @rdname kernels
#' @export
kernel_epanechnikov <- function(decay = 2) {
  function(distance) {
    u <- distance * decay
    ifelse(abs(u) <= 1, 0.75 * (1 - u ^ 2), 0)
  }
}


#' @rdname kernels
#' @export
kernel_triangular <- function(decay = 2) {
  function(distance) {
    u <- distance * decay
    ifelse(abs(u) <= 1, 1 - abs(u), 0)
  }
}


#' @rdname kernels
#' @export
kernel_boxcar <- function(decay = 2) {
  function(distance) {
    u <- distance * decay
    ifelse(abs(u) <= 1, 1, 0)
  }
}


#' @rdname kernels
#' @export
kernel_bisquare <- function(decay = 2) {
  function(distance) {
    u <- distance * decay
    ifelse(abs(u) <= 1, (1 - u^2)^2, 0)
  }
}


#' @rdname kernels
#' @export
kernel_tricube <- function(decay = 2) {
  function(distance) {
    u <- distance * decay
    ifelse(abs(u) <= 1, (1 - u^2)^3, 0)
  }
}


normalize_decay <- function(decay, schema) {
  1 / (mean(diff(unlist(schema))) * 0.5 / decay)
}
