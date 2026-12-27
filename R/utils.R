#' Shared Performance-Tier Colours
#'
#' Green/yellow/red for the "On target"/"Below target"/"Far below target"
#' tiers a `plot_*_county_coverage()`/`plot_*_*_rate_by_county()` function
#' assigns (via [.tier_by_rate()]) -- shared across cervical, breast and
#' colorectal charts, since these are universal semantic colours (traffic-
#' light performance), not a cancer-specific brand hue.
#' @noRd
.tier_palette <- c(
  green  = '#2E8B57',
  yellow = '#E8A33D',
  red    = '#C0392B'
)

#' Requires a Named Column in a Screening Summary
#'
#' Generalises `plot_cervical_*()`'s `.require_coverage_col()` to any
#' column name, for the breast/colorectal achievement charts, whose
#' coverage columns are named `cbe_coverage`, `mammogram_coverage` or
#' `coverage` (FOBT) rather than always `coverage`. Without this check,
#' plotting a summary that is missing the column fails deep inside ggplot2
#' with an unhelpful "Column `x` not found" error; this gives an
#' actionable one instead.
#'
#' @param data A tibble from a `summarise_*_screening()` function
#' @param col The column name required (e.g. `"cbe_coverage"`)
#' @param hint Optional additional `cli`-formatted bullet(s) explaining why
#'   `col` might be missing and what to do about it
#' @param arg_call The caller environment, for error messages
#'
#' @return `NULL`, invisibly, if `col` is present
#'
#' @noRd
.require_column <- function(data, col, hint = NULL, arg_call = caller_env()) {
  if (!col %in% names(data)) {
    message <- c('x' = '{.arg data} has no {.field {col}} column.')
    if (!is.null(hint)) message <- c(message, hint)
    cancerscreening_abort(message, call = arg_call)
  }

  return(invisible())
}

check_numeric <- function(number, arg = caller_arg(number), error_call = caller_env()) {

  check_required(number, arg = arg, call = error_call)

  if (!(is_scalar_double(number) || is_scalar_integerish(number))) {
    cancerscreening_abort(
      c('x' = '{.arg {arg}} should be scalar numeric'),
      class = 'cancerscreening_invalid_numeric',
      call = error_call
    )
  }
}

#' The current, official KHIS server
#' @noRd
.khis_server <- 'https://hiskenya.dha.go.ke'

#' Warns if the Configured KHIS Server Looks Wrong
#'
#' cancerscreening's data-retrieval functions call KHIS for data element and
#' dataset IDs specific to KHIS. If credentials were set for a different
#' DHIS2 instance, results may come back empty or meaningless, so this warns
#' (without blocking the call) when the configured server does not match
#' [.khis_server]. Comparison ignores case and a trailing slash.
#'
#' @return `NULL`, invisibly. Called for its side effect of warning.
#'
#' @noRd

.check_khis_server <- function(call = caller_env()) {

  server <- khis_base_url()

  if (is.null(server) || !nzchar(server)) {
    return(invisible())
  }

  normalise <- function(x) sub('/+$', '', tolower(x))
  khis_server <- .khis_server

  if (!identical(normalise(server), normalise(khis_server))) {
    cancerscreening_warn(
      c(
        '!' = 'The KHIS credentials are set for {.url {server}}, which does not look like the KHIS server.',
        'i' = 'cancerscreening functions rely on data element and dataset IDs specific to KHIS ({.url {khis_server}}); data retrieved from a different DHIS2 instance may be empty or incorrect.'
      ),
      call = call
    )
  }

  return(invisible())
}

#' Organisation Unit Column Names, Coarsest First
#' @noRd
.org_levels <- c('country', 'county', 'subcounty', 'ward', 'facility')

