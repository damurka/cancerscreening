# Plot Cervical Cancer Screening Volume and Coverage Over Time


`plot_cervical_trend()` draws a single combination chart: coverage as a line against the WHO 70% target, and the number of women screened as labelled bars compressed into a band along the bottom, over the period column present in `data` (`month`, `quarter`, `fiscal_year` or `year`, finest granularity first).

## Usage

```r
plot_cervical_trend(data, target = 0.7, bar_height = 0.4)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_cervical_screening()`](../cervical-cancer-screening/summarise-cervical-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). If `.by` included more than one period column (e.g. `.by = c(year, month)`, so `month` isn't ambiguous across years), the finest one present is used. Must have a `coverage` column, so `data` needs to have come from `level = "country"` or `"county"` -- [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) has no population below county level, so `coverage` isn't available at `"subcounty"`, `"ward"` or `"facility"`; use [`plot_cervical_positivity()`](./plot-cervical-positivity.md), [`plot_cervical_method_mix()`](./plot-cervical-method-mix.md) or [`plot_cervical_treatment_rate()`](./plot-cervical-treatment-rate.md) for those instead. |
| `target` | Coverage value the dashed reference line is drawn at, and the top of the percentage axis (see Details). Defaults to `0.70`, the WHO Cervical Cancer Elimination Strategy 2030 target. |
| `bar_height` | Fraction of the percentage axis (0 to `target`) the tallest bar may occupy, keeping bars in a low band so the coverage line reads clearly above them. Defaults to `0.4`; lower it if bars still reach too high for a particular dataset. |

## Value

A ggplot object

## Details

Volume (an absolute count) and coverage (a percentage of target) have no fixed relationship to each other from one period to the next, so simply overlaying raw bar heights against the coverage axis can make a bar cross the target reference line in a way that says nothing about that period's actual coverage. To avoid that, the percentage axis runs from 0 to `target` (or up to the highest coverage value in `data`, if that exceeds `target`), the same range the reference line marks the top of, and bars are capped to `bar_height` of that same range (so the tallest bar in `data` reaches exactly that height) rather than scaled to align with any particular coverage value; their exact height on the shared axis is not meaningful, only their labelled counts and their relative volume to each other.

## Examples

``` r
cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
plot_cervical_trend(cervical_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_cervical_trend-unnamed-chunk-2-1.png)
