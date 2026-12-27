test_that("khisr re-exports are unmodified passthroughs", {
  reexported <- c(
    'khis_cred', 'khis_has_cred', 'khis_cred_clear', 'khis_username', 'khis_base_url',
    'get_metadata', 'get_organisation_units', 'get_data_elements', 'get_data_sets',
    'get_category_option_combos', 'metadata_filter'
  )

  for (fn in reexported) {
    expect_identical(
      get(fn, envir = asNamespace('cancerscreening')),
      get(fn, envir = asNamespace('khisr')),
      info = fn
    )
  }
})
