# Fetch the Raw Data Behind a Colorectal Cancer Screening Summary


`get_colorectal_screening_data()` fetches the target population and raw FOBT/colonoscopy data that [`summarise_colorectal_screening()`](./summarise-colorectal-screening.md) needs, as a single bundle, without aggregating them. Call this once and pass the result to [`summarise_colorectal_screening()`](./summarise-colorectal-screening.md) as many times as you like (e.g. with a different `.by`) without re-fetching from KHIS.

## Usage

```r
get_colorectal_screening_data(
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
| `start_date` | The start date to retrieve data. Required, in the format `YYYY-MM-dd`. Its calendar year is also used to look up the target ramp for that year. |
| `end_date` | The ending date for data retrieval (default is the current date). |
| `level` | The desired level of aggregation: `"country"` (default), `"county"`, `"subcounty"`, `"ward"` or `"facility"`. `target` is only fetched at `"country"` or `"county"`, the levels supported by [`get_colorectal_target_population()`](../target-population/target-population.md); see Details. |
| `organisations` | A list of organisation unit ids to filter the FOBT/ colonoscopy data to before aggregating. Does not filter the target population; see Details. |
| `...` | Other analytics query options, forwarded to [`get_colorectal_fobt()`](./get-colorectal-fobt.md) and [`get_colorectal_colonoscopy()`](./get-colorectal-colonoscopy.md) (and from there on to [`get_analytics_formatted()`](../analytics-table-data/get-analytics-formatted.md) and the underlying KHIS analytics call). |

## Value

A list with three tibbles -- `target` (from [`get_colorectal_target_population()`](../target-population/target-population.md), or `NULL` at `level = "subcounty"`, `"ward"` or `"facility"`), `fobt` (from [`get_colorectal_fobt()`](./get-colorectal-fobt.md)) and `colonoscopy` (from [`get_colorectal_colonoscopy()`](./get-colorectal-colonoscopy.md)) -- with the requested `level` recorded in a `"level"` attribute.

## Details

Per the [Kenya National Cancer Screening and Early Diagnosis Guidelines 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>), FOBT and colonoscopy are not two independent, additive screening options: average-risk clients are "offered an annual FOBT," and a positive FOBT is to be followed by colonoscopy (colonoscopy is also the primary test offered directly to increased/high-risk clients). This fetches both, so [`summarise_colorectal_screening()`](./summarise-colorectal-screening.md) can follow that structure rather than simply adding the two together.

FOBT/colonoscopy data can be fetched at any `level`, but [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) only provides population projections at `"country"` and `"county"` granularity. So at `level = "subcounty"`, `"ward"` or `"facility"`, `target` is `NULL`, and [`summarise_colorectal_screening()`](./summarise-colorectal-screening.md) omits `target`, `months` and `coverage` from its output rather than erroring. The `level` the data was fetched at is recorded in a `"level"` attribute on the returned list, which is how [`summarise_colorectal_screening()`](./summarise-colorectal-screening.md) knows whether to include them.

If `organisations` is used to filter to a subset of facilities, `target` still represents the full country/county population -- it is not reduced to match the filtered organisations -- so `coverage` is only meaningful when `organisations` covers (or is left as) the whole area being summarised.

## Examples

``` r
colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)

# Re-summarise the same fetch different ways, with no further KHIS calls
summarise_colorectal_screening(colorectal_data)
```

```output
# A tibble: 47 × 15
   country county       target months fobt_screened coverage fobt_positive
   <chr>   <chr>         <dbl>  <int>         <dbl>    <dbl>         <dbl>
 1 Kenya   Mombasa      38308.     11           253  0.00720           123
 2 Kenya   Kwale        21338.     NA            NA NA                  NA
 3 Kenya   Kilifi       58806.     NA            NA NA                  NA
 4 Kenya   Tana River    6894.      1             5  0.00870             5
 5 Kenya   Lamu          4722.     NA            NA NA                  NA
 6 Kenya   Taita-Taveta 16216.     NA            NA NA                  NA
 7 Kenya   Garissa      22007.     NA            NA NA                  NA
 8 Kenya   Wajir        13556.     NA            NA NA                  NA
 9 Kenya   Mandera      12035.     NA            NA NA                  NA
10 Kenya   Marsabit      8754.     NA            NA NA                  NA
# ℹ 37 more rows
# ℹ 8 more variables: fobt_negative <dbl>, fobt_positivity <dbl>,
#   colonoscopy_total <dbl>, colonoscopy_follow_up_rate <dbl>,
#   no_abnormality <dbl>, polyps <dbl>, cancer <dbl>, other_abnormalities <dbl>
```

``` r
summarise_colorectal_screening(colorectal_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 15
  country fiscal_year   target months fobt_screened coverage fobt_positive
  <chr>   <fct>          <dbl>  <int>         <dbl>    <dbl>         <dbl>
1 Kenya   2024/2025   1484741.      6           834 0.00112            533
2 Kenya   2025/2026   1484741.      6           739 0.000995           408
# ℹ 8 more variables: fobt_negative <dbl>, fobt_positivity <dbl>,
#   colonoscopy_total <dbl>, colonoscopy_follow_up_rate <dbl>,
#   no_abnormality <dbl>, polyps <dbl>, cancer <dbl>, other_abnormalities <dbl>
```

```r title="Not run"
# Facility-level data has no target population or coverage, only volumes
facility_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_colorectal_screening(facility_data)
```
