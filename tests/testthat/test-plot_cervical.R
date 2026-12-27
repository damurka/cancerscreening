mk_national <- function() {
  tibble::tibble(
    year = 2023:2025,
    target = 1000,
    total_screened = c(300, 400, 500),
    coverage = c(0.3, 0.4, 0.5),
    via_prop = c(0.6, 0.55, 0.5),
    hpv_prop = c(0.3, 0.33, 0.36),
    pap_prop = c(0.1, 0.12, 0.14),
    via_positivity = c(0.09, 0.085, 0.08),
    hpv_positivity = c(0.16, 0.15, 0.14),
    pap_positivity = c(0.03, 0.029, 0.028),
    treatment_rate = c(0.6, 0.7, 0.8),
    total_treated = c(150, 210, 320)
  )
}

mk_county <- function() {
  tibble::tibble(
    county = c('Bomet', 'Kisumu', 'Nakuru'),
    target = c(1000, 2000, 1500),
    coverage = c(0.85, 0.55, 0.25)
  )
}

mk_county_treatment <- function() {
  tibble::tibble(
    county = c('Bomet', 'Kisumu', 'Nakuru'),
    total_treated = c(90, 55, 25),
    treatment_rate = c(0.95, 0.75, 0.50)
  )
}

mk_month <- function() {
  tibble::tibble(
    month = factor(month.name[1:3], levels = month.name, ordered = TRUE),
    target = 1000,
    total_screened = c(80, 90, 100),
    coverage = c(0.08, 0.09, 0.10),
    via_prop = c(0.6, 0.55, 0.5),
    hpv_prop = c(0.3, 0.33, 0.36),
    pap_prop = c(0.1, 0.12, 0.14),
    via_positivity = c(0.09, 0.085, 0.08),
    hpv_positivity = c(0.16, 0.15, 0.14),
    pap_positivity = c(0.03, 0.029, 0.028),
    treatment_rate = c(0.6, 0.7, 0.8),
    total_treated = c(50, 60, 70)
  )
}

mk_facility <- function() {
  # the shape of summarise_cervical_screening() output fetched at
  # level = 'facility' -- no target/coverage, since kpp2019 has no
  # facility-level population
  tibble::tibble(
    country = 'Kenya', county = 'Vihiga', year = 2026,
    month = factor(month.name[1:3], levels = month.name, ordered = TRUE),
    total_screened = c(100, 120, 90),
    via_prop = c(0.6, 0.58, 0.55), hpv_prop = c(0.3, 0.33, 0.33), pap_prop = c(0.1, 0.08, 0.11),
    via_positivity = c(0.1, 0.1, 0.1), hpv_positivity = c(0.17, 0.15, 0.17), pap_positivity = c(0.1, 0.1, 0.1),
    total_treated = c(5, 6, 4), treatment_rate = c(0.83, 0.86, 0.8)
  )
}

test_that("plot_cervical_positivity, plot_cervical_method_mix and plot_cervical_treatment_rate work without a coverage column", {
  data <- mk_facility()

  expect_s3_class(plot_cervical_positivity(data), 'ggplot')
  expect_s3_class(plot_cervical_method_mix(data), 'ggplot')
  expect_s3_class(plot_cervical_treatment_rate(data), 'ggplot')
})

