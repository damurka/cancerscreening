test_that("get_cervical_treated works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_cervical_treated(), "start_date")
  expect_error(get_cervical_treated(start_date = '1234'), 'start_date')
  expect_error(get_cervical_treated(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_cervical_treated(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_cervical_treated(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_cervical_treated recodes element to Cryotherapy/Thermoablation/LEEP/Other", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(c(
      'Number of clients treated using Cryotherapy',
      'Number of clients treated using LEEP',
      'Number of clients treated using Thermocoagulation',
      'Number of other treatment given (e.g. Hysterectomy, cone biopsy)',
      'MOH 711 Cervical cancer clients treated using Cryotherapy',
      'MOH 711 Cervical cancer treated using LEEP'
    )),
    .package = 'cancerscreening'
  )

  result <- get_cervical_treated(start_date = '2023-01-01')

  expect_equal(
    as.character(result$element),
    c('Cryotherapy', 'LEEP', 'Thermoablation', 'Other', 'Cryotherapy', 'LEEP')
  )
})