#' Resolves Which Organisation Unit Columns to Group a Screening Summary By
#'
#' * `.by` omitted entirely (`NULL`): grouped at the full organisation unit
#'   granularity the underlying data was fetched at -- e.g. one row per
#'   facility, if fetched at `level = "facility"`.
#' * `.by` given and names at least one organisation unit column: grouped
#'   by `"country"` plus whichever of those columns it named -- e.g.
#'   fetched at `level = "facility"`, then
#'   `.by = c(county, subcounty, year, month)` collapses ward and facility
#'   away, grouping by county and subcounty instead of the full fetched
#'   granularity.
#' * `.by` given but names no organisation unit column at all (e.g. `.by =
#'   year`, or `.by = c(year, month)`): grouped by `"country"` alone, i.e.
#'   a national rollup, regardless of the level the data happened to be
#'   fetched at -- since there is nothing in `.by` saying which place to
#'   keep rows separate for.
#'
#' @param by_is_null Whether `.by` itself was `NULL` (the default,
#'   `rlang::quo_is_null(rlang::enquo(.by))`) as opposed to given but
#'   selecting no organisation unit column
#' @param requested Character vector of all column names resolved from
#'   `.by` (i.e. `names(tidyselect::eval_select(enquo(.by), data = ...))`)
#' @param available_org_levels Character vector of organisation unit
#'   columns actually present in the fetched data (e.g.
#'   `c('country', 'county', 'subcounty', 'ward', 'facility')` if fetched
#'   at `level = "facility"`)
#'
#' @return Character vector of organisation unit columns to group by, in
#'   [.org_levels] order, always including `"country"`
#'
#' @noRd
.resolve_group_keys <- function(by_is_null, requested, available_org_levels) {
  requested_org_levels <- intersect(available_org_levels, requested)

  group_keys <- if (length(requested_org_levels) > 0) {
    union('country', requested_org_levels)
  } else if (by_is_null) {
    available_org_levels
  } else {
    'country'
  }

  intersect(.org_levels, group_keys)
}

strip_organisation_suffix <- function(.data, level) {

  rename_map <- c(country = 'kenya')
  if (level >= 3) rename_map <- c(rename_map, subcounty = 'sub_county')
  if (level >= 4) rename_map <- c(rename_map, ward = 'county_assembly_ward')
  if (level == 5) rename_map <- c(rename_map, facility = 'health_facility')

  .data <- rename(.data, any_of(rename_map))

  if (level >= 2) {
    .data <- mutate(.data, across(
      any_of(c('county', 'subcounty', 'ward')),
      ~ str_remove(.x, ' (County|Sub County|Ward)$')
    ))
  }

  return(.data)
}

#' Normalises a County Name for Fuzzy Matching
#'
#' Reduces a county name to letters only, upper-cased, with a trailing
#' "City" dropped (kpp2019's "Nairobi City" is the only county name that
#' has one). This is the key [.align_county_to_khis()] matches on, so
#' spelling differences that are purely punctuation or spacing (hyphen vs
#' space, "City" vs no "City") do not need to be enumerated by hand.
#'
#' @param county A character vector of county names
#'
#' @return A character vector of normalised keys
#'
#' @noRd
.county_key <- function(county) {
  county <- gsub('(?i)\\s*city$', '', county, perl = TRUE)
  toupper(gsub('[^A-Za-z]', '', county))
}

#' Aligns kpp2019 County Names to Their KHIS Spelling
#'
#' kpp2019 and KHIS spell a handful of county names differently: kpp2019
#' hyphenates ("Elgeyo-Marakwet", "Taita-Taveta", "Tharaka-Nithi",
#' "Trans-Nzoia") where KHIS uses a space, and kpp2019 uses Nairobi's full
#' gazetted name, "Nairobi City", where KHIS just says "Nairobi". Left
#' un-aligned, joining kpp2019-sourced target population data against
#' KHIS-sourced screening data by county silently drops these five
#' counties as unmatched (`NA` target, `NA` coverage), with no warning.
#'
#' Matching is done on a normalised key ([.county_key()]) rather than a
#' hardcoded name-for-name table, so it survives punctuation and spacing
#' differences without needing to know every county's exact KHIS spelling
#' in advance.
#'
#' @param county A character vector of county names from a kpp2019-sourced
#'   tibble (e.g. the `county` column of
#'   `get_cervical_target_population(level = 'county')`).
#' @param khis_county A character vector of county names as reported by
#'   KHIS (e.g. the `county` column of
#'   `get_cervical_screened(level = 'county')`), used as the canonical
#'   spelling `county` is aligned to.
#'
#' @return `county`, with any entry that has a normalised-key match in
#'   `khis_county` replaced by that match's KHIS spelling; entries with no
#'   match (e.g. when `khis_county` is empty, or genuinely does not cover
#'   that county) are returned unchanged.
#'
#' @noRd
.align_county_to_khis <- function(county, khis_county) {
  khis_lookup <- unique(khis_county)
  aligned <- khis_lookup[match(.county_key(county), .county_key(khis_lookup))]
  coalesce(aligned, county)
}

