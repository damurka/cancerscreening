test_that("get_analytics_formatted validates level without calling KHIS", {
  expect_error(get_analytics_formatted('abc', '2023-01-01', level = 'other'), 'level')
})

test_that("get_analytics_formatted maps level to the numeric org unit level", {
  seen_level <- NULL

  testthat::local_mocked_bindings(
    get_analytics_by_level = function(element_ids, start_date, end_date = NULL, level = 1, org_ids = NULL, ...) {
      seen_level <<- level
      tibble::tibble(
        kenya = 'Kenya',
        period = as.Date('2023-02-01'),
        year = 2023,
        month = 'February',
        category = 'Initial Screening',
        element = 'MOH 711 Clients screened using VIA /VILI /HPV VILI / HPV',
        value = 10
      )
    },
    .package = 'khisr'
  )

  get_analytics_formatted('abc', '2023-01-01', level = 'country')
  expect_equal(seen_level, 1)

  get_analytics_formatted('abc', '2023-01-01', level = 'facility')
  expect_equal(seen_level, 5)
})

test_that("get_analytics_formatted strips organisation suffixes and adds fiscal_year", {
  testthat::local_mocked_bindings(
    get_analytics_by_level = function(element_ids, start_date, end_date = NULL, level = 1, org_ids = NULL, ...) {
      tibble::tibble(
        kenya = 'Kenya',
        county = 'Kisumu County',
        period = as.Date('2023-08-15'),
        year = 2023,
        month = 'August',
        category = 'Routine Screening',
        element = 'Number of clients who received VIA or VIA/ VILI Screening',
        value = 25
      )
    },
    .package = 'khisr'
  )

  result <- get_analytics_formatted('abc', '2023-01-01', level = 'county')

  expect_equal(result$country, 'Kenya')
  expect_equal(result$county, 'Kisumu')
  expect_equal(as.character(result$fiscal_year), '2023/2024')
})

test_that("get_analytics_formatted forwards organisations and extra args to the KHIS call", {
  seen <- list()

  testthat::local_mocked_bindings(
    get_analytics_by_level = function(element_ids, start_date, end_date = NULL, level = 1, org_ids = NULL, ...) {
      seen$element_ids <<- element_ids
      seen$org_ids <<- org_ids
      seen$dots <<- list(...)
      tibble::tibble(
        kenya = 'Kenya',
        period = as.Date('2023-02-01'),
        year = 2023,
        month = 'February',
        category = 'Initial Screening',
        element = 'HPV',
        value = 1
      )
    },
    .package = 'khisr'
  )

  get_analytics_formatted(c('a', 'b'), '2023-01-01', organisations = c('org1', 'org2'), retry = 2)

  expect_equal(seen$element_ids, c('a', 'b'))
  expect_equal(seen$org_ids, c('org1', 'org2'))
  expect_equal(seen$dots$retry, 2)
})
