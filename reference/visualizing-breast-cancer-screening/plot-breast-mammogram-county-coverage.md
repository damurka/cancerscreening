# Plot Breast Cancer Mammogram Screening Coverage by County


`plot_breast_mammogram_county_coverage()` is [`plot_breast_cbe_county_coverage()`](./plot-breast-cbe-county-coverage.md)'s counterpart for mammography: a horizontal bar chart of mammogram coverage by county for a single year, colour-coded by performance tier.

## Usage

```r
plot_breast_mammogram_county_coverage(
  data,
  green = 1,
  yellow = 0.5,
  year = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_breast_screening()`](../breast-cancer-screening/summarise-breast-screening.md), called with `level = 'county'`. |
| `green` | CBE coverage at or above which a county is coloured green (on target). Defaults to `1` (100% of that year's phased target; see [`plot_breast_cbe_trend()`](./plot-breast-cbe-trend.md)'s Details). |
| `yellow` | CBE coverage at or above which (and below `green`) a county is coloured yellow, rather than red. Defaults to `0.5`. |
| `year` | If `data` has a `year` column (i.e. `.by` included `year`), which year to plot. Defaults to the most recent year present. Ignored if `data` has no `year` column (e.g. it already covers a single year). |

## Value

A ggplot object

## Examples

``` r
breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
breast_summary <- summarise_breast_screening(breast_data)
plot_breast_mammogram_county_coverage(breast_summary)
```

```output
Warning: Removed 28 rows containing missing values or values outside the scale range
(`geom_col()`).
Warning: Removed 28 rows containing missing values or values outside the scale range
(`geom_text()`).
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_breast_mammogram_county_coverage-unnamed-chunk-2-1.png)