test_that("plot_cervical_trend returns a ggplot combining bars and a line", {
  p <- plot_cervical_trend(mk_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
})

test_that("plot_cervical_trend compresses bars into a band below the coverage line", {
  data <- mk_national()
  p <- plot_cervical_trend(data)

  col_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  line_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomLine')

  bar_y <- ggplot2::layer_data(p, col_layer)$y
  line_y <- ggplot2::layer_data(p, line_layer)$y

  # coverage is plotted on its own raw (0-1) scale
  expect_equal(sort(line_y), sort(data$coverage))
  # bars are scaled down, capped to bar_height (default 0.4) of the 0-target axis
  y_max <- max(c(data$coverage, 0.70))
  expect_true(max(bar_y) < max(data$total_screened))
  expect_equal(max(bar_y), y_max * 0.4)
  # every bar stays below every coverage point, so the line reads clearly above them
  expect_true(all(bar_y <= min(line_y) + 1e-9))
})

test_that("plot_cervical_trend labels each bar with its screened count, centered in the bar", {
  data <- mk_national()
  p <- plot_cervical_trend(data)

  col_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  text_layer <- which(vapply(p$layers, function(l) inherits(l$geom, 'GeomText'), logical(1)))

  bar_y <- ggplot2::layer_data(p, col_layer)$y
  label_data <- ggplot2::layer_data(p, text_layer)

  expect_setequal(label_data$label, scales::label_comma()(data$total_screened))
  # labels sit at half the bar height (centered), not above the bar
  expect_equal(sort(label_data$y), sort(bar_y / 2))
})

test_that("plot_cervical_trend never lets a bar exceed the target reference line", {
  # tallest bar deliberately paired with a low-coverage period, the exact
  # shape of data that produced a misleadingly bar-above-target chart before
  data <- tibble::tibble(
    year = 2020:2025,
    total_screened = c(114213, 537576, 434889, 749336, 694751, 344395),
    coverage = c(0.19, 0.30, 0.24, 0.42, 0.39, 0.39)
  )

  p <- plot_cervical_trend(data, target = 0.70)

  col_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  bar_data <- ggplot2::layer_data(p, col_layer)

  # bars are positioned by x (factor(year)); match each bar back to its
  # period by that x position rather than assuming row order is preserved
  bar_by_year <- setNames(bar_data$y, levels(factor(data$year))[bar_data$x])

  expect_true(max(bar_by_year) < 0.70)
  # each bar stays below its OWN period's coverage point -- not just below
  # the target line -- so the line always reads above the bars
  for (i in seq_len(nrow(data))) {
    expect_lte(bar_by_year[[as.character(data$year[i])]], data$coverage[i])
  }
})

test_that("plot_cervical_trend draws the target reference line at the requested value", {
  p_default <- plot_cervical_trend(mk_national())
  p_custom <- plot_cervical_trend(mk_national(), target = 0.5)

  hline_default_idx <- which(vapply(p_default$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))
  hline_custom_idx <- which(vapply(p_custom$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))

  expect_equal(unique(ggplot2::layer_data(p_default, hline_default_idx)$yintercept), 0.70)
  expect_equal(unique(ggplot2::layer_data(p_custom, hline_custom_idx)$yintercept), 0.5)
})

test_that("plot_cervical_trend errors without a period column", {
  expect_error(plot_cervical_trend(mk_county()), 'period column')
})

test_that("plot_cervical_trend gives an actionable error when data has no coverage column", {
  expect_error(plot_cervical_trend(mk_facility()), 'coverage')
})

test_that(".require_coverage_col is silent when coverage is present, and errors otherwise", {
  expect_null(cancerscreening:::.require_coverage_col(tibble::tibble(coverage = 0.5)))
  expect_error(cancerscreening:::.require_coverage_col(tibble::tibble(total_screened = 100)), 'coverage')
})

test_that("plot_cervical_trend uses month, not year, when both are present", {
  data <- tibble::tibble(
    year = rep(2025, 12),
    month = factor(month.name, levels = month.name, ordered = TRUE),
    target = 1200,
    total_screened = 100,
    coverage = 0.1
  )

  p <- plot_cervical_trend(data)

  expect_identical(nrow(p$data), 12L)
  expect_identical(levels(p$data$month), month.name)
})

test_that("plot_cervical_trend drops rows with a missing period value, with a warning", {
  data <- tibble::tibble(
    year = c(2023, 2024, NA),
    target = 1000,
    total_screened = c(300, 400, 50),
    coverage = c(0.3, 0.4, 0.05)
  )

  expect_warning(p <- plot_cervical_trend(data), 'missing')
  expect_identical(nrow(p$data), 2L)
})

test_that("plot_cervical_county_coverage assigns tiers correctly", {
  p <- plot_cervical_county_coverage(mk_county())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')       # coverage 0.85
  expect_identical(tiers[['Kisumu']], 'Below target')   # coverage 0.55
  expect_identical(tiers[['Nakuru']], 'Far below target') # coverage 0.25
})

test_that("plot_cervical_county_coverage respects custom thresholds", {
  data <- mk_county()
  p_default <- plot_cervical_county_coverage(data)
  p_strict <- plot_cervical_county_coverage(data, green = 0.90, yellow = 0.60)

  expect_true(all(c('On target') %in% p_default$data$tier))
  expect_false(any(p_strict$data$tier == 'On target'))
})

test_that("plot_cervical_county_coverage errors without a county column", {
  expect_error(plot_cervical_county_coverage(mk_national()), 'county')
})

test_that("plot_cervical_county_coverage errors when data has no coverage column", {
  data <- tibble::tibble(county = c('Bomet', 'Kisumu', 'Nakuru'), target = c(1000, 2000, 1500))
  expect_error(plot_cervical_county_coverage(data), 'coverage')
})

test_that("plot_cervical_county_coverage shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_county(), year = 2024, coverage = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_county(), year = 2025, coverage = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_cervical_county_coverage(data)
  expect_identical(nrow(p_default$data), 3L)
  expect_equal(sort(p_default$data$coverage), c(0.40, 0.50, 0.60))

  p_2024 <- plot_cervical_county_coverage(data, year = 2024)
  expect_identical(nrow(p_2024$data), 3L)
  expect_equal(sort(p_2024$data$coverage), c(0.10, 0.20, 0.30))

  # no faceting -- a single panel either way
  expect_true(is.null(p_default$facet) || inherits(p_default$facet, 'FacetNull'))
})

