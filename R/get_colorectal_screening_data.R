#' Fetch the Raw Data Behind a Colorectal Cancer Screening Summary
#'
#' `get_colorectal_screening_data()` fetches the target population and raw
#' FOBT/colonoscopy data that [summarise_colorectal_screening()] needs, as a
#' single bundle, without aggregating them. Call this once and pass the
#' result to [summarise_colorectal_screening()] as many times as you like
#' (e.g. with a different `.by`) without re-fetching from KHIS.
#'
#' @details
#' Per the [Kenya National Cancer Screening and Early Diagnosis Guidelines
#' 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>),
#' FOBT and colonoscopy are not two independent, additive screening options:
#' average-risk clients are "offered an annual FOBT," and a positive FOBT is
#' to be followed by colonoscopy (colonoscopy is also the primary test
#' offered directly to increased/high-risk clients). This fetches both, so
#' [summarise_colorectal_screening()] can follow that structure rather than
#' simply adding the two together.
#'
#' FOBT/colonoscopy data can be fetched at any `level`, but
#' [kpp2019][kpp2019::pop1] only provides population projections at
#' `"country"` and `"county"` granularity. So at `level = "subcounty"`,
#' `"ward"` or `"facility"`, `target` is `NULL`, and
#' [summarise_colorectal_screening()] omits `target`, `months` and
#' `coverage` from its output rather than erroring. The `level` the data was
#' fetched at is recorded in a `"level"` attribute on the returned list,
#' which is how [summarise_colorectal_screening()] knows whether to include
#' them.
#'
#' If `organisations` is used to filter to a subset of facilities, `target`
#' still represents the full country/county population -- it is not reduced
#' to match the filtered organisations -- so `coverage` is only meaningful
#' when `organisations` covers (or is left as) the whole area being
#' summarised.
#'
#' @param start_date The start date to retrieve data. Required, in the
#'   format `YYYY-MM-dd`. Its calendar year is also used to look up the
#'   target ramp for that year.
#' @param end_date The ending date for data retrieval (default is the
#'   current date).
#' @param level The desired level of aggregation: `"country"` (default),
#'   `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `target` is only
#'   fetched at `"country"` or `"county"`, the levels supported by
#'   [get_colorectal_target_population()]; see Details.
#' @param organisations A list of organisation unit ids to filter the FOBT/
#'   colonoscopy data to before aggregating. Does not filter the target
#'   population; see Details.
#' @param ... Other analytics query options, forwarded to
#'   [get_colorectal_fobt()] and [get_colorectal_colonoscopy()] (and from
#'   there on to [get_analytics_formatted()] and the underlying KHIS
#'   analytics call).
#'
#' @return A list with three tibbles -- `target` (from
#'   [get_colorectal_target_population()], or `NULL` at `level =
#'   "subcounty"`, `"ward"` or `"facility"`), `fobt` (from
#'   [get_colorectal_fobt()]) and `colonoscopy` (from
#'   [get_colorectal_colonoscopy()]) -- with the requested `level` recorded
#'   in a `"level"` attribute.
#'
#' @export
#'
#' @examplesIf khis_has_cred()
#' colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
#'
#' # Re-summarise the same fetch different ways, with no further KHIS calls
#' summarise_colorectal_screening(colorectal_data)
#' summarise_colorectal_screening(colorectal_data, .by = fiscal_year)
#'
#' \dontrun{
#' # Facility-level data has no target population or coverage, only volumes
#' facility_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'facility')
#' summarise_colorectal_screening(facility_data)
#' }

get_colorectal_screening_data <- function(start_date,
                                          end_date = NULL,
                                          level = c('country', 'county', 'subcounty', 'ward', 'facility'),
                                          organisations = NULL,
                                          ...) {

  level <- arg_match(level)
  target_year <- as.integer(format(as.Date(start_date), '%Y'))

  data <- list(
    target = if (level %in% c('country', 'county')) get_colorectal_target_population(target_year, level = level) else NULL,
    fobt = get_colorectal_fobt(start_date, end_date = end_date, level = level, organisations = organisations, ...),
    colonoscopy = get_colorectal_colonoscopy(start_date, end_date = end_date, level = level, organisations = organisations, ...)
  )

  return(.new_screening_data(data, level))
}
