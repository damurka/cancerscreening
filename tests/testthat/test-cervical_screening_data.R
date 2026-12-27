mk_bundle <- function() {
  fake_target <- tibble::tibble(country = 'Kenya', target = 1200)

  mk <- function(elements, values) {
    tibble::tibble(
      country = 'Kenya', period = as.Date('2025-01-01'), fiscal_year = factor('2024/2025'),
      year = 2025, age_group = '25-49', element = elements, value = values
    )
  }

  list(
    target = fake_target,
    screened = mk(c('VIA', 'HPV', 'Pap Smear'), c(180, 90, 30)),
    positive = mk(c('VIA', 'HPV', 'Pap Smear'), c(18, 9, 3)),
    treated = mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(9, 3, 3, 3))
  )
}

test_that("get_cervical_screening_data fetches and bundles the four raw pieces", {
  seen <- list()

  testthat::local_mocked_bindings(
    get_cervical_target_population = function(year, level = c('country', 'county')) {
      seen$target_year <<- year
      tibble::tibble(country = 'Kenya', target = 1200)
    },
    get_cervical_screened = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$screened <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    get_cervical_positive = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$positive <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    get_cervical_treated = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$treated <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    .package = 'cancerscreening'
  )

  data <- get_cervical_screening_data('2025-03-01', '2025-06-30')

  expect_setequal(names(data), c('target', 'screened', 'positive', 'treated'))
  expect_identical(seen$target_year, 2025L)
  expect_true(seen$screened && seen$positive && seen$treated)
})

test_that("summarise_cervical_screening reshapes an already-fetched bundle without any KHIS calls", {
  fetch_calls <- 0
  testthat::local_mocked_bindings(
    # .by naming 'year' is covered separately below -- it re-derives the
    # target per year (a local kpp2019 lookup, not a KHIS call), so
    # get_cervical_target_population() legitimately gets called there
    get_cervical_target_population = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_cervical_screened = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_cervical_positive = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_cervical_treated = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    .package = 'cancerscreening'
  )

  bundle <- mk_bundle()

  no_by <- summarise_cervical_screening(bundle)
  by_fiscal_year <- summarise_cervical_screening(bundle, .by = fiscal_year)

  expect_equal(fetch_calls, 0)

  expect_false('fiscal_year' %in% names(no_by))
  expect_true('fiscal_year' %in% names(by_fiscal_year))

  # both reshape the SAME underlying numbers
  expect_equal(no_by$total_screened, 300)
  expect_equal(by_fiscal_year$total_screened, 300)
})

test_that("summarise_cervical_screening re-derives the target per year instead of broadcasting a pre-fetched single-year snapshot, without calling the KHIS-backed functions", {
  khis_calls <- 0
  testthat::local_mocked_bindings(
    get_cervical_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = if (year == 2025) 1200 else 2400)
    },
    get_cervical_screened = function(...) { khis_calls <<- khis_calls + 1; stop('should not be called') },
    get_cervical_positive = function(...) { khis_calls <<- khis_calls + 1; stop('should not be called') },
    get_cervical_treated = function(...) { khis_calls <<- khis_calls + 1; stop('should not be called') },
    .package = 'cancerscreening'
  )

  mk <- function(elements, values, years) {
    tibble::tibble(
      country = 'Kenya', period = as.Date(paste0(years, '-01-01')), year = years,
      age_group = '25-49', element = elements, value = values
    )
  }

  # a pre-fetched target with no year column -- a single snapshot, exactly
  # like get_cervical_screening_data() fetches it (anchored to start_date's year)
  bundle <- list(
    target = tibble::tibble(country = 'Kenya', target = 1200),
    screened = mk(c('VIA', 'VIA'), c(180, 360), c(2025, 2026)),
    positive = mk(c('VIA', 'VIA'), c(18, 36), c(2025, 2026)),
    treated = mk(c('LEEP', 'LEEP'), c(9, 18), c(2025, 2026))
  )

  by_year <- summarise_cervical_screening(bundle, .by = year)

  expect_equal(khis_calls, 0)
  expect_true('year' %in% names(by_year))
  expect_identical(by_year$target[by_year$year == 2025], 1200)
  expect_identical(by_year$target[by_year$year == 2026], 2400)
})