test_that("plot_cervical_county_coverage errors on a year with no rows, and on year without a year column", {
  data <- dplyr::mutate(mk_county(), year = 2024)

  expect_error(plot_cervical_county_coverage(data, year = 1999), 'No rows')
  expect_error(plot_cervical_county_coverage(mk_county(), year = 2024), 'year')
})

test_that("plot_cervical_treatment_rate_by_county assigns tiers correctly", {
  p <- plot_cervical_treatment_rate_by_county(mk_county_treatment())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')         # treatment_rate 0.95
  expect_identical(tiers[['Kisumu']], 'Below target')     # treatment_rate 0.75
  expect_identical(tiers[['Nakuru']], 'Far below target') # treatment_rate 0.50
})

test_that("plot_cervical_treatment_rate_by_county respects custom thresholds", {
  data <- mk_county_treatment()
  p_default <- plot_cervical_treatment_rate_by_county(data)
  p_strict <- plot_cervical_treatment_rate_by_county(data, green = 0.99, yellow = 0.96)

  expect_true(all(c('On target') %in% p_default$data$tier))
  expect_false(any(p_strict$data$tier == 'On target'))
})

test_that("plot_cervical_treatment_rate_by_county errors without a county column", {
  expect_error(plot_cervical_treatment_rate_by_county(mk_national()), 'county')
})

test_that("plot_cervical_treatment_rate_by_county errors when data has no treatment_rate column", {
  data <- tibble::tibble(county = c('Bomet', 'Kisumu', 'Nakuru'), total_treated = c(90, 55, 25))
  expect_error(plot_cervical_treatment_rate_by_county(data), 'treatment_rate')
})

test_that("plot_cervical_treatment_rate_by_county works without a coverage column (treatment_rate needs no target population)", {
  data <- dplyr::mutate(mk_county_treatment(), subcounty = c('Sub A', 'Sub B', 'Sub C'))
  expect_false('coverage' %in% names(data))
  p <- plot_cervical_treatment_rate_by_county(data)
  expect_s3_class(p, 'ggplot')
})

test_that("plot_cervical_treatment_rate_by_county shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_county_treatment(), year = 2024, treatment_rate = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_county_treatment(), year = 2025, treatment_rate = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_cervical_treatment_rate_by_county(data)
  expect_identical(nrow(p_default$data), 3L)
  expect_equal(sort(p_default$data$treatment_rate), c(0.40, 0.50, 0.60))

  p_2024 <- plot_cervical_treatment_rate_by_county(data, year = 2024)
  expect_identical(nrow(p_2024$data), 3L)
  expect_equal(sort(p_2024$data$treatment_rate), c(0.10, 0.20, 0.30))
})

test_that("plot_cervical_treatment_rate_by_county errors on a year with no rows, and on year without a year column", {
  data <- dplyr::mutate(mk_county_treatment(), year = 2024)

  expect_error(plot_cervical_treatment_rate_by_county(data, year = 1999), 'No rows')
  expect_error(plot_cervical_treatment_rate_by_county(mk_county_treatment(), year = 2024), 'year')
})

test_that("plot_cervical_method_mix returns a 100% stacked bar", {
  p <- plot_cervical_method_mix(mk_national())

  expect_s3_class(p, 'ggplot')
  expect_identical(unique(p$data$method), factor(c('VIA', 'HPV', 'Pap Smear'), levels = c('VIA', 'HPV', 'Pap Smear')))
  # proportions within each year should sum to 1
  totals <- dplyr::summarise(p$data, total = sum(prop), .by = year)
  expect_equal(totals$total, rep(1, nrow(totals)))
})

