# Retrieves Data for Colorectal Screening Using FOBT


`get_colorectal_fobt()` retrieves data for colorectal screening using FOBT within a specified period from the KHIS API server.

## Usage

```r
get_colorectal_fobt(
  start_date,
  end_date = NULL,
  level = c("country", "county", "subcounty", "ward", "facility"),
  organisations = NULL,
  ...
)
```

## Arguments

| Argument | Description |
|---|---|
| `start_date` | The start date to retrieve data. It is required and in the format `YYYY-MM-dd`. |
| `end_date` | The ending date for data retrieval (default is the current date). |
| `level` | The desired data granularity: `"country"` (the default), `"county"`, `"subcounty"`, `"ward"`, or `"facility"`. |
| `organisations` | A list of organization units ids to be filtered. |
| `...` | Other options that can be passed onto KHIS API. |

## Value

A tibble containing data for colorectal screening with the following columns:

- country - Name of the country.
- county - Name of the county. Optional if the level is `county`, `subcounty`, `ward` or `facility`.
- subcounty - Name of the subcounty. Optional if the level is `subcounty`, `ward` or `facility`.
- ward - Name of the ward. Optional if the level is `ward` or `facility`.
- facility - Name of the health facility. Optional if the level `facility`.
- period - The month and year of the data.
- fiscal_year- The financial year of the report(July-June Cycle).
- year - The calendar year of the report.
- month - The month name of the report.
- age_group - The age group category of the report (45-54, 55-64, or 65-75).
- element - The FOBT result (Positive, Negative).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
data <- get_colorectal_fobt(start_date = '2023-02-01', end_date = '2023-12-31')
data
```

```output
# A tibble: 66 × 10
   value country element  age_group period     month    year quarter fiscal_year
   <dbl> <chr>   <fct>    <fct>     <date>     <ord>   <dbl> <fct>   <fct>      
 1    21 Kenya   Negative 65-75     2023-03-01 March    2023 Q3      2022/2023  
 2     9 Kenya   Negative 65-75     2023-02-01 Februa…  2023 Q3      2022/2023  
 3    18 Kenya   Negative 65-75     2023-06-01 June     2023 Q4      2022/2023  
 4    23 Kenya   Positive 55-64     2023-09-01 Septem…  2023 Q1      2023/2024  
 5    25 Kenya   Negative 55-64     2023-03-01 March    2023 Q3      2022/2023  
 6    14 Kenya   Negative 55-64     2023-02-01 Februa…  2023 Q3      2022/2023  
 7    16 Kenya   Negative 65-75     2023-05-01 May      2023 Q4      2022/2023  
 8    32 Kenya   Positive 45-54     2023-02-01 Februa…  2023 Q3      2022/2023  
 9    20 Kenya   Negative 65-75     2023-04-01 April    2023 Q4      2022/2023  
10    25 Kenya   Positive 65-75     2023-09-01 Septem…  2023 Q1      2023/2024  
# ℹ 56 more rows
# ℹ 1 more variable: source <chr>
```
