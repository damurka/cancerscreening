# Plot Cervical Cancer Screening Coverage by County


`plot_cervical_county_coverage()` draws a horizontal bar chart of screening coverage by county for a single year, colour-coded by performance tier (green, yellow, red).

## Usage

```r
plot_cervical_county_coverage(data, green = 0.7, yellow = 0.4, year = NULL)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_cervical_screening()`](../cervical-cancer-screening/summarise-cervical-screening.md), called with `level = 'county'`. |
| `green` | Coverage at or above which a county is coloured green (on target). Defaults to `0.70`, the WHO Cervical Cancer Elimination Strategy 2030 target. |
| `yellow` | Coverage at or above which (and below `green`) a county is coloured yellow, rather than red. Defaults to `0.40`. |
| `year` | If `data` has a `year` column (i.e. `.by` included `year`), which year to plot. Defaults to the most recent year present. Ignored if `data` has no `year` column (e.g. it already covers a single year). |

## Value

A ggplot object

## Examples

``` r
cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'county', timeout = 300)
cervical_summary <- summarise_cervical_screening(cervical_data)
plot_cervical_county_coverage(cervical_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_cervical_county_coverage-unnamed-chunk-2-1.png)
