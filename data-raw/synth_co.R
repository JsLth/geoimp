library(tidycensus)
library(tigris)
library(terra)

co_pop <- get_decennial(
  geography = "tract",
  variables = "P1_001N",
  state = "CO",
  year = 2020,
  geometry = TRUE
)

co_inc <- get_acs(
  geography = "block group",
  variables = "B19013_001",
  state = "CO",
  geometry = TRUE
)

counties <- counties("CO")
states <- states()
co <- states[states$NAME %in% "Colorado",]

pop <- wp_data("USA", year = 2020)
co_tr <- vect(co)
pop <- project(pop, crs(co_tr))
pop <- crop(pop, co_tr, mask = TRUE)
