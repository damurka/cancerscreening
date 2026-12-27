mk_bundle <- function() {
  mk <- function(elements, values) {
    tibble::tibble(
      country = 'Kenya', period = as.Date('2025-01-01'), fiscal_year = factor('2024/2025'),
      age_group = '45-54', element = elements, value = values
    )
  }

  list(
    target = tibble::tibble(country = 'Kenya', target = 1200),
    fobt = mk(c('Positive', 'Negative'), c(10, 90)),
    colonoscopy = mk(c('No Abnormality', 'Polyps', 'Cancer', 'Other Abnormalities'), c(6, 2, 1, 1))
  )
}

test_that("get_colorectal_screening_data fetches and bundles the three raw pieces", {
  seen <- list()

  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(year, level = c('country', 'county')) {
      seen$target_year <<- year
      tibble::tibble(country = 'Kenya', target = 1200)
    },
    get_colorectal_fobt = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$fobt <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    get_colorectal_colonoscopy = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$colonoscopy <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    .package = 'cancerscreening'
  )

  data <- get_colorectal_screening_data('2025-03-01', '2025-06-30')

  expect_setequal(names(data), c('target', 'fobt', 'colonoscopy'))
  expect_identical(seen$target_year, 2025L)
  expect_true(seen$fobt && seen$colonoscopy)
})

test_that("summarise_colorectal_screening reshapes an already-fetched bundle without any KHIS calls", {
  fetch_calls <- 0
  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_colorectal_fobt = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_colorectal_colonoscopy = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    .package = 'cancerscreening'
  )

  bundle <- mk_bundle()

  no_by <- summarise_colorectal_screening(bundle)
  by_fiscal_year <- summarise_colorectal_screening(bundle, .by = fiscal_year)

  expect_equal(fetch_calls, 0)
  expect_false('fiscal_year' %in% names(no_by))
  expect_true('fiscal_year' %in% names(by_fiscal_year))
  expect_equal(no_by$fobt_screened, 100)
  expect_equal(no_by$colonoscopy_total, 10)
})

test_that("summarise_colorectal_screening joins kpp2019 and KHIS county spellings that differ only in punctuation", {
  mk <- function(elements, values) {
    tibble::tibble(
      country = 'Kenya', county = 'Nairobi', period = as.Date('2025-01-01'),
      fiscal_year = factor('2024/2025'), age_group = '45-54', element = elements, value = values
    )
  }

  bundle <- list(
    target = tibble::tibble(country = 'Kenya', county = 'Nairobi City', target = 1200),
    fobt = mk(c('Positive', 'Negative'), c(10, 90)),
    colonoscopy = mk(c('No Abnormality', 'Polyps', 'Cancer', 'Other Abnormalities'), c(6, 2, 1, 1))
  )

  result <- summarise_colorectal_screening(bundle)

  expect_identical(result$county, 'Nairobi')
  expect_false(anyNA(result$target))
  expect_false(anyNA(result$coverage))
})

test_that("summarise_colorectal_screening derives target/coverage on the fly when .by re-aggregates facility data up to county", {
  mk <- function(elements, values, facility, county) {
    tibble::tibble(
      country = 'Kenya', county = county, subcounty = 'Sub A', ward = 'Ward 1', facility = facility,
      period = as.Date('2025-01-01'), year = 2025, age_group = '45-54', element = elements, value = values
    )
  }

  bundle <- list(
    target = NULL,
    fobt = dplyr::bind_rows(
      mk(c('Positive', 'Negative'), c(10, 90), 'Facility A', 'Bomet'),
      mk(c('Positive', 'Negative'), c(5, 45), 'Facility C', 'Kisumu')
    ),
    colonoscopy = dplyr::bind_rows(
      mk(c('No Abnormality', 'Polyps', 'Cancer', 'Other Abnormalities'), c(6, 2, 1, 1), 'Facility A', 'Bomet'),
      mk(c('No Abnormality', 'Polyps', 'Cancer', 'Other Abnormalities'), c(3, 1, 1, 0), 'Facility C', 'Kisumu')
    )
  )

  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'), target = c(1200, 2400, 1500))
    },
    .package = 'cancerscreening'
  )

  result <- summarise_colorectal_screening(bundle, .by = c(county, year))

  expect_identical(sort(as.character(result$county)), c('Bomet', 'Kisumu'))
  expect_equal(result$target[result$county == 'Bomet'], 1200)
  expect_equal(result$target[result$county == 'Kisumu'], 2400)
  expect_false(anyNA(result$coverage))
})

