# Plot Colorectal Cancer Colonoscopy Follow-Up Rate by County


`plot_colorectal_colonoscopy_rate_by_county()` draws a horizontal bar chart of colonoscopy follow-up rate by county for a single year, colour-coded by performance tier -- the by-county counterpart to [`plot_colorectal_colonoscopy_rate()`](./plot-colorectal-colonoscopy-rate.md), mirroring [`plot_cervical_treatment_rate_by_county()`](../visualizing-cervical-cancer-screening/plot-cervical-treatment-rate-by-county.md). Unlike the FOBT county chart, this needs no target population, so it works even on data fetched below county level, as long as a `county` column is present.

## Usage

```r
plot_colorectal_colonoscopy_rate_by_county(
  data,
  green = 0.9,
  yellow = 0.6,
  year = NULL
)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_colorectal_screening()`](../colorectal-cancer-screening/summarise-colorectal-screening.md), called with `level = 'county'`. |
| `green` | Follow-up rate at or above which a county is coloured green (on target). Defaults to `0.90` (see [`plot_colorectal_colonoscopy_rate()`](./plot-colorectal-colonoscopy-rate.md)'s `target` for why). |
| `yellow` | Follow-up rate at or above which (and below `green`) a county is coloured yellow, rather than red. Defaults to `0.60`. |
| `year` | If `data` has a `year` column (i.e. `.by` included `year`), which year to plot. Defaults to the most recent year present. Ignored if `data` has no `year` column (e.g. it already covers a single year). |

## Value

A ggplot object

## Examples

``` r
colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
colorectal_summary <- summarise_colorectal_screening(colorectal_data)
plot_colorectal_colonoscopy_rate_by_county(colorectal_summary)
```

```output
Warning: Removed 34 rows containing missing values or values outside the scale range
(`geom_col()`).
Warning: Removed 34 rows containing missing values or values outside the scale range
(`geom_text()`).
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_colorectal_colonoscopy_rate_by_county-unnamed-chunk-2-1.png)
