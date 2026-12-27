# Plot Breast Cancer CBE Screening Volume and Coverage Over Time


`plot_breast_cbe_trend()` draws a single combination chart: Clinical Breast Examination (CBE) coverage as a line against `target`, and the number of women screened as labelled bars compressed into a band along the bottom, over the period column present in `data`.

## Usage

```r
plot_breast_cbe_trend(data, target = 1, bar_height = 0.4)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_breast_screening()`](../breast-cancer-screening/summarise-breast-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). Must have a `cbe_coverage` column, so `data` needs to have come from `level = "country"` or `"county"`. |
| `target` | Coverage value the dashed reference line is drawn at, and the top of the percentage axis (see Details). Defaults to `1` (100% of that year's phased target). |
| `bar_height` | Fraction of the percentage axis (0 to `target`) the tallest bar may occupy, keeping bars in a low band so the coverage line reads clearly above them. Defaults to `0.4`. |

## Value

A ggplot object

## Details

`cbe_coverage` (from [`summarise_breast_screening()`](../breast-cancer-screening/summarise-breast-screening.md)) is already a ratio against that year's phased target population (see [`get_breast_cbe_target_population()`](../target-population/target-population.md): the eligible population targeted ramps from 5% in 2021 to 42% by 2030) -- so `target = 1` means "reached the phased target for that year," not a fixed share of the whole eligible population. Volume and coverage otherwise have no fixed relationship to each other from one period to the next, so bars are capped to `bar_height` of the `c(0, target)` axis rather than scaled to align with any particular coverage value, for the same reason described in [`plot_cervical_trend()`](../visualizing-cervical-cancer-screening/plot-cervical-trend.md)'s Details.

## Examples

``` r
breast_data <- get_breast_screening_data('2019-01-01', '2025-12-31', timeout = 300)
breast_summary <- summarise_breast_screening(breast_data, .by = year)
plot_breast_cbe_trend(breast_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_breast_cbe_trend-unnamed-chunk-2-1.png)