#' The Single Calendar Year Covered by a Bundle of Period-Bearing Tibbles
#'
#' Used to record a `"year"` attribute on a `summarise_*_screening()`
#' result (see [.new_screening_summary()]) when the underlying data happens
#' to cover exactly one calendar year -- e.g. so `plot_cervical_trend()` can
#' put that year in its title when `.by = month` was used without also
#' including `year`, and so there is no `year` column to read it from
#' directly.
#'
#' @param data A list as returned by a `get_*_screening_data()` function
#' @param pieces Names of the `period`-bearing tibbles within `data` to
#'   check (e.g. `c('screened', 'positive', 'treated')` for cervical)
#'
#' @return The single calendar year covered by every row across `pieces`,
#'   or `NULL` if the data spans more than one year (or `pieces` has no
#'   rows at all)
#'
#' @noRd
.single_data_year <- function(data, pieces) {
  periods <- do.call(c, lapply(data[pieces], function(x) x$period))
  years <- unique(year(periods))
  if (length(years) == 1) years else NULL
}

#' Reconstructs a Screening Summary as a Classed Tibble
#'
#' Wraps the tibble a `summarise_*_screening()` function builds in the
#' `cancerscreening_summary` class via [tibble::new_tibble()] -- rather
#' than assigning `class<-` directly, which does not set up a tibble's
#' internals the same way -- carrying two pieces of metadata the
#' `plot_cervical_*()` functions read to decide what belongs in a chart
#' title:
#'
#' * `level`: the organisation unit level the data was fetched at (e.g.
#'   `"county"`), taken from the `"level"` attribute a `get_*_screening_data()`
#'   function set on its input `data`, or the finest of `group_keys` if
#'   that is unavailable (e.g. a manually built bundle in a test).
#' * `year`: the single calendar year covered by the underlying data, from
#'   [.single_data_year()]; `NULL` if the data spans more than one year.
#'
#' @param summary The tibble built by a `summarise_*_screening()` function
#' @param data The `get_*_screening_data()`-shaped list `summary` was built
#'   from
#' @param group_keys Character vector of organisation unit columns used to
#'   group `summary` (e.g. `c('country', 'county')`)
#' @param year From [.single_data_year()]
#'
#' @return `summary`, classed `cancerscreening_summary`, with `level` and
#'   `year` attributes set
#'
#' @noRd
.new_screening_summary <- function(summary, data, group_keys, year) {
  level <- attr(data, 'level') %||% group_keys[length(group_keys)]

  new_tibble(
    summary,
    nrow = nrow(summary),
    class = 'cancerscreening_summary',
    level = level,
    year = year
  )
}

#' Classes a `get_*_screening_data()` Bundle
#'
#' The list a `get_*_screening_data()` function returns is not a tibble (its
#' tibbles have different numbers of rows), so it is classed the ordinary
#' way -- via `class<-` -- rather than [tibble::new_tibble()], which is only
#' for tibbles (see [.new_screening_summary()]).
#'
#' @param data The list to class (e.g. `list(target = ..., screened = ...)`)
#' @param level The organisation unit level `data` was fetched at, recorded
#'   in a `"level"` attribute; read back by `summarise_*_screening()` via
#'   [.new_screening_summary()] and by the `"level"` argument of the
#'   underlying `get_*()` calls it was set from
#'
#' @return `data`, classed `cancerscreening_screening_data`, with a
#'   `"level"` attribute
#'
#' @noRd
.new_screening_data <- function(data, level) {
  attr(data, 'level') <- level
  class(data) <- c('cancerscreening_screening_data', class(data))
  data
}

