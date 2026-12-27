# Retrieves Data for Clinical Breast Examinations (CBE) Conducted


`get_breast_cbe()` retrieves data for CBE conducted within a specified period from the KHIS API server.

## Usage

```r
get_breast_cbe(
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

A tibble containing data for CBE conducted with the following columns:

- country - Name of the country
- county - Name of the county. Optional if the level is `county`, `subcounty`, `ward` or `facility`.
- subcounty - Name of the subcounty. Optional if the level is `subcounty`, `ward` or `facility`.
- ward - Name of the ward. Optional if the level is `ward` or `facility`.
- facility - Name of the health facility. Optional if the level `facility`.
- period - The month and year of the data.
- fiscal_year- The financial year of the report(July-June Cycle).
- year - The calendar year of the report.
- month - The month name of the report.
- age_group - The age group category of the report (25-34, 35-39, 40-55, 56-74, or 75+).
- element - The CBE result (Normal, Abnormal).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
cbe_data <- get_breast_cbe(start_date = '2023-02-01', end_date = '2023-12-31')
cbe_data
```

```output
# A tibble: 110 × 10
   value country element  age_group period     month    year quarter fiscal_year
   <dbl> <chr>   <fct>    <fct>     <date>     <ord>   <dbl> <fct>   <fct>      
 1   137 Kenya   Abnormal 35-39     2023-06-01 June     2023 Q4      2022/2023  
 2   156 Kenya   Abnormal 35-39     2023-05-01 May      2023 Q4      2022/2023  
 3   150 Kenya   Abnormal 35-39     2023-07-01 July     2023 Q1      2023/2024  
 4   119 Kenya   Abnormal 35-39     2023-04-01 April    2023 Q4      2022/2023  
 5   100 Kenya   Abnormal 35-39     2023-08-01 August   2023 Q1      2023/2024  
 6   116 Kenya   Abnormal 35-39     2023-02-01 Februa…  2023 Q3      2022/2023  
 7 11438 Kenya   Normal   35-39     2023-12-01 Decemb…  2023 Q2      2023/2024  
 8 21763 Kenya   Normal   25-34     2023-09-01 Septem…  2023 Q1      2023/2024  
 9    56 Kenya   Abnormal 35-39     2023-09-01 Septem…  2023 Q1      2023/2024  
10    97 Kenya   Abnormal 35-39     2023-03-01 March    2023 Q3      2022/2023  
# ℹ 100 more rows
# ℹ 1 more variable: source <chr>
```
