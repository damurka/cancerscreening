# Retrieves the Bone Marrow Laboratory Data


`get_lab_bone_marrow()` retrieves bone marrow lab data for a specified period from the KHIS API server.

## Usage

```r
get_lab_bone_marrow(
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

A tibble containing bone marrow lab data with the following columns:

- country - Name of the country.
- county - Name of the county. Optional if the level is `county`, `subcounty`, `ward` or `facility`.
- subcounty - Name of the subcounty. Optional if the level is `subcounty`, `ward` or `facility`.
- ward - Name of the ward. Optional if the level is `ward` or `facility`.
- facility - Name of the health facility. Optional if the level `facility`.
- period - The month and year of the data.
- fiscal_year- The financial year of the report(July-June Cycle).
- year - The calendar year of the report.
- month - The month name of the report.
- category - The age group category of the report
- element - The data element.
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
data <- get_lab_bone_marrow(start_date = '2023-02-01', end_date = '2023-12-31')
data
```

```output
# A tibble: 35 × 10
   value country element     category period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>       <fct>    <date>     <ord> <dbl> <fct>   <fct>      
 1    22 Kenya   Trephine b… Total E… 2023-12-01 Dece…  2023 Q2      2023/2024  
 2     2 Kenya   Bone marro… Maligna… 2023-05-01 May    2023 Q4      2022/2023  
 3     1 Kenya   Bone marro… Maligna… 2023-04-01 April  2023 Q4      2022/2023  
 4     2 Kenya   Bone marro… Maligna… 2023-03-01 March  2023 Q3      2022/2023  
 5     2 Kenya   Bone marro… Maligna… 2023-07-01 July   2023 Q1      2023/2024  
 6    15 Kenya   Trephine b… Total E… 2023-02-01 Febr…  2023 Q3      2022/2023  
 7     2 Kenya   Bone marro… Maligna… 2023-11-01 Nove…  2023 Q2      2023/2024  
 8     1 Kenya   Bone marro… Maligna… 2023-08-01 Augu…  2023 Q1      2023/2024  
 9    21 Kenya   Bone marro… Total E… 2023-10-01 Octo…  2023 Q2      2023/2024  
10    21 Kenya   Trephine b… Total E… 2023-10-01 Octo…  2023 Q2      2023/2024  
# ℹ 25 more rows
# ℹ 1 more variable: source <chr>
```
