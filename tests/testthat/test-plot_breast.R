mk_breast_national <- function() {
  tibble::tibble(
    year = 2021:2025,
    cbe_target = 100000,
    cbe_screened = c(4000, 9000, 16000, 28000, 45000),
    cbe_coverage = c(0.40, 0.60, 0.85, 1.00, 1.10),
    cbe_abnormal_rate = c(0.050, 0.060, 0.055, 0.050, 0.048),
    mammogram_target = 60000,
    mammogram_screened = c(2000, 4000, 7000, 12000, 20000),
    mammogram_coverage = c(0.30, 0.45, 0.60, 0.75, 0.90),
    mammogram_abnormal_rate = c(0.080, 0.075, 0.070, 0.065, 0.060)
  )
}

mk_breast_county <- function() {
  tibble::tibble(
    county = c('Bomet', 'Kisumu', 'Nakuru'),
    cbe_coverage = c(1.20, 0.60, 0.30),
    mammogram_coverage = c(1.10, 0.55, 0.20)
  )
}

test_that("plot_breast_cbe_trend returns a ggplot combining bars and a line", {
  p <- plot_breast_cbe_trend(mk_breast_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
})

test_that("plot_breast_cbe_trend draws the target reference line at 1 (100%) by default", {
  p <- plot_breast_cbe_trend(mk_breast_national())
  hline_idx <- which(vapply(p$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))
  expect_equal(unique(ggplot2::layer_data(p, hline_idx)$yintercept), 1)
})

test_that("plot_breast_cbe_trend errors without a cbe_coverage column", {
  data <- dplyr::select(mk_breast_national(), -cbe_coverage)
  expect_error(plot_breast_cbe_trend(data), 'cbe_coverage')
})

test_that("plot_breast_cbe_trend errors on multi-county data", {
  data <- dplyr::mutate(mk_breast_national(), country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru', 'Bomet', 'Kisumu'))
  expect_error(plot_breast_cbe_trend(data), 'county')
})

test_that("plot_breast_cbe_county_coverage assigns tiers correctly", {
  p <- plot_breast_cbe_county_coverage(mk_breast_county())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')         # cbe_coverage 1.20
  expect_identical(tiers[['Kisumu']], 'Below target')     # cbe_coverage 0.60
  expect_identical(tiers[['Nakuru']], 'Far below target') # cbe_coverage 0.30
})

test_that("plot_breast_cbe_county_coverage errors without a county column", {
  expect_error(plot_breast_cbe_county_coverage(mk_breast_national()), 'county')
})

test_that("plot_breast_cbe_county_coverage shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_breast_county(), year = 2024, cbe_coverage = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_breast_county(), year = 2025, cbe_coverage = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_breast_cbe_county_coverage(data)
  expect_equal(sort(p_default$data$cbe_coverage), c(0.40, 0.50, 0.60))

  p_2024 <- plot_breast_cbe_county_coverage(data, year = 2024)
  expect_equal(sort(p_2024$data$cbe_coverage), c(0.10, 0.20, 0.30))
})

test_that("plot_breast_cbe_county_coverage errors when no rows match year", {
  data <- dplyr::mutate(mk_breast_county(), year = 2024)
  expect_error(plot_breast_cbe_county_coverage(data, year = 2099), 'year')
})

test_that("plot_breast_cbe_county_coverage errors when year is given but there is no year column", {
  expect_error(plot_breast_cbe_county_coverage(mk_breast_county(), year = 2024), 'year')
})

test_that("plot_breast_mammogram_trend returns a ggplot combining bars and a line", {
  p <- plot_breast_mammogram_trend(mk_breast_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
})

test_that("plot_breast_mammogram_trend uses a different colour pair from plot_breast_cbe_trend", {
  data <- mk_breast_national()
  p_mammogram <- plot_breast_mammogram_trend(data)
  p_cbe <- plot_breast_cbe_trend(data)

  col_mammogram <- which(vapply(p_mammogram$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  col_cbe <- which(vapply(p_cbe$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')

  expect_false(
    unique(ggplot2::layer_data(p_mammogram, col_mammogram)$fill) ==
      unique(ggplot2::layer_data(p_cbe, col_cbe)$fill)
  )
})

test_that("plot_breast_mammogram_county_coverage assigns tiers correctly", {
  p <- plot_breast_mammogram_county_coverage(mk_breast_county())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')         # mammogram_coverage 1.10
  expect_identical(tiers[['Kisumu']], 'Below target')     # mammogram_coverage 0.55
  expect_identical(tiers[['Nakuru']], 'Far below target') # mammogram_coverage 0.20
})

test_that("plot_breast_mammogram_county_coverage shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_breast_county(), year = 2024, mammogram_coverage = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_breast_county(), year = 2025, mammogram_coverage = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_breast_mammogram_county_coverage(data)
  expect_equal(sort(p_default$data$mammogram_coverage), c(0.40, 0.50, 0.60))

  p_2024 <- plot_breast_mammogram_county_coverage(data, year = 2024)
  expect_equal(sort(p_2024$data$mammogram_coverage), c(0.10, 0.20, 0.30))
})

test_that("plot_breast_mammogram_county_coverage errors without a county column", {
  expect_error(plot_breast_mammogram_county_coverage(mk_breast_national()), 'county')
})

test_that("plot_breast_mammogram_county_coverage errors when no rows match year", {
  data <- dplyr::mutate(mk_breast_county(), year = 2024)
  expect_error(plot_breast_mammogram_county_coverage(data, year = 2099), 'year')
})

test_that("plot_breast_mammogram_county_coverage errors when year is given but there is no year column", {
  expect_error(plot_breast_mammogram_county_coverage(mk_breast_county(), year = 2024), 'year')
})

test_that("plot_breast_abnormal_rate returns a line chart with one line per method", {
  p <- plot_breast_abnormal_rate(mk_breast_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomLine' %in% geoms)
  expect_identical(nlevels(p$data$method), 2L)
  expect_identical(levels(p$data$method), c('CBE', 'Mammogram'))
})

test_that("plot_breast_abnormal_rate connects points into one line per method, even when period is discrete", {
  data <- tibble::tibble(
    month = factor(month.name[1:3], levels = month.name, ordered = TRUE),
    cbe_abnormal_rate = c(0.05, 0.06, 0.055),
    mammogram_abnormal_rate = c(0.08, 0.075, 0.07)
  )
  p <- plot_breast_abnormal_rate(data)

  line_layer <- which(vapply(p$layers, function(l) class(l$geom)[1], character(1)) == 'GeomLine')
  built <- ggplot2::layer_data(p, line_layer)
  expect_identical(length(unique(built$group)), 2L)
})
