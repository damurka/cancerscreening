# Plot Colorectal Cancer Colonoscopy Follow-Up Rate Over Time


`plot_colorectal_colonoscopy_rate()` draws a single combination chart, built the same way as [`plot_cervical_treatment_rate()`](../visualizing-cervical-cancer-screening/plot-cervical-treatment-rate.md): colonoscopy follow-up rate (colonoscopies / FOBT-positive) as a line against a target, and the number of colonoscopies performed as labelled bars compressed into a band along the bottom, over the period column present in `data`. Unlike the FOBT charts, this needs no target population -- `colonoscopy_follow_up_rate` is colonoscopies divided by FOBT positives, not compared against a population estimate -- so it works at any `level`, as long as `data` is aggregated to a single place over time.

## Usage

```r
plot_colorectal_colonoscopy_rate(data, target = 0.9, bar_height = 0.4)
```

## Arguments

| Argument | Description |
|---|---|
| `data` | A tibble from [`summarise_colorectal_screening()`](../colorectal-cancer-screening/summarise-colorectal-screening.md), called with `.by` set to a period column and aggregated to a single `level` (no `county` breakdown; summarise across counties first if needed). Must have a `coverage` column, so `data` needs to have come from `level = "country"` or `"county"`. |
| `target` | Follow-up rate value the dashed reference line is drawn at, and the top of the percentage axis (see [`plot_cervical_trend()`](../visualizing-cervical-cancer-screening/plot-cervical-trend.md)'s Details for why bars are capped rather than scaled to this axis). Defaults to `0.90`. The national guidelines call for a positive FOBT to be followed by colonoscopy but do not specify a target percentage, so treat this default as a reasonable aspiration (matching the "90" in the WHO 90-70-90 cervical strategy), not an official colorectal figure. |
| `bar_height` | Fraction of the percentage axis (0 to `target`) the tallest bar may occupy, keeping bars in a low band so the coverage line reads clearly above them. Defaults to `0.4`. |

## Value

A ggplot object

## Examples

``` r
colorectal_data <- get_colorectal_screening_data('2019-01-01', '2025-12-31', timeout = 300)
colorectal_summary <- summarise_colorectal_screening(colorectal_data, .by = year)
plot_colorectal_colonoscopy_rate(colorectal_summary)
```

![plot of chunk unnamed-chunk-2](https://cancerscreening.damurka.com/man/examples/plot_colorectal_colonoscopy_rate-unnamed-chunk-2-1.png)
