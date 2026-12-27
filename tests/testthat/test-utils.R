mk_org_data <- function(level) {
  # A real KHIS response only includes organisation unit columns up to the
  # requested level, so build the fixture the same way.
  cols <- list(kenya = 'Kenya')
  if (level >= 2) cols$county <- 'Embu County'
  if (level >= 3) cols$sub_county <- 'Manyatta Sub County'
  if (level >= 4) cols$county_assembly_ward <- 'Kirimari Ward'
  if (level == 5) cols$health_facility <- 'Embu Level 5'
  cols$value <- 1
  tibble::as_tibble(cols)
}

test_that("strip_organisation_suffix renames and strips suffixes per level", {
  level1 <- cancerscreening:::strip_organisation_suffix(mk_org_data(1), 1)
  expect_identical(level1$country, 'Kenya')
  expect_false('county' %in% names(level1))

  level2 <- cancerscreening:::strip_organisation_suffix(mk_org_data(2), 2)
  expect_identical(level2$country, 'Kenya')
  expect_identical(level2$county, 'Embu')

  level3 <- cancerscreening:::strip_organisation_suffix(mk_org_data(3), 3)
  expect_identical(level3$county, 'Embu')
  expect_identical(level3$subcounty, 'Manyatta')
  expect_false('sub_county' %in% names(level3))

  level4 <- cancerscreening:::strip_organisation_suffix(mk_org_data(4), 4)
  expect_identical(level4$subcounty, 'Manyatta')
  expect_identical(level4$ward, 'Kirimari')
  expect_false('county_assembly_ward' %in% names(level4))

  level5 <- cancerscreening:::strip_organisation_suffix(mk_org_data(5), 5)
  expect_identical(level5$ward, 'Kirimari')
  expect_identical(level5$facility, 'Embu Level 5')
  expect_false('health_facility' %in% names(level5))
})

test_that("add_fiscal_year computes quarter and July-June fiscal year", {
  periods <- as.Date(c('2024-01-15', '2024-07-15', '2024-12-15', '2023-06-30', '2025-06-30'))
  result <- cancerscreening:::add_fiscal_year(tibble::tibble(period = periods))

  expect_identical(names(result), c('period', 'quarter', 'fiscal_year'))
  expect_identical(as.character(result$quarter), c('Q3', 'Q1', 'Q2', 'Q4', 'Q4'))
  expect_identical(
    as.character(result$fiscal_year),
    c('2023/2024', '2024/2025', '2024/2025', '2022/2023', '2024/2025')
  )
})

test_that("add_fiscal_year respects a custom fiscal_start", {
  periods <- as.Date(c('2024-01-15', '2024-04-15'))
  result <- cancerscreening:::add_fiscal_year(tibble::tibble(period = periods), fiscal_start = 1)

  expect_identical(as.character(result$quarter), c('Q1', 'Q2'))
  expect_identical(as.character(result$fiscal_year), c('2023/2024', '2023/2024'))
})

test_that(".align_county_to_khis aligns kpp2019's hyphenated names to KHIS's spacing", {
  county <- c('Elgeyo-Marakwet', 'Taita-Taveta', 'Tharaka-Nithi', 'Trans-Nzoia', 'Bomet')
  khis_county <- c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Bomet', 'Kisumu')

  aligned <- cancerscreening:::.align_county_to_khis(county, khis_county)

  expect_identical(aligned, c('Elgeyo Marakwet', 'Taita Taveta', 'Tharaka Nithi', 'Trans Nzoia', 'Bomet'))
})

test_that(".align_county_to_khis aligns kpp2019's 'Nairobi City' to KHIS's 'Nairobi'", {
  aligned <- cancerscreening:::.align_county_to_khis('Nairobi City', c('Nairobi', 'Bomet'))
  expect_identical(aligned, 'Nairobi')
})

test_that(".align_county_to_khis leaves a county with no match in khis_county unchanged", {
  aligned <- cancerscreening:::.align_county_to_khis('Bomet', c('Kisumu', 'Nakuru'))
  expect_identical(aligned, 'Bomet')
})

test_that(".single_data_year returns the year when every piece covers exactly one", {
  data <- list(
    a = tibble::tibble(period = as.Date(c('2025-01-01', '2025-06-01'))),
    b = tibble::tibble(period = as.Date('2025-11-01'))
  )
  expect_identical(cancerscreening:::.single_data_year(data, c('a', 'b')), 2025)
})

test_that(".single_data_year returns NULL when the data spans more than one year", {
  data <- list(a = tibble::tibble(period = as.Date(c('2024-12-01', '2025-01-01'))))
  expect_null(cancerscreening:::.single_data_year(data, 'a'))
})

test_that(".new_screening_data classes a list and records a level attribute", {
  data <- cancerscreening:::.new_screening_data(list(a = 1), 'county')

  expect_identical(class(data), c('cancerscreening_screening_data', 'list'))
  expect_identical(attr(data, 'level'), 'county')
})

test_that(".new_screening_summary classes a tibble via new_tibble, with level and year attributes", {
  summary <- tibble::tibble(county = 'Bomet', total_screened = 100)
  data <- cancerscreening:::.new_screening_data(list(), 'county')

  result <- cancerscreening:::.new_screening_summary(summary, data, c('country', 'county'), 2025)

  expect_identical(class(result), c('cancerscreening_summary', 'tbl_df', 'tbl', 'data.frame'))
  expect_identical(attr(result, 'level'), 'county')
  expect_identical(attr(result, 'year'), 2025)
})

test_that(".new_screening_summary falls back to the finest group_keys when data has no level attribute", {
  summary <- tibble::tibble(county = 'Bomet', total_screened = 100)

  result <- cancerscreening:::.new_screening_summary(summary, list(), c('country', 'county'), NULL)

  expect_identical(attr(result, 'level'), 'county')
})