test_that("summarise_colorectal_screening does not derive a target when .by keeps subcounty/ward/facility grouping", {
  mk <- function(elements, values) {
    tibble::tibble(
      country = 'Kenya', county = 'Bomet', subcounty = 'Sub A', ward = 'Ward 1', facility = 'Facility A',
      period = as.Date('2025-01-01'), year = 2025, age_group = '45-54', element = elements, value = values
    )
  }

  bundle <- list(
    target = NULL,
    fobt = mk(c('Positive', 'Negative'), c(10, 90)),
    colonoscopy = mk(c('No Abnormality', 'Polyps', 'Cancer', 'Other Abnormalities'), c(6, 2, 1, 1))
  )

  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(...) stop('should not be called'),
    .package = 'cancerscreening'
  )

  result <- summarise_colorectal_screening(bundle, .by = c(county, subcounty, year))

  expect_false('target' %in% names(result))
  expect_false('coverage' %in% names(result))
})

test_that("summarise_colorectal_screening collapses a county-level target to country when .by asks for country alone", {
  mk <- function(elements, values, counties = c('Bomet', 'Kisumu')) {
    tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '45-54',
      element = rep(elements, times = length(counties)), value = values
    )
  }

  bundle <- list(
    target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), target = c(1200, 2400)),
    fobt = mk(c('Positive', 'Negative'), c(10, 90, 5, 45)),
    colonoscopy = mk(c('No Abnormality', 'Polyps'), c(6, 2, 3, 1))
  )

  result <- summarise_colorectal_screening(bundle, .by = country)

  expect_identical(nrow(result), 1L)
  expect_false('county' %in% names(result))
  expect_identical(result$target, 3600)
  expect_identical(result$fobt_screened, 150)
})

test_that("summarise_colorectal_screening infers national when .by names no organisation unit column, unlike .by = NULL", {
  mk <- function(elements, values, counties = c('Bomet', 'Kisumu')) {
    tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '45-54',
      element = rep(elements, times = length(counties)), value = values
    )
  }

  bundle <- list(
    target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), target = c(1200, 2400)),
    fobt = mk(c('Positive', 'Negative'), c(10, 90, 5, 45)),
    colonoscopy = mk(c('No Abnormality', 'Polyps'), c(6, 2, 3, 1))
  )

  # .by = NULL (the default) keeps the full fetched granularity: one row per county
  by_null <- summarise_colorectal_screening(bundle)
  expect_identical(nrow(by_null), 2L)
  expect_true('county' %in% names(by_null))

  # .by = year names no organisation unit column at all, so it rolls all
  # the way up to a single national total instead -- and, since .by
  # includes year, the target is re-derived per year rather than reusing
  # the pre-fetched (county-level, single-year-snapshot) bundle$target
  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = 3600)
    },
    .package = 'cancerscreening'
  )

  by_year <- summarise_colorectal_screening(bundle, .by = year)
  expect_identical(nrow(by_year), 1L)
  expect_false('county' %in% names(by_year))
  expect_identical(by_year$target, 3600)
  expect_identical(by_year$fobt_screened, 150)
})

test_that("summarise_colorectal_screening re-derives the target per year instead of broadcasting a pre-fetched single-year snapshot", {
  mk <- function(elements, values, years) {
    tibble::tibble(
      country = 'Kenya', period = as.Date(paste0(years, '-01-01')), year = years,
      age_group = '45-54', element = elements, value = values
    )
  }

  # a pre-fetched target with no year column -- a single snapshot, exactly
  # like get_colorectal_screening_data() fetches it (anchored to start_date's year)
  bundle <- list(
    target = tibble::tibble(country = 'Kenya', target = 1200),
    fobt = mk(c('Positive', 'Positive'), c(10, 20), c(2025, 2026)),
    colonoscopy = mk(c('Polyps', 'Polyps'), c(3, 6), c(2025, 2026))
  )

  testthat::local_mocked_bindings(
    get_colorectal_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = if (year == 2025) 1200 else 2400)
    },
    .package = 'cancerscreening'
  )

  by_year <- summarise_colorectal_screening(bundle, .by = year)

  expect_identical(by_year$target[by_year$year == 2025], 1200)
  expect_identical(by_year$target[by_year$year == 2026], 2400)
})