test_that("summarise_cervical_screening joins kpp2019 and KHIS county spellings that differ only in punctuation", {
  # data$target comes from kpp2019 (hyphenated, "Nairobi City"); the other
  # three tibbles come from KHIS (spaced, "Nairobi") -- a naive left_join()
  # on 'county' drops every one of these as unmatched.
  mk <- function(elements, values, county) {
    tibble::tibble(
      country = 'Kenya', county = county, period = as.Date('2025-01-01'),
      fiscal_year = factor('2024/2025'), year = 2025, age_group = '25-49',
      element = elements, value = values
    )
  }

  bundle <- list(
    target = tibble::tibble(
      country = 'Kenya',
      county = c('Elgeyo-Marakwet', 'Taita-Taveta', 'Tharaka-Nithi', 'Trans-Nzoia', 'Nairobi City'),
      target = 1200
    ),
    screened = mk(rep('VIA', 5), rep(180, 5), c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Nairobi')),
    positive = mk(rep('VIA', 5), rep(18, 5), c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Nairobi')),
    treated = mk(rep('Thermoablation', 5), rep(9, 5), c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Nairobi'))
  )

  result <- summarise_cervical_screening(bundle)

  expect_identical(sort(result$county), sort(c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Nairobi')))
  expect_false(anyNA(result$target))
  expect_false(anyNA(result$coverage))
})

test_that("summarise_cervical_screening groups by the organisation unit columns named in .by, not the full fetched granularity", {
  mk <- function(elements, values, facility, ward, subcounty, county) {
    tibble::tibble(
      country = 'Kenya', county = county, subcounty = subcounty, ward = ward, facility = facility,
      period = as.Date('2025-01-01'), year = 2025, month = factor('January', levels = month.name, ordered = TRUE),
      age_group = '25-49', element = elements, value = values
    )
  }

  # two facilities in the same county/subcounty (different ward), fetched at
  # level = 'facility' -- no target, since kpp2019 has no facility population
  bundle <- list(
    target = NULL,
    screened = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(40, 20, 5), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    ),
    positive = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(4, 2, 1), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    ),
    treated = dplyr::bind_rows(
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(2, 1, 1, 0), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    )
  )

  # default (no .by): full fetched granularity -- one row per facility
  by_facility <- summarise_cervical_screening(bundle)
  expect_identical(nrow(by_facility), 2L)
  expect_true(all(c('subcounty', 'ward', 'facility') %in% names(by_facility)))

  # naming only county/subcounty in .by collapses ward and facility away
  by_subcounty <- summarise_cervical_screening(bundle, .by = c(county, subcounty, year, month))
  expect_identical(nrow(by_subcounty), 1L)
  expect_identical(as.character(by_subcounty$county), 'Bomet')
  expect_identical(as.character(by_subcounty$subcounty), 'Sub A')
  expect_false('ward' %in% names(by_subcounty))
  expect_false('facility' %in% names(by_subcounty))
  expect_true('year' %in% names(by_subcounty))
  expect_true('month' %in% names(by_subcounty))
  expect_equal(by_subcounty$total_screened, 165)
})

test_that("summarise_cervical_screening derives target/coverage on the fly when .by re-aggregates facility data up to county", {
  mk <- function(elements, values, facility, county, year, month) {
    tibble::tibble(
      country = 'Kenya', county = county, subcounty = 'Sub A', ward = 'Ward 1', facility = facility,
      period = as.Date(sprintf('%d-%02d-01', year, match(month, month.name))),
      year = year, month = factor(month, levels = month.name, ordered = TRUE),
      age_group = '25-49', element = elements, value = values
    )
  }

  # fetched at level = 'facility' -- no pre-fetched target
  bundle <- list(
    target = NULL,
    screened = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10), 'Facility A', 'Bomet', 2025, 'January'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(50, 25, 8), 'Facility C', 'Kisumu', 2025, 'February')
    ),
    positive = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1), 'Facility A', 'Bomet', 2025, 'January'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(5, 2, 1), 'Facility C', 'Kisumu', 2025, 'February')
    ),
    treated = dplyr::bind_rows(
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1), 'Facility A', 'Bomet', 2025, 'January'),
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(2, 1, 1, 0), 'Facility C', 'Kisumu', 2025, 'February')
    )
  )

  seen_calls <- list()
  testthat::local_mocked_bindings(
    get_cervical_target_population = function(year, level = c('country', 'county')) {
      seen_calls[[length(seen_calls) + 1]] <<- list(year = year, level = level)
      tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'), target = c(1200, 2400, 1500))
    },
    .package = 'cancerscreening'
  )

  result <- summarise_cervical_screening(bundle, .by = c(county, year, month))

  # only one call, for the single year present, at county level
  expect_identical(length(seen_calls), 1L)
  expect_identical(seen_calls[[1]]$year, 2025)
  expect_identical(seen_calls[[1]]$level, 'county')

  # Nakuru (present in the mocked target but not in screened) is dropped
  expect_identical(sort(as.character(result$county)), c('Bomet', 'Kisumu'))
  expect_equal(result$target[result$county == 'Bomet'], 1200)
  expect_equal(result$target[result$county == 'Kisumu'], 2400)
  expect_false(anyNA(result$coverage))
})

