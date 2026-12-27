# Breast charts

Every chart for breast cancer screening, with the line of code that draws it.

cancerscreening has five `plot_breast_*()` functions, all built on the
output of [`summarise_breast_screening()`](../../reference/breast-cancer-screening/summarise-breast-screening.md), for tracking Kenya's progress
against the phased CBE/mammography screening targets (5% of the eligible
population targeted in 2021, ramping to 42% by 2030 -- see
[`get_breast_cbe_target_population()`](../../reference/target-population/target-population.md)). This article shows each chart
alongside the code that produces it.

> **Example data**
>
> The charts here show example data, so this page can be built without signing in. Don't quote them as Kenya's figures.

## Get the data

Log in once per session, then fetch once with [`get_breast_screening_data()`](../../reference/breast-cancer-screening/get-breast-screening-data.md)
and shape it with [`summarise_breast_screening()`](../../reference/breast-cancer-screening/summarise-breast-screening.md) -- over time for one
place, or across counties for one year. Because the fetch and the shaping
are separate steps, you can reshape the same fetch as many ways as you
like (a different `.by`, say) without re-downloading from KHIS:

``` r
khis_login(config_path = "path/to/credentials.json")

# fetch once, 2021-2025
breast_data <- get_breast_screening_data("2021-01-01", "2025-12-31")

# national, one row per year
national <- summarise_breast_screening(breast_data, .by = year)

# every county, one row each, for the whole range fetched
by_county_data <- get_breast_screening_data("2025-01-01", "2025-12-31", level = "county")
by_county <- summarise_breast_screening(by_county_data)
```

`national` comes back with one row per year -- separate target, coverage
and abnormal rate for CBE and mammogram, since they cover different
eligible age ranges and there is no single combined coverage figure:

```output
# A tibble: 5 × 9
   year cbe_target cbe_screened cbe_coverage cbe_abnormal_rate mammogram_target
  <int>      <dbl>        <dbl>        <dbl>             <dbl>            <dbl>
1  2021     509000       204000         0.4              0.05            226000
2  2022     842000       505000         0.6              0.06            375000
3  2023    1086000       923000         0.85             0.055           485000
4  2024    1679000      1679000         1                0.05            753000
5  2025    2306000      2537000         1.1              0.048          1038000
# ℹ 3 more variables: mammogram_screened <dbl>, mammogram_coverage <dbl>,
#   mammogram_abnormal_rate <dbl>
```

## CBE coverage over time

[`plot_breast_cbe_trend()`](../../reference/visualizing-breast-cancer-screening/plot-breast-cbe-trend.md) draws Clinical Breast Examination (CBE) coverage
as a line against `target`, with screening volume as bars kept in a low
band underneath. `cbe_coverage` is already a ratio against that year's
*phased* target (not a fixed percentage of the whole eligible population),
so `target = 1` -- the default -- means "reached the phased target for
that year."

``` r
plot_breast_cbe_trend(national)
```

