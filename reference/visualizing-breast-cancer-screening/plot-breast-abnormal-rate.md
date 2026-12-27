# Plot Breast Cancer Screening Abnormal Rate


`plot_breast_abnormal_rate()` draws a line chart of abnormal rate for CBE and mammogram, over the period column present in `data` -- the breast counterpart to [`plot_cervical_positivity()`](../visualizing-cervical-cancer-screening/plot-cervical-positivity.md).

## Usage

```r
plot_breast_abnormal_rate(data)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_breast_screening()`](../breast-cancer-screening/summarise-breast-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). Must have a `cbe_coverage` column, so `data` needs to have come from `level = "country"` or `"county"`. |

## Value

A ggplot object

## Examples

``` r
breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
breast_summary <- summarise_breast_screening(breast_data, .by = year)
plot_breast_abnormal_rate(breast_summary)
```

```output
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_line()`).
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_point()`).
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_breast_abnormal_rate-unnamed-chunk-2-1.png)