test_that("summarise_cervical_screening derives a separate target per year when year is named in .by", {
  mk <- function(elements, values, county, year) {
    tibble::tibble(
      country = 'Kenya', county = county, subcounty = 'Sub A', ward = 'Ward 1', facility = 'Facility A',
      period = as.Date(sprintf('%d-01-01', year)), year = year,
      month = factor('January', levels = month.name, ordered = TRUE),
      age_group = '25-49', element = elements, value = values
    )
  }

  bundle <- list(
    target = NULL,
    screened = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10), 'Bomet', 2025),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(70, 35, 12), 'Bomet', 2026)
    ),
    positive = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1), 'Bomet', 2025),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(7, 3, 1), 'Bomet', 2026)
    ),
    treated = dplyr::bind_rows(
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1), 'Bomet', 2025),
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1), 'Bomet', 2026)
    )
  )

  testthat::local_mocked_bindings(
    get_cervical_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', county = 'Bomet', target = if (year == 2025) 1200 else 1500)
    },
    .package = 'cancerscreening'
  )

  result <- summarise_cervical_screening(bundle, .by = c(county, year, month))

  expect_equal(result$target[result$year == 2025], 1200)
  expect_equal(result$target[result$year == 2026], 1500)
})

test_that("summarise_cervical_screening does not derive a target when .by keeps subcounty/ward/facility grouping", {
  mk <- function(elements, values) {
    tibble::tibble(
      country = 'Kenya', county = 'Bomet', subcounty = 'Sub A', ward = 'Ward 1', facility = 'Facility A',
      period = as.Date('2025-01-01'), year = 2025, month = factor('January', levels = month.name, ordered = TRUE),
      age_group = '25-49', element = elements, value = values
    )
  }

  bundle <- list(
    target = NULL,
    screened = mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10)),
    positive = mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1)),
    treated = mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1))
  )

  testthat::local_mocked_bindings(
    get_cervical_target_population = function(...) stop('should not be called'),
    .package = 'cancerscreening'
  )

  result <- summarise_cervical_screening(bundle, .by = c(county, subcounty, year, month))

  expect_false('target' %in% names(result))
  expect_false('coverage' %in% names(result))
})

test_that("summarise_cervical_screening's .filter restricts screened/positive/treated before aggregating", {
  mk <- function(elements, values, facility, ward, subcounty, county) {
    tibble::tibble(
      country = 'Kenya', county = county, subcounty = subcounty, ward = ward, facility = facility,
      period = as.Date('2025-01-01'), year = 2025, month = factor('January', levels = month.name, ordered = TRUE),
      age_group = '25-49', element = elements, value = values
    )
  }

  bundle <- list(
    target = NULL,
    screened = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(40, 20, 5), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    ),
    positive = dplyr::bind_rows(
      mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('VIA', 'HPV', 'Pap Smear'), c(4, 2, 1), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    ),
    treated = dplyr::bind_rows(
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1), 'Facility A', 'Ward 1', 'Sub A', 'Bomet'),
      mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(2, 1, 1, 0), 'Facility B', 'Ward 2', 'Sub A', 'Bomet')
    )
  )

  restricted <- summarise_cervical_screening(bundle, .by = c(county, subcounty, year, month), .filter = ward == 'Ward 1')

  expect_identical(nrow(restricted), 1L)
  expect_equal(restricted$total_screened, 100)  # Facility A only: 60 + 30 + 10
})

