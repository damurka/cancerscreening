#' cancerscreening colorectal plotting palette
#'
#' Blue, the international colorectal cancer awareness colour. `fobt_bar`/
#' `fobt_line` and `colonoscopy_bar`/`colonoscopy_line` are two distinct
#' blue shades -- deliberately different from each other, the same way
#' cervical's coverage/treatment charts use different hues -- so a FOBT
#' chart and a colonoscopy chart stay visually distinct when shown side by
#' side.
#' @noRd
.rect_palette <- c(
  fobt_bar          = '#1D6FA5',
  fobt_line         = '#0B3D5C',
  colonoscopy_bar   = '#5DADE2',
  colonoscopy_line  = '#1B4F72'
)

#' Plot Colorectal Cancer FOBT Screening Volume and Coverage Over Time
#'
#' `plot_colorectal_fobt_trend()` draws a single combination chart: FOBT
#' coverage as a line against `target`, and the number of women screened
#' as labelled bars compressed into a band along the bottom, over the
#' period column present in `data`.
#'
#' @details
#' `coverage` (from [summarise_colorectal_screening()]) is already a ratio
#' against that year's phased target population (see
#' [get_colorectal_target_population()]: the eligible population targeted
#' ramps from 5% in 2021 to 42% by 2030) -- so `target = 1` means "reached
#' the phased target for that year," not a fixed share of the whole
#' eligible population. Volume and coverage otherwise have no fixed
#' relationship to each other from one period to the next, so bars are
#' capped to `bar_height` of the `c(0, target)` axis rather than scaled to
#' align with any particular coverage value, for the same reason described
#' in [plot_cervical_trend()]'s Details.
#'
#' @param data A tibble from [summarise_colorectal_screening()], called
#'   with `.by` set to a period column and aggregated to a single `level`
#'   (no `county` breakdown; summarise across counties first if needed).
#'   Must have a `coverage` column, so `data` needs to have come from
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
#' colorectal_data <- get_colorectal_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' colorectal_summary <- summarise_colorectal_screening(colorectal_data, .by = year)
#' plot_colorectal_fobt_trend(colorectal_summary)

