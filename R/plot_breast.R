#' cancerscreening breast plotting palette
#'
#' Pink, the international breast cancer awareness colour. `cbe_bar`/
#' `cbe_line` and `mammogram_bar`/`mammogram_line` are two distinct pink/
#' rose shades -- deliberately different from each other, the same way
#' cervical's coverage/treatment charts use different hues -- so a CBE
#' chart and a mammogram chart stay visually distinct when shown side by
#' side.
#' @noRd
.brst_palette <- c(
  cbe_bar         = '#D6336C',
  cbe_line        = '#7A1F3D',
  mammogram_bar   = '#F06595',
  mammogram_line  = '#A61E4D'
)

#' Plot Breast Cancer CBE Screening Volume and Coverage Over Time
#'
#' `plot_breast_cbe_trend()` draws a single combination chart: Clinical
#' Breast Examination (CBE) coverage as a line against `target`, and the
#' number of women screened as labelled bars compressed into a band along
#' the bottom, over the period column present in `data`.
#'
#' @details
#' `cbe_coverage` (from [summarise_breast_screening()]) is already a ratio
#' against that year's phased target population (see
#' [get_breast_cbe_target_population()]: the eligible population targeted
#' ramps from 5% in 2021 to 42% by 2030) -- so `target = 1` means "reached
#' the phased target for that year," not a fixed share of the whole
#' eligible population. Volume and coverage otherwise have no fixed
#' relationship to each other from one period to the next, so bars are
#' capped to `bar_height` of the `c(0, target)` axis rather than scaled to
#' align with any particular coverage value, for the same reason described
#' in [plot_cervical_trend()]'s Details.
#'
#' @param data A tibble from [summarise_breast_screening()], called with
#'   `.by` set to a period column and aggregated to a single `level` (no
#'   `county` breakdown; summarise across counties first if needed). Must
#'   have a `cbe_coverage` column, so `data` needs to have come from
#'   `level = "country"` or `"county"`.
#' @param target Coverage value the dashed reference line is drawn at, and
#'   the top of the percentage axis (see Details). Defaults to `1` (100%
#'   of that year's phased target).
#' @param bar_height Fraction of the percentage axis (0 to `target`) the
#'   tallest bar may occupy, keeping bars in a low band so the coverage
#'   line reads clearly above them. Defaults to `0.4`.
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' breast_summary <- summarise_breast_screening(breast_data, .by = year)
#' plot_breast_cbe_trend(breast_summary)