test_that("summarise_cervical_screening's .filter defaults to NULL, applying no filter", {
  bundle <- mk_bundle()
  result <- summarise_cervical_screening(bundle)
  expect_equal(result$total_screened, 300)
})

test_that("summarise_cervical_screening collapses a county-level target to country when .by asks for country alone", {
  fake_target <- tibble::tibble(country = 'Kenya', county = factor(c('Bomet', 'Kisumu')), target = c(1200, 2400))

  mk <- function(elements, values, counties = c('Bomet', 'Kisumu')) {
    tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '25-49',
      element = rep(elements, times = length(counties)), value = values
    )
  }

  bundle <- list(
    target = fake_target,
    screened = mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10, 120, 60, 20)),
    positive = mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1, 12, 6, 2)),
    treated = mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1, 6, 2, 2, 2))
  )

  # naming only 'country' in .by collapses the county-level target/result to
  # a single national row, summing the target rather than leaving it at the
  # county-level target's own granularity
  result <- summarise_cervical_screening(bundle, .by = country)

  expect_identical(nrow(result), 1L)
  expect_false('county' %in% names(result))
  expect_identical(result$target, 3600)
  expect_identical(result$total_screened, 300)
})

test_that("summarise_cervical_screening infers national when .by names no organisation unit column, unlike .by = NULL", {
  fake_target <- tibble::tibble(country = 'Kenya', county = factor(c('Bomet', 'Kisumu')), target = c(1200, 2400))

  mk <- function(elements, values, counties = c('Bomet', 'Kisumu')) {
    tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '25-49',
      element = rep(elements, times = length(counties)), value = values
    )
  }

  bundle <- list(
    target = fake_target,
    screened = mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10, 120, 60, 20)),
    positive = mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1, 12, 6, 2)),
    treated = mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1, 6, 2, 2, 2))
  )

  # .by = NULL (the default) keeps the full fetched granularity: one row per county
  by_null <- summarise_cervical_screening(bundle)
  expect_identical(nrow(by_null), 2L)
  expect_true('county' %in% names(by_null))

  # .by = year names no organisation unit column at all, so it rolls all
  # the way up to a single national total instead -- and, since .by
  # includes year, the target is re-derived per year rather than reusing
  # the pre-fetched (county-level, single-year-snapshot) fake_target
  testthat::local_mocked_bindings(
    get_cervical_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = 3600)
    },
    .package = 'cancerscreening'
  )

  by_year <- summarise_cervical_screening(bundle, .by = year)
  expect_identical(nrow(by_year), 1L)
  expect_false('county' %in% names(by_year))
  expect_identical(by_year$target, 3600)
  expect_identical(by_year$total_screened, 300)
})

test_that("summarise_cervical_screening still keeps the county-level target when .by includes county", {
  fake_target <- tibble::tibble(country = 'Kenya', county = factor(c('Bomet', 'Kisumu')), target = c(1200, 2400))

  mk <- function(elements, values, counties = c('Bomet', 'Kisumu')) {
    tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '25-49',
      element = rep(elements, times = length(counties)), value = values
    )
  }

  bundle <- list(
    target = fake_target,
    screened = mk(c('VIA', 'HPV', 'Pap Smear'), c(60, 30, 10, 120, 60, 20)),
    positive = mk(c('VIA', 'HPV', 'Pap Smear'), c(6, 3, 1, 12, 6, 2)),
    treated = mk(c('Thermoablation', 'Cryotherapy', 'LEEP', 'Other'), c(3, 1, 1, 1, 6, 2, 2, 2))
  )

  result <- summarise_cervical_screening(bundle, .by = county)

  expect_identical(nrow(result), 2L)
  expect_true('county' %in% names(result))
  expect_false(anyNA(result$target))
})