plot_colorectal_fobt_trend <- function(data, target = 1, bar_height = 0.4) {

  .require_column(
    data, 'coverage',
    hint = c('i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"}.')
  )

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$coverage, target), na.rm = TRUE)
  scale_factor <- max(data$fobt_screened, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$fobt_screened / scale_factor, fill = 'Women screened'), width = 0.6) +
    geom_text(
      aes(y = (.data$fobt_screened / scale_factor) / 2, label = label_comma()(.data$fobt_screened)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$coverage, group = 1, color = 'Coverage'), linewidth = 1.1) +
    geom_point(aes(y = .data$coverage, color = 'Coverage'), size = 2.6) +
    geom_label(
      aes(y = .data$coverage, label = percent(.data$coverage, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.rect_palette['fobt_line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Women screened' = unname(.rect_palette['fobt_bar']))) +
    scale_color_manual(values = c('Coverage' = unname(.rect_palette['fobt_line']))) +
    scale_y_continuous(
      name = 'FOBT coverage (% of phased target)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Women screened', labels = label_comma())
    ) +
    labs(
      title = str_glue('Colorectal cancer screening: FOBT coverage{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} of phased target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Colorectal Cancer FOBT Screening Coverage by County
#'
#' `plot_colorectal_fobt_county_coverage()` draws a horizontal bar chart of
#' FOBT coverage by county for a single year, colour-coded by performance
#' tier (green, yellow, red) -- the by-county counterpart to
#' [plot_colorectal_fobt_trend()], mirroring
#' [plot_cervical_county_coverage()].
#'
#' @param data A tibble from [summarise_colorectal_screening()], called
#'   with `level = 'county'`.
#' @param green Coverage at or above which a county is coloured green (on
#'   target). Defaults to `1` (100% of that year's phased target; see
#'   [plot_colorectal_fobt_trend()]'s Details).
#' @param yellow Coverage at or above which (and below `green`) a county is
#'   coloured yellow, rather than red. Defaults to `0.5`.
#' @param year If `data` has a `year` column (i.e. `.by` included `year`),
#'   which year to plot. Defaults to the most recent year present. Ignored
#'   if `data` has no `year` column (e.g. it already covers a single year).
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' colorectal_summary <- summarise_colorectal_screening(colorectal_data)
#' plot_colorectal_fobt_county_coverage(colorectal_summary)

plot_colorectal_fobt_county_coverage <- function(data, green = 1, yellow = 0.5, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  .require_column(
    data, 'coverage',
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

  data <- .tier_by_rate(data, 'coverage', green, yellow)

  ggplot(data, aes(x = .data$county, y = .data$coverage, fill = .data$tier)) +
    geom_col(width = 0.7) +
    geom_hline(yintercept = green, linetype = 'dashed', color = 'grey40') +
    geom_text(aes(label = percent(.data$coverage, accuracy = 1)), hjust = -0.15, size = 3.2) +
    coord_flip(ylim = c(0, max(data$coverage, na.rm = TRUE) * 1.15)) +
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
      title = 'Colorectal cancer screening: FOBT coverage by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'FOBT coverage'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}

#' Plot Colorectal Cancer Colonoscopy Follow-Up Rate Over Time
#'
#' `plot_colorectal_colonoscopy_rate()` draws a single combination chart,
#' built the same way as [plot_cervical_treatment_rate()]: colonoscopy
#' follow-up rate (colonoscopies / FOBT-positive) as a line against a
#' target, and the number of colonoscopies performed as labelled bars
#' compressed into a band along the bottom, over the period column
#' present in `data`. Unlike the FOBT charts, this needs no target
#' population -- `colonoscopy_follow_up_rate` is colonoscopies divided by
#' FOBT positives, not compared against a population estimate -- so it
#' works at any `level`, as long as `data` is aggregated to a single place
#' over time.
#'
#' @inheritParams plot_colorectal_fobt_trend
#' @param target Follow-up rate value the dashed reference line is drawn
#'   at, and the top of the percentage axis (see
#'   [plot_cervical_trend()]'s Details for why bars are capped rather than
#'   scaled to this axis). Defaults to `0.90`. The national guidelines
#'   call for a positive FOBT to be followed by colonoscopy but do not
#'   specify a target percentage, so treat this default as a reasonable
#'   aspiration (matching the "90" in the WHO 90-70-90 cervical strategy),
#'   not an official colorectal figure.
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' colorectal_data <- get_colorectal_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' colorectal_summary <- summarise_colorectal_screening(colorectal_data, .by = year)
#' plot_colorectal_colonoscopy_rate(colorectal_summary)

plot_colorectal_colonoscopy_rate <- function(data, target = 0.90, bar_height = 0.4) {

  .require_column(data, 'colonoscopy_follow_up_rate')
  .require_column(data, 'colonoscopy_total')

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$colonoscopy_follow_up_rate, target), na.rm = TRUE)
  scale_factor <- max(data$colonoscopy_total, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$colonoscopy_total / scale_factor, fill = 'Colonoscopies'), width = 0.6) +
    geom_text(
      aes(y = (.data$colonoscopy_total / scale_factor) / 2, label = label_comma()(.data$colonoscopy_total)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$colonoscopy_follow_up_rate, group = 1, color = 'Follow-up rate'), linewidth = 1.1) +
    geom_point(aes(y = .data$colonoscopy_follow_up_rate, color = 'Follow-up rate'), size = 2.6) +
    geom_label(
      aes(y = .data$colonoscopy_follow_up_rate, label = percent(.data$colonoscopy_follow_up_rate, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.rect_palette['colonoscopy_line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Colonoscopies' = unname(.rect_palette['colonoscopy_bar']))) +
    scale_color_manual(values = c('Follow-up rate' = unname(.rect_palette['colonoscopy_line']))) +
    scale_y_continuous(
      name = 'Colonoscopy follow-up rate (% of FOBT-positive)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Colonoscopies', labels = label_comma())
    ) +
    labs(
      title = str_glue('Colorectal cancer screening: colonoscopy follow-up{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Colorectal Cancer Colonoscopy Follow-Up Rate by County
#'
#' `plot_colorectal_colonoscopy_rate_by_county()` draws a horizontal bar
#' chart of colonoscopy follow-up rate by county for a single year,
#' colour-coded by performance tier -- the by-county counterpart to
#' [plot_colorectal_colonoscopy_rate()], mirroring
#' [plot_cervical_treatment_rate_by_county()]. Unlike the FOBT county
#' chart, this needs no target population, so it works even on data
#' fetched below county level, as long as a `county` column is present.
#'
#' @param data A tibble from [summarise_colorectal_screening()], called
#'   with `level = 'county'`.
#' @param green Follow-up rate at or above which a county is coloured
#'   green (on target). Defaults to `0.90` (see
#'   [plot_colorectal_colonoscopy_rate()]'s `target` for why).
#' @param yellow Follow-up rate at or above which (and below `green`) a
#'   county is coloured yellow, rather than red. Defaults to `0.60`.
#' @param year If `data` has a `year` column (i.e. `.by` included `year`),
#'   which year to plot. Defaults to the most recent year present. Ignored
#'   if `data` has no `year` column (e.g. it already covers a single year).
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' colorectal_summary <- summarise_colorectal_screening(colorectal_data)
#' plot_colorectal_colonoscopy_rate_by_county(colorectal_summary)

plot_colorectal_colonoscopy_rate_by_county <- function(data, green = 0.90, yellow = 0.60, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  .require_column(data, 'colonoscopy_follow_up_rate')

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

  data <- .tier_by_rate(data, 'colonoscopy_follow_up_rate', green, yellow)

  ggplot(data, aes(x = .data$county, y = .data$colonoscopy_follow_up_rate, fill = .data$tier)) +
    geom_col(width = 0.7) +
    geom_hline(yintercept = green, linetype = 'dashed', color = 'grey40') +
    geom_text(aes(label = percent(.data$colonoscopy_follow_up_rate, accuracy = 1)), hjust = -0.15, size = 3.2) +
    coord_flip(ylim = c(0, max(data$colonoscopy_follow_up_rate, na.rm = TRUE) * 1.15)) +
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
      title = 'Colorectal cancer screening: colonoscopy follow-up rate by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'Follow-up rate'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}
