# Retrieves Data for Colorectal Screening using Colonoscopy


`get_colorectal_colonoscopy()` retrieves data for colorectal screening using colonoscopy within a specified period from the KHIS API server.

## Usage

```r
get_colorectal_colonoscopy(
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
- element - The colonoscopy finding (No Abnormality, Polyps, Cancer, Other Abnormalities).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
data <- get_colorectal_colonoscopy(start_date = '2023-02-01', end_date = '2023-12-31')
data
```

```output
# A tibble: 110 × 10
   value country element    age_group period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>      <fct>     <date>     <ord> <dbl> <fct>   <fct>      
 1     1 Kenya   Other Abn… 55-64     2023-11-01 Nove…  2023 Q2      2023/2024  
 2     9 Kenya   Other Abn… 55-64     2023-10-01 Octo…  2023 Q2      2023/2024  
 3    16 Kenya   Other Abn… 65-75     2023-10-01 Octo…  2023 Q2      2023/2024  
 4     2 Kenya   Other Abn… 55-64     2023-12-01 Dece…  2023 Q2      2023/2024  
 5     3 Kenya   Other Abn… 45-54     2023-12-01 Dece…  2023 Q2      2023/2024  
 6     1 Kenya   Cancer     45-54     2023-09-01 Sept…  2023 Q1      2023/2024  
 7    18 Kenya   No Abnorm… 65-75     2023-05-01 May    2023 Q4      2022/2023  
 8    13 Kenya   Other Abn… 45-54     2023-05-01 May    2023 Q4      2022/2023  
 9     8 Kenya   Other Abn… 45-54     2023-04-01 April  2023 Q4      2022/2023  
10    23 Kenya   No Abnorm… 65-75     2023-07-01 July   2023 Q1      2023/2024  
# ℹ 100 more rows
# ℹ 1 more variable: source <chr>
```