#' Derives Target Population On the Fly When Re-Aggregating Up to Country/County
#'
#' `data` fetched at `level = "subcounty"`, `"ward"` or `"facility"` has no
#' pre-fetched target population, since [kpp2019][kpp2019::pop1] has none
#' below county level. But `.by` can re-aggregate such `data` back up to
#' country or county level (see [.resolve_group_keys()]), where kpp2019
#' *does* have population data -- this fetches it lazily in that case,
#' rather than leaving `target`/`coverage` permanently unavailable just
#' because of the level `data` happened to be fetched at.
#'
#' If `year` is one of the columns requested in `.by`, a separate target is
#' derived for each distinct year present in `reference` (kpp2019's
#' population, and so the target derived from it, differs by year -- see
#' [get_cervical_target_population()]). Otherwise, a single target is
#' derived, anchored to the earliest year present in `reference`, mirroring
#' how [get_cervical_screening_data()] anchors its own target fetch to the
#' calendar year of `start_date`.
#'
#' @param target_fn A `get_*_target_population()`-shaped function,
#'   `function(year, level)`
#' @param reference The raw KHIS-sourced tibble to read `year` values from
#'   (e.g. `data$screened`)
#' @param group_keys Character vector of organisation unit columns to
#'   group by; only called when this is a non-empty subset of
#'   `c('country', 'county')`
#' @param requested Character vector of all column names resolved from
#'   `.by`
#'
#' @return A list: `target` (the derived target tibble; has a `year`
#'   column when derived per-year) and `by_year` (whether `target` has
#'   that `year` column, and so needs it as part of the join key it is
#'   joined to `reference`-derived data by)
#'
#' @noRd
.derive_target_population <- function(target_fn, reference, group_keys, requested) {
  target_level <- if ('county' %in% group_keys) 'county' else 'country'

  if ('year' %in% requested) {
    years <- sort(unique(reference$year))
    target <- bind_rows(lapply(years, function(yr) mutate(target_fn(yr, level = target_level), year = yr)))
    return(list(target = target, by_year = TRUE))
  }

  year <- min(reference$year, na.rm = TRUE)
  list(target = target_fn(year, level = target_level), by_year = FALSE)
}

