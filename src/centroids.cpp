#include <cpp11.hpp>
#include <cmath>
#include <vector>
using namespace cpp11;

[[cpp11::register]]
cpp11::list planar_centroid_cpp(cpp11::doubles x, cpp11::doubles y, cpp11::doubles wts = cpp11::doubles(), double power = 1) {
  int n = x.size();
  double x_mean = 0, y_mean = 0, total_wts = 0;

  if (wts.size() == 0) {
    // If no weights are provided, compute the unweighted centroid
    for (int i = 0; i < n; i++) {
      x_mean += x[i];
      y_mean += y[i];
    }
    x_mean /= n;
    y_mean /= n;
  } else {
    // If weights are provided, compute the weighted centroid
    for (int i = 0; i < n; i++) {
      double weight = std::pow(wts[i], power); // Apply the power scaling
      x_mean += x[i] * weight;
      y_mean += y[i] * weight;
      total_wts += weight;
    }
    if (total_wts > 0) {
      x_mean /= total_wts;
      y_mean /= total_wts;
    } else {
      x_mean = NA_REAL;
      y_mean = NA_REAL;
    }
  }

  cpp11::writable::list result = cpp11::writable::list({"x"_nm = x_mean, "y"_nm = y_mean});
  return result;
}

[[cpp11::register]]
cpp11::list cartesian_centroid_cpp(cpp11::doubles x, cpp11::doubles y, cpp11::doubles z, cpp11::doubles wts = cpp11::doubles(), double power = 1) {
  int n = x.size();
  double x_mean = 0, y_mean = 0, z_mean = 0, total_wts = 0;

  if (wts.size() == 0) {
    // If no weights are provided, compute the unweighted centroid
    for (int i = 0; i < n; i++) {
      x_mean += x[i];
      y_mean += y[i];
      z_mean += z[i];
    }
    x_mean /= n;
    y_mean /= n;
    z_mean /= n;
  } else {
    // If weights are provided, compute the weighted centroid
    for (int i = 0; i < n; i++) {
      double weight = std::pow(wts[i], power); // Apply the power scaling
      x_mean += x[i] * weight;
      y_mean += y[i] * weight;
      z_mean += z[i] * weight;
      total_wts += weight;
    }
    if (total_wts > 0) {
      x_mean /= total_wts;
      y_mean /= total_wts;
      z_mean /= total_wts;
    } else {
      x_mean = NA_REAL;
      y_mean = NA_REAL;
      z_mean = NA_REAL;
    }
  }

  // Normalize the centroid
  double l = std::sqrt(x_mean * x_mean + y_mean * y_mean + z_mean * z_mean);
  if (l != 0) {
    x_mean /= l;
    y_mean /= l;
    z_mean /= l;
  }

  cpp11::writable::list result = cpp11::writable::list({"x"_nm = x_mean, "y"_nm = y_mean, "z"_nm = z_mean});
  return result;
}
