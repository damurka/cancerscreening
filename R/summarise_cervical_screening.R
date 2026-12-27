#' Summarise Cervical Cancer Screening Data Already Fetched
#'
#' `summarise_cervical_screening()` does the aggregation, joining and
#' coverage calculation for a bundle fetched with
#' [get_cervical_screening_data()], for the `25-49` target age group:
#' eligible target population, screening volumes and method mix (VIA, HPV,
#' Pap Smear), positivity rates, and precancerous treatment volumes and
#' method mix (Thermoablation, Cryotherapy, LEEP, Other). Fetch once with
#' [get_cervical_screening_data()], then call this as many times as you
#' like -- e.g. with a different `.by` -- without re-fetching from KHIS.
#'
#' @param data A list as returned by [get_cervical_screening_data()]: a
#'   `target`, `screened`, `positive` and `treated` tibble, with the
#'   organisation unit level fetched recorded in a `"level"` attribute.
#' @param .filter Optional, an unquoted logical expression used to filter
#'   `screened`, `positive` and `treated` (not `target`) before aggregating,
#'   e.g. `.filter = subcounty == 'Hamisi'` or
#'   `.filter = ward %in% c('Ward A', 'Ward B')`. Works like
#'   [dplyr::filter()]'s condition, evaluated with `data`'s columns in
#'   scope (any organisation unit, period, `age_group` or `element`
#'   column). `target` is left as-is, matching how the `organisations`
#'   argument of [get_cervical_screening_data()] does not reduce it either
#'   -- see its Details.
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
#'   If `data` already has a `target` (fetched at `level = "country"` or
#'   `"county"`), `.by` can still go coarser than that -- e.g. `.by =
#'   year` alone, or `.by = country` explicitly, on `data` fetched at
#'   `level = "county"` -- and sums the county-level `target` down to a
#'   single national total instead of staying at county granularity. It
#'   cannot go finer, since kpp2019 has no population data below county
#'   level.
#'
#'   If `data` has no `target` (fetched at `level = "subcounty"`, `"ward"`
#'   or `"facility"`) but `.by` re-aggregates it back up to `country` or
#'   `county` level, `target` (and `coverage`) is derived on the fly at
#'   that point instead of staying unavailable -- see Details.
#'
#' @details
#' * `coverage` = `total_screened / (target / 12 * months)`, where `target`
#'   is the annual target described in [get_cervical_target_population()]
#'   (the female population aged 25-49, divided by 5, using the population
#'   projected for 2025 or 2030 depending on the year) and `months` is the
#'   number of distinct months of data underlying each row -- so a range
#'   shorter than a year is compared against a proportionally smaller
#'   target rather than the full annual one.
#' * `via_positivity`, `hpv_positivity`, `pap_positivity` = positive results
#'   divided by the number screened by that method. Expected ranges are
#'   roughly 5-10% for VIA, 5-25% for HPV and 1-5% for Pap Smear.
#' * `treatment_rate` = `total_treated / via_positive`, since VIA is used for
#'   triage even for HPV-positive clients, so VIA positives approximate the
#'   population requiring treatment.
#'
#' When `data` has no `target` but `.by` narrows the organisation unit
#' grouping down to `country` or `county` (see `.by`), the target
#' population is fetched lazily via [get_cervical_target_population()]: a
#' single target, anchored to the earliest year present in `data`, unless
#' `year` is itself one of the columns named in `.by` -- in which case a
#' separate target is derived for each year present (since the target
#' [kpp2019][kpp2019::pop1] gives differs by year), joined in alongside it.
#'
#' @return A tibble with one row per organisation unit grouping (see `.by`),
#'   and the following columns: the organisation unit columns present in
#'   `data` (`country`, and `county`, `subcounty`, `ward`, `facility` as
#'   applicable), any `.by` period columns, `target`, `months`,
#'   `total_screened`, `coverage`, `via_screened`, `via_prop`,
#'   `hpv_screened`, `hpv_prop`, `pap_screened`, `pap_prop`, `via_positive`,
#'   `via_positivity`, `hpv_positive`, `hpv_positivity`, `pap_positive`,
#'   `pap_positivity`, `total_treated`, `treatment_rate`, `thermoablation`,
#'   `thermoablation_prop`, `cryotherapy`, `cryotherapy_prop`, `leep`,
#'   `leep_prop`, `other_treatment`, `other_treatment_prop`. `target`,
#'   `months` and `coverage` are omitted only when `data` has no `target`
#'   and `.by` does not narrow the organisation unit grouping down to
#'   `country` or `county` either (see `.by` and Details).
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', timeout = 300)
#' summarise_cervical_screening(cervical_data, .by = fiscal_year)
#'
#' \dontrun{
#' # Fetched at facility level, then re-aggregated up to county/subcounty
#' facility_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'facility')
#' summarise_cervical_screening(facility_data, .by = c(county, subcounty, year, month))
#'
#' # Re-aggregated up to county instead -- target/coverage are derived on
#' # the fly, even though facility_data itself has no target
#' summarise_cervical_screening(facility_data, .by = c(county, year, month))
#'
#' # Restrict to one subcounty, instead of filtering the result afterwards
#' summarise_cervical_screening(
#'   facility_data,
#'   .by = c(county, subcounty, year, month),
#'   .filter = subcounty == 'Hamisi'
#' )
#' }

