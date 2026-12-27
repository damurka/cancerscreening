# Retrieves Cervical Cancer Screening Data with Positive Results


`get_cervical_positive()` retrieves cervical cancer screening data with positive results for a specified period from the KHIS API server.

## Usage

```r
get_cervical_positive(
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

A tibble containing cervical cancer screening data with positive results with the following columns:

- country - Name of the country.
- county - Name of the county. Optional if the level is `county`, `subcounty`, `ward` or `facility`.
- subcounty - Name of the subcounty. Optional if the level is `subcounty`, `ward` or `facility`.
- ward - Name of the ward. Optional if the level is `ward` or `facility`.
- facility - Name of the health facility. Optional if the level `facility`.
- period - The month and year of the data.
- fiscal_year- The financial year of the report(July-June Cycle).
- year - The calendar year of the report.
- month - The month name of the report.
- age_group - The age group category of the report (<25, 25-49, 50+).
- category - The screening context (Initial Screening, Routine Screening, Post-treatment Screening).
- element - The data element (VIA, HPV, Pap Smear or Suspicious Lesion).
- source - The source report (MOH 711 or MOH 745).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
positive <- get_cervical_positive(start_date = '2023-02-01', end_date = '2023-12-31')
positive
```

```output
# A tibble: 406 × 11
   value country element     category period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>       <fct>    <date>     <ord> <dbl> <fct>   <fct>      
 1    11 Kenya   Suspicious… Initial… 2023-12-01 Dece…  2023 Q2      2023/2024  
 2    64 Kenya   VIA         Initial… 2023-10-01 Octo…  2023 Q2      2023/2024  
 3    27 Kenya   Suspicious… Initial… 2023-10-01 Octo…  2023 Q2      2023/2024  
 4     3 Kenya   HPV         <NA>     2023-11-01 Nove…  2023 Q2      2023/2024  
 5    14 Kenya   Suspicious… Initial… 2023-11-01 Nove…  2023 Q2      2023/2024  
 6     7 Kenya   HPV         <NA>     2023-10-01 Octo…  2023 Q2      2023/2024  
 7    52 Kenya   VIA         Initial… 2023-11-01 Nove…  2023 Q2      2023/2024  
 8     1 Kenya   Pap Smear   <NA>     2023-10-01 Octo…  2023 Q2      2023/2024  
 9    30 Kenya   VIA         Initial… 2023-12-01 Dece…  2023 Q2      2023/2024  
10     1 Kenya   Pap Smear   <NA>     2023-11-01 Nove…  2023 Q2      2023/2024  
# ℹ 396 more rows
# ℹ 2 more variables: age_group <fct>, source <fct>
```
