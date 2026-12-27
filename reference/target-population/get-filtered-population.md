# Filters the Population


`get_filtered_population()` filters the [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) county population projections based on age and level for the given year

## Usage

```r
get_filtered_population(
  year,
  min_age,
  max_age,
  modifier = 1,
  level = c("country", "county"),
  pop_sex = c("female", "male", "both")
)
```

## Arguments

| Argument | Description |
|---|---|
| `year` | The year to project the population for. Projections are only available for 2020 to 2035; values outside this range are clamped to the nearest bound. |
| `min_age` | The minimum age to include in the filtered data |
| `max_age` | The maximum age to include in the filtered data |
| `modifier` | A multiplier that affect the population projection. Default 1 |
| `level` | The desired level of the organization unit hierarchy to retrieve data for: `"country"` or `"county"`. |
| `pop_sex` | The desired population sex: `"male"`, `"female"` (default), `"both"` |

## Value

A tibble containing the target population

## Examples

``` r
# Get the female population in 2022 aged 25-49 years
filtered_population <- get_filtered_population(2022, 25, 49, pop_sex = 'female')
filtered_population
```

```output
# A tibble: 1 × 2
  country   target
  <chr>      <dbl>
1 Kenya   8162084.
```

``` r
# Get 5% male population in 2022 aged 40-75 years
filtered_population <- get_filtered_population(2022, 40, 75, modifier = 0.05, pop_sex = 'male')
filtered_population
```

```output
# A tibble: 1 × 2
  country  target
  <chr>     <dbl>
1 Kenya   225239.
```
