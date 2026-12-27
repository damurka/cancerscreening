# Retrieves Data for Breast Ultrasound Conducted


`get_breast_ultrasound()` retrieves data for breast ultrasounds conducted within a specified period from the KHIS API server.

## Usage

```r
get_breast_ultrasound(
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

A tibble containing data for breast ultrasound conducted with the following columns:

- country - Name of the country.
- county - Name of the county. Optional if the level is `county`, `subcounty`, `ward` or `facility`.
- subcounty - Name of the subcounty. Optional if the level is `subcounty`, `ward` or `facility`.
- ward - Name of the ward. Optional if the level is `ward` or `facility`.
- facility - Name of the health facility. Optional if the level `facility`.
- period - The month and year of the data.
- fiscal_year- The financial year of the report(July-June Cycle).
- year - The calendar year of the report.
- month - The month name of the report.
- age_group - The age group category of the report (25-34, 35-39, 40-55, 56-74, or 75+).
- element - The BIRADS score (BIRADS 0-3, BIRADS 4, BIRADS 5, BIRADS 6).
- category - Whether the result is Normal (BIRADS 0-3) or Abnormal.
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
ultrasound_data <- get_breast_ultrasound(start_date = '2023-02-01', end_date = '2023-12-31')
ultrasound_data
```

```output
# A tibble: 149 × 11
   value country element    age_group period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>      <fct>     <date>     <ord> <dbl> <fct>   <fct>      
 1   259 Kenya   BIRADS 0-3 25-34     2023-12-01 Dece…  2023 Q2      2023/2024  
 2   368 Kenya   BIRADS 0-3 25-34     2023-11-01 Nove…  2023 Q2      2023/2024  
 3     9 Kenya   BIRADS 0-3 56-74     2023-03-01 March  2023 Q3      2022/2023  
 4    18 Kenya   BIRADS 0-3 56-74     2023-05-01 May    2023 Q4      2022/2023  
 5   296 Kenya   BIRADS 0-3 25-34     2023-10-01 Octo…  2023 Q2      2023/2024  
 6    12 Kenya   BIRADS 0-3 56-74     2023-04-01 April  2023 Q4      2022/2023  
 7    23 Kenya   BIRADS 0-3 56-74     2023-08-01 Augu…  2023 Q1      2023/2024  
 8    81 Kenya   BIRADS 0-3 56-74     2023-07-01 July   2023 Q1      2023/2024  
 9    13 Kenya   BIRADS 0-3 56-74     2023-06-01 June   2023 Q4      2022/2023  
10     7 Kenya   BIRADS 0-3 56-74     2023-09-01 Sept…  2023 Q1      2023/2024  
# ℹ 139 more rows
# ℹ 2 more variables: source <chr>, category <fct>
```
