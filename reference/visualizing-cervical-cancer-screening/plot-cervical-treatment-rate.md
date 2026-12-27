# Plot Cervical Precancer Treatment Volume and Rate Over Time


`plot_cervical_treatment_rate()` draws a single combination chart, built the same way as [`plot_cervical_trend()`](./plot-cervical-trend.md): treatment rate (treated / VIA-positive) as a line against a target, and the number of women treated as labelled bars compressed into a band along the bottom, over the period column present in `data`. It uses a different colour pair (amber/brown) from [`plot_cervical_trend()`](./plot-cervical-trend.md)'s (teal), so the two read as distinct charts when shown side by side.

## Usage

```r
plot_cervical_treatment_rate(data, target = 0.9, bar_height = 0.4)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_cervical_screening()`](../cervical-cancer-screening/summarise-cervical-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). If `.by` included more than one period column (e.g. `.by = c(year, month)`, so `month` isn't ambiguous across years), the finest one present is used. Must have a `coverage` column, so `data` needs to have come from `level = "country"` or `"county"` -- [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) has no population below county level, so `coverage` isn't available at `"subcounty"`, `"ward"` or `"facility"`; use [`plot_cervical_positivity()`](./plot-cervical-positivity.md), [`plot_cervical_method_mix()`](./plot-cervical-method-mix.md) or `plot_cervical_treatment_rate()` for those instead. |
| `target` | Treatment rate value the dashed reference line is drawn at, and the top of the percentage axis (see [`plot_cervical_trend()`](./plot-cervical-trend.md) Details for why bars are capped rather than scaled to this axis). Defaults to `0.90`, reflecting the "90" in the WHO 90-70-90 Cervical Cancer Elimination Strategy targets (90% of women with a positive screen receive treatment). |
| `bar_height` | Fraction of the percentage axis (0 to `target`) the tallest bar may occupy, keeping bars in a low band so the coverage line reads clearly above them. Defaults to `0.4`; lower it if bars still reach too high for a particular dataset. |

## Value

A ggplot object

## Examples

``` r
cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
plot_cervical_treatment_rate(cervical_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_cervical_treatment_rate-unnamed-chunk-2-1.png)
