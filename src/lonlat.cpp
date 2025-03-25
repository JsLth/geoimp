#include <cpp11.hpp>
#include <cmath>
#include <vector>
using namespace cpp11;

[[cpp11::register]]
cpp11::list lonlat_to_cartesian(cpp11::doubles lon, cpp11::doubles lat) {
  int n = lon.size();
  cpp11::writable::doubles x(n), y(n), z(n);

  for (int i = 0; i < n; i++) {
    double phi = ((90 - lat[i]) * M_PI) / 180;
    double theta = (lon[i] * M_PI) / 180;

    x[i] = std::sin(phi) * std::cos(theta);
    y[i] = std::sin(phi) * std::sin(theta);
    z[i] = std::cos(phi);
  }

  return cpp11::writable::list({"x"_nm = x, "y"_nm = y, "z"_nm = z});
}

[[cpp11::register]]
cpp11::list cartesian_to_lonlat(cpp11::doubles x, cpp11::doubles y, cpp11::doubles z) {
  int n = x.size();
  cpp11::writable::doubles lat(n), lon(n);

  for (int i = 0; i < n; i++) {
    lat[i] = 90 - ((180 * std::acos(z[i])) / M_PI);
    if (x[i] > 0) {
      lon[i] = std::atan(y[i] / x[i]) * (180 / M_PI);
    } else if (x[i] == 0 && y[i] == 0) {
      lon[i] = 0;
    } else if (x[i] == 0) {
      lon[i] = (y[i] > 0 ? 90 : -90);
    } else {
      lon[i] = std::atan(y[i] / x[i]) * (180 / M_PI) + 180;
      if (y[i] < 0) {
        lon[i] -= 360;
      }
    }
  }

  return cpp11::writable::list({"lon"_nm = lon, "lat"_nm = lat});
}
