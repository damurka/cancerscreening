mk_colorectal_national <- function() {
  tibble::tibble(
    year = 2021:2025,
    target = 80000,
    fobt_screened = c(3000, 7000, 12000, 22000, 35000),
    coverage = c(0.35, 0.55, 0.70, 0.90, 1.05),
    colonoscopy_total = c(200, 500, 900, 1600, 2500),
    colonoscopy_follow_up_rate = c(0.50, 0.60, 0.70, 0.80, 0.92)
  )
}

mk_colorectal_county <- function() {
  tibble::tibble(
    county = c('Bomet', 'Kisumu', 'Nakuru'),
    coverage = c(1.15, 0.60, 0.30),
    colonoscopy_follow_up_rate = c(0.95, 0.75, 0.35)
  )
}

test_that("plot_colorectal_fobt_trend returns a ggplot combining bars and a line", {
  p <- plot_colorectal_fobt_trend(mk_colorectal_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
})

test_that("plot_colorectal_fobt_trend draws the target reference line at 1 (100%) by default", {
  p <- plot_colorectal_fobt_trend(mk_colorectal_national())
  hline_idx <- which(vapply(p$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))
  expect_equal(unique(ggplot2::layer_data(p, hline_idx)$yintercept), 1)
})

test_that("plot_colorectal_fobt_trend errors without a coverage column", {
  data <- dplyr::select(mk_colorectal_national(), -coverage)
  expect_error(plot_colorectal_fobt_trend(data), 'coverage')
})

test_that("plot_colorectal_fobt_trend errors on multi-county data", {
  data <- dplyr::mutate(mk_colorectal_national(), country = 'Kenya', county = c('Bomet', 'Kisumu', 'Nakuru', 'Bomet', 'Kisumu'))
  expect_error(plot_colorectal_fobt_trend(data), 'county')
})

test_that("plot_colorectal_fobt_county_coverage assigns tiers correctly", {
  p <- plot_colorectal_fobt_county_coverage(mk_colorectal_county())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')         # coverage 1.15
  expect_identical(tiers[['Kisumu']], 'Below target')     # coverage 0.60
  expect_identical(tiers[['Nakuru']], 'Far below target') # coverage 0.30
})

test_that("plot_colorectal_fobt_county_coverage errors without a county column", {
  expect_error(plot_colorectal_fobt_county_coverage(mk_colorectal_national()), 'county')
})

test_that("plot_colorectal_fobt_county_coverage shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_colorectal_county(), year = 2024, coverage = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_colorectal_county(), year = 2025, coverage = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_colorectal_fobt_county_coverage(data)
  expect_equal(sort(p_default$data$coverage), c(0.40, 0.50, 0.60))

  p_2024 <- plot_colorectal_fobt_county_coverage(data, year = 2024)
  expect_equal(sort(p_2024$data$coverage), c(0.10, 0.20, 0.30))
})

test_that("plot_colorectal_fobt_county_coverage errors when no rows match year", {
  data <- dplyr::mutate(mk_colorectal_county(), year = 2024)
  expect_error(plot_colorectal_fobt_county_coverage(data, year = 2099), 'year')
})

test_that("plot_colorectal_fobt_county_coverage errors when year is given but there is no year column", {
  expect_error(plot_colorectal_fobt_county_coverage(mk_colorectal_county(), year = 2024), 'year')
})

test_that("plot_colorectal_colonoscopy_rate returns a ggplot combining bars and a line", {
  p <- plot_colorectal_colonoscopy_rate(mk_colorectal_national())

  expect_s3_class(p, 'ggplot')
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true('GeomCol' %in% geoms)
  expect_true('GeomLine' %in% geoms)
})

test_that("plot_colorectal_colonoscopy_rate draws the 90% target line by default", {
  p <- plot_colorectal_colonoscopy_rate(mk_colorectal_national())
  hline_idx <- which(vapply(p$layers, function(l) inherits(l$geom, 'GeomHline'), logical(1)))
  expect_equal(unique(ggplot2::layer_data(p, hline_idx)$yintercept), 0.90)
})

test_that("plot_colorectal_colonoscopy_rate works without a coverage column (needs no target population)", {
  data <- dplyr::select(mk_colorectal_national(), -target, -coverage)
  p <- plot_colorectal_colonoscopy_rate(data)
  expect_s3_class(p, 'ggplot')
})

test_that("plot_colorectal_colonoscopy_rate uses a different colour pair from plot_colorectal_fobt_trend", {
  data <- mk_colorectal_national()
  p_colonoscopy <- plot_colorectal_colonoscopy_rate(data)
  p_fobt <- plot_colorectal_fobt_trend(data)

  col_colonoscopy <- which(vapply(p_colonoscopy$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')
  col_fobt <- which(vapply(p_fobt$layers, function(l) class(l$geom)[1], character(1)) == 'GeomCol')

  expect_false(
    unique(ggplot2::layer_data(p_colonoscopy, col_colonoscopy)$fill) ==
      unique(ggplot2::layer_data(p_fobt, col_fobt)$fill)
  )
})

test_that("plot_colorectal_colonoscopy_rate_by_county assigns tiers correctly", {
  p <- plot_colorectal_colonoscopy_rate_by_county(mk_colorectal_county())

  expect_s3_class(p, 'ggplot')
  tiers <- setNames(as.character(p$data$tier), as.character(p$data$county))
  expect_identical(tiers[['Bomet']], 'On target')          # colonoscopy_follow_up_rate 0.95
  expect_identical(tiers[['Kisumu']], 'Below target')      # colonoscopy_follow_up_rate 0.75
  expect_identical(tiers[['Nakuru']], 'Far below target')  # colonoscopy_follow_up_rate 0.35
})

test_that("plot_colorectal_colonoscopy_rate_by_county works without a coverage column (needs no target population)", {
  data <- dplyr::select(mk_colorectal_county(), -coverage)
  p <- plot_colorectal_colonoscopy_rate_by_county(data)
  expect_s3_class(p, 'ggplot')
})

test_that("plot_colorectal_colonoscopy_rate_by_county errors without a county column", {
  expect_error(plot_colorectal_colonoscopy_rate_by_county(mk_colorectal_national()), 'county')
})

test_that("plot_colorectal_colonoscopy_rate_by_county shows a single year, defaulting to the most recent", {
  data <- dplyr::bind_rows(
    dplyr::mutate(mk_colorectal_county(), year = 2024, colonoscopy_follow_up_rate = c(0.10, 0.20, 0.30)),
    dplyr::mutate(mk_colorectal_county(), year = 2025, colonoscopy_follow_up_rate = c(0.40, 0.50, 0.60))
  )

  p_default <- plot_colorectal_colonoscopy_rate_by_county(data)
  expect_equal(sort(p_default$data$colonoscopy_follow_up_rate), c(0.40, 0.50, 0.60))

  p_2024 <- plot_colorectal_colonoscopy_rate_by_county(data, year = 2024)
  expect_equal(sort(p_2024$data$colonoscopy_follow_up_rate), c(0.10, 0.20, 0.30))
})

test_that("plot_colorectal_colonoscopy_rate_by_county errors when no rows match year", {
  data <- dplyr::mutate(mk_colorectal_county(), year = 2024)
  expect_error(plot_colorectal_colonoscopy_rate_by_county(data, year = 2099), 'year')
})

test_that("plot_colorectal_colonoscopy_rate_by_county errors when year is given but there is no year column", {
  expect_error(plot_colorectal_colonoscopy_rate_by_county(mk_colorectal_county(), year = 2024), 'year')
})
