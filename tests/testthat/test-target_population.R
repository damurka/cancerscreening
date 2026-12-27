test_that("target_population works correctly", {

  expect_error(get_cervical_target_population(), 'year')
  expect_error(get_breast_cbe_target_population(), 'year')
  expect_error(get_breast_mammogram_target_population(), 'year')
  expect_error(get_colorectal_target_population(), 'year')

  expect_error(get_cervical_target_population('dfdfdf'), 'year')
  expect_error(get_breast_cbe_target_population('dfdfdf'), 'year')
  expect_error(get_breast_mammogram_target_population('dfdfdf'), 'year')
  expect_error(get_colorectal_target_population('dfdfdf'), 'year')

  expect_error(get_cervical_target_population(2022, 'dfdfdf'), 'level')
  expect_error(get_breast_cbe_target_population(2022, 'dfdfdf'), 'level')
  expect_error(get_breast_mammogram_target_population(2022, 'dfdfdf'), 'level')
  expect_error(get_colorectal_target_population(2022, 'dfdfdf'), 'level')

  expect_no_error(get_cervical_target_population(2022))
  expect_no_error(get_breast_cbe_target_population(2022))
  expect_no_error(get_breast_mammogram_target_population(2022))
  expect_no_error(get_colorectal_target_population(2022))
})

test_that("get_cervical_target_population steps between a 2025 band and a 2030 band", {
  band_2025 <- get_cervical_target_population(2025)$target

  expect_equal(get_cervical_target_population(2015)$target, band_2025)
  expect_equal(get_cervical_target_population(2021)$target, band_2025)
  expect_equal(get_cervical_target_population(2023)$target, band_2025)

  band_2030 <- get_cervical_target_population(2030)$target

  expect_equal(get_cervical_target_population(2026)$target, band_2030)
  expect_equal(get_cervical_target_population(2028)$target, band_2030)
  expect_equal(get_cervical_target_population(2035)$target, band_2030)

  expect_false(isTRUE(all.equal(band_2025, band_2030)))
})

test_that("get_colorectal_target_population includes people aged 75", {
  # 42% of everyone aged 45-74, and of a fifth of those aged 75-79
  expected <- function(counties) {
    kpp2019::pop1 %>%
      dplyr::filter(year == 2030, gender == 'Total', county %in% counties) %>%
      dplyr::mutate(share = dplyr::case_when(
        age %in% c('45-49', '50-54', '55-59', '60-64', '65-69', '70-74') ~ 1,
        age == '75-79' ~ 1 / 5,
        .default = 0
      )) %>%
      dplyr::summarise(target = sum(pop * share) * 0.42, .by = county)
  }

  expect_equal(get_colorectal_target_population(2030)$target, expected('Kenya')$target, ignore_attr = TRUE)

  by_county <- get_colorectal_target_population(2030, level = 'county')
  expect_equal(nrow(by_county), 47)
  counties <- expected(by_county$county)
  expect_equal(by_county$target, counties$target[match(by_county$county, counties$county)], ignore_attr = TRUE)
})

test_that("breast targets stop at age 74", {
  women <- get_filtered_population(2030, 25, 75, pop_sex = 'female')$target
  expect_equal(get_breast_cbe_target_population(2030)$target, women * 0.42, ignore_attr = TRUE)
})
