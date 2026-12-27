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
