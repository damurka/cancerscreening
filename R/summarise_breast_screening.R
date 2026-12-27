#' Summarise Breast Cancer Screening Data Already Fetched
#'
#' `summarise_breast_screening()` does the aggregation, joining and coverage
#' calculation for a bundle fetched with [get_breast_screening_data()], from
#' Clinical Breast Examination (CBE) and mammography data. CBE (target ages
#' 25-74) and mammography (target ages 40-74) cover different eligible
#' populations, so each gets its own `*_target`, `*_months` and
#' `*_coverage`; there is no single combined coverage figure. Fetch once
#' with [get_breast_screening_data()], then call this as many times as you
#' like -- e.g. with a different `.by` -- without re-fetching from KHIS.
#'
#' @param data A list as returned by [get_breast_screening_data()]: a
#'   `cbe_target`, `mammogram_target`, `cbe` and `mammogram` tibble, with the
#'   organisation unit level fetched recorded in a `"level"` attribute.
#' @param .filter Optional, an unquoted logical expression used to filter
#'   `cbe` and `mammogram` (not `cbe_target`/`mammogram_target`) before
#'   aggregating, e.g. `.filter = subcounty == 'Hamisi'`. Works like
#'   [dplyr::filter()]'s condition, evaluated with `data`'s columns in
#'   scope (any organisation unit, period, `age_group`, `element` or
#'   `category` column). The targets are left as-is, matching how the
#'   `organisations` argument of [get_breast_screening_data()] does not
#'   reduce them either -- see its Details.
#' @param .by Optional, unquoted column name(s) to additionally group by,
#'   e.g. `.by = fiscal_year` or `.by = c(fiscal_year, quarter)`. Defaults to
#'   `NULL`, which aggregates across the whole range covered by `data`, at
#'   the full organisation unit granularity `data` was fetched at (e.g. one
#'   row per facility, if fetched at `level = "facility"`), as a single
#'   period.
#'
#'   `.by` can also name organisation unit columns (`county`, `subcounty`,
#'   `ward`, `facility`) to re-aggregate `data` at a coarser level than it
#'   was fetched at -- e.g. `data` fetched at `level = "facility"`, then
#'   `.by = c(county, subcounty, year, month)` to collapse `ward` and
#'   `facility` away, grouping by county and subcounty instead.
#'
#'   Naming `.by` at all but leaving out every organisation unit column --
#'   e.g. `.by = year` alone -- rolls `data` all the way up to a single
#'   national total per period, regardless of the level it was fetched at;
#'   this is different from leaving `.by` as `NULL`, which keeps the full
#'   fetched granularity.
#'
#'   If `data` already has `cbe_target`/`mammogram_target` (fetched at
#'   `level = "country"` or `"county"`), `.by` can still go coarser than
#'   that -- e.g. `.by = year` alone, or `.by = country` explicitly, on
#'   data fetched at `level = "county"` -- and the target is summed down
#'   to match, rather than staying at county granularity. It cannot go
#'   finer, since kpp2019 has no population data below county level. If
#'   `data` has no targets (fetched at `level = "subcounty"`, `"ward"` or
#'   `.by` re-aggregates it back up to `country` or `county` level, they
#'   are derived on the fly instead -- see Details.
#'
#' @details
#' `*_coverage` = `*_screened / (*_target / 12 * *_months)`, where
#' `*_months` is the number of distinct months of data underlying that
#' test's row -- so a range shorter than a year is compared against a
#' proportionally smaller target rather than the full annual one. The CBE
#' and mammography targets ramp up over 2021-2030 (see
#' [get_breast_cbe_target_population()]).
#'
#' When `data` has no `cbe_target`/`mammogram_target` but `.by` narrows the
#' organisation unit grouping down to `country` or `county` (see `.by`),
#' they are fetched lazily via [get_breast_cbe_target_population()] and
#' [get_breast_mammogram_target_population()]: a single target each,
#' anchored to the earliest year present in `data`, unless `year` is
#' itself one of the columns named in `.by` -- in which case a separate
#' target is derived for each year present.
#'
#' @return A tibble with one row per organisation unit grouping (see `.by`),
#'   and the following columns: the organisation unit columns present in
#'   `data` (`country`, and `county`, `subcounty`, `ward`, `facility` as
#'   applicable), any `.by` period columns, `cbe_target`, `cbe_months`,
#'   `cbe_screened`, `cbe_coverage`, `cbe_normal`, `cbe_abnormal`,
#'   `cbe_abnormal_rate`, `mammogram_target`, `mammogram_months`,
#'   `mammogram_screened`, `mammogram_coverage`, `mammogram_birads_0_3`,
#'   `mammogram_birads_4`, `mammogram_birads_5`, `mammogram_birads_6`,
#'   `mammogram_normal`, `mammogram_abnormal`, `mammogram_abnormal_rate`.
#'   `*_target`, `*_months` and `*_coverage` are omitted only when `data`
#'   has no `cbe_target`/`mammogram_target` and `.by` does not narrow the
#'   organisation unit grouping down to `country` or `county` either (see
#'   `.by` and Details).
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', timeout = 300)
#' summarise_breast_screening(breast_data, .by = fiscal_year)
#'
#' \dontrun{
#' # Fetched at facility level, then re-aggregated up to county/subcounty
#' facility_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'facility')
#' summarise_breast_screening(facility_data, .by = c(county, subcounty, year, month))
#'
#' # Re-aggregated up to county instead -- targets/coverage are derived on
#' # the fly, even though facility_data itself has no targets
#' summarise_breast_screening(facility_data, .by = c(county, year, month))
#'
#' # Restrict to one subcounty, instead of filtering the result afterwards
#' summarise_breast_screening(
#'   facility_data,
#'   .by = c(county, subcounty, year, month),
#'   .filter = subcounty == 'Hamisi'
#' )
#' }

