mk_bundle <- function() {
  mk <- function(elements, values, extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', period = as.Date('2025-01-01'), fiscal_year = factor('2024/2025'),
      age_group = '40-55', element = elements, value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  list(
    cbe_target = tibble::tibble(country = 'Kenya', cbe_target = 1200),
    mammogram_target = tibble::tibble(country = 'Kenya', mammogram_target = 2400),
    cbe = mk(c('Normal', 'Abnormal'), c(90, 10)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6'), c(180, 12, 6, 2),
      extra = list(category = c('Normal', 'Abnormal', 'Abnormal', 'Abnormal'))
    )
  )
}

test_that("get_breast_screening_data fetches and bundles the four raw pieces", {
  seen <- list()

  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(year, level = c('country', 'county')) {
      seen$cbe_target_year <<- year
      tibble::tibble(country = 'Kenya', target = 1200)
    },
    get_breast_mammogram_target_population = function(year, level = c('country', 'county')) {
      seen$mammogram_target_year <<- year
      tibble::tibble(country = 'Kenya', target = 2400)
    },
    get_breast_cbe = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$cbe <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    get_breast_mammogram = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      seen$mammogram <<- TRUE
      tibble::tibble(country = 'Kenya')
    },
    .package = 'cancerscreening'
  )

  data <- get_breast_screening_data('2025-03-01', '2025-06-30')

  expect_setequal(names(data), c('cbe_target', 'mammogram_target', 'cbe', 'mammogram'))
  expect_identical(seen$cbe_target_year, 2025L)
  expect_identical(seen$mammogram_target_year, 2025L)
  expect_true(seen$cbe && seen$mammogram)
  # target columns already renamed to disambiguate cbe vs mammogram
  expect_true('cbe_target' %in% names(data$cbe_target))
  expect_true('mammogram_target' %in% names(data$mammogram_target))
})

test_that("get_breast_screening_data skips target population below county level", {
  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(...) stop('should not be called'),
    get_breast_mammogram_target_population = function(...) stop('should not be called'),
    get_breast_cbe = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      tibble::tibble(country = 'Kenya')
    },
    get_breast_mammogram = function(start_date, end_date = NULL, level = 'country', organisations = NULL, ...) {
      tibble::tibble(country = 'Kenya')
    },
    .package = 'cancerscreening'
  )

  data <- get_breast_screening_data('2025-03-01', '2025-06-30', level = 'facility')

  expect_null(data$cbe_target)
  expect_null(data$mammogram_target)
})

test_that("summarise_breast_screening reshapes an already-fetched bundle without any KHIS calls", {
  fetch_calls <- 0
  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_breast_mammogram_target_population = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_breast_cbe = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    get_breast_mammogram = function(...) { fetch_calls <<- fetch_calls + 1; stop('should not be called') },
    .package = 'cancerscreening'
  )

  bundle <- mk_bundle()

  no_by <- summarise_breast_screening(bundle)
  by_fiscal_year <- summarise_breast_screening(bundle, .by = fiscal_year)

  expect_equal(fetch_calls, 0)
  expect_false('fiscal_year' %in% names(no_by))
  expect_true('fiscal_year' %in% names(by_fiscal_year))
  expect_equal(no_by$cbe_screened, 100)
  expect_equal(no_by$mammogram_screened, 200)
})

test_that("summarise_breast_screening joins kpp2019 and KHIS county spellings that differ only in punctuation", {
  mk <- function(elements, values, extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', county = 'Trans Nzoia', period = as.Date('2025-01-01'),
      fiscal_year = factor('2024/2025'), age_group = '40-55', element = elements, value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  bundle <- list(
    cbe_target = tibble::tibble(country = 'Kenya', county = 'Trans-Nzoia', cbe_target = 1200),
    mammogram_target = tibble::tibble(country = 'Kenya', county = 'Trans-Nzoia', mammogram_target = 2400),
    cbe = mk(c('Normal', 'Abnormal'), c(90, 10)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6'), c(180, 12, 6, 2),
      extra = list(category = c('Normal', 'Abnormal', 'Abnormal', 'Abnormal'))
    )
  )

  result <- summarise_breast_screening(bundle)

  expect_identical(result$county, 'Trans Nzoia')
  expect_false(anyNA(result$cbe_target))
  expect_false(anyNA(result$mammogram_target))
})

test_that("summarise_breast_screening derives cbe_target/mammogram_target on the fly when .by re-aggregates facility data up to county", {
  mk <- function(elements, values, facility, county, extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', county = county, subcounty = 'Sub A', ward = 'Ward 1', facility = facility,
      period = as.Date('2025-01-01'), year = 2025, age_group = '40-55', element = elements, value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  bundle <- list(
    cbe_target = NULL,
    mammogram_target = NULL,
    cbe = dplyr::bind_rows(
      mk(c('Normal', 'Abnormal'), c(90, 10), 'Facility A', 'Bomet'),
      mk(c('Normal', 'Abnormal'), c(45, 5), 'Facility C', 'Kisumu')
    ),
    mammogram = dplyr::bind_rows(
      mk(c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6'), c(180, 12, 6, 2), 'Facility A', 'Bomet',
         extra = list(category = c('Normal', 'Abnormal', 'Abnormal', 'Abnormal'))),
      mk(c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6'), c(90, 6, 3, 1), 'Facility C', 'Kisumu',
         extra = list(category = c('Normal', 'Abnormal', 'Abnormal', 'Abnormal')))
    )
  )

  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'), target = c(1200, 2400, 1500))
    },
    get_breast_mammogram_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'), target = c(2400, 4800, 3000))
    },
    .package = 'cancerscreening'
  )

  result <- summarise_breast_screening(bundle, .by = c(county, year))

  expect_identical(sort(as.character(result$county)), c('Bomet', 'Kisumu'))
  expect_equal(result$cbe_target[result$county == 'Bomet'], 1200)
  expect_equal(result$mammogram_target[result$county == 'Kisumu'], 4800)
  expect_false(anyNA(result$cbe_coverage))
  expect_false(anyNA(result$mammogram_coverage))
})