![plot of chunk unnamed-chunk-5](https://cancerscreening.damurka.com/vignettes/articles/figure/breast-charts/unnamed-chunk-5-1.png)

## CBE coverage by county

[`plot_breast_cbe_county_coverage()`](../../reference/visualizing-breast-cancer-screening/plot-breast-cbe-county-coverage.md) shows every county's CBE coverage for
one year, sorted low to high and colour-coded by performance tier against
`green` (default `1`, i.e. 100% of that year's phased target).

``` r
plot_breast_cbe_county_coverage(by_county)
```

![plot of chunk unnamed-chunk-6](https://cancerscreening.damurka.com/vignettes/articles/figure/breast-charts/unnamed-chunk-6-1.png)

`year` picks which year to plot (defaulting to the most recent present),
and `green`/`yellow` move the tier cut-offs:

``` r
plot_breast_cbe_county_coverage(by_county, year = 2024, green = 0.9, yellow = 0.4)
```

## Mammogram coverage over time

[`plot_breast_mammogram_trend()`](../../reference/visualizing-breast-cancer-screening/plot-breast-mammogram-trend.md) is [`plot_breast_cbe_trend()`](../../reference/visualizing-breast-cancer-screening/plot-breast-cbe-trend.md)'s counterpart
for mammography, in a different pink shade so the two stay visually
distinct when shown side by side.

``` r
plot_breast_mammogram_trend(national)
```

![plot of chunk unnamed-chunk-8](https://cancerscreening.damurka.com/vignettes/articles/figure/breast-charts/unnamed-chunk-8-1.png)

## Mammogram coverage by county

[`plot_breast_mammogram_county_coverage()`](../../reference/visualizing-breast-cancer-screening/plot-breast-mammogram-county-coverage.md) is
[`plot_breast_cbe_county_coverage()`](../../reference/visualizing-breast-cancer-screening/plot-breast-cbe-county-coverage.md)'s counterpart for mammography.

``` r
plot_breast_mammogram_county_coverage(by_county)
```

![plot of chunk unnamed-chunk-9](https://cancerscreening.damurka.com/vignettes/articles/figure/breast-charts/unnamed-chunk-9-1.png)

## Abnormal rate

[`plot_breast_abnormal_rate()`](../../reference/visualizing-breast-cancer-screening/plot-breast-abnormal-rate.md) draws abnormal rate for CBE and mammogram as
two lines over time -- useful for spotting a test whose abnormal-call rate
is drifting. Unlike the coverage charts, it needs no target population, so
it works at any `level`, as long as `data` is aggregated to a single place
over time.

``` r
plot_breast_abnormal_rate(national)
```

![plot of chunk unnamed-chunk-10](https://cancerscreening.damurka.com/vignettes/articles/figure/breast-charts/unnamed-chunk-10-1.png)

## Good to know

**Single place only.** The three over-time charts expect one row per
period -- the whole country, or one county, subcounty, ward or facility.
Pass data covering several counties and the function stops with an error,
rather than silently stacking their bars on top of each other:

``` r
mixed_up <- dplyr::mutate(national, county = c("Bomet", "Kisumu", "Nakuru", "Bomet", "Kisumu"))
plot_breast_cbe_trend(mixed_up)
#> Error in `plot_breast_cbe_trend()`:
#> ✖ `data` covers more than one 'county'.
#> ℹ Summarise across 'county' first (e.g. by not including it in `.by`), or
#>   filter `data` down to a single one, before plotting.
```

**Title says the scope.** When the data resolves to a single place or a
single year, the chart says so in its title automatically -- e.g.
`"... -- Hamisi (2025)"` for a single subcounty's monthly data.

**Coverage needs a population.** `cbe_coverage`/`mammogram_coverage` are
only available at `level = "country"` or `"county"`, since the population
data they're built on has no subcounty breakdown. Abnormal rate has no
such limit.

**No chart for ultrasound.** Breast ultrasound is fetched by
[`get_breast_ultrasound()`](../../reference/breast-cancer-screening/get-breast-ultrasound.md), but -- per the national screening guidelines --
it is not recommended for routine screening and has no population-level
target, so [`get_breast_screening_data()`](../../reference/breast-cancer-screening/get-breast-screening-data.md)/[`summarise_breast_screening()`](../../reference/breast-cancer-screening/summarise-breast-screening.md)
don't include it, and there is no `plot_breast_ultrasound_*()`.

**Re-aggregating still works.** Fetch once at facility level, then reshape
with `summarise_breast_screening(data, .by = c(county, year))` --
targets/coverage are derived on the fly for the counties actually
present, so you don't need to refetch KHIS to get a coverage view:

``` r
facility_data <- get_breast_screening_data("2025-01-01", "2025-12-31", level = "facility")
summarise_breast_screening(facility_data, .by = c(county, year))
```
