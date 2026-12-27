# Retrieves Cervical Cancer Screening Data


`get_cervical_screened()` retrieves cervical cancer screening data for a specified period from the KHIS API server.

## Usage

```r
get_cervical_screened(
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

A tibble containing cervical cancer screening data with the following columns:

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
- element - The data element (HPV, VIA or Pap Smear).
- source - The source report (MOH 711 or MOH 745).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
screened <- get_cervical_screened(start_date = '2023-02-01', end_date = '2023-12-31')
screened
```

```output
# A tibble: 360 × 11
   value country element   category   period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>     <fct>      <date>     <ord> <dbl> <fct>   <fct>      
 1   971 Kenya   Pap Smear Initial S… 2023-04-01 April  2023 Q4      2022/2023  
 2    38 Kenya   HPV       <NA>       2023-08-01 Augu…  2023 Q1      2023/2024  
 3     4 Kenya   VIA       Post-trea… 2023-12-01 Dece…  2023 Q2      2023/2024  
 4  1060 Kenya   Pap Smear Initial S… 2023-05-01 May    2023 Q4      2022/2023  
 5  1068 Kenya   Pap Smear Initial S… 2023-03-01 March  2023 Q3      2022/2023  
 6 12974 Kenya   VIA       Routine S… 2023-10-01 Octo…  2023 Q2      2023/2024  
 7    33 Kenya   HPV       <NA>       2023-06-01 June   2023 Q4      2022/2023  
 8    72 Kenya   VIA       Post-trea… 2023-11-01 Nove…  2023 Q2      2023/2024  
 9    98 Kenya   HPV       <NA>       2023-09-01 Sept…  2023 Q1      2023/2024  
10    11 Kenya   HPV       <NA>       2023-05-01 May    2023 Q4      2022/2023  
# ℹ 350 more rows
# ℹ 2 more variables: age_group <fct>, source <fct>
```
