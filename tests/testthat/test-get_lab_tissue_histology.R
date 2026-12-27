test_that("get_lab_tissue_histology works", {
  skip_if_no_cred()
  skip_if_offline()

  expect_error(get_lab_tissue_histology(), "start_date")
  expect_error(get_lab_tissue_histology(start_date = '1234'), 'start_date')
  expect_error(get_lab_tissue_histology(start_date = '2022-01-01', end_date = '1234'), 'end_date')
  expect_error(get_lab_tissue_histology(start_date = '2020-01-01', level = 'other'), "level")
  expect_no_error(get_lab_tissue_histology(start_date = '2023-07-01', end_date = '2023-12-31'))

})

test_that("get_lab_tissue_histology strips the MOH 706 Rev 2020 prefix and tags the source", {
  testthat::local_mocked_bindings(
    get_analytics_formatted = function(...) fake_analytics_rows('MOH 706 Rev 2020_Tissue histology benign'),
    .package = 'cancerscreening'
  )

  result <- get_lab_tissue_histology(start_date = '2023-01-01')

  expect_equal(as.character(result$element), 'Tissue histology benign')
  expect_equal(result$source, 'MOH 706')
})
