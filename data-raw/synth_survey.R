pkgload::load_all()
library(giscoR)
library(terra)
library(sf)
library(dplyr)
library(httr2)
library(gstat)
library(zoo)

set.seed(123)

# Download population and admin data
bel_pop <- wp_data(id = 30238) |> terra::project("EPSG:3035")
bel_lau <- gisco_get_lau(country = "BE", year = 2021, epsg = 3035)

# Define the levels of the fake survey items
place_types <- c(
  "Village (< 5,000)",
  "Town (5,000-50,000)",
  "City (50,000-100,000)",
  "Large city (> 100,000)"
)
internet_use <- c(
  "Never",
  "Less than 1 day a week",
  "1-2 days a week",
  "3-5 days a week",
  "6-7 days a week"
)

# Sample population-weighted locations of fake respondents
respondents <- wt_sample(crop(bel_pop, vect(bel_lau)), size = 2000, power = 0.5)

# Simulate geocodes
places <- st_join(
  sf::st_sf(geometry = respondents),
  bel_lau,
  join = st_nearest_feature
)$LAU_NAME |>
  case_match(
    "Opzullik" ~ "Silly",
    "Jurbeke" ~ "Jurbise",
    "Perwijs (Nijvel)" ~ "Perwez",
    "Celles (Doornik)" ~ "Celles",
    "Genepiën" ~ "Genappe",
    .default = places
  ) |>
  iconv(to = "ASCII//TRANSLIT")

# Simulate place type perceptions
pop <- terra::extract(bel_pop, vect(respondents))[[2]]
subj_places <- case_when(
  pop < 100 ~ place_types[1],
  pop >= 100 & pop < 500 ~ place_types[2],
  pop >= 500 & pop < 1000 ~ place_types[3],
  pop >= 1000 ~ place_types[4]
)
i <- sample(seq_along(subj_places), 2000, replace = TRUE, prob = pop ^ 0.8)
subj_places <- ordered(subj_places[i], levels = place_types)


# Simulate internet access variable
read_sf_zip <- function(url) {
  tempf <- tempfile(fileext = ".zip")
  download(url, tempf)
  files <- unzip(tempf, list = TRUE)$Name
  shp <- files[is_file_ext(files, "shp")]
  if (!length(shp)) {
    stop("zip archive does not contain a shapefile.")
  }
  exdir <- file.path(tempdir(), "sf_zip_dir")
  on.exit(unlink(exdir))
  unzip(tempf, files = files, exdir = exdir)
  sf::read_sf(file.path(exdir, shp))
}
bel_zip <- read_sf_zip("https://bgu.bpost.be/assets/9738c7c0-5255-11ea-8895-34e12d0f0423_x-shapefile_4326.zip") |>
  st_transform(3035)
bel_wifi <- request("https://api.wigle.net/api/v2/stats/regions?country=BE") |>
  req_auth_basic(Sys.getenv("WIGLE_USER"), Sys.getenv("WIGLE_TOKEN")) |>
  req_perform() |>
  resp_body_json(simplifyVector = TRUE) |>
  _$postalCode
bel_wifi <- left_join(bel_zip, bel_wifi, by = c("nouveau_PO" = "postalCode"))
bel_wifi$pop <- terra::extract(bel_pop, vect(bel_wifi), fun = median)[[2]]
bel_wifi$wifi_cap <- bel_wifi$wifiCount / bel_wifi$pop
bel_wifi_no_na <- st_zm(bel_wifi[!is.na(bel_wifi$wifi_cap), ])
bel_wifi <- idw(wifi_cap ~ 1, bel_wifi_no_na, newdata = st_zm(bel_wifi))
wifi <- extract(vect(bel_wifi), vect(respondents))$var1.pred
wifi <- na.locf(wifi)
wifi_use <- case_when(
  wifi < 10 ~ internet_use[1],
  wifi >= 10 & wifi < 20 ~ internet_use[2],
  wifi >= 20 & wifi < 30 ~ internet_use[3],
  wifi >= 30 & wifi < 40 ~ internet_use[4],
  wifi >= 40 ~ internet_use[5]
)
i <- sample(seq_along(wifi_use), 2000, replace = TRUE, prob = wifi ^ 0.7)
wifi_use <- ordered(wifi_use[i], levels = internet_use)

synth <- tibble(
  internet_pol = wifi_use,
  place_cat = subj_places,
  location = places
)

usethis::use_data(synth, overwrite = TRUE)