test_that("plot_cervical_positivity returns a line chart with one line per method", {
  p <- plot_cervical_positivity(mk_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomLine' %in% geoms)
  expect_identical(nlevels(p$data$method), 3L)
})

test_that("plot_cervical_positivity connects points into one line per method, even when period is a discrete column", {
  # month is a factor (discrete), like coverage/coverage-summary output at
  # .by = month -- ggplot2's default grouping is the interaction of ALL
  # discrete aesthetics including x, so without an explicit `group`, every
  # (month, method) combination becomes its own one-point group and no line
  # segments are drawn at all, even though the GeomLine layer is present
  p <- plot_cervical_positivity(mk_month())

  line_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomLine')
  built <- ggplot2::layer_data(p, line_layer)

  # one group per method (3), not one group per (month, method) row (9)
  expect_identical(length(unique(built$group)), 3L)
})

test_that("plot_cervical_treatment_rate returns a ggplot combining bars and a line", {
  p <- plot_cervical_treatment_rate(mk_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
  expect_true('GeomLabel' %in% geoms)
})

test_that("plot_cervical_treatment_rate draws the 90% target line by default", {
  p <- plot_cervical_treatment_rate(mk_national())

  hline_idx <- which(vapply(p$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))
  expect_equal(unique(ggplot2::layer_data(p, hline_idx)$yintercept), 0.90)
})

test_that("plot_cervical_treatment_rate uses a different colour pair from plot_cervical_trend", {
  data <- mk_national()
  p_treatment <- plot_cervical_treatment_rate(data)
  p_trend <- plot_cervical_trend(data)

  col_layer_treatment <- which(vapply(p_treatment$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  col_layer_trend <- which(vapply(p_trend$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')

  bar_fill_treatment <- unique(ggplot2::layer_data(p_treatment, col_layer_treatment)$fill)
  bar_fill_trend <- unique(ggplot2::layer_data(p_trend, col_layer_trend)$fill)

  expect_false(bar_fill_treatment == bar_fill_trend)
})

test_that("plot_cervical_treatment_rate compresses bars into a band below the treatment rate line", {
  data <- mk_national()
  p <- plot_cervical_treatment_rate(data)

  col_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  line_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomLine')

  bar_y <- ggplot2::layer_data(p, col_layer)$y
  line_y <- ggplot2::layer_data(p, line_layer)$y

  expect_equal(sort(line_y), sort(data$treatment_rate))
  y_max <- max(c(data$treatment_rate, 0.90))
  expect_true(max(bar_y) < max(data$total_treated))
  expect_equal(max(bar_y), y_max * 0.4)
  expect_true(all(bar_y <= min(line_y) + 1e-9))
})

test_that(".period_title_suffix appends the year for month-level data with a year column", {
  data <- dplyr::mutate(mk_month(), year = 2025)
  expect_identical(cancerscreening:::.period_title_suffix(data, 'month'), ' (2025)')
})

test_that(".period_title_suffix appends the year for month-level data via a year attribute, when there is no year column", {
  data <- mk_month()
  attr(data, 'year') <- 2025
  expect_identical(cancerscreening:::.period_title_suffix(data, 'month'), ' (2025)')
})

test_that(".period_title_suffix is empty when month data spans more than one year", {
  data <- dplyr::mutate(mk_month(), year = c(2024, 2025, 2025))
  expect_identical(cancerscreening:::.period_title_suffix(data, 'month'), '')
})

test_that(".period_title_suffix is empty when there is no year column or attribute", {
  expect_identical(cancerscreening:::.period_title_suffix(mk_month(), 'month'), '')
})

test_that(".period_title_suffix is empty for a non-month period, even with a single year", {
  data <- dplyr::mutate(mk_national(), year = 2025)
  expect_identical(cancerscreening:::.period_title_suffix(data, 'year'), '')
})

test_that("plot_cervical_trend puts the year in the title for single-year month data", {
  data <- mk_month()
  attr(data, 'year') <- 2025
  p <- plot_cervical_trend(data)
  expect_identical(as.character(p$labels$title), 'Cervical cancer screening: coverage (2025)')
})

test_that("plot_cervical_trend has no year in the title for multi-year data", {
  p <- plot_cervical_trend(mk_national())
  expect_identical(as.character(p$labels$title), 'Cervical cancer screening: coverage')
})

test_that(".place_title_suffix names the finest organisation unit column with a single value", {
  data <- tibble::tibble(country = 'Kenya', county = 'Bomet')
  expect_identical(cancerscreening:::.place_title_suffix(data), ' -- Bomet')

  data <- tibble::tibble(country = 'Kenya', county = 'Bomet', subcounty = 'Bomet Central')
  expect_identical(cancerscreening:::.place_title_suffix(data), ' -- Bomet Central')
})

test_that(".place_title_suffix skips a column with more than one value in favour of a coarser one", {
  # two facilities, but both in the same subcounty -- should name the subcounty
  data <- tibble::tibble(
    country = 'Kenya', county = 'Vihiga', subcounty = 'Hamisi',
    facility = c('Facility A', 'Facility B')
  )
  expect_identical(cancerscreening:::.place_title_suffix(data), ' -- Hamisi')
})

test_that(".place_title_suffix falls back to country when nothing finer is single-valued", {
  data <- tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'))
  expect_identical(cancerscreening:::.place_title_suffix(data), ' -- Kenya')
})

test_that(".place_title_suffix is empty when data has no organisation unit columns at all", {
  expect_identical(cancerscreening:::.place_title_suffix(tibble::tibble(year = 2025)), '')
})

test_that("plot_cervical_trend puts the place in the title for single-county data", {
  data <- dplyr::mutate(mk_national(), county = 'Bomet')
  p <- plot_cervical_trend(data)
  expect_identical(as.character(p$labels$title), 'Cervical cancer screening: coverage -- Bomet')
})

test_that("plot_cervical_trend puts both place and year in the title for single-county, single-year month data", {
  data <- mk_month()
  data$county <- 'Bomet'
  attr(data, 'year') <- 2025
  p <- plot_cervical_trend(data)
  expect_identical(as.character(p$labels$title), 'Cervical cancer screening: coverage -- Bomet (2025)')
})

test_that("plot_cervical_trend errors when data covers more than one county, instead of silently mislabelling it", {
  # each row is a DIFFERENT county's own year, not one county across years --
  # bars would silently stack and the coverage line would jump between
  # counties if this were allowed through
  data <- dplyr::mutate(mk_national(), country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'))
  expect_error(plot_cervical_trend(data), 'county')
})

test_that(".require_single_entity is silent when no organisation unit column varies", {
  expect_null(cancerscreening:::.require_single_entity(tibble::tibble(country = 'Kenya', year = 2023:2025)))
  expect_null(cancerscreening:::.require_single_entity(tibble::tibble(county = 'Bomet', year = 2023:2025)))
  # no organisation unit column at all is not an error either
  expect_null(cancerscreening:::.require_single_entity(tibble::tibble(year = 2023:2025)))
})

test_that(".require_single_entity errors on the finest varying organisation unit column", {
  data <- tibble::tibble(country = 'Kenya', county = c('Bomet', 'Kisumu'), subcounty = 'Sub A')
  expect_error(cancerscreening:::.require_single_entity(data), 'county')

  data <- tibble::tibble(country = 'Kenya', county = 'Bomet', subcounty = c('Sub A', 'Sub B'))
  expect_error(cancerscreening:::.require_single_entity(data), 'subcounty')
})

test_that(".require_single_entity does not flag month legitimately repeating across years for one place", {
  # documented caveat of .detect_period_col(): month alone can repeat across
  # years for a SINGLE entity -- that is not the "multiple entities" problem
  # this guard is meant to catch
  data <- tibble::tibble(
    country = 'Kenya', county = 'Bomet',
    year = c(2024, 2024, 2025, 2025),
    month = factor(c('January', 'February', 'January', 'February'), levels = month.name, ordered = TRUE)
  )
  expect_null(cancerscreening:::.require_single_entity(data))
})

test_that("plot_cervical_positivity, plot_cervical_method_mix and plot_cervical_treatment_rate error on multi-county data", {
  data <- dplyr::mutate(mk_national(), country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru'))

  expect_error(plot_cervical_positivity(data), 'county')
  expect_error(plot_cervical_method_mix(data), 'county')
  expect_error(plot_cervical_treatment_rate(data), 'county')
})
