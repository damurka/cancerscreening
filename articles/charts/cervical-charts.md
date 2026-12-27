# Cervical charts

Every chart for cervical cancer screening, with the line of code that draws it.

cancerscreening has six `plot_cervical_*()` functions, all built on the
output of [`summarise_cervical_screening()`](../../reference/cervical-cancer-screening/summarise-cervical-screening.md), for tracking Kenya's progress
against the WHO 90-70-90 cervical cancer elimination targets: 70% of
eligible women screened, 90% of screen-positive women treated. This
article shows each chart alongside the code that produces it.

> **Example data**
>
> The charts here show example data, so this page can be built without signing in. Don't quote them as Kenya's figures.

## Get the data

Log in once per session, then fetch once with [`get_cervical_screening_data()`](../../reference/cervical-cancer-screening/get-cervical-screening-data.md)
and shape it with [`summarise_cervical_screening()`](../../reference/cervical-cancer-screening/summarise-cervical-screening.md) -- over time for one
place, or across counties for one year. Because the fetch and the shaping
are separate steps, you can reshape the same fetch as many ways as you
like (a different `.by`, say) without re-downloading from KHIS:

``` r
khis_login(config_path = "path/to/credentials.json")

# fetch once, 2020-2025
cervical_data <- get_cervical_screening_data("2020-01-01", "2025-12-31")

# national, one row per year
national <- summarise_cervical_screening(cervical_data, .by = year)

# every county, one row each, for the whole range fetched
by_county_data <- get_cervical_screening_data("2025-01-01", "2025-12-31", level = "county")
by_county <- summarise_cervical_screening(by_county_data)
```

`national` comes back with one row per year and 28 columns -- screening
volume, coverage, method mix, positivity and treatment, all in one tibble:

```output
# A tibble: 6 × 12
   year  target total_screened coverage treatment_rate total_treated via_prop
  <int>   <dbl>          <dbl>    <dbl>          <dbl>         <dbl>    <dbl>
1  2020 1783454         214537     0.12           0.28          1031     0.88
2  2021 1783454         388860     0.22           0.24          2290     0.93
3  2022 1783454         509933     0.29           0.29          4129     0.92
4  2023 1783454         583126     0.33           0.44          6302     0.92
5  2024 1783454         780510     0.44           0.45          7865     0.92
6  2025 1783454         842330     0.48           0.52          9120     0.9 
# ℹ 5 more variables: hpv_prop <dbl>, pap_prop <dbl>, via_positivity <dbl>,
#   hpv_positivity <dbl>, pap_positivity <dbl>
```

## Coverage over time

[`plot_cervical_trend()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-trend.md) draws coverage as a line against the 70% target,
with screening volume as bars kept in a low band underneath -- so a busy
period's bar can never be mistaken for one that hit the target. It needs a
`coverage` column, so `data` must come from `level = "country"` or
`"county"`, aggregated to a single place over time.

``` r
plot_cervical_trend(national)
```

![plot of chunk unnamed-chunk-5](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-5-1.png)

The target and the bars' headroom are both adjustable:

``` r
plot_cervical_trend(national, target = 0.80, bar_height = 0.5)
```

## Coverage by county

[`plot_cervical_county_coverage()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-county-coverage.md) shows every county's coverage for one
year, sorted low to high and colour-coded by performance tier against the
70% target. It needs `county` and `coverage` columns, at `level = "county"`.

``` r
plot_cervical_county_coverage(by_county)
```

![plot of chunk unnamed-chunk-7](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-7-1.png)

`year` picks which year to plot (defaulting to the most recent present),
and `green`/`yellow` move the tier cut-offs:

``` r
plot_cervical_county_coverage(by_county, year = 2024, green = 0.75, yellow = 0.50)
```

## Screening method mix

[`plot_cervical_method_mix()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-method-mix.md) draws a 100% stacked bar of which method --
VIA, HPV or Pap Smear -- did the screening each period. Unlike coverage,
it needs no target population, so it works at any `level`, as long as
`data` is aggregated to a single place over time.

``` r
plot_cervical_method_mix(national)
```

![plot of chunk unnamed-chunk-9](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-9-1.png)

## Positivity rate

[`plot_cervical_positivity()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-positivity.md) draws positivity rate for each method as
three lines -- useful for spotting a method whose positive-call rate is
drifting. Also level-independent, like the method mix chart.

``` r
plot_cervical_positivity(national)
```

![plot of chunk unnamed-chunk-10](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-10-1.png)

## Treatment rate over time

[`plot_cervical_treatment_rate()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-treatment-rate.md) is the treatment-side counterpart to
[`plot_cervical_trend()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-trend.md): treatment rate as a line against the 90% target,
with the number of women treated as bars underneath. It also needs no
target population -- `treatment_rate` is treated divided by VIA-positive,
not compared against a population estimate.

``` r
plot_cervical_treatment_rate(national)
```

![plot of chunk unnamed-chunk-11](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-11-1.png)

## Treatment rate by county

[`plot_cervical_treatment_rate_by_county()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-treatment-rate-by-county.md) is the by-county counterpart to
[`plot_cervical_county_coverage()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-county-coverage.md), for treatment rate against the 90%
target instead of coverage against 70%. Because it needs no target
population, it works even on data fetched below county level, as long as
a `county` column is present.

``` r
plot_cervical_treatment_rate_by_county(by_county)
```

![plot of chunk unnamed-chunk-12](https://cancerscreening.damurka.com/vignettes/articles/figure/cervical-charts/unnamed-chunk-12-1.png)

## Good to know

**Single place only.** The four over-time charts expect one row per
period -- the whole country, or one county, subcounty, ward or facility.
Pass data covering several counties and the function stops with an error,
rather than silently stacking their bars on top of each other:

``` r
mixed_up <- dplyr::mutate(national, county = c("Bomet", "Kisumu", "Nakuru", "Bomet", "Kisumu", "Nakuru"))
plot_cervical_trend(mixed_up)
#> Error in `plot_cervical_trend()`:
#> ✖ `data` covers more than one 'county'.
#> ℹ Summarise across 'county' first (e.g. by not including it in `.by`), or
#>   filter `data` down to a single one, before plotting.
```

**Title says the scope.** When the data resolves to a single place or a
single year, the chart says so in its title automatically -- e.g.
`"... -- Hamisi (2025)"` for a single subcounty's monthly data.

**Coverage needs a population.** `coverage` is only available at
`level = "country"` or `"county"`, since the population data it's built on
has no subcounty breakdown. `treatment_rate`, positivity and method mix
have no such limit.

**Re-aggregating still works.** Fetch once at facility level, then reshape
with `summarise_cervical_screening(data, .by = c(county, year))` --
coverage is derived on the fly for the counties actually present, so you
don't need to refetch KHIS to get a coverage view:

``` r
facility_data <- get_cervical_screening_data("2025-01-01", "2025-12-31", level = "facility")
summarise_cervical_screening(facility_data, .by = c(county, year))
```
