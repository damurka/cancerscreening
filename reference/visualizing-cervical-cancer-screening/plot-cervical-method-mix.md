# Plot Cervical Cancer Screening Method Mix


`plot_cervical_method_mix()` draws a 100% stacked bar chart showing the share of women screened by method (VIA, HPV, Pap Smear), over the period column present in `data`.

## Usage

```r
plot_cervical_method_mix(data)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_cervical_screening()`](../cervical-cancer-screening/summarise-cervical-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). If `.by` included more than one period column (e.g. `.by = c(year, month)`, so `month` isn't ambiguous across years), the finest one present is used. Must have a `coverage` column, so `data` needs to have come from `level = "country"` or `"county"` -- [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) has no population below county level, so `coverage` isn't available at `"subcounty"`, `"ward"` or `"facility"`; use [`plot_cervical_positivity()`](./plot-cervical-positivity.md), `plot_cervical_method_mix()` or [`plot_cervical_treatment_rate()`](./plot-cervical-treatment-rate.md) for those instead. |

## Value

A ggplot object

## Examples

``` r
cervical_data <- get_cervical_screening_data('2019-01-01', '2025-12-31', timeout = 300)
cervical_summary <- summarise_cervical_screening(cervical_data, .by = year)
plot_cervical_method_mix(cervical_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_cervical_method_mix-unnamed-chunk-2-1.png)