plot_breast_cbe_trend <- function(data, target = 1, bar_height = 0.4) {

  .require_column(
    data, 'cbe_coverage',
    hint = c('i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"}.')
  )

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$cbe_coverage, target), na.rm = TRUE)
  scale_factor <- max(data$cbe_screened, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$cbe_screened / scale_factor, fill = 'Women screened'), width = 0.6) +
    geom_text(
      aes(y = (.data$cbe_screened / scale_factor) / 2, label = label_comma()(.data$cbe_screened)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$cbe_coverage, group = 1, color = 'Coverage'), linewidth = 1.1) +
    geom_point(aes(y = .data$cbe_coverage, color = 'Coverage'), size = 2.6) +
    geom_label(
      aes(y = .data$cbe_coverage, label = percent(.data$cbe_coverage, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.brst_palette['cbe_line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Women screened' = unname(.brst_palette['cbe_bar']))) +
    scale_color_manual(values = c('Coverage' = unname(.brst_palette['cbe_line']))) +
    scale_y_continuous(
      name = 'CBE coverage (% of phased target)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Women screened', labels = label_comma())
    ) +
    labs(
      title = str_glue('Breast cancer screening: CBE coverage{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} of phased target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Breast Cancer CBE Screening Coverage by County
#'
#' `plot_breast_cbe_county_coverage()` draws a horizontal bar chart of CBE
#' coverage by county for a single year, colour-coded by performance tier
#' (green, yellow, red) -- the by-county counterpart to
#' [plot_breast_cbe_trend()], mirroring [plot_cervical_county_coverage()].
#'
#' @param data A tibble from [summarise_breast_screening()], called with
#'   `level = 'county'`.
#' @param green CBE coverage at or above which a county is coloured green
#'   (on target). Defaults to `1` (100% of that year's phased target; see
#'   [plot_breast_cbe_trend()]'s Details).
#' @param yellow CBE coverage at or above which (and below `green`) a
#'   county is coloured yellow, rather than red. Defaults to `0.5`.
#' @param year If `data` has a `year` column (i.e. `.by` included `year`),
#'   which year to plot. Defaults to the most recent year present. Ignored
#'   if `data` has no `year` column (e.g. it already covers a single year).
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' breast_summary <- summarise_breast_screening(breast_data)
#' plot_breast_cbe_county_coverage(breast_summary)

plot_breast_cbe_county_coverage <- function(data, green = 1, yellow = 0.5, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  .require_column(
    data, 'cbe_coverage',
    hint = c('i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"}.')
  )

  check_numeric(green)
  check_numeric(yellow)

  if ('year' %in% names(data)) {
    data <- .drop_na_period(data, 'year')
    year <- if (is.null(year)) max(data$year, na.rm = TRUE) else { check_numeric(year); year }
    data <- data[data$year == year, ]

    if (nrow(data) == 0) {
      cancerscreening_abort(c('x' = 'No rows for {.field year} {year}.'))
    }
  } else if (!is.null(year)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field year} column to select {.arg year} {year} from.',
        'i' = 'Call the summary function with {.code .by} including {.code year}.'
      )
    )
  }

  data <- .tier_by_rate(data, 'cbe_coverage', green, yellow)

  ggplot(data, aes(x = .data$county, y = .data$cbe_coverage, fill = .data$tier)) +
    geom_col(width = 0.7) +
    geom_hline(yintercept = green, linetype = 'dashed', color = 'grey40') +
    geom_text(aes(label = percent(.data$cbe_coverage, accuracy = 1)), hjust = -0.15, size = 3.2) +
    coord_flip(ylim = c(0, max(data$cbe_coverage, na.rm = TRUE) * 1.15)) +
    scale_y_continuous(labels = percent, expand = expansion(mult = c(0, 0.05))) +
    scale_fill_manual(
      values = c(
        'Far below target' = unname(.tier_palette['red']),
        'Below target' = unname(.tier_palette['yellow']),
        'On target' = unname(.tier_palette['green'])
      ),
      labels = .tier_labels(green, yellow)
    ) +
    labs(
      title = 'Breast cancer screening: CBE coverage by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'CBE coverage'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}

#' Plot Breast Cancer Mammogram Screening Volume and Coverage Over Time
#'
#' `plot_breast_mammogram_trend()` is [plot_breast_cbe_trend()]'s
#' counterpart for mammography -- coverage as a line against `target`, and
#' the number of women screened as labelled bars compressed into a band
#' along the bottom.
#'
#' @inheritParams plot_breast_cbe_trend
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' breast_summary <- summarise_breast_screening(breast_data, .by = year)
#' plot_breast_mammogram_trend(breast_summary)

plot_breast_mammogram_trend <- function(data, target = 1, bar_height = 0.4) {

  .require_column(
    data, 'mammogram_coverage',
    hint = c('i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"}.')
  )

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$mammogram_coverage, target), na.rm = TRUE)
  scale_factor <- max(data$mammogram_screened, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$mammogram_screened / scale_factor, fill = 'Women screened'), width = 0.6) +
    geom_text(
      aes(y = (.data$mammogram_screened / scale_factor) / 2, label = label_comma()(.data$mammogram_screened)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$mammogram_coverage, group = 1, color = 'Coverage'), linewidth = 1.1) +
    geom_point(aes(y = .data$mammogram_coverage, color = 'Coverage'), size = 2.6) +
    geom_label(
      aes(y = .data$mammogram_coverage, label = percent(.data$mammogram_coverage, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.brst_palette['mammogram_line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Women screened' = unname(.brst_palette['mammogram_bar']))) +
    scale_color_manual(values = c('Coverage' = unname(.brst_palette['mammogram_line']))) +
    scale_y_continuous(
      name = 'Mammogram coverage (% of phased target)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Women screened', labels = label_comma())
    ) +
    labs(
      title = str_glue('Breast cancer screening: mammogram coverage{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} of phased target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Breast Cancer Mammogram Screening Coverage by County
#'
#' `plot_breast_mammogram_county_coverage()` is
#' [plot_breast_cbe_county_coverage()]'s counterpart for mammography: a
#' horizontal bar chart of mammogram coverage by county for a single year,
#' colour-coded by performance tier.
#'
#' @inheritParams plot_breast_cbe_county_coverage
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' breast_summary <- summarise_breast_screening(breast_data)
#' plot_breast_mammogram_county_coverage(breast_summary)

plot_breast_mammogram_county_coverage <- function(data, green = 1, yellow = 0.5, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  .require_column(
    data, 'mammogram_coverage',
    hint = c('i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"}.')
  )

  check_numeric(green)
  check_numeric(yellow)

  if ('year' %in% names(data)) {
    data <- .drop_na_period(data, 'year')
    year <- if (is.null(year)) max(data$year, na.rm = TRUE) else { check_numeric(year); year }
    data <- data[data$year == year, ]

    if (nrow(data) == 0) {
      cancerscreening_abort(c('x' = 'No rows for {.field year} {year}.'))
    }
  } else if (!is.null(year)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field year} column to select {.arg year} {year} from.',
        'i' = 'Call the summary function with {.code .by} including {.code year}.'
      )
    )
  }

  data <- .tier_by_rate(data, 'mammogram_coverage', green, yellow)

  ggplot(data, aes(x = .data$county, y = .data$mammogram_coverage, fill = .data$tier)) +
    geom_col(width = 0.7) +
    geom_hline(yintercept = green, linetype = 'dashed', color = 'grey40') +
    geom_text(aes(label = percent(.data$mammogram_coverage, accuracy = 1)), hjust = -0.15, size = 3.2) +
    coord_flip(ylim = c(0, max(data$mammogram_coverage, na.rm = TRUE) * 1.15)) +
    scale_y_continuous(labels = percent, expand = expansion(mult = c(0, 0.05))) +
    scale_fill_manual(
      values = c(
        'Far below target' = unname(.tier_palette['red']),
        'Below target' = unname(.tier_palette['yellow']),
        'On target' = unname(.tier_palette['green'])
      ),
      labels = .tier_labels(green, yellow)
    ) +
    labs(
      title = 'Breast cancer screening: mammogram coverage by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'Mammogram coverage'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}

#' Plot Breast Cancer Screening Abnormal Rate
#'
#' `plot_breast_abnormal_rate()` draws a line chart of abnormal rate for
#' CBE and mammogram, over the period column present in `data` -- the
#' breast counterpart to [plot_cervical_positivity()].
#'
#' @inheritParams plot_breast_cbe_trend
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' breast_summary <- summarise_breast_screening(breast_data, .by = year)
#' plot_breast_abnormal_rate(breast_summary)

plot_breast_abnormal_rate <- function(data) {

  method = rate = cbe_abnormal_rate = mammogram_abnormal_rate = NULL # due to NSE notes in R CMD check

  .require_column(data, 'cbe_abnormal_rate')
  .require_column(data, 'mammogram_abnormal_rate')

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  rate_data <- data %>%
    select(all_of(period), CBE = cbe_abnormal_rate, Mammogram = mammogram_abnormal_rate) %>%
    pivot_longer(-all_of(period), names_to = 'method', values_to = 'rate') %>%
    mutate(method = factor(method, levels = c('CBE', 'Mammogram')))

  ggplot(rate_data, aes(
    x = !!sym(period), y = .data$rate, color = .data$method, group = .data$method
  )) +
    geom_line(linewidth = 1) +
    geom_point(size = 2) +
    scale_y_continuous(
      labels = percent,
      limits = c(0, NA),
      expand = expansion(mult = c(0, 0.08))
    ) +
    scale_color_manual(values = c(
      CBE = unname(.brst_palette['cbe_line']), Mammogram = unname(.brst_palette['mammogram_line'])
    )) +
    labs(
      title = str_glue('Breast cancer screening: abnormal rate{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      x = NULL, y = 'Abnormal rate'
    ) +
    .cacx_theme()
}
