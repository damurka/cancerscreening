# Screening Target Populations


These functions subsets the Kenyan population to the desirable screening population.

## Usage

```r
get_cervical_target_population(year, level = c("country", "county"))

get_breast_cbe_target_population(year, level = c("country", "county"))

get_breast_mammogram_target_population(year, level = c("country", "county"))

get_colorectal_target_population(year, level = c("country", "county"))
```

## Arguments

| Argument | Description |
|---|---|
| `year` | Year for which to estimate population. |
| `level` | The desired level of the organization unit hierarchy to retrieve data for: `"country"` (default) or `"county"`. |

## Value

A tibble containing the target screening population

- country - name of the country, always `"Kenya"`
- county - name of the county. Only present if the level is county
- target - number to be screened

A tibble containing the target screening population

A tibble containing the target screening population

A tibble containing the target screening population

## Details

`get_cervical_target_population()` subsets the target population for cervical cancer screening: females aged between 25 years and 50 years

`get_breast_cbe_target_population()` subsets the target population for clinical breast examination: females aged between 25 years and 74 years

`get_breast_mammogram_target_population()` subsets the target population for breast cancer screening through mammography: females aged between 40 years to 74 years

`get_colorectal_target_population()` subsets the target population for colorectal cancer screening: males and females aged between 45 years to 75 years

These target populations are guided by the [Kenya National Cancer Screening and Early Diagnosis Guidelines 2024](<https://www.afro.who.int/sites/default/files/2025-03/National%20Cancer%20Screening%20Guidelines%202024.pdf>). The population projections for the country and counties are sourced from the [kpp2019](<https://cran.r-project.org/package=kpp2019>) package, which provides the Kenya National Bureau of Statistics' 2019 census-based population projections by county, age and sex. Projections are available for the years 2020 to 2035; years outside this range are clamped to the nearest bound.

Cervical cancer screening follows the WHO Cervical Cancer Elimination Strategy 2030 target: every eligible woman screened once every 5 years, so the annual target is the female population aged 25-49 divided by 5. The population snapshot used steps in two bands rather than growing smoothly year by year: requests for 2025 and earlier use the population projected for 2025, and requests for 2026 and later use the population projected for 2030 -- so, for example, `year = 2021` and `year = 2025` return the same target, as do `year = 2026` and `year = 2030`.

Breast and colorectal cancer targets ramp up over the years 2021-2030 as a proportion of the eligible population (5% in 2021 rising to 42% in 2030), reflecting the phased scale-up of these screening programmes; years outside 2021-2030 are clamped to the nearest bound.

The projections group ages in fives, so people aged 75, the last age in the colorectal target, are estimated as a fifth of those aged 75-79.

## Examples

``` r
# Get the country projection for cervical cancer screening for the year 2024
target_population <- get_cervical_target_population(2024)
target_population
```

```output
# A tibble: 1 × 2
  country   target
  <chr>      <dbl>
1 Kenya   1783454.
```

``` r
# Get the projection for cervical cancer screening for 2022 by county
target_population <- get_cervical_target_population(2022, level = 'county')
target_population
```

```output
# A tibble: 47 × 3
   country county       target
   <chr>   <fct>         <dbl>
 1 Kenya   Mombasa      53179.
 2 Kenya   Kwale        26683.
 3 Kenya   Kilifi       49226.
 4 Kenya   Tana River    9388.
 5 Kenya   Lamu          5170.
 6 Kenya   Taita-Taveta 11728.
 7 Kenya   Garissa      28986.
 8 Kenya   Wajir        25231.
 9 Kenya   Mandera      26940.
10 Kenya   Marsabit     14284.
# ℹ 37 more rows
```

``` r
# Get the projection for CBE for 2022 by county
target_population <- get_breast_cbe_target_population(2022, level = 'county')
target_population
```

```output
# A tibble: 47 × 3
   country county       target
   <chr>   <fct>         <dbl>
 1 Kenya   Mombasa      23368.
 2 Kenya   Kwale        12529.
 3 Kenya   Kilifi       26931.
 4 Kenya   Tana River    4332.
 5 Kenya   Lamu          2478.
 6 Kenya   Taita-Taveta  6885.
 7 Kenya   Garissa      13166.
 8 Kenya   Wajir        10090.
 9 Kenya   Mandera      10478.
10 Kenya   Marsabit      6131.
# ℹ 37 more rows
```

``` r
# Get the country projection of women to perform mammogram for the year 2024
target_population <- get_breast_mammogram_target_population(2024)
target_population
```

```output
# A tibble: 1 × 2
  country  target
  <chr>     <dbl>
1 Kenya   753152.
```

``` r
# Get the country projection colorectal cancer screening for the year 2024
target_population <- get_colorectal_target_population(2024)
target_population
```

```output
# A tibble: 1 × 2
  country   target
  <chr>      <dbl>
1 Kenya   1076183.
```