test_that("summarise_breast_screening does not derive targets when .by keeps subcounty/ward/facility grouping", {
  mk <- function(elements, values, extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', county = 'Bomet', subcounty = 'Sub A', ward = 'Ward 1', facility = 'Facility A',
      period = as.Date('2025-01-01'), year = 2025, age_group = '40-55', element = elements, value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  bundle <- list(
    cbe_target = NULL,
    mammogram_target = NULL,
    cbe = mk(c('Normal', 'Abnormal'), c(90, 10)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 4', 'BIRADS 5', 'BIRADS 6'), c(180, 12, 6, 2),
      extra = list(category = c('Normal', 'Abnormal', 'Abnormal', 'Abnormal'))
    )
  )

  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(...) stop('should not be called'),
    get_breast_mammogram_target_population = function(...) stop('should not be called'),
    .package = 'cancerscreening'
  )

  result <- summarise_breast_screening(bundle, .by = c(county, subcounty, year))

  expect_false('cbe_target' %in% names(result))
  expect_false('mammogram_target' %in% names(result))
})

test_that("summarise_breast_screening collapses a county-level target to country when .by asks for country alone", {
  mk <- function(elements, values, counties = c('Bomet', 'Kisumu'), extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '40-55',
      element = rep(elements, times = length(counties)), value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  bundle <- list(
    cbe_target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), cbe_target = c(1200, 2400)),
    mammogram_target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), mammogram_target = c(2400, 4800)),
    cbe = mk(c('Normal', 'Abnormal'), c(90, 10, 180, 20)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 4'), c(90, 10, 180, 20),
      extra = list(category = rep(c('Normal', 'Abnormal'), 2))
    )
  )

  result <- summarise_breast_screening(bundle, .by = country)

  expect_identical(nrow(result), 1L)
  expect_false('county' %in% names(result))
  expect_identical(result$cbe_target, 3600)
  expect_identical(result$mammogram_target, 7200)
  expect_identical(result$cbe_screened, 300)
})

test_that("summarise_breast_screening infers national when .by names no organisation unit column, unlike .by = NULL", {
  mk <- function(elements, values, counties = c('Bomet', 'Kisumu'), extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', county = rep(counties, each = length(elements)),
      period = as.Date('2025-01-01'), year = 2025, age_group = '40-55',
      element = rep(elements, times = length(counties)), value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  bundle <- list(
    cbe_target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), cbe_target = c(1200, 2400)),
    mammogram_target = tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), mammogram_target = c(2400, 4800)),
    cbe = mk(c('Normal', 'Abnormal'), c(90, 10, 180, 20)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 4'), c(90, 10, 180, 20),
      extra = list(category = rep(c('Normal', 'Abnormal'), 2))
    )
  )

  # .by = NULL (the default) keeps the full fetched granularity: one row per county
  by_null <- summarise_breast_screening(bundle)
  expect_identical(nrow(by_null), 2L)
  expect_true('county' %in% names(by_null))

  # .by = year names no organisation unit column at all, so it rolls all
  # the way up to a single national total instead -- and, since .by
  # includes year, the target is re-derived per year rather than reusing
  # the pre-fetched (single-year-snapshot) bundle$cbe_target/mammogram_target
  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = 3600)
    },
    get_breast_mammogram_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = 7200)
    },
    .package = 'cancerscreening'
  )

  by_year <- summarise_breast_screening(bundle, .by = year)
  expect_identical(nrow(by_year), 1L)
  expect_false('county' %in% names(by_year))
  expect_identical(by_year$cbe_target, 3600)
  expect_identical(by_year$cbe_screened, 300)
})

test_that("summarise_breast_screening re-derives the target per year instead of broadcasting a pre-fetched single-year snapshot", {
  mk <- function(elements, values, years, extra = list()) {
    base <- tibble::tibble(
      country = 'Kenya', period = as.Date(paste0(years, '-01-01')), year = years,
      age_group = '40-55', element = elements, value = values
    )
    if (length(extra)) base <- dplyr::bind_cols(base, tibble::as_tibble(extra))
    base
  }

  # a pre-fetched target with no year column -- a single snapshot, exactly
  # like get_breast_screening_data() fetches it (anchored to start_date's year)
  bundle <- list(
    cbe_target = tibble::tibble(country = 'Kenya', cbe_target = 1200),
    mammogram_target = tibble::tibble(country = 'Kenya', mammogram_target = 2400),
    cbe = mk(c('Normal', 'Normal'), c(100, 300), c(2021, 2023)),
    mammogram = mk(
      c('BIRADS 0-3', 'BIRADS 0-3'), c(50, 150), c(2021, 2023),
      extra = list(category = c('Normal', 'Normal'))
    )
  )

  testthat::local_mocked_bindings(
    get_breast_cbe_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = if (year == 2021) 500000 else 1000000)
    },
    get_breast_mammogram_target_population = function(year, level = c('country', 'county')) {
      tibble::tibble(country = 'Kenya', target = if (year == 2021) 200000 else 400000)
    },
    .package = 'cancerscreening'
  )

  result <- summarise_breast_screening(bundle, .by = year)

  expect_identical(nrow(result), 2L)
  expect_identical(result$cbe_target[result$year == 2021], 500000)
  expect_identical(result$cbe_target[result$year == 2023], 1000000)
  expect_identical(result$mammogram_target[result$year == 2021], 200000)
  expect_identical(result$mammogram_target[result$year == 2023], 400000)
})

