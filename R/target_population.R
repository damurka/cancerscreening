#' Screening Target Populations
#'
#' These functions subsets the Kenyan population to the desirable screening population.
#'
#' `get_cervical_target_population()` subsets the target population for cervical
#'   cancer screening: females aged between 25 years and 50 years
#'
#' `get_breast_cbe_target_population()` subsets the target population for clinical
#'   breast examination: females aged between 25 years and 74 years
#'
#' `get_breast_mammogram_target_population()` subsets the target population for
#' breast cancer screening through mammography: females aged between 40 years to 74 years
#'
#' `get_colorectal_target_population()` subsets the target population for
#' colorectal cancer screening: males and females aged between 45 years to 75 years
#'
#' @details
#' These target populations are guided by the
#' [Kenya National Cancer Screening and Early Diagnosis Guidelines 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>).
#' The population projections for the country and counties are sourced from the
#' [kpp2019](https://cran.r-project.org/package=kpp2019) package, which provides
#' the Kenya National Bureau of Statistics' 2019 census-based population
#' projections by county, age and sex. Projections are available for the years
#' 2020 to 2035; years outside this range are clamped to the nearest bound.
#'
#' Cervical cancer screening follows the WHO Cervical Cancer Elimination
#' Strategy 2030 target: every eligible woman screened once every 5 years, so
#' the annual target is the female population aged 25-49 divided by 5.
#' The population snapshot used steps in two bands rather than growing
#' smoothly year by year: requests for 2025 and earlier use the population
#' projected for 2025, and requests for 2026 and later use the population
#' projected for 2030 -- so, for example, `year = 2021` and `year = 2025`
#' return the same target, as do `year = 2026` and `year = 2030`.
#'
#' Breast and colorectal cancer targets ramp up over the years 2021-2030 as a
#' proportion of the eligible population (5% in 2021 rising to 42% in 2030),
#' reflecting the phased scale-up of these screening programmes; years
#' outside 2021-2030 are clamped to the nearest bound.
#'
#' The projections group ages in fives, so people aged 75, the last age in the
#' colorectal target, are estimated as a fifth of those aged 75-79.
#'
#' @param year Year for which to estimate population.
#' @param level The desired level of the organization unit hierarchy to retrieve
#'   data for: `"country"` (default) or `"county"`.
#'
#' @return A tibble containing the target screening population
#'
#' * country    - name of the country, always `"Kenya"`
#' * county     - name of the county. Only present if the level is county
#' * target     - number to be screened
#'
#' @export
#'
#' @examples
#' # Get the country projection for cervical cancer screening for the year 2024
#' target_population <- get_cervical_target_population(2024)
#' target_population
#'
#' # Get the projection for cervical cancer screening for 2022 by county
#' target_population <- get_cervical_target_population(2022, level = 'county')
#' target_population
#'
#' # Get the projection for CBE for 2022 by county
#' target_population <- get_breast_cbe_target_population(2022, level = 'county')
#' target_population
#'
#' # Get the country projection of women to perform mammogram for the year 2024
#' target_population <- get_breast_mammogram_target_population(2024)
#' target_population
#'
#' # Get the country projection colorectal cancer screening for the year 2024
#' target_population <- get_colorectal_target_population(2024)
#' target_population
#'
#' @name target_population

get_cervical_target_population <- function(year, level = c('country', 'county')) {

  check_numeric(year)

  year <- case_when(
    year <= 2025 ~ 2025,
    year > 2025 ~ 2030
  )

  population <- get_filtered_population(year, min_age = 25, max_age = 50, modifier = 1/5, level = level, pop_sex = 'female')

  return(population)
}

#' @rdname target_population
#' @return A tibble containing the target screening population
#' @export
get_breast_cbe_target_population <- function(year, level = c('country', 'county')) {
  population <- .get_ramped_target_population(year, min_age = 25, max_age = 75, pop_sex = 'female', level = level)
  return(population)
}

#' @rdname target_population
#' @return A tibble containing the target screening population
#' @export
get_breast_mammogram_target_population <- function(year, level = c('country', 'county')) {
  population <- .get_ramped_target_population(year, min_age = 40, max_age = 75, pop_sex = 'female', level = level)
  return(population)
}

#' @rdname target_population
#' @return A tibble containing the target screening population
#' @export
get_colorectal_target_population <- function(year, level = c('country', 'county')) {
  population <- .get_ramped_target_population(year, min_age = 45, max_age = 75, pop_sex = 'both', level = level)

  # The guidelines include people aged 75, but the projections only have them
  # in the 75-79 band, so a fifth of that band stands in for them
  band_75_79 <- .get_ramped_target_population(year, min_age = 75, max_age = 80, pop_sex = 'both', level = level)
  by <- setdiff(names(population), 'target')
  matching <- match(do.call(paste, population[by]), do.call(paste, band_75_79[by]))
  population$target <- population$target + band_75_79$target[matching] / 5

  return(population)
}

