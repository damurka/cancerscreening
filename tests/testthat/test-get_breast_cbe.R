test_that("get_breast_cbe works correctly", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_breast_cbe(), "start_date")
  expect_error(get_breast_cbe(start_date = '1234'), 'start_date')
  expect_error(get_breast_cbe(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_breast_cbe(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_breast_cbe(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_breast_cbe recodes element to Normal/Abnormal and age_group from category", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(
      c('CBE Normal', 'CBE Abnormal'),
      category = c('25-34 years', '56-74 years')
    ),
    .package = 'cancerscreening'
  )

  result <- get_breast_cbe(start_date = '2023-01-01')

  expect_equal(as.character(result$element), c('Normal', 'Abnormal'))
  expect_equal(as.character(result$age_group), c('25-34', '56-74'))
})
