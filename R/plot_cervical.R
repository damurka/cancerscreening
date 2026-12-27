#' cancerscreening plotting palette and theme
#'
#' `bar`/`line` are teal, the international cervical cancer awareness
#' colour: `bar` (a mid-tone teal) for coverage/volume bars, `line` (a deep
#' teal, for contrast and label legibility) for the coverage line.
#' `treatment_bar`/`treatment_line` are a warm amber/brown pair, deliberately
#' a different hue from `bar`/`line` so a coverage chart and a treatment
#' chart stay visually distinct when shown side by side. `via`/`hpv`/`pap`
#' are three further distinct hues (teal, orange, purple) rather than shades
#' of one colour, so the three screening methods stay easy to tell apart.
#' @noRd
.cacx_palette <- c(
  bar             = '#2A9D8F',
  line            = '#134E4A',
  treatment_bar   = '#D98C3D',
  treatment_line  = '#7A4A1E',
  green           = '#2E8B57',
  yellow          = '#E8A33D',
  red             = '#C0392B',
  via             = '#2A9D8F',
  hpv             = '#E76F51',
  pap             = '#6A4C93'
)

#' @noRd
.cacx_theme <- function() {
  theme_minimal(base_size = 12) +
    theme(
      panel.grid = element_blank(),
      axis.line = element_line(color = 'grey50'),
      axis.ticks = element_line(color = 'grey50'),
      plot.title = element_text(face = 'bold', hjust = 0.5),
      plot.subtitle = element_text(color = 'grey40', hjust = 0.5),
      axis.title = element_text(color = 'grey30'),
      legend.position = 'top',
      legend.title = element_blank()
    )
}

#' Detects the Period Column in a Screening Summary
#'
#' Looks for one of `month`, `quarter`, `fiscal_year` or `year` (in that
#' order, finest granularity first) among `data`'s columns -- i.e. whatever
#' `.by` was passed to `summarise_cervical_screening()` et al. -- and
#' errors if none is present.
#'
#' `.by` is often set to more than one of these together, e.g.
#' `.by = c(year, month)` so that `month` alone (just "January", "February",
#' etc, with no year) isn't ambiguous across multiple years. When several
#' are present, the finest one is used for plotting, since that's the more
#' informative view and matches what a user asking for month-level data
#' expects to see; this assumes the data covers a single year; a range
#' spanning several years would need a combined period column of its own.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param arg_call The caller environment, for error messages
#'
#' @return The name of the detected period column
#'
#' @noRd
.detect_period_col <- function(data, arg_call = caller_env()) {
  candidates <- c('month', 'quarter', 'fiscal_year', 'year')
  found <- intersect(candidates, names(data))

  if (length(found) == 0) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no period column ({.field year}, {.field fiscal_year}, {.field quarter} or {.field month}).',
        'i' = 'Call the summarise function with {.code .by} set, e.g. {.code summarise_cervical_screening(data, .by = year)}.'
      ),
      call = arg_call
    )
  }

  found[[1]]
}

#' Requires a Coverage Column in a Screening Summary
#'
#' `plot_cervical_trend()` charts `coverage`, which only exists when `data`
#' was fetched at `level = "country"` or `"county"` (see
#' [get_cervical_screening_data()]) -- at `"subcounty"`, `"ward"` or
#' `"facility"`, [kpp2019][kpp2019::pop1] has no population to compute a
#' target or coverage against, so `summarise_cervical_screening()` omits
#' it. Without this check, plotting such a summary fails deep inside
#' ggplot2 with an unhelpful "Column `coverage` not found" error; this
#' gives an actionable one instead.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param arg_call The caller environment, for error messages
#'
#' @return `NULL`, invisibly, if `coverage` is present
#'
#' @noRd
.require_coverage_col <- function(data, arg_call = caller_env()) {
  if (!'coverage' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field coverage} column.',
        'i' = 'Coverage needs a target population, only available at {.code level = "country"} or {.code "county"} -- data fetched at a finer level (e.g. {.code "facility"}) has no {.field coverage} to plot.',
        'i' = 'For facility/ward/subcounty-level data, use {.fn plot_cervical_positivity}, {.fn plot_cervical_method_mix} or {.fn plot_cervical_treatment_rate} instead, which do not require coverage.'
      ),
      call = arg_call
    )
  }

  return(invisible())
}