#' Computes a Phased-Scale-Up Screening Target
#'
#' Shared implementation for the breast and colorectal target population
#' functions: the eligible population (by age range and sex) is multiplied by
#' the proportion of that population targeted for screening in the given
#' year, which ramps up from 5% in 2021 to 42% in 2030.
#'
#' @inheritParams get_filtered_population
#'
#' @return A tibble containing the target screening population
#'
#' @noRd
.get_ramped_target_population <- function(year, min_age, max_age = 75, pop_sex = c('female', 'male', 'both'), level = c('country', 'county')) {

  check_numeric(year)

  year <- case_when(
    year < 2021 ~ 2021,
    year > 2030 ~ 2030,
    .default = year
  )

  ramped_target_percent <- c(
    '2021' = 0.05, '2022' = 0.08, '2023' = 0.10,
    '2024' = 0.15, '2025' = 0.20, '2026' = 0.25,
    '2027' = 0.30, '2028' = 0.33, '2029' = 0.37, '2030' = 0.42
  )

  population <- get_filtered_population(year, min_age, max_age, ramped_target_percent[toString(year)], level, pop_sex = pop_sex)

  return(population)
}

#' Filters the Population
#'
#' `get_filtered_population()` filters the [kpp2019][kpp2019::pop1] county
#' population projections based on age and level for the given year
#'
#' @param year The year to project the population for. Projections are only
#'   available for 2020 to 2035; values outside this range are clamped to the
#'   nearest bound.
#' @param min_age The minimum age to include in the filtered data
#' @param max_age  The maximum age to include in the filtered data
#' @param modifier A multiplier that affect the population projection. Default 1
#' @param level The desired level of the organization unit hierarchy to retrieve
#'   data for: `"country"` or `"county"`.
#' @param pop_sex The desired population sex: `"male"`, `"female"` (default), `"both"`
#'
#' @return A tibble containing the target population
#'
#' @export
#'
#' @examples
#'
#' # Get the female population in 2022 aged 25-49 years
#' filtered_population <- get_filtered_population(2022, 25, 49, pop_sex = 'female')
#' filtered_population
#'
#'# Get 5% male population in 2022 aged 40-75 years
#' filtered_population <- get_filtered_population(2022, 40, 75, modifier = 0.05, pop_sex = 'male')
#' filtered_population

get_filtered_population <- function(year,
                                    min_age,
                                    max_age,
                                    modifier = 1,
                                    level = c('country', 'county'),
                                    pop_sex = c('female', 'male', 'both')) {
  age = age_lower = county = gender = pop = NULL # due to NSE notes in R CMD check

  check_numeric(year)
  check_numeric(min_age)
  check_numeric(max_age)
  check_numeric(modifier)

  level <- arg_match(level)
  pop_sex <- arg_match(pop_sex)

  gender_value <- switch (pop_sex,
    female = 'Female',
    male = 'Male',
    both = 'Total'
  )

  projection_year <- .clamp_projection_year(year)

  population <- kpp2019::pop1 %>%
    mutate(age_lower = .age_band_lower(age)) %>%
    filter(
      year == projection_year,
      gender == gender_value,
      age_lower >= min_age,
      age_lower < max_age,
      if (level == 'country') county == 'Kenya' else county != 'Kenya'
    ) %>%
    mutate(country = 'Kenya') %>%
    summarise(
      target = sum(pop, na.rm = TRUE) * modifier,
      .by = any_of(c('country', if (level == 'county') 'county'))
    )

  return(population)
}

#' Clamps the Year to the Range Supported by kpp2019 Projections
#'
#' @param year Year for which to estimate population
#'
#' @return The year clamped to the `2020`-`2035` range covered by
#'   [kpp2019::pop1]
#'
#' @noRd

.clamp_projection_year <- function(year) {
  min(max(year, 2020), 2035)
}

#' Extracts the Lower Bound of a kpp2019 Age Band
#'
#' kpp2019 reports age in 5-year bands, e.g. `"25-29"`, plus an open-ended
#' `"80+"` band and an `"All Ages"` total. This extracts the numeric lower
#' bound of each band, e.g. `25` and `80`, so bands can be filtered by age
#' range; `"All Ages"` becomes `NA` and is dropped by any comparison.
#'
#' `age` only ever takes a handful of distinct values (kpp2019's 18 age
#' bands), so the string parsing is done once per distinct value and mapped
#' back, rather than once per element of `age` -- for the ~41,000 rows in
#' [kpp2019::pop1] this is the difference between 18 regex evaluations and
#' 41,000.
#'
#' @param age A character or factor vector of kpp2019 age bands
#'
#' @return An integer vector of lower bounds
#'
#' @noRd

.age_band_lower <- function(age) {
  age <- as.factor(age)
  level_lower <- suppressWarnings(as.integer(gsub('[^0-9].*', '', levels(age))))
  level_lower[as.integer(age)]
}
