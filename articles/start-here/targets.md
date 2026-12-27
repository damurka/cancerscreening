# How many people should be screened?

Where each cancer screening target comes from, how it changes from year to year, and how to make one of your own.

A target is how many people should be screened in a year. You don't need an account for these functions: they work without the internet.

``` r
library(cancerscreening)
get_cervical_target_population(2025)
```

```output
# A tibble: 1 × 2
  country   target
  <chr>      <dbl>
1 Kenya   1783454.
```

## Who is in each target

| Test | Who | Function |
|---|---|---|
| Cervical cancer | Women aged 25 to 49 | [`get_cervical_target_population()`](../../reference/target-population/target-population.md) |
| Breast examination | Women aged 25 to 74 | [`get_breast_cbe_target_population()`](../../reference/target-population/target-population.md) |
| Mammogram | Women aged 40 to 74 | [`get_breast_mammogram_target_population()`](../../reference/target-population/target-population.md) |
| Colorectal cancer | Everyone aged 45 to 75 | [`get_colorectal_target_population()`](../../reference/target-population/target-population.md) |

The numbers come from Kenya's census projections, in the [kpp2019](https://kpp2019.damurka.com) package. The ages come from Kenya's [screening guidelines of 2024](https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf).

## How they change

![Lines from 2021 to 2030. Cervical steps once, from 1.8 to 2.0 million. Breast examination rises from 0.5 to 5.6 million, colorectal from 0.3 to 3.8 million and mammogram from 0.2 to 2.6 million](</vignettes/articles/figure/targets/unnamed-chunk-3-1.png>)

#### Cervical

A woman needs a test every five years. So each year's target is a fifth of all women aged 25 to 49:

$$
\text{target} = \frac{\text{women aged 25 to 49}}{5}
$$

It uses the population of 2025 for every year up to 2025, and of 2030 for every year after. So it changes only once:

``` r
get_cervical_target_population(2025)$target
```

```output
[1] 1783454
```

``` r
get_cervical_target_population(2026)$target
```

```output
[1] 2019812
```

``` r
get_cervical_target_population(2030)$target
```

```output
[1] 2019812
```

#### Breast and colorectal

These programmes are still growing. Each year's target is a bigger share of the people who could be screened: 5% in 2021, up to 42% in 2030.

``` r
get_colorectal_target_population(2021)$target
```

```output
    2021 
321352.8
```

``` r
get_colorectal_target_population(2030)$target
```

```output
   2030 
3773660
```

> **Coverage can fall while screening grows**
>
> Breast and colorectal targets rise fast. If you screen 10% more people but the target grows by 30%, your coverage goes down.

## For each county

``` r
get_cervical_target_population(2026, level = "county") |>
  arrange(desc(target)) |>
  head()
```

```output
# A tibble: 6 × 3
  country county        target
  <chr>   <fct>          <dbl>
1 Kenya   Nairobi City 197292.
2 Kenya   Kiambu       112146.
3 Kenya   Nakuru        99596.
4 Kenya   Kakamega      75999.
5 Kenya   Bungoma       69804.
6 Kenya   Meru          61496.
```

There are no targets for sub-counties, wards or clinics, because the projections stop at counties.

## Make your own

[`get_filtered_population()`](../../reference/target-population/get-filtered-population.md) takes any ages. Women aged 30 to 49, for each county:

``` r
get_filtered_population(
  year = 2026,
  min_age = 30,
  max_age = 50,
  pop_sex = "female",
  level = "county"
) |>
  head(3)
```

```output
# A tibble: 3 × 3
  country county   target
  <chr>   <fct>     <dbl>
1 Kenya   Mombasa 204706.
2 Kenya   Kwale    97345.
3 Kenya   Kilifi  184174.
```

To screen each of them once every three years, divide by three:

``` r
get_filtered_population(2026, min_age = 30, max_age = 50, pop_sex = "female", modifier = 1 / 3)
```

```output
# A tibble: 1 × 2
  country   target
  <chr>      <dbl>
1 Kenya   2228393.
```

> **Ages come in fives**
>
> The projections group people as 25 to 29, 30 to 34 and so on. Start and end on one of those, or you won't get the ages you expect.
>
> The colorectal target goes up to 75, which is inside a group. It counts a fifth of the people aged 75 to 79.

## Which years can I use?

Projections go from 2020 to 2035. A year outside that gives you the nearest one, without a message. For breast and colorectal, the share stops growing in 2030.
