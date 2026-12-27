# Plot Colorectal Cancer FOBT Screening Coverage by County


`plot_colorectal_fobt_county_coverage()` draws a horizontal bar chart of FOBT coverage by county for a single year, colour-coded by performance tier (green, yellow, red) -- the by-county counterpart to [`plot_colorectal_fobt_trend()`](./plot-colorectal-fobt-trend.md), mirroring [`plot_cervical_county_coverage()`](../visualizing-cervical-cancer-screening/plot-cervical-county-coverage.md).

## Usage

```r
plot_colorectal_fobt_county_coverage(
  data,
  green = 1,
  yellow = 0.5,
  year = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_colorectal_screening()`](../colorectal-cancer-screening/summarise-colorectal-screening.md), called with `level = 'county'`. |
| `green` | Coverage at or above which a county is coloured green (on target). Defaults to `1` (100% of that year's phased target; see [`plot_colorectal_fobt_trend()`](./plot-colorectal-fobt-trend.md)'s Details). |
| `yellow` | Coverage at or above which (and below `green`) a county is coloured yellow, rather than red. Defaults to `0.5`. |
| `year` | If `data` has a `year` column (i.e. `.by` included `year`), which year to plot. Defaults to the most recent year present. Ignored if `data` has no `year` column (e.g. it already covers a single year). |

## Value

A ggplot object

## Examples

``` r
colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county')
colorectal_summary <- summarise_colorectal_screening(colorectal_data)
plot_colorectal_fobt_county_coverage(colorectal_summary)
```
