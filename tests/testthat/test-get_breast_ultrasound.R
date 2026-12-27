test_that("get_breast_ultrasound works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_breast_ultrasound(), "start_date")
  expect_error(get_breast_ultrasound(start_date = '1234'), 'start_date')
  expect_error(get_breast_ultrasound(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_breast_ultrasound(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_breast_ultrasound(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_breast_ultrasound recodes element to BIRADS bands and derives Normal/Abnormal", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(c(
      'Ultrasound - BIRADS -0- to 3',
      'Ultrasound - BIRADS -4',
      'Ultrasound - BIRADS -5',
      'Ultrasound - BIRADS -6'
    )),
    .package = 'cancerscreening'
  )

  result <- get_breast_ultrasound(start_date = '2023-01-01')

  expect_equal(
    as.character(result$element),
    c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6')
  )
  expect_equal(
    as.character(result$category),
    c('Normal', 'Abnormal', 'Abnormal', 'Abnormal')
  )
})
