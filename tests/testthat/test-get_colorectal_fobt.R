test_that("get_colorectal_fobt works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_colorectal_fobt(), "start_date")
  expect_error(get_colorectal_fobt(start_date = '1234'), 'start_date')
  expect_error(get_colorectal_fobt(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_colorectal_fobt(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_colorectal_fobt(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_colorectal_fobt recodes element to Positive/Negative", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(c('FOBT-Negative', 'FOBT-Positive')),
    .package = 'cancerscreening'
  )

  result <- get_colorectal_fobt(start_date = '2023-01-01')

  expect_equal(as.character(result$element), c('Negative', 'Positive'))
})
