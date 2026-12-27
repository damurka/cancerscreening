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

Screening data (`screened`, `positive`, `treated`) can be fetched at any `level`, but [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) only provides population projections at `"country"` and `"county"` granularity. So at `level = "subcounty"`, `"ward"` or `"facility"`, `target` is `NULL` -- there is no population to compute a target or coverage against -- and [`summarise_cervical_screening()`](./summarise-cervical-screening.md) omits `target`, `months` and `coverage` from its output rather than erroring. The `level` the data was fetched at is recorded in a `"level"` attribute on the returned list, which is how [`summarise_cervical_screening()`](./summarise-cervical-screening.md) knows whether to include them.

If `organisations` is used to filter to a subset of facilities, `target` still represents the full country/county population from [`get_cervical_target_population()`](../target-population/target-population.md) -- it is not reduced to match the filtered organisations -- so `coverage` is only meaningful when `organisations` covers (or is left as) the whole area being summarised.

## Examples

``` r
cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)

# Re-summarise the same fetch different ways, with no further KHIS calls
summarise_cervical_screening(cervical_data)
```

```output
# A tibble: 47 × 28
   country county    target months total_screened coverage via_screened via_prop
   <chr>   <chr>      <dbl>  <int>          <dbl>    <dbl>        <dbl>    <dbl>
 1 Kenya   Mombasa   53179.     12          32974  0.620          30137    0.914
 2 Kenya   Kwale     26683.     12           7015  0.263           6560    0.935
 3 Kenya   Kilifi    49226.     12          23217  0.472          22842    0.984
 4 Kenya   Tana Riv…  9388.     12           1303  0.139           1235    0.948
 5 Kenya   Lamu       5170.     12           1004  0.194            987    0.983
 6 Kenya   Taita Ta… 11728.     12           6725  0.573           6695    0.996
 7 Kenya   Garissa   28986.     12           1678  0.0579          1661    0.990
 8 Kenya   Wajir     25231.     12            230  0.00912          219    0.952
 9 Kenya   Mandera   26940.     10            140  0.00624          136    0.971
10 Kenya   Marsabit  14284.     12           1257  0.0880           824    0.656
# ℹ 37 more rows
# ℹ 20 more variables: hpv_screened <dbl>, hpv_prop <dbl>, pap_screened <dbl>,
#   pap_prop <dbl>, via_positive <dbl>, via_positivity <dbl>,
#   hpv_positive <dbl>, hpv_positivity <dbl>, pap_positive <dbl>,
#   pap_positivity <dbl>, total_treated <dbl>, treatment_rate <dbl>,
#   thermoablation <dbl>, thermoablation_prop <dbl>, cryotherapy <dbl>,
#   cryotherapy_prop <dbl>, leep <dbl>, leep_prop <dbl>, …
```

``` r
summarise_cervical_screening(cervical_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 28
  country fiscal_year   target months total_screened coverage via_screened
  <chr>   <fct>          <dbl>  <int>          <dbl>    <dbl>        <dbl>
1 Kenya   2025/2026   1783453.      6        344503     0.386       303354
2 Kenya   2024/2025   1783453.      6        328059.    0.368       286835
# ℹ 21 more variables: via_prop <dbl>, hpv_screened <dbl>, hpv_prop <dbl>,
#   pap_screened <dbl>, pap_prop <dbl>, via_positive <dbl>,
#   via_positivity <dbl>, hpv_positive <dbl>, hpv_positivity <dbl>,
#   pap_positive <dbl>, pap_positivity <dbl>, total_treated <dbl>,
#   treatment_rate <dbl>, thermoablation <dbl>, thermoablation_prop <dbl>,
#   cryotherapy <dbl>, cryotherapy_prop <dbl>, leep <dbl>, leep_prop <dbl>,
#   other_treatment <dbl>, other_treatment_prop <dbl>
```

``` r
summarise_cervical_screening(cervical_data, .by = month)
```

```output
# A tibble: 12 × 28
   country month     target months total_screened coverage via_screened via_prop
   <chr>   <ord>      <dbl>  <int>          <dbl>    <dbl>        <dbl>    <dbl>
 1 Kenya   July      1.78e6      1         65570     0.441        55642    0.849
 2 Kenya   March     1.78e6      1         51650     0.348        43655    0.845
 3 Kenya   August    1.78e6      1         64532     0.434        54158    0.839
 4 Kenya   November  1.78e6      1         53448     0.360        48028    0.899
 5 Kenya   April     1.78e6      1         55467     0.373        47381    0.854
 6 Kenya   February  1.78e6      1         47894.    0.322        42540    0.888
 7 Kenya   September 1.78e6      1         58468     0.393        53943    0.923
 8 Kenya   May       1.78e6      1         55403     0.373        48675    0.879
 9 Kenya   January   1.78e6      1         60896     0.410        53627    0.881
10 Kenya   December  1.78e6      1         37090     0.250        31618    0.852
11 Kenya   June      1.78e6      1         56749     0.382        50957    0.898
12 Kenya   October   1.78e6      1         65395     0.440        59965    0.917
# ℹ 20 more variables: hpv_screened <dbl>, hpv_prop <dbl>, pap_screened <dbl>,
#   pap_prop <dbl>, via_positive <dbl>, via_positivity <dbl>,
#   hpv_positive <dbl>, hpv_positivity <dbl>, pap_positive <dbl>,
#   pap_positivity <dbl>, total_treated <dbl>, treatment_rate <dbl>,
#   thermoablation <dbl>, thermoablation_prop <dbl>, cryotherapy <dbl>,
#   cryotherapy_prop <dbl>, leep <dbl>, leep_prop <dbl>, other_treatment <dbl>,
#   other_treatment_prop <dbl>
```

```r title="Not run"
# Facility-level data has no target population or coverage, only volumes
facility_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_cervical_screening(facility_data)
```