#' Builds a " (<year>)" Chart Title Suffix for Month-Level Data
#'
#' When `period` is `"month"`, month names alone ("January", "February", ...)
#' don't say which year they belong to, so if `data` covers exactly one
#' calendar year, this returns a suffix like `" (2025)"` to append to a
#' chart's title. The year is read from a `year` column if `data` has one
#' (e.g. from `.by = c(year, month)`), or otherwise from the `"year"`
#' attribute [.new_screening_summary()] sets (e.g. from `.by = month` alone,
#' where the range covers a single year but no `year` column is present).
#'
#' Returns `""` for any other `period`, or if `data` spans more than one
#' year.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param period The period column name, from [.detect_period_col()]
#'
#' @return A character scalar: `""`, or `" (<year>)"`
#'
#' @noRd
.period_title_suffix <- function(data, period) {
  if (period != 'month') {
    return('')
  }

  year <- if ('year' %in% names(data)) {
    years <- unique(data$year)
    if (length(years) == 1) years else NULL
  } else {
    attr(data, 'year')
  }

  if (is.null(year)) '' else str_glue(' ({year})')
}

#' Builds a " -- <place>" Chart Title Suffix
#'
#' Looks for the finest organisation unit column present in `data`
#' (`facility`, `ward`, `subcounty`, `county`, then `country`, in that
#' order) that has exactly one distinct non-`NA` value, and returns a
#' suffix like `" -- Bomet"` naming it, so a chart summarising a single
#' place says so in its title instead of leaving the scope implicit.
#'
#' A column with more than one distinct value (e.g. `county` when `data`
#' covers several counties) is skipped in favour of a coarser one, rather
#' than stopping the search -- e.g. several facilities within one
#' subcounty still resolve to that subcounty's name. `country` is always
#' `"Kenya"`, so it is only reached (and shown) when nothing finer narrows
#' `data` down to a single place -- confirming the chart is a national
#' aggregate rather than leaving that ambiguous.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#'
#' @return A character scalar: `" -- <place>"`, or `""` if `data` has none
#'   of the organisation unit columns
#'
#' @noRd
.place_title_suffix <- function(data) {
  for (col in rev(.org_levels)) {
    if (!col %in% names(data)) {
      next
    }

    values <- unique(data[[col]])
    values <- values[!is.na(values)]

    if (length(values) == 1) {
      return(str_glue(' -- {values}'))
    }
  }

  ''
}

#' Drops Rows With a Missing Period Value
#'
#' Warns and drops any row where the detected period column is `NA`, so a
#' single incomplete row doesn't show up as a stray "NA" category on a plot.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param period The period column name, from [.detect_period_col()]
#'
#' @return `data`, with `NA`-period rows removed
#'
#' @noRd
.drop_na_period <- function(data, period) {
  is_na <- is.na(data[[period]])

  if (any(is_na)) {
    cancerscreening_warn(c(
      '!' = '{sum(is_na)} row{?s} with a missing {.field {period}} {?was/were} dropped before plotting.'
    ))
    data <- data[!is_na, ]
  }

  return(data)
}

#' Requires a Single Entity, Not Several Unrelated Ones Sharing Rows
#'
#' The trend-style `plot_cervical_*()` functions assume `data` already
#' represents a single entity (the whole country, or one county, subcounty,
#' ward or facility) over time -- one row per period. If `data` actually
#' covers several counties (say) that were never summarised together,
#' nothing downstream catches that: bars silently stack on top of each
#' other, a `group = 1` line jumps back and forth between entities, and the
#' title's place suffix stays blank (or falls back to "Kenya") without
#' saying the chart is actually a jumbled mix of several places. This
#' catches that case up front with an actionable error instead, by checking
#' whether any organisation unit column present in `data` (`country`,
#' `county`, `subcounty`, `ward`, `facility`) has more than one distinct
#' value.
#'
#' This deliberately does not look for duplicate period values instead --
#' `.detect_period_col()` already accepts (with a documented caveat) that
#' `month` alone can legitimately repeat across different years for a
#' single entity, and that is not the problem being guarded against here.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param arg_call The caller environment, for error messages
#'
#' @return `NULL`, invisibly, if no organisation unit column varies
#'
#' @noRd
.require_single_entity <- function(data, arg_call = caller_env()) {
  varying <- Filter(function(col) {
    col %in% names(data) && length(unique(data[[col]][!is.na(data[[col]])])) > 1
  }, .org_levels)

  if (length(varying) == 0) {
    return(invisible())
  }

  cancerscreening_abort(
    c(
      'x' = '{.arg data} covers more than one {.field {varying[[length(varying)]]}}.',
      'i' = 'Summarise across {.field {toString(varying)}} first (e.g. by not including it in {.code .by}), or filter {.arg data} down to a single one, before plotting.'
    ),
    call = arg_call
  )
}

