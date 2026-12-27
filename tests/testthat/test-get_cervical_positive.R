test_that("get_cervical_positive works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_cervical_positive(), "start_date")
  expect_error(get_cervical_positive(start_date = '1234'), 'start_date')
  expect_error(get_cervical_positive(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_cervical_positive(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_cervical_positive(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_cervical_positive recodes element to VIA/HPV/Pap Smear/Suspicious Lesion", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows(c(
      'Number of clients with Positive Cytology result',
      'Number of clients with Positive HPV result',
      'Number of clients with Positive VIA or VIA/VILI result',
      'Number of clients with suspicious cancer lesions',
      'MOH 711 Cervical cancer clients with Positive Cytology result',
      'MOH 711 Cervical cancer clients with Positive HPV result',
      'MOH 711 Cervical cancer clients with Positive VIA/VILI result',
      'MOH 711 Clients with suspicious cancer lesion'
    )),
    .package = 'cancerscreening'
  )

  result <- get_cervical_positive(start_date = '2023-01-01')

  expect_equal(
    as.character(result$element),
    c('Pap Smear', 'HPV', 'VIA', 'Suspicious Lesion', 'Pap Smear', 'HPV', 'VIA', 'Suspicious Lesion')
  )
})
