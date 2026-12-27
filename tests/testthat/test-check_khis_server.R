test_that(".check_khis_server warns when the server is not KHIS", {
  withr::defer(khis_cred_clear())

  khisr:::.auth$set_base_url('https://other.dhis2.org')
  expect_warning(cancerscreening:::.check_khis_server(), 'does not look like the KHIS server')
})

test_that(".check_khis_server is silent for the KHIS server, with or without a trailing slash", {
  withr::defer(khis_cred_clear())

  khisr:::.auth$set_base_url('https://hiskenya.dha.go.ke')
  expect_no_warning(cancerscreening:::.check_khis_server())

  khisr:::.auth$set_base_url('https://hiskenya.dha.go.ke/')
  expect_no_warning(cancerscreening:::.check_khis_server())
})

test_that(".check_khis_server is silent when no server is configured", {
  khis_cred_clear()
  expect_no_warning(cancerscreening:::.check_khis_server())
})
