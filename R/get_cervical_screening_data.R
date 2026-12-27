#' Fetch the Raw Data Behind a Cervical Cancer Screening Summary
#'
#' `get_cervical_screening_data()` fetches the target population and raw
#' screened/positive/treated data that [summarise_cervical_screening()]
#' needs, as a single bundle, without aggregating them. Call this once and
#' pass the result to [summarise_cervical_screening()] as many times as you
#' like (e.g. with a different `.by`) without re-fetching from KHIS.
#'
#' @param start_date The start date to retrieve data. Required, in the
#'   format `YYYY-MM-dd`. Its calendar year is also used to look up the
#'   target population (see Details).
#' @param end_date The ending date for data retrieval (default is the
#'   current date).
#' @param level The desired level of aggregation: `"country"` (default),
#'   `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `target` is only
#'   fetched at `"country"` or `"county"`, the levels supported by
#'   [get_cervical_target_population()]; see Details.
#' @param organisations A list of organisation unit ids to filter the
#'   screened/positive/treated data to before aggregating. Does not filter
#'   the target population; see Details.
#' @param ... Other analytics query options, forwarded to
#'   [get_cervical_screened()], [get_cervical_positive()] and
#'   [get_cervical_treated()] (and from there on to
#'   [get_analytics_formatted()] and the underlying KHIS analytics call) --
#'   e.g. additional DHIS2 dimension/filter arguments. Not forwarded to
#'   [get_cervical_target_population()].
#'
#' @details
#' Screening data (`screened`, `positive`, `treated`) can be fetched at any
#' `level`, but [kpp2019][kpp2019::pop1] only provides population
#' projections at `"country"` and `"county"` granularity. So at
#' `level = "subcounty"`, `"ward"` or `"facility"`, `target` is `NULL` --
#' there is no population to compute a target or coverage against -- and
#' [summarise_cervical_screening()] omits `target`, `months` and `coverage`
#' from its output rather than erroring. The `level` the data was fetched at
#' is recorded in a `"level"` attribute on the returned list, which is how
#' [summarise_cervical_screening()] knows whether to include them.
#'
#' If `organisations` is used to filter to a subset of facilities, `target`
#' still represents the full country/county population from
#' [get_cervical_target_population()] -- it is not reduced to match the
#' filtered organisations -- so `coverage` is only meaningful when
#' `organisations` covers (or is left as) the whole area being summarised.
#'
#' @return A list with four tibbles -- `target` (from
#'   [get_cervical_target_population()], or `NULL` at `level = "subcounty"`,
#'   `"ward"` or `"facility"`), `screened` (from [get_cervical_screened()]),
#'   `positive` (from [get_cervical_positive()]) and `treated` (from
#'   [get_cervical_treated()]) -- with the requested `level` recorded in a
#'   `"level"` attribute.
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#'
#' # Re-summarise the same fetch different ways, with no further KHIS calls
#' summarise_cervical_screening(cervical_data)
#' summarise_cervical_screening(cervical_data, .by = fiscal_year)
#' summarise_cervical_screening(cervical_data, .by = month)
#'
#' \dontrun{
#' # Facility-level data has no target population or coverage, only volumes
#' facility_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'facility')
#' summarise_cervical_screening(facility_data)
#' }

get_cervical_screening_data <- function(start_date,
                                        end_date = NULL,
                                        level = c('country', 'county', 'subcounty', 'ward', 'facility'),
                                        organisations = NULL,
                                        ...) {

  level <- arg_match(level)
  target_year <- as.integer(format(as.Date(start_date), '%Y'))

  data <- list(
    target = if (level %in% c('country', 'county')) get_cervical_target_population(target_year, level = level) else NULL,
    screened = get_cervical_screened(start_date, end_date = end_date, level = level, organisations = organisations, ...),
    positive = get_cervical_positive(start_date, end_date = end_date, level = level, organisations = organisations, ...),
    treated = get_cervical_treated(start_date, end_date = end_date, level = level, organisations = organisations, ...)
  )

  return(.new_screening_data(data, level))
}