summarise_breast_screening <- function(data, .by = NULL, .filter = NULL) {

  age_group = element = category = value = period = target = NULL # due to NSE notes in R CMD check
  cbe_target = cbe_months = cbe_screened = cbe_abnormal = NULL
  mammogram_target = mammogram_months = mammogram_screened = mammogram_abnormal = NULL

  filter_quo <- enquo(.filter)
  if (!quo_is_null(filter_quo)) {
    data$cbe <- filter(data$cbe, !!filter_quo)
    data$mammogram <- filter(data$mammogram, !!filter_quo)
  }

  available_org_levels <- intersect(.org_levels, names(data$cbe))

  by_quo <- enquo(.by)
  requested <- names(eval_select(by_quo, data = data$cbe))
  group_keys <- .resolve_group_keys(quo_is_null(by_quo), requested, available_org_levels)

  # rename() with a quoted old name, not a bare `target` symbol -- a bare
  # symbol here intermittently tripped tidyselect's external-vector
  # deprecation warning once this closure started being invoked from
  # inside .resolve_screening_target() (which has its own local variable
  # named `target`), even though the two are unrelated call frames
  cbe_target_fn <- function(year, level) rename(get_breast_cbe_target_population(year, level = level), cbe_target = 'target')
  mammogram_target_fn <- function(year, level) rename(get_breast_mammogram_target_population(year, level = level), mammogram_target = 'target')

  cbe_resolved <- .resolve_screening_target(data$cbe_target, cbe_target_fn, 'cbe_target', data$cbe, group_keys, requested)
  mammogram_resolved <- .resolve_screening_target(data$mammogram_target, mammogram_target_fn, 'mammogram_target', data$cbe, group_keys, requested)

  data$cbe_target <- cbe_resolved$target
  data$mammogram_target <- mammogram_resolved$target
  has_target <- cbe_resolved$has_target
  by_year_target <- cbe_resolved$by_year

  by_cols <- setdiff(requested, group_keys)
  by_keys <- c(group_keys, by_cols)

  # CBE target covers ages 25-74; the age_group bands reported are 25-34,
  # 35-39, 40-55, 56-74 and 75+
  cbe <- data$cbe %>%
    filter(age_group %in% c('25-34', '35-39', '40-55', '56-74')) %>%
    summarise(
      cbe_months = n_distinct(period),
      cbe_screened = sum(value),
      cbe_normal = sum(if_else(element == 'Normal', value, 0)),
      cbe_abnormal = sum(if_else(element == 'Abnormal', value, 0)),
      .by = any_of(by_keys)
    ) %>%
    mutate(cbe_abnormal_rate = cbe_abnormal / cbe_screened)

  # Mammography target covers ages 40-74, i.e. the 40-55 and 56-74 bands
  mammogram <- data$mammogram %>%
    filter(age_group %in% c('40-55', '56-74')) %>%
    summarise(
      mammogram_months = n_distinct(period),
      mammogram_screened = sum(value),
      mammogram_birads_0_3 = sum(if_else(element == 'BIRADS 0-3', value, 0)),
      mammogram_birads_4 = sum(if_else(element == 'BIRADS 4', value, 0)),
      mammogram_birads_5 = sum(if_else(element == 'BIRADS 5', value, 0)),
      mammogram_birads_6 = sum(if_else(element == 'BIRADS 6', value, 0)),
      mammogram_abnormal = sum(if_else(category == 'Abnormal', value, 0)),
      .by = any_of(by_keys)
    ) %>%
    mutate(
      mammogram_normal = mammogram_screened - mammogram_abnormal,
      mammogram_abnormal_rate = mammogram_abnormal / mammogram_screened
    )

  target_join_keys <- if (by_year_target) c(group_keys, 'year') else group_keys

  summary <- if (has_target) {
    data$cbe_target %>%
      ungroup() %>%
      left_join(cbe, by = target_join_keys) %>%
      mutate(cbe_coverage = cbe_screened / (cbe_target / 12 * cbe_months)) %>%
      left_join(ungroup(data$mammogram_target), by = target_join_keys) %>%
      left_join(mammogram, by = by_keys) %>%
      mutate(mammogram_coverage = mammogram_screened / (mammogram_target / 12 * mammogram_months))
  } else {
    cbe %>% left_join(mammogram, by = by_keys)
  }

  summary <- summary %>%
    select(any_of(c(
      group_keys, by_cols,
      'cbe_target', 'cbe_months', 'cbe_screened', 'cbe_coverage',
      'cbe_normal', 'cbe_abnormal', 'cbe_abnormal_rate',
      'mammogram_target', 'mammogram_months', 'mammogram_screened', 'mammogram_coverage',
      'mammogram_birads_0_3', 'mammogram_birads_4', 'mammogram_birads_5', 'mammogram_birads_6',
      'mammogram_normal', 'mammogram_abnormal', 'mammogram_abnormal_rate'
    )))

  if (!has_target) {
    summary$cbe_months <- NULL
    summary$mammogram_months <- NULL
  }

  year <- .single_data_year(data, c('cbe', 'mammogram'))

  return(.new_screening_summary(summary, data, group_keys, year))
}