#' Plot Cervical Cancer Screening Volume and Coverage Over Time
#'
#' `plot_cervical_trend()` draws a single combination chart: coverage as a
#' line against the WHO 70% target, and the number of women screened as
#' labelled bars compressed into a band along the bottom, over the period
#' column present in `data` (`month`, `quarter`, `fiscal_year` or `year`,
#' finest granularity first).
#'
#' @details
#' Volume (an absolute count) and coverage (a percentage of target) have no
#' fixed relationship to each other from one period to the next, so simply
#' overlaying raw bar heights against the coverage axis can make a bar cross
#' the target reference line in a way that says nothing about that period's
#' actual coverage. To avoid that, the percentage axis runs from 0 to
#' `target` (or up to the highest coverage value in `data`, if that exceeds
#' `target`), the same range the reference line marks the top of, and bars
#' are capped to `bar_height` of that same range (so the tallest bar in
#' `data` reaches exactly that height) rather than scaled to align with any
#' particular coverage value; their exact height on the shared axis is not
#' meaningful, only their labelled counts and their relative volume to each
#' other.
#'
#' @param data A tibble from [summarise_cervical_screening()], called with
#'   `.by` set to a period column and aggregated to a single `level` (no
#'   `county` breakdown; summarise across counties first if needed). If
#'   `.by` included more than one period column (e.g. `.by = c(year,
#'   month)`, so `month` isn't ambiguous across years), the finest one
#'   present is used. Must have a `coverage` column, so `data` needs to
#'   have come from `level = "country"` or `"county"` --
#'   [kpp2019][kpp2019::pop1] has no population below county level, so
#'   `coverage` isn't available at `"subcounty"`, `"ward"` or `"facility"`;
#'   use [plot_cervical_positivity()], [plot_cervical_method_mix()] or
#'   [plot_cervical_treatment_rate()] for those instead.
#' @param target Coverage value the dashed reference line is drawn at, and
#'   the top of the percentage axis (see Details). Defaults to `0.70`, the
#'   WHO Cervical Cancer Elimination Strategy 2030 target.
#' @param bar_height Fraction of the percentage axis (0 to `target`) the
#'   tallest bar may occupy, keeping bars in a low band so the coverage line
#'   reads clearly above them. Defaults to `0.4`; lower it if bars still
#'   reach too high for a particular dataset.
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
#' plot_cervical_trend(cervical_summary)

