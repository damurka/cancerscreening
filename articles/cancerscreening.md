# Get started with cancerscreening


cancerscreening gets Kenya's cervical, breast and colorectal cancer screening data, and compares it with the national targets.

## 1. See the targets

This works without an account. It's how many women should be screened for cervical cancer in 2026:

``` r
library(cancerscreening)
get_cervical_target_population(2026)
#> # A tibble: 1 × 2
#>   country   target
#>   <chr>      <dbl>
#> 1 Kenya   2019812.
```

For each county:

``` r
get_cervical_target_population(2026, level = "county")
#> # A tibble: 47 × 3
#>    country county       target
#>    <chr>   <fct>         <dbl>
#>  1 Kenya   Mombasa      58945.
#>  2 Kenya   Kwale        32786.
#>  3 Kenya   Kilifi       56385.
#>  4 Kenya   Tana River   11471.
#>  5 Kenya   Lamu          6135.
#>  6 Kenya   Taita-Taveta 12544.
#>  7 Kenya   Garissa      33801.
#>  8 Kenya   Wajir        32713.
#>  9 Kenya   Mandera      35901.
#> 10 Kenya   Marsabit     18356.
#> # ℹ 37 more rows
```

The numbers come from the census projections in the kpp2019 package. The ages come from Kenya's [screening guidelines of 2024](https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf).

## 2. Sign in

The screening data is on the Kenya Health Information System (KHIS), so you need an account there. Put your details in a file:

``` json
{
  "credentials": {
    "username": "your-username",
    "password": "your-password"
  }
}
```

Then:

``` r
khis_login(config_path = "path/to/secret.json")
```

## 3. Get the data

``` r
cervical <- get_cervical_screening_data(
  "2024-01-01", "2024-12-31",
  level = "county"
)
```

This has the women screened, those with a positive result, those treated, and the target.

## 4. Sum it up, and draw it

``` r
by_county <- summarise_cervical_screening(cervical)
by_county

plot_cervical_county_coverage(by_county)
```

You can sum it up again without asking KHIS:

``` r
summarise_cervical_screening(cervical, .by = c(county, fiscal_year))
```

## The other cancers

They work the same way:

| Cancer | Get | Sum up | Draw |
|:-------|:----|:-------|:-----|
| Cervical | [`get_cervical_screening_data()`](../reference/cervical-cancer-screening/get-cervical-screening-data.md) | [`summarise_cervical_screening()`](../reference/cervical-cancer-screening/summarise-cervical-screening.md) | [`plot_cervical_trend()`](../reference/visualizing-cervical-cancer-screening/plot-cervical-trend.md) |
| Breast | [`get_breast_screening_data()`](../reference/breast-cancer-screening/get-breast-screening-data.md) | [`summarise_breast_screening()`](../reference/breast-cancer-screening/summarise-breast-screening.md) | [`plot_breast_cbe_trend()`](../reference/visualizing-breast-cancer-screening/plot-breast-cbe-trend.md) |
| Colorectal | [`get_colorectal_screening_data()`](../reference/colorectal-cancer-screening/get-colorectal-screening-data.md) | [`summarise_colorectal_screening()`](../reference/colorectal-cancer-screening/summarise-colorectal-screening.md) | [`plot_colorectal_fobt_trend()`](../reference/visualizing-colorectal-cancer-screening/plot-colorectal-fobt-trend.md) |

For one kind of number, such as mammograms or laboratory results, there's a function of its own. The guides at <https://cancerscreening.damurka.com> list them all.
