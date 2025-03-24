#include <cpp11.hpp>
#include <cpp11/list.hpp>
#include <cpp11/doubles.hpp>
#include <cpp11/integers.hpp>
#include <cpp11/strings.hpp>
#include <cpp11/data_frame.hpp>
#include <R_ext/Random.h>
#include <vector>
#include <unordered_map>

using namespace cpp11;

// Function to check if a point is inside a polygon
bool is_point_in_polygon(double x, double y, const std::vector<std::pair<double, double>>& polygon) {
  int n = polygon.size();
  bool inside = false;
  for (int i = 0, j = n - 1; i < n; j = i++) {
    double xi = polygon[i].first, yi = polygon[i].second;
    double xj = polygon[j].first, yj = polygon[j].second;
    bool intersect = ((yi > y) != (yj > y)) &&
      (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
    if (intersect) {
      inside = !inside;
    }
  }
  return inside;
}

// Function to sample points within a multipolygon using rejection sampling
cpp11::writable::doubles_matrix<> sample_points(const std::vector<std::vector<std::pair<double, double>>>& multipolygon, int size) {
  // Placeholder for sampled points
  cpp11::writable::doubles_matrix<> pts(size, 2);

  // Calculate bounding box of the multipolygon
  double min_x = multipolygon[0][0].first, max_x = multipolygon[0][0].first;
  double min_y = multipolygon[0][0].second, max_y = multipolygon[0][0].second;
  for (const auto& polygon : multipolygon) {
    for (const auto& point : polygon) {
      if (point.first < min_x) min_x = point.first;
      if (point.first > max_x) max_x = point.first;
      if (point.second < min_y) min_y = point.second;
      if (point.second > max_y) max_y = point.second;
    }
  }

  // Synchronize R's RNG state
  GetRNGstate();

  // Generate sample points
  int count = 0;
  while (count < size) {
    double x = unif_rand() * (max_x - min_x) + min_x;
    double y = unif_rand() * (max_y - min_y) + min_y;

    // Check if the point is inside any polygon in the multipolygon
    bool inside = false;
    for (const auto& polygon : multipolygon) {
      if (is_point_in_polygon(x, y, polygon)) {
        inside = true;
        break;
      }
    }

    if (inside) {
      pts(count, 0) = x;
      pts(count, 1) = y;
      count++;
    }
  }

  // Restore R's RNG state
  PutRNGstate();

  return pts;
}


[[cpp11::register]]
cpp11::list sample_polygons_cpp(cpp11::list polygons, cpp11::integers sizes) {
  int n = polygons.size();
  cpp11::writable::list result;

  for (int i = 0; i < n; ++i) {
    cpp11::data_frame polygon_df = polygons[i];
    int size = sizes[i];

    // Extract columns from the data frame
    cpp11::integers L1 = polygon_df["L1"];
    cpp11::integers L2 = polygon_df["L2"];
    cpp11::doubles X = polygon_df["X"];
    cpp11::doubles Y = polygon_df["Y"];

    // Group coordinates by polygon and ring
    std::unordered_map<int, std::unordered_map<int, std::vector<std::pair<double, double>>>> multipolygon_map;
    for (int j = 0; j < polygon_df.nrow(); ++j) {
      int l1 = L1[j];
      int l2 = L2[j];
      double x = X[j];
      double y = Y[j];
      multipolygon_map[l1][l2].emplace_back(x, y);
    }

    // Flatten the map into a vector of polygons
    std::vector<std::vector<std::pair<double, double>>> multipolygon;
    for (const auto& poly_pair : multipolygon_map) {
      for (const auto& ring_pair : poly_pair.second) {
        multipolygon.push_back(ring_pair.second);
      }
    }

    result.push_back(sample_points(multipolygon, size));
  }
  return result;
}
