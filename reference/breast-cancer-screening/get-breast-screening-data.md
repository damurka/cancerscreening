# Fetch the Raw Data Behind a Breast Cancer Screening Summary


`get_breast_screening_data()` fetches the target populations and raw CBE/ mammogram data that [`summarise_breast_screening()`](./summarise-breast-screening.md) needs, as a single bundle, without aggregating them. Call this once and pass the result to [`summarise_breast_screening()`](./summarise-breast-screening.md) as many times as you like (e.g. with a different `.by`) without re-fetching from KHIS.

## Usage

```r
get_breast_screening_data(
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
| `start_date` | The start date to retrieve data. Required, in the format `YYYY-MM-dd`. Its calendar year is also used to look up the CBE/mammography target ramp for that year. |
| `end_date` | The ending date for data retrieval (default is the current date). |
| `level` | The desired level of aggregation: `"country"` (default), `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `*_target` is only fetched at `"country"` or `"county"`, the levels supported by [`get_breast_cbe_target_population()`](../target-population/target-population.md); see Details. |
| `organisations` | A list of organisation unit ids to filter the CBE/ mammogram data to before aggregating. Does not filter the target populations; see Details. |
| `...` | Other analytics query options, forwarded to [`get_breast_cbe()`](./get-breast-cbe.md) and [`get_breast_mammogram()`](./get-breast-mammogram.md) (and from there on to [`get_analytics_formatted()`](../analytics-table-data/get-analytics-formatted.md) and the underlying KHIS analytics call). |

## Value

A list with four tibbles -- `cbe_target` (from [`get_breast_cbe_target_population()`](../target-population/target-population.md), or `NULL` at `level = "subcounty"`, `"ward"` or `"facility"`), `mammogram_target` (from [`get_breast_mammogram_target_population()`](../target-population/target-population.md), `NULL` under the same conditions), `cbe` (from [`get_breast_cbe()`](./get-breast-cbe.md)) and `mammogram` (from [`get_breast_mammogram()`](./get-breast-mammogram.md)) -- with the requested `level` recorded in a `"level"` attribute.

## Details

Per the [Kenya National Cancer Screening and Early Diagnosis Guidelines 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>), mammography is "the recommended method of screening for women in the average risk population," while breast ultrasound "is not recommended for routine screening" (used only as an adjunct for women under 40 or to complement mammography for dense breasts). Accordingly this fetches [`get_breast_cbe()`](./get-breast-cbe.md) and [`get_breast_mammogram()`](./get-breast-mammogram.md) -- the two tests with a corresponding target population function -- and does not include [`get_breast_ultrasound()`](./get-breast-ultrasound.md), which has no population-level target.

CBE/mammogram data can be fetched at any `level`, but [kpp2019](https://rdrr.io/cran/kpp2019/man/pop1.html) only provides population projections at `"country"` and `"county"` granularity. So at `level = "subcounty"`, `"ward"` or `"facility"`, `cbe_target` and `mammogram_target` are `NULL`, and [`summarise_breast_screening()`](./summarise-breast-screening.md) omits the `*_target`, `*_months` and `*_coverage` columns from its output rather than erroring. The `level` the data was fetched at is recorded in a `"level"` attribute on the returned list, which is how [`summarise_breast_screening()`](./summarise-breast-screening.md) knows whether to include them.

If `organisations` is used to filter to a subset of facilities, the targets still represent the full country/county population -- they are not reduced to match the filtered organisations -- so `*_coverage` is only meaningful when `organisations` covers (or is left as) the whole area being summarised.

## Examples

``` r
breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county')

# Re-summarise the same fetch different ways, with no further KHIS calls
summarise_breast_screening(breast_data)
summarise_breast_screening(breast_data, .by = fiscal_year)

# Facility-level data has no target population or coverage, only volumes
facility_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_breast_screening(facility_data)
```
