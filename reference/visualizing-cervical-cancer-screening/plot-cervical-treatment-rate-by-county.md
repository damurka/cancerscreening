# Plot Cervical Precancer Treatment Rate by County


`plot_cervical_treatment_rate_by_county()` draws a horizontal bar chart of treatment rate (treated / VIA-positive) by county for a single year, colour-coded by performance tier (green, yellow, red) -- the by-county counterpart to [`plot_cervical_treatment_rate()`](./plot-cervical-treatment-rate.md)'s over-time view, mirroring [`plot_cervical_county_coverage()`](./plot-cervical-county-coverage.md) for `treatment_rate` instead of `coverage`.

## Usage

```r
plot_cervical_treatment_rate_by_county(
  data,
  green = 0.9,
  yellow = 0.6,
  year = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_cervical_screening()`](../cervical-cancer-screening/summarise-cervical-screening.md), called with `level = 'county'`. Unlike [`plot_cervical_county_coverage()`](./plot-cervical-county-coverage.md), this does not require a `coverage` column -- `treatment_rate` does not depend on a target population, so `data` fetched at any `level` that still has a `county` column works. |
| `green` | Treatment rate at or above which a county is coloured green (on target). Defaults to `0.90`, the "90" in the WHO 90-70-90 Cervical Cancer Elimination Strategy targets. |
| `yellow` | Treatment rate at or above which (and below `green`) a county is coloured yellow, rather than red. Defaults to `0.60`. |
| `year` | If `data` has a `year` column (i.e. `.by` included `year`), which year to plot. Defaults to the most recent year present. Ignored if `data` has no `year` column (e.g. it already covers a single year). |

## Value

A ggplot object

## Examples

``` r
cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
cervical_summary <- summarise_cervical_screening(cervical_data)
plot_cervical_treatment_rate_by_county(cervical_summary)
```

```output
Warning: Removed 6 rows containing missing values or values outside the scale range
(`geom_col()`).
Warning: Removed 6 rows containing missing values or values outside the scale range
(`geom_text()`).
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_cervical_treatment_rate_by_county-unnamed-chunk-2-1.png)
