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

CBE/mammogram data can be fetched at any `level`, but [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) only provides population projections at `"country"` and `"county"` granularity. So at `level = "subcounty"`, `"ward"` or `"facility"`, `cbe_target` and `mammogram_target` are `NULL`, and [`summarise_breast_screening()`](./summarise-breast-screening.md) omits the `*_target`, `*_months` and `*_coverage` columns from its output rather than erroring. The `level` the data was fetched at is recorded in a `"level"` attribute on the returned list, which is how [`summarise_breast_screening()`](./summarise-breast-screening.md) knows whether to include them.

If `organisations` is used to filter to a subset of facilities, the targets still represent the full country/county population -- they are not reduced to match the filtered organisations -- so `*_coverage` is only meaningful when `organisations` covers (or is left as) the whole area being summarised.

## Examples

``` r
breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)

# Re-summarise the same fetch different ways, with no further KHIS calls
summarise_breast_screening(breast_data)
```

```output
# A tibble: 47 × 20
   country county     cbe_target cbe_months cbe_screened cbe_coverage cbe_normal
   <chr>   <chr>           <dbl>      <int>        <dbl>        <dbl>      <dbl>
 1 Kenya   Mombasa        65619.         12        26690      0.407        26407
 2 Kenya   Kwale          34200.         12         4668      0.136         4628
 3 Kenya   Kilifi         71885.         12        16807      0.234        16186
 4 Kenya   Tana River     11855.         12         1582      0.133         1563
 5 Kenya   Lamu            6856.         12          736      0.107          717
 6 Kenya   Taita Tav…     17998.         12         2861      0.159         2840
 7 Kenya   Garissa        36568.         12         3189      0.0872        3183
 8 Kenya   Wajir          29763.         12          573      0.0193         571
 9 Kenya   Mandera        30868.         10          100      0.00389        100
10 Kenya   Marsabit       17298.         12          424      0.0245         397
# ℹ 37 more rows
# ℹ 13 more variables: cbe_abnormal <dbl>, cbe_abnormal_rate <dbl>,
#   mammogram_target <dbl>, mammogram_months <int>, mammogram_screened <dbl>,
#   mammogram_coverage <dbl>, mammogram_birads_0_3 <dbl>,
#   mammogram_birads_4 <dbl>, mammogram_birads_5 <dbl>,
#   mammogram_birads_6 <dbl>, mammogram_normal <dbl>, mammogram_abnormal <dbl>,
#   mammogram_abnormal_rate <dbl>
```

``` r
summarise_breast_screening(breast_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 20
  country fiscal_year cbe_target cbe_months cbe_screened cbe_coverage cbe_normal
  <chr>   <fct>            <dbl>      <int>        <dbl>        <dbl>      <dbl>
1 Kenya   2024/2025     2305626.          6      293799.        0.255    289375.
2 Kenya   2025/2026     2305626.          6      323591         0.281    318533 
# ℹ 13 more variables: cbe_abnormal <dbl>, cbe_abnormal_rate <dbl>,
#   mammogram_target <dbl>, mammogram_months <int>, mammogram_screened <dbl>,
#   mammogram_coverage <dbl>, mammogram_birads_0_3 <dbl>,
#   mammogram_birads_4 <dbl>, mammogram_birads_5 <dbl>,
#   mammogram_birads_6 <dbl>, mammogram_normal <dbl>, mammogram_abnormal <dbl>,
#   mammogram_abnormal_rate <dbl>
```

```r title="Not run"
# Facility-level data has no target population or coverage, only volumes
facility_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_breast_screening(facility_data)
```
