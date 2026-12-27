test_that("get_cervical_screened works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_cervical_screened(), "start_date")
  expect_error(get_cervical_screened(start_date = '1234'), 'start_date')
  expect_error(get_cervical_screened(start_date = '2022-01-01', end_date = '1234'),'end_date')
  expect_error(get_cervical_screened(start_date = '2020-01-01', level = 'other'),"level")
  expect_no_error(get_cervical_screened(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_cervical_screened recodes element to VIA/HPV/Pap Smear", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(c(
      'Number of clients who received VIA or VIA/ VILI Screening',
      'Number of clients who received HPV Test',
      'Number of clients who received Pap smear',
      'MOH 711 Clients screened using VIA /VILI /HPV VILI / HPV',
      'MOH 711 Clients screened  using Pap smear',
      'MOH 711 Clients screened for Cervical Cancer using HPV test'
    )),
    .package = 'cancerscreening'
  )

  result <- get_cervical_screened(start_date = '2023-01-01')

  expect_equal(
    as.character(result$element),
    c('VIA', 'HPV', 'Pap Smear', 'VIA', 'Pap Smear', 'HPV')
  )
})
