#' Fetch the Raw Data Behind a Breast Cancer Screening Summary
#'
#' `get_breast_screening_data()` fetches the target populations and raw CBE/
#' mammogram data that [summarise_breast_screening()] needs, as a single
#' bundle, without aggregating them. Call this once and pass the result to
#' [summarise_breast_screening()] as many times as you like (e.g. with a
#' different `.by`) without re-fetching from KHIS.
#'
#' @details
#' Per the [Kenya National Cancer Screening and Early Diagnosis Guidelines
#' 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>),
#' mammography is "the recommended method of screening for women in the
#' average risk population," while breast ultrasound "is not recommended for
#' routine screening" (used only as an adjunct for women under 40 or to
#' complement mammography for dense breasts). Accordingly this fetches
#' [get_breast_cbe()] and [get_breast_mammogram()] -- the two tests with a
#' corresponding target population function -- and does not include
#' [get_breast_ultrasound()], which has no population-level target.
#'
#' CBE/mammogram data can be fetched at any `level`, but
#' [kpp2019][kpp2019::pop1] only provides population projections at
#' `"country"` and `"county"` granularity. So at `level = "subcounty"`,
#' `"ward"` or `"facility"`, `cbe_target` and `mammogram_target` are `NULL`,
#' and [summarise_breast_screening()] omits the `*_target`, `*_months` and
#' `*_coverage` columns from its output rather than erroring. The `level`
#' the data was fetched at is recorded in a `"level"` attribute on the
#' returned list, which is how [summarise_breast_screening()] knows whether
#' to include them.
#'
#' If `organisations` is used to filter to a subset of facilities, the
#' targets still represent the full country/county population -- they are
#' not reduced to match the filtered organisations -- so `*_coverage` is
#' only meaningful when `organisations` covers (or is left as) the whole
#' area being summarised.
#'
#' @param start_date The start date to retrieve data. Required, in the
#'   format `YYYY-MM-dd`. Its calendar year is also used to look up the
#'   CBE/mammography target ramp for that year.
#' @param end_date The ending date for data retrieval (default is the
#'   current date).
#' @param level The desired level of aggregation: `"country"` (default),
#'   `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `*_target` is
#'   only fetched at `"country"` or `"county"`, the levels supported by
#'   [get_breast_cbe_target_population()]; see Details.
#' @param organisations A list of organisation unit ids to filter the CBE/
#'   mammogram data to before aggregating. Does not filter the target
#'   populations; see Details.
#' @param ... Other analytics query options, forwarded to [get_breast_cbe()]
#'   and [get_breast_mammogram()] (and from there on to
#'   [get_analytics_formatted()] and the underlying KHIS analytics call).
#'
#' @return A list with four tibbles -- `cbe_target` (from
#'   [get_breast_cbe_target_population()], or `NULL` at `level =
#'   "subcounty"`, `"ward"` or `"facility"`), `mammogram_target` (from
#'   [get_breast_mammogram_target_population()], `NULL` under the same
#'   conditions), `cbe` (from [get_breast_cbe()]) and `mammogram` (from
#'   [get_breast_mammogram()]) -- with the requested `level` recorded in a
#'   `"level"` attribute.
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#'
#' # Re-summarise the same fetch different ways, with no further KHIS calls
#' summarise_breast_screening(breast_data)
#' summarise_breast_screening(breast_data, .by = fiscal_year)
#'
#' \dontrun{
#' # Facility-level data has no target population or coverage, only volumes
#' facility_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'facility')
#' summarise_breast_screening(facility_data)
#' }

get_breast_screening_data <- function(start_date,
                                      end_date = NULL,
                                      level = c('country', 'county', 'subcounty', 'ward', 'facility'),
                                      organisations = NULL,
                                      ...) {

  target = NULL # due to NSE notes in R CMD check

  level <- arg_match(level)
  target_year <- as.integer(format(as.Date(start_date), '%Y'))
  has_target <- level %in% c('country', 'county')

  data <- list(
    cbe_target = if (has_target) {
      get_breast_cbe_target_population(target_year, level = level) %>% rename(cbe_target = target)
    } else {
      NULL
    },
    mammogram_target = if (has_target) {
      get_breast_mammogram_target_population(target_year, level = level) %>% rename(mammogram_target = target)
    } else {
      NULL
    },
    cbe = get_breast_cbe(start_date, end_date = end_date, level = level, organisations = organisations, ...),
    mammogram = get_breast_mammogram(start_date, end_date = end_date, level = level, organisations = organisations, ...)
  )

  return(.new_screening_data(data, level))
}
