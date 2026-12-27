test_that("khis_login defaults server to the KHIS server", {
  called_with <- NULL
  testthat::local_mocked_bindings(
    khis_cred = function(username = NULL, password = NULL, token = NULL, server = NULL, api_version = NULL, config_path = NULL) {
      called_with <<- server
      invisible(NULL)
    },
    .package = 'khisr'
  )

  khis_login(username = 'u', password = 'p')
  expect_identical(called_with, 'https://hiskenya.dha.go.ke')
})

test_that("khis_login lets callers override the server", {
  called_with <- NULL
  testthat::local_mocked_bindings(
    khis_cred = function(username = NULL, password = NULL, token = NULL, server = NULL, api_version = NULL, config_path = NULL) {
      called_with <<- server
      invisible(NULL)
    },
    .package = 'khisr'
  )

  khis_login(username = 'u', password = 'p', server = 'https://other.dhis2.org')
  expect_identical(called_with, 'https://other.dhis2.org')
})

test_that("khis_login forwards token and config_path unchanged", {
  args <- NULL
  testthat::local_mocked_bindings(
    khis_cred = function(username = NULL, password = NULL, token = NULL, server = NULL, api_version = NULL, config_path = NULL) {
      args <<- list(username = username, password = password, token = token, server = server, api_version = api_version, config_path = config_path)
      invisible(NULL)
    },
    .package = 'khisr'
  )

  khis_login(token = 'd2pat_abc')
  expect_identical(args$token, 'd2pat_abc')
  expect_null(args$username)
  expect_identical(args$server, 'https://hiskenya.dha.go.ke')

  khis_login(config_path = 'some/path.json')
  expect_identical(args$config_path, 'some/path.json')
})
