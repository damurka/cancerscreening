test_that("get_filtered_population works correct", {

  expect_error(get_filtered_population(), 'year')
  expect_error(get_filtered_population(2022), 'min_age')
  expect_error(get_filtered_population(2022, 5), 'max_age')
  expect_error(get_filtered_population(2022, 5, 34, level='invalid'), 'level')
  expect_no_error(get_filtered_population(2022, 5, 34, level='county'),)
  expect_error(get_filtered_population(2022, 5, 4, pop_sex='other'), 'pop_sex')
  expect_no_error(get_filtered_population(2022, 5, 4, pop_sex='both'))

  expect_error(get_filtered_population(c(2022, 2023), 5, 30), 'year')
  expect_error(get_filtered_population('2022', 5, 30),'year')
  expect_error(get_filtered_population(2022, '5', 30), 'min_age')
  expect_error(get_filtered_population(2022, 5, '55'),'max_age')
})

test_that("get_filtered_population computes the expected target against kpp2019 directly", {
  expected <- kpp2019::pop1 %>%
    dplyr::filter(year == 2022, gender == 'Female', county == 'Kenya', age %in% c('25-29', '30-34', '35-39', '40-44', '45-49')) %>%
    dplyr::summarise(target = sum(pop, na.rm = TRUE)) %>%
    dplyr::pull(target)

  result <- get_filtered_population(2022, 25, 50, pop_sex = 'female')
  expect_equal(result$target, expected)

  # modifier is a simple multiplier
  result_half <- get_filtered_population(2022, 25, 50, modifier = 0.5, pop_sex = 'female')
  expect_equal(result_half$target, expected * 0.5)
})

test_that("get_filtered_population clamps years outside kpp2019's 2020-2035 range", {
  below <- get_filtered_population(2010, 25, 50, pop_sex = 'female')
  at_2020 <- get_filtered_population(2020, 25, 50, pop_sex = 'female')
  expect_equal(below$target, at_2020$target)

  above <- get_filtered_population(2040, 25, 50, pop_sex = 'female')
  at_2035 <- get_filtered_population(2035, 25, 50, pop_sex = 'female')
  expect_equal(above$target, at_2035$target)
})
