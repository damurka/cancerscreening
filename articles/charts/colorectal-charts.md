# Colorectal charts

Every chart for colorectal cancer screening, with the line of code that draws it.

cancerscreening has four `plot_colorectal_*()` functions, all built on the
output of [`summarise_colorectal_screening()`](../../reference/colorectal-cancer-screening/summarise-colorectal-screening.md), for tracking Kenya's
progress on FOBT screening and the colonoscopy follow-up it should trigger
when positive.

> **Example data**
>
> The charts here show example data, so this page can be built without signing in. Don't quote them as Kenya's figures.

## Get the data

Log in once per session, then fetch once with
[`get_colorectal_screening_data()`](../../reference/colorectal-cancer-screening/get-colorectal-screening-data.md) and shape it with
[`summarise_colorectal_screening()`](../../reference/colorectal-cancer-screening/summarise-colorectal-screening.md) -- over time for one place, or across
counties for one year. Because the fetch and the shaping are separate
steps, you can reshape the same fetch as many ways as you like (a
different `.by`, say) without re-downloading from KHIS:

``` r
khis_login(config_path = "path/to/credentials.json")

# fetch once, 2021-2025
colorectal_data <- get_colorectal_screening_data("2021-01-01", "2025-12-31")

# national, one row per year
national <- summarise_colorectal_screening(colorectal_data, .by = year)

# every county, one row each, for the whole range fetched
by_county_data <- get_colorectal_screening_data("2025-01-01", "2025-12-31", level = "county")
by_county <- summarise_colorectal_screening(by_county_data)
```

`national` comes back with one row per year -- FOBT volume and coverage,
plus colonoscopy volume and its follow-up rate against FOBT positives:

```output
# A tibble: 5 × 6
   year  target fobt_screened coverage colonoscopy_total colonoscopy_follow_up…¹
  <int>   <dbl>         <dbl>    <dbl>             <dbl>                   <dbl>
1  2021  318000        111300     0.35              7800                    0.5 
2  2022  529000        290950     0.55             20400                    0.6 
3  2023  685000        479500     0.7              33600                    0.7 
4  2024 1065000        958500     0.9              67100                    0.8 
5  2025 1469000       1542450     1.05            108000                    0.92
# ℹ abbreviated name: ¹​colonoscopy_follow_up_rate
```

## FOBT coverage over time

[`plot_colorectal_fobt_trend()`](../../reference/visualizing-colorectal-cancer-screening/plot-colorectal-fobt-trend.md) draws FOBT coverage as a line against
`target`, with screening volume as bars kept in a low band underneath.
`coverage` is already a ratio against that year's *phased* target (not a
fixed percentage of the whole eligible population), so `target = 1` --
the default -- means "reached the phased target for that year."

``` r
plot_colorectal_fobt_trend(national)
```

![plot of chunk unnamed-chunk-5](https://cancerscreening.damurka.com/vignettes/articles/figure/colorectal-charts/unnamed-chunk-5-1.png)

## FOBT coverage by county

[`plot_colorectal_fobt_county_coverage()`](../../reference/visualizing-colorectal-cancer-screening/plot-colorectal-fobt-county-coverage.md) shows every county's FOBT
coverage for one year, sorted low to high and colour-coded by performance
tier against `green` (default `1`, i.e. 100% of that year's phased
target).

``` r
plot_colorectal_fobt_county_coverage(by_county)
```

![plot of chunk unnamed-chunk-6](https://cancerscreening.damurka.com/vignettes/articles/figure/colorectal-charts/unnamed-chunk-6-1.png)

`year` picks which year to plot (defaulting to the most recent present),
and `green`/`yellow` move the tier cut-offs:

``` r
plot_colorectal_fobt_county_coverage(by_county, year = 2024, green = 0.9, yellow = 0.4)
```

## Colonoscopy follow-up rate over time

[`plot_colorectal_colonoscopy_rate()`](../../reference/visualizing-colorectal-cancer-screening/plot-colorectal-colonoscopy-rate.md) is built the same way as
[`plot_cervical_treatment_rate()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-treatment-rate.md): colonoscopy follow-up rate (colonoscopies
/ FOBT-positive) as a line against a target, with the number of
colonoscopies performed as bars underneath. Unlike the FOBT charts, it
needs no target population, so it works at any `level`, as long as `data`
is aggregated to a single place over time.

``` r
plot_colorectal_colonoscopy_rate(national)
```

![plot of chunk unnamed-chunk-8](https://cancerscreening.damurka.com/vignettes/articles/figure/colorectal-charts/unnamed-chunk-8-1.png)

The national guidelines call for a positive FOBT to be followed by
colonoscopy but don't specify a target percentage, so the default
`target = 0.90` is a reasonable aspiration, not an official figure --
adjust it to whatever your programme targets:

``` r
plot_colorectal_colonoscopy_rate(national, target = 0.80)
```

## Colonoscopy follow-up rate by county

[`plot_colorectal_colonoscopy_rate_by_county()`](../../reference/visualizing-colorectal-cancer-screening/plot-colorectal-colonoscopy-rate-by-county.md) is the by-county
counterpart, mirroring [`plot_cervical_treatment_rate_by_county()`](../../reference/visualizing-cervical-cancer-screening/plot-cervical-treatment-rate-by-county.md). Because
it needs no target population, it works even on data fetched below county
level, as long as a `county` column is present.

``` r
plot_colorectal_colonoscopy_rate_by_county(by_county)
```

![plot of chunk unnamed-chunk-10](https://cancerscreening.damurka.com/vignettes/articles/figure/colorectal-charts/unnamed-chunk-10-1.png)

## Good to know

**Single place only.** The two over-time charts expect one row per
period -- the whole country, or one county, subcounty, ward or facility.
Pass data covering several counties and the function stops with an error,
rather than silently stacking their bars on top of each other:

``` r
mixed_up <- dplyr::mutate(national, county = c("Bomet", "Kisumu", "Nakuru", "Bomet", "Kisumu"))
plot_colorectal_fobt_trend(mixed_up)
#> Error in `plot_colorectal_fobt_trend()`:
#> ✖ `data` covers more than one 'county'.
#> ℹ Summarise across 'county' first (e.g. by not including it in `.by`), or
#>   filter `data` down to a single one, before plotting.
```

**Title says the scope.** When the data resolves to a single place or a
single year, the chart says so in its title automatically -- e.g.
`"... -- Hamisi (2025)"` for a single subcounty's monthly data.

**Coverage needs a population.** `coverage` (FOBT) is only available at
`level = "country"` or `"county"`, since the population data it's built on
has no subcounty breakdown. Colonoscopy follow-up rate has no such limit.

**Colonoscopy is a follow-up rate, not independent coverage.** The
national guidelines call for a positive FOBT to be followed by
colonoscopy rather than treating the two as independent, additive
screening volumes -- `colonoscopy_total` also includes colonoscopies for
increased/high-risk clients screened directly (not preceded by an FOBT),
so `colonoscopy_follow_up_rate` can exceed 100%.

**Re-aggregating still works.** Fetch once at facility level, then reshape
with `summarise_colorectal_screening(data, .by = c(county, year))` --
target/coverage is derived on the fly for the counties actually present,
so you don't need to refetch KHIS to get a coverage view:

``` r
facility_data <- get_colorectal_screening_data("2025-01-01", "2025-12-31", level = "facility")
summarise_colorectal_screening(facility_data, .by = c(county, year))
```
