# Plot Breast Cancer Mammogram Screening Volume and Coverage Over Time


`plot_breast_mammogram_trend()` is [`plot_breast_cbe_trend()`](./plot-breast-cbe-trend.md)'s counterpart for mammography -- coverage as a line against `target`, and the number of women screened as labelled bars compressed into a band along the bottom.

## Usage

```r
plot_breast_mammogram_trend(data, target = 1, bar_height = 0.4)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_breast_screening()`](../breast-cancer-screening/summarise-breast-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). Must have a `cbe_coverage` column, so `data` needs to have come from `level = "country"` or `"county"`. |
| `target` | Coverage value the dashed reference line is drawn at, and the top of the percentage axis (see Details). Defaults to `1` (100% of that year's phased target). |
| `bar_height` | Fraction of the percentage axis (0 to `target`) the tallest bar may occupy, keeping bars in a low band so the coverage line reads clearly above them. Defaults to `0.4`. |

## Value

A ggplot object

## Examples

``` r
breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
breast_summary <- summarise_breast_screening(breast_data, .by = year)
plot_breast_mammogram_trend(breast_summary)
```

```output
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_col()`).
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_text()`).
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_line()`).
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_point()`).
Warning: Removed 2 rows containing missing values or values outside the scale range
(`geom_label()`).
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_breast_mammogram_trend-unnamed-chunk-2-1.png)
