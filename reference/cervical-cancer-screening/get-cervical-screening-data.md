# Fetch the Raw Data Behind a Cervical Cancer Screening Summary


`get_cervical_screening_data()` fetches the target population and raw screened/positive/treated data that [`summarise_cervical_screening()`](./summarise-cervical-screening.md) needs, as a single bundle, without aggregating them. Call this once and pass the result to [`summarise_cervical_screening()`](./summarise-cervical-screening.md) as many times as you like (e.g. with a different `.by`) without re-fetching from KHIS.

## Usage

```r
get_cervical_screening_data(
  start_date,
  end_date = NULL,
  level = c("country", "county", "subcounty", "ward", "facility"),
  organisations = NULL,
  ...
)
```

## Arguments

| Argument | Description |
|---|---|
| `start_date` | The start date to retrieve data. Required, in the format `YYYY-MM-dd`. Its calendar year is also used to look up the target population (see Details). |
| `end_date` | The ending date for data retrieval (default is the current date). |
| `level` | The desired level of aggregation: `"country"` (default), `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `target` is only fetched at `"country"` or `"county"`, the levels supported by [`get_cervical_target_population()`](../target-population/target-population.md); see Details. |
| `organisations` | A list of organisation unit ids to filter the screened/positive/treated data to before aggregating. Does not filter the target population; see Details. |
| `...` | Other analytics query options, forwarded to [`get_cervical_screened()`](./get-cervical-screened.md), [`get_cervical_positive()`](./get-cervical-positive.md) and [`get_cervical_treated()`](./get-cervical-treated.md) (and from there on to [`get_analytics_formatted()`](../analytics-table-data/get-analytics-formatted.md) and the underlying KHIS analytics call) -- e.g. additional DHIS2 dimension/filter arguments. Not forwarded to [`get_cervical_target_population()`](../target-population/target-population.md). |

## Value

A list with four tibbles -- `target` (from [`get_cervical_target_population()`](../target-population/target-population.md), or `NULL` at `level = "subcounty"`, `"ward"` or `"facility"`), `screened` (from [`get_cervical_screened()`](./get-cervical-screened.md)), `positive` (from [`get_cervical_positive()`](./get-cervical-positive.md)) and `treated` (from [`get_cervical_treated()`](./get-cervical-treated.md)) -- with the requested `level` recorded in a `"level"` attribute.

## Details

Screening data (`screened`, `positive`, `treated`) can be fetched at any `level`, but [kpp2019](https://rdrr.io/cran/kpp2019/man/pop1.html) only provides population projections at `"country"` and `"county"` granularity. So at `level = "subcounty"`, `"ward"` or `"facility"`, `target` is `NULL` -- there is no population to compute a target or coverage against -- and [`summarise_cervical_screening()`](./summarise-cervical-screening.md) omits `target`, `months` and `coverage` from its output rather than erroring. The `level` the data was fetched at is recorded in a `"level"` attribute on the returned list, which is how [`summarise_cervical_screening()`](./summarise-cervical-screening.md) knows whether to include them.

If `organisations` is used to filter to a subset of facilities, `target` still represents the full country/county population from [`get_cervical_target_population()`](../target-population/target-population.md) -- it is not reduced to match the filtered organisations -- so `coverage` is only meaningful when `organisations` covers (or is left as) the whole area being summarised.

## Examples

``` r
cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county')

# Re-summarise the same fetch different ways, with no further KHIS calls
summarise_cervical_screening(cervical_data)
summarise_cervical_screening(cervical_data, .by = fiscal_year)
summarise_cervical_screening(cervical_data, .by = month)

# Facility-level data has no target population or coverage, only volumes
facility_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_cervical_screening(facility_data)
```
