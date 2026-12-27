test_that("get_screening_reporting_analytics validates level without calling KHIS", {
  expect_error(get_screening_reporting_analytics('2023-01-01', level = 'other'), 'level')
})

test_that("get_screening_reporting_analytics maps level and formats the response", {
  seen <- list()

  testthat::local_mocked_bindings(
    get_data_sets_by_level = function(dataset_ids, start_date, end_date = NULL, level = 1, org_ids = NULL, ...) {
      seen$dataset_ids <<- dataset_ids
      seen$level <<- level
      tibble::tibble(
        kenya = 'Kenya',
        county = 'Nakuru County',
        period = as.Date('2023-05-01'),
        year = 2023,
        month = 'May',
        category = 'Reporting Rate',
        element = 'MOH 745 Reporting rate',
        value = 87
      )
    },
    .package = 'khisr'
  )

  result <- get_screening_reporting_analytics('2023-01-01', level = 'county')

  expect_equal(seen$dataset_ids, 'WWh5hbCmvND')
  expect_equal(seen$level, 2)
  expect_equal(result$county, 'Nakuru')
  expect_equal(as.character(result$fiscal_year), '2022/2023')
})