#' Resolves a Screening Target Population for summarise_*_screening()
#'
#' Shared by [summarise_cervical_screening()], [summarise_breast_screening()]
#' and [summarise_colorectal_screening()]: given a target tibble that may or
#' may not already have been pre-fetched, works out whether it needs to be
#' derived on the fly, coarsened to match `group_keys`, have its county
#' names aligned to KHIS's spelling, or restricted to the counties/years
#' `reference` actually has -- so each caller does this once per target
#' column instead of repeating the same handful of steps inline.
#'
#' * If `target` is `NULL` (no pre-fetched target, i.e. `data` was fetched
#'   at `level = "subcounty"`, `"ward"` or `"facility"`), or `target` is
#'   pre-fetched but `requested` (i.e. `.by`) includes `year`, one is
#'   derived on the fly via [.derive_target_population()] whenever
#'   `group_keys` is a non-empty subset of `c('country', 'county')`, and
#'   restricted afterwards to just the counties (and years, if derived
#'   per-year) `reference` actually has -- unlike a pre-fetched target,
#'   which is deliberately left at the full population, un-reduced by
#'   `organisations` (see e.g. [get_cervical_screening_data()]'s Details).
#'   A pre-fetched target is always a single snapshot anchored to one
#'   year (the calendar year of the `start_date` it was fetched with), so
#'   it cannot correctly represent more than one year on its own --
#'   deriving fresh, per-year values instead is what makes `.by = year`
#'   (or any `.by` including `year`) return a different target for each
#'   year, rather than the same snapshot broadcast to every row. This
#'   never needs another KHIS call, since `target_fn` (a
#'   `get_*_target_population()`) reads from kpp2019 directly.
#' * A target (pre-fetched or derived) is always fetched/derived at exactly
#'   `group_keys`'s level, or at `county` level when `group_keys` asks for
#'   something coarser (e.g. `group_keys = "country"` alone, from `data`
#'   fetched at `level = "county"`) -- coarsened down to `group_keys` by
#'   summing, since kpp2019's county populations do sum to the country
#'   total.
#' * A target with a `county` column has its county names aligned to
#'   KHIS's spelling (see [.align_county_to_khis()]) before being returned,
#'   ready to join against `reference`.
#'
#' @param target The `data$<target_field>` tibble as returned by a
#'   `get_*_screening_data()` bundle, or `NULL` if `data` was fetched below
#'   county level (no pre-fetched target)
#' @param target_fn A `get_*_target_population()`-shaped function,
#'   `function(year, level)`, whose result already has `target_col` as its
#'   population column name (see e.g. how `summarise_breast_screening()`
#'   renames `target` to `cbe_target`/`mammogram_target` before passing it)
#' @param target_col The name of `target`'s population column, e.g.
#'   `"target"`, `"cbe_target"` or `"mammogram_target"`
#' @param reference The raw KHIS-sourced tibble `target` is ultimately
#'   joined against (e.g. `data$screened`, `data$cbe`, `data$fobt`)
#' @param group_keys,requested As resolved by [.resolve_group_keys()]
#'
#' @return A list: `target` (the resolved target tibble, or `NULL` if
#'   there still isn't one), `has_target` and `by_year` (whether `target`
#'   has a `year` column, and so needs it as part of any join key it is
#'   used with)
#'
#' @noRd
.resolve_screening_target <- function(target, target_fn, target_col, reference, group_keys, requested) {
  county = NULL # due to NSE notes in R CMD check

  had_prefetched_target <- !is.null(target)
  needs_per_year <- 'year' %in% requested

  # A pre-fetched target is always a single snapshot anchored to one year
  # (get_*_screening_data() fetches it for the calendar year of
  # start_date), so it cannot correctly represent more than one year on
  # its own. If .by asks for a separate row per year, re-derive the
  # target fresh -- per year -- via target_fn instead of reusing that one
  # snapshot for every year; this never needs a KHIS call, since
  # target_fn (a get_*_target_population()) reads from kpp2019 directly.
  # A pre-fetched target is always fetched at exactly group_keys's level
  # in every other case, so the subset check below is automatically
  # satisfied whenever had_prefetched_target is TRUE.
  should_derive <- (!had_prefetched_target || needs_per_year) && all(group_keys %in% c('country', 'county'))

  has_target <- had_prefetched_target
  by_year_target <- FALSE
  was_derived <- FALSE

  if (should_derive) {
    derived <- .derive_target_population(target_fn, reference, group_keys, requested)
    target <- derived$target
    by_year_target <- derived$by_year
    has_target <- TRUE
    was_derived <- TRUE
  }

  if (has_target) {
    target_levels <- intersect(.org_levels, names(target))
    if (!all(target_levels %in% group_keys)) {
      target <- summarise(target, "{target_col}" := sum(.data[[target_col]]), .by = any_of(group_keys))
    }
  }

  if (has_target && 'county' %in% group_keys) {
    target <- mutate(target, county = .align_county_to_khis(county, reference$county))
  }

  if (has_target && was_derived) {
    # a freshly derived target covers every county in Kenya (and, if
    # by_year_target, every county crossed with every year present);
    # scope it down to just the (county[, year]) combinations actually
    # present in reference -- unlike a pre-fetched target, which is
    # deliberately left at full population, un-reduced by organisations
    # (see e.g. get_cervical_screening_data()'s Details)
    restrict_keys <- c(if ('county' %in% names(target)) 'county', if (by_year_target) 'year')
    if (length(restrict_keys) > 0) {
      target <- semi_join(target, reference, by = restrict_keys)
    }
  }

  list(target = target, has_target = has_target, by_year = by_year_target)
}

add_fiscal_year <- function(.data, fiscal_start = 7) {

  period = year_quarter = fiscal_year_num = NULL

  check_numeric(fiscal_start)

  .data %>%
    mutate(
      year_quarter = quarter(period, fiscal_start = fiscal_start, type = 'year.quarter'),
      fiscal_year_num = trunc(year_quarter),
      quarter = factor(str_glue('Q{round((year_quarter - fiscal_year_num) * 10)}')),
      fiscal_year = factor(str_glue('{fiscal_year_num - 1}/{fiscal_year_num}')),
      year_quarter = NULL,
      fiscal_year_num = NULL
    )
}