summarise_cervical_screening <- function(data, .by = NULL, .filter = NULL) {

  age_group = element = value = period = target = months = NULL # due to NSE notes in R CMD check
  total_screened = via_screened = hpv_screened = pap_screened = NULL
  via_positive = hpv_positive = pap_positive = NULL
  total_treated = thermoablation = cryotherapy = leep = other_treatment = NULL

  filter_quo <- enquo(.filter)
  if (!quo_is_null(filter_quo)) {
    data$screened <- filter(data$screened, !!filter_quo)
    data$positive <- filter(data$positive, !!filter_quo)
    data$treated <- filter(data$treated, !!filter_quo)
  }

  available_org_levels <- intersect(.org_levels, names(data$screened))

  by_quo <- enquo(.by)
  requested <- names(eval_select(by_quo, data = data$screened))
  group_keys <- .resolve_group_keys(quo_is_null(by_quo), requested, available_org_levels)

  resolved <- .resolve_screening_target(
    data$target, get_cervical_target_population, 'target', data$screened, group_keys, requested
  )
  data$target <- resolved$target
  has_target <- resolved$has_target
  by_year_target <- resolved$by_year

  by_cols <- setdiff(requested, group_keys)
  by_keys <- c(group_keys, by_cols)

  screened <- data$screened %>%
    filter(age_group == '25-49') %>%
    summarise(
      months = n_distinct(period),
      total_screened = sum(value),
      via_screened = sum(if_else(element == 'VIA', value, 0)),
      hpv_screened = sum(if_else(element == 'HPV', value, 0)),
      pap_screened = sum(if_else(element == 'Pap Smear', value, 0)),
      .by = any_of(by_keys)
    ) %>%
    mutate(
      via_prop = via_screened / total_screened,
      hpv_prop = hpv_screened / total_screened,
      pap_prop = pap_screened / total_screened
    )

  positive <- data$positive %>%
    filter(age_group == '25-49') %>%
    summarise(
      via_positive = sum(if_else(element == 'VIA', value, 0)),
      hpv_positive = sum(if_else(element == 'HPV', value, 0)),
      pap_positive = sum(if_else(element == 'Pap Smear', value, 0)),
      .by = any_of(by_keys)
    )

  treated <- data$treated %>%
    filter(age_group == '25-49') %>%
    summarise(
      total_treated = sum(value),
      thermoablation = sum(if_else(element == 'Thermoablation', value, 0)),
      cryotherapy = sum(if_else(element == 'Cryotherapy', value, 0)),
      leep = sum(if_else(element == 'LEEP', value, 0)),
      other_treatment = sum(if_else(element == 'Other', value, 0)),
      .by = any_of(by_keys)
    ) %>%
    mutate(
      thermoablation_prop = thermoablation / total_treated,
      cryotherapy_prop = cryotherapy / total_treated,
      leep_prop = leep / total_treated,
      other_treatment_prop = other_treatment / total_treated
    )

  target_join_keys <- if (by_year_target) c(group_keys, 'year') else group_keys

  summary <- if (has_target) {
    data$target %>%
      left_join(screened, by = target_join_keys) %>%
      mutate(coverage = total_screened / (target / 12 * months))
  } else {
    screened
  }

  summary <- summary %>%
    left_join(positive, by = by_keys) %>%
    mutate(
      via_positivity = via_positive / via_screened,
      hpv_positivity = hpv_positive / hpv_screened,
      pap_positivity = pap_positive / pap_screened
    ) %>%
    left_join(treated, by = by_keys) %>%
    mutate(treatment_rate = total_treated / via_positive) %>%
    select(any_of(c(
      group_keys, by_cols, 'target', 'months', 'total_screened', 'coverage',
      'via_screened', 'via_prop', 'hpv_screened', 'hpv_prop', 'pap_screened', 'pap_prop',
      'via_positive', 'via_positivity', 'hpv_positive', 'hpv_positivity', 'pap_positive', 'pap_positivity',
      'total_treated', 'treatment_rate',
      'thermoablation', 'thermoablation_prop', 'cryotherapy', 'cryotherapy_prop',
      'leep', 'leep_prop', 'other_treatment', 'other_treatment_prop'
    )))

  if (!has_target) summary$months <- NULL

  year <- .single_data_year(data, c('screened', 'positive', 'treated'))

  return(.new_screening_summary(summary, data, group_keys, year))
}