plot_cervical_trend <- function(data, target = 0.70, bar_height = 0.4) {

  .require_coverage_col(data)

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$coverage, target), na.rm = TRUE)
  scale_factor <- max(data$total_screened, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$total_screened / scale_factor, fill = 'Women screened'), width = 0.6) +
    geom_text(
      aes(y = (.data$total_screened / scale_factor) / 2, label = label_comma()(.data$total_screened)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$coverage, group = 1, color = 'Coverage'), linewidth = 1.1) +
    geom_point(aes(y = .data$coverage, color = 'Coverage'), size = 2.6) +
    geom_label(
      aes(y = .data$coverage, label = percent(.data$coverage, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.cacx_palette['line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Women screened' = unname(.cacx_palette['bar']))) +
    scale_color_manual(values = c('Coverage' = unname(.cacx_palette['line']))) +
    scale_y_continuous(
      name = 'Coverage (% of annual target)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Women screened', labels = label_comma())
    ) +
    labs(
      title = str_glue('Cervical cancer screening: coverage{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Assigns Performance Tiers Against a Rate Target
#'
#' Buckets a rate column (`coverage` or `treatment_rate`) into three
#' performance tiers -- `"On target"`, `"Below target"`, `"Far below
#' target"` -- against `green`/`yellow` thresholds, shared by
#' [plot_cervical_county_coverage()] and
#' [plot_cervical_treatment_rate_by_county()].
#'
#' @param data A tibble with `rate_col` and `county` columns
#' @param rate_col Name of the rate column to tier (`"coverage"` or
#'   `"treatment_rate"`)
#' @param green Rate at or above which a county is `"On target"`
#' @param yellow Rate at or above which (and below `green`) a county is
#'   `"Below target"`, rather than `"Far below target"`
#'
#' @return `data`, with a `tier` factor column added, and `county` turned
#'   into a factor ordered by mean rate (ascending, for `coord_flip()`)
#'
#' @noRd
.tier_by_rate <- function(data, rate_col, green, yellow) {
  tier = county = NULL # due to NSE notes in R CMD check

  data <- mutate(
    data,
    tier = case_when(
      .data[[rate_col]] >= green ~ 'On target',
      .data[[rate_col]] >= yellow ~ 'Below target',
      .default = 'Far below target'
    ),
    tier = factor(tier, levels = c('Far below target', 'Below target', 'On target'))
  )

  county_order <- data %>%
    summarise(rate = mean(.data[[rate_col]], na.rm = TRUE), .by = county) %>%
    arrange(.data$rate) %>%
    pull(county)

  mutate(data, county = factor(county, levels = county_order))
}

#' Builds Performance-Tier Legend Labels
#'
#' @param green Rate at or above which a county is `"On target"`
#' @param yellow Rate at or above which (and below `green`) a county is
#'   `"Below target"`
#'
#' @return A named character vector of legend labels, for
#'   `scale_fill_manual(labels = ...)`
#'
#' @noRd
.tier_labels <- function(green, yellow) {
  c(
    'Far below target' = str_glue('< {percent(yellow)}'),
    'Below target' = str_glue('{percent(yellow)}-{percent(green - 0.01)}'),
    'On target' = str_glue('{"\\u2265"} {percent(green)}')
  )
}

#' Plot Cervical Cancer Screening Coverage by County
#'
#' `plot_cervical_county_coverage()` draws a horizontal bar chart of
#' screening coverage by county for a single year, colour-coded by
#' performance tier (green, yellow, red).
#'
#' @param data A tibble from [summarise_cervical_screening()], called with
#'   `level = 'county'`.
#' @param green Coverage at or above which a county is coloured green (on
#'   target). Defaults to `0.70`, the WHO Cervical Cancer Elimination
#'   Strategy 2030 target.
#' @param yellow Coverage at or above which (and below `green`) a county is
#'   coloured yellow, rather than red. Defaults to `0.40`.
#' @param year If `data` has a `year` column (i.e. `.by` included `year`),
#'   which year to plot. Defaults to the most recent year present. Ignored
#'   if `data` has no `year` column (e.g. it already covers a single year).
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data)
#' plot_cervical_county_coverage(cervical_summary)

plot_cervical_county_coverage <- function(data, green = 0.70, yellow = 0.40, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  .require_coverage_col(data)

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
        'Far below target' = unname(.cacx_palette['red']),
        'Below target' = unname(.cacx_palette['yellow']),
        'On target' = unname(.cacx_palette['green'])
      ),
      labels = .tier_labels(green, yellow)
    ) +
    labs(
      title = 'Cervical cancer screening coverage by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'Coverage'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}

#' Plot Cervical Cancer Screening Method Mix
#'
#' `plot_cervical_method_mix()` draws a 100% stacked bar chart showing the
#' share of women screened by method (VIA, HPV, Pap Smear), over the period
#' column present in `data`.
#'
#' @inheritParams plot_cervical_trend
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
#' plot_cervical_method_mix(cervical_summary)

plot_cervical_method_mix <- function(data) {

  method = prop = via_prop = hpv_prop = pap_prop = NULL # due to NSE notes in R CMD check

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  method_mix <- data %>%
    select(all_of(period), VIA = via_prop, HPV = hpv_prop, `Pap Smear` = pap_prop) %>%
    pivot_longer(-all_of(period), names_to = 'method', values_to = 'prop') %>%
    mutate(method = factor(method, levels = c('VIA', 'HPV', 'Pap Smear')))

  ggplot(method_mix, aes(x = factor(!!sym(period)), y = .data$prop, fill = .data$method)) +
    geom_col(width = 0.65, position = 'fill') +
    geom_text(
      aes(label = percent(.data$prop, accuracy = 1)),
      position = position_fill(vjust = 0.5), size = 3, color = 'white'
    ) +
    scale_y_continuous(
      name = 'Share of women screened',
      labels = percent,
      limits = c(0, 1),
      expand = expansion(mult = c(0, 0.02))
    ) +
    scale_fill_manual(values = c(
      VIA = unname(.cacx_palette['via']), HPV = unname(.cacx_palette['hpv']), `Pap Smear` = unname(.cacx_palette['pap'])
    )) +
    labs(
      title = str_glue('Screening method mix{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = 'Share of women screened, by method',
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Cervical Cancer Screening Positivity Rate
#'
#' `plot_cervical_positivity()` draws a line chart of positivity rate by
#' screening method (VIA, HPV, Pap Smear), over the period column present
#' in `data`.
#'
#' @inheritParams plot_cervical_trend
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
#' plot_cervical_positivity(cervical_summary)

plot_cervical_positivity <- function(data) {

  method = positivity = via_positivity = hpv_positivity = pap_positivity = NULL # due to NSE notes in R CMD check

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  positivity_data <- data %>%
    select(all_of(period), VIA = via_positivity, HPV = hpv_positivity, `Pap Smear` = pap_positivity) %>%
    pivot_longer(-all_of(period), names_to = 'method', values_to = 'positivity') %>%
    mutate(method = factor(method, levels = c('VIA', 'HPV', 'Pap Smear')))

  # group must be set explicitly: x (period) is discrete, and ggplot2's
  # default grouping is the interaction of ALL discrete aesthetics
  # (including x, not just color) -- without this, every (period, method)
  # combination becomes its own one-point group and geom_line draws nothing
  ggplot(positivity_data, aes(
    x = !!sym(period), y = .data$positivity, color = .data$method, group = .data$method
  )) +
    geom_line(linewidth = 1) +
    geom_point(size = 2) +
    scale_y_continuous(
      labels = percent,
      limits = c(0, NA),
      expand = expansion(mult = c(0, 0.08))
    ) +
    scale_color_manual(values = c(
      VIA = unname(.cacx_palette['via']), HPV = unname(.cacx_palette['hpv']), `Pap Smear` = unname(.cacx_palette['pap'])
    )) +
    labs(
      title = str_glue('Positivity rate by screening method{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      x = NULL, y = 'Positivity'
    ) +
    .cacx_theme()
}

#' Plot Cervical Precancer Treatment Volume and Rate Over Time
#'
#' `plot_cervical_treatment_rate()` draws a single combination chart, built
#' the same way as [plot_cervical_trend()]: treatment rate (treated /
#' VIA-positive) as a line against a target, and the number of women
#' treated as labelled bars compressed into a band along the bottom, over
#' the period column present in `data`. It uses a different colour pair
#' (amber/brown) from [plot_cervical_trend()]'s (teal), so the two read as
#' distinct charts when shown side by side.
#'
#' @inheritParams plot_cervical_trend
#' @param target Treatment rate value the dashed reference line is drawn
#'   at, and the top of the percentage axis (see [plot_cervical_trend()]
#'   Details for why bars are capped rather than scaled to this axis).
#'   Defaults to `0.90`, reflecting the "90" in the WHO 90-70-90 Cervical
#'   Cancer Elimination Strategy targets (90% of women with a positive
#'   screen receive treatment).
#'
#' @return A ggplot object
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
#' plot_cervical_treatment_rate(cervical_summary)

plot_cervical_treatment_rate <- function(data, target = 0.90, bar_height = 0.4) {

  period <- .detect_period_col(data)
  data <- .drop_na_period(data, period)
  .require_single_entity(data)

  check_numeric(target)
  check_numeric(bar_height)

  y_max <- max(c(data$treatment_rate, target), na.rm = TRUE)
  scale_factor <- max(data$total_treated, na.rm = TRUE) / (y_max * bar_height)

  ggplot(data, aes(x = factor(!!sym(period)))) +
    geom_col(aes(y = .data$total_treated / scale_factor, fill = 'Women treated'), width = 0.6) +
    geom_text(
      aes(y = (.data$total_treated / scale_factor) / 2, label = label_comma()(.data$total_treated)),
      size = 3, color = 'white', fontface = 'bold'
    ) +
    geom_hline(yintercept = target, linetype = 'dashed', color = 'grey40') +
    geom_line(aes(y = .data$treatment_rate, group = 1, color = 'Treatment rate'), linewidth = 1.1) +
    geom_point(aes(y = .data$treatment_rate, color = 'Treatment rate'), size = 2.6) +
    geom_label(
      aes(y = .data$treatment_rate, label = percent(.data$treatment_rate, accuracy = 1)),
      vjust = -0.6, size = 3.4, color = unname(.cacx_palette['treatment_line']),
      fill = 'white', alpha = 0.85, linewidth = 0, label.padding = unit(0.12, 'lines')
    ) +
    scale_fill_manual(values = c('Women treated' = unname(.cacx_palette['treatment_bar']))) +
    scale_color_manual(values = c('Treatment rate' = unname(.cacx_palette['treatment_line']))) +
    scale_y_continuous(
      name = 'Treatment rate (% of VIA-positive)',
      labels = percent,
      limits = c(0, y_max),
      expand = expansion(mult = c(0, 0.05)),
      sec.axis = sec_axis(~ . * scale_factor, name = 'Women treated', labels = label_comma())
    ) +
    labs(
      title = str_glue('Cervical precancer treatment: rate{.place_title_suffix(data)}{.period_title_suffix(data, period)}'),
      subtitle = str_glue('Dashed line = {percent(target)} target'),
      x = NULL
    ) +
    .cacx_theme()
}

#' Plot Cervical Precancer Treatment Rate by County
#'
#' `plot_cervical_treatment_rate_by_county()` draws a horizontal bar chart
#' of treatment rate (treated / VIA-positive) by county for a single year,
#' colour-coded by performance tier (green, yellow, red) -- the
#' by-county counterpart to [plot_cervical_treatment_rate()]'s
#' over-time view, mirroring [plot_cervical_county_coverage()] for
#' `treatment_rate` instead of `coverage`.
#'
#' @param data A tibble from [summarise_cervical_screening()], called with
#'   `level = 'county'`. Unlike [plot_cervical_county_coverage()], this
#'   does not require a `coverage` column -- `treatment_rate` does not
#'   depend on a target population, so `data` fetched at any `level` that
#'   still has a `county` column works.
#' @param green Treatment rate at or above which a county is coloured green
#'   (on target). Defaults to `0.90`, the "90" in the WHO 90-70-90 Cervical
#'   Cancer Elimination Strategy targets.
#' @param yellow Treatment rate at or above which (and below `green`) a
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
#' cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#' cervical_summary <- summarise_cervical_screening(cervical_data)
#' plot_cervical_treatment_rate_by_county(cervical_summary)

plot_cervical_treatment_rate_by_county <- function(data, green = 0.90, yellow = 0.60, year = NULL) {

  if (!'county' %in% names(data)) {
    cancerscreening_abort(
      c(
        'x' = '{.arg data} has no {.field county} column.',
        'i' = "Call the summary function with {.code level = 'county'}."
      )
    )
  }

  if (!'treatment_rate' %in% names(data)) {
    cancerscreening_abort(c('x' = '{.arg data} has no {.field treatment_rate} column.'))
  }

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

  data <- .tier_by_rate(data, 'treatment_rate', green, yellow)

  ggplot(data, aes(x = .data$county, y = .data$treatment_rate, fill = .data$tier)) +
    geom_col(width = 0.7) +
    geom_hline(yintercept = green, linetype = 'dashed', color = 'grey40') +
    geom_text(aes(label = percent(.data$treatment_rate, accuracy = 1)), hjust = -0.15, size = 3.2) +
    coord_flip(ylim = c(0, max(data$treatment_rate, na.rm = TRUE) * 1.15)) +
    scale_y_continuous(labels = percent, expand = expansion(mult = c(0, 0.05))) +
    scale_fill_manual(
      values = c(
        'Far below target' = unname(.cacx_palette['red']),
        'Below target' = unname(.cacx_palette['yellow']),
        'On target' = unname(.cacx_palette['green'])
      ),
      labels = .tier_labels(green, yellow)
    ) +
    labs(
      title = 'Cervical precancer treatment rate by county',
      subtitle = if (!is.null(year)) str_glue('Year {year}') else NULL,
      x = NULL, y = 'Treatment rate'
    ) +
    .cacx_theme() +
    theme(legend.position = 'bottom')
}
