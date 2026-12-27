# Work out coverage

Turn screening counts into coverage by county, year or quarter, and understand every number in the summary.

Coverage is the people you screened, as a share of the people you should have:

$$
\text{coverage} = \frac{\text{people screened}}{\text{people who should be screened}}
$$

### 1. Get the data once

```r
cervical <- get_cervical_screening_data(
  "2024-01-01", "2024-12-31",
  level = "county"
)
```

### 2. Sum it up

``` r
by_county <- summarise_cervical_screening(cervical)

select(by_county, county, target, total_screened, coverage)
```

```output
# A tibble: 3 × 4
  county target total_screened coverage
  <chr>   <dbl>          <dbl>    <dbl>
1 Nyeri  30445.          12036    0.395
2 Nakuru 85664.          32094    0.375
3 Kisumu 45230.          26078    0.577
```

A coverage of 0.5 means half of the women who should be screened that year were.

> **Example data**
>
> The numbers on this page are made up, for three counties. Don't quote them.

## Ask in other ways

`.by` says how to split it. You don't get the data again:

#### By quarter

``` r
summarise_cervical_screening(cervical, .by = c(county, quarter)) |>
  select(county, quarter, months, total_screened, coverage) |>
  head(4)
```

```output
# A tibble: 4 × 5
  county quarter months total_screened coverage
  <chr>  <chr>    <int>          <dbl>    <dbl>
1 Nyeri  Q3           3           2601    0.342
2 Nyeri  Q4           3           2872    0.377
3 Nyeri  Q1           3           3145    0.413
4 Nyeri  Q2           3           3418    0.449
```

`Q1` is July to September, the start of Kenya's financial year.

#### By financial year

``` r
summarise_cervical_screening(cervical, .by = c(county, fiscal_year)) |>
  select(county, fiscal_year, months, total_screened, coverage) |>
  head(4)
```

```output
# A tibble: 4 × 5
  county fiscal_year months total_screened coverage
  <chr>  <chr>        <int>          <dbl>    <dbl>
1 Nyeri  2023/2024        6           5473    0.360
2 Nyeri  2024/2025        6           6563    0.431
3 Nakuru 2023/2024        6          14595    0.341
4 Nakuru 2024/2025        6          17499    0.409
```

#### One county

``` r
summarise_cervical_screening(cervical, .filter = county == "Nyeri", .by = c(county, year)) |>
  select(county, year, total_screened, coverage)
```

```output
# A tibble: 1 × 4
  county  year total_screened coverage
  <chr>  <int>          <dbl>    <dbl>
1 Nyeri   2024          12036    0.395
```

> **Part of a year is fine**
>
> Look at `months`. For three months of data, the target is three twelfths of the year's. So a quarter's coverage and a year's can be compared.

> **Name the county in .by**
>
> `.by = year` alone gives one number for all of Kenya. If you only got some counties, they're compared with the whole country's target, and coverage looks far too low.

## What else is in the summary?

| Column | What it tells you |
|---|---|
| `via_prop`, `hpv_prop`, `pap_prop` | Which test was used, as a share of all tests |
| `via_positivity`, `hpv_positivity`, `pap_positivity` | How many tests of each kind were positive |
| `total_treated` | Women treated |
| `treatment_rate` | Women treated, for each one with a positive VIA |
| `thermoablation_prop`, `cryotherapy_prop`, `leep_prop` | How they were treated |

Positive results are usually 5 to 10% for VIA, 5 to 25% for HPV, and 1 to 5% for Pap smears. Far outside that, check how tests are being read or reported.

## Breast and colorectal

They work the same way.

#### Breast

```r
breast <- get_breast_screening_data("2024-01-01", "2024-12-31", level = "county")
summarise_breast_screening(breast)
```

Examinations and mammograms are for different ages, so each has its own target and its own coverage.

#### Colorectal

```r
colorectal <- get_colorectal_screening_data("2024-01-01", "2024-12-31", level = "county")
summarise_colorectal_screening(colorectal)
```

Coverage is for stool tests. A colonoscopy comes after a positive one, so it's shown as a share of those.

## Do it by hand

When you need a different age group or target:

```r
library(dplyr)

target <- get_cervical_target_population(2024, level = "county")

screened <- get_cervical_screened("2024-01-01", "2024-12-31", level = "county") |>
  filter(age_group == "25-49") |>
  summarise(screened = sum(value, na.rm = TRUE), .by = county)

target |>
  left_join(screened, by = "county") |>
  mutate(coverage = screened / target)
```

KHIS and the census don't always write a county the same way. After joining, look for counties with no number. The summary functions match them for you.

## Draw it

``` r
plot_cervical_county_coverage(by_county)
```

![Bars of coverage for three example counties, sorted from low to high](</vignettes/articles/figure/screening-coverage/unnamed-chunk-6-1.png>)

[Every cervical chart](https://cancerscreening.damurka.com/articles/charts/cervical-charts.md) · [Breast](https://cancerscreening.damurka.com/articles/charts/breast-charts.md) · [Colorectal](https://cancerscreening.damurka.com/articles/charts/colorectal-charts.md)
