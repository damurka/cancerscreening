# Retrieves Cervical Cancer Screening Data on HIV Positive Women


`get_cervical_hiv_screened()` retrieves cervical cancer screening and positivity data for HIV positive women for a specified period from the KHIS API server.

## Usage

```r
get_cervical_hiv_screened(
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

A tibble containing cervical cancer screening data on HIV positive women with the following columns:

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
- element - Whether the client was screened or had a positive result (Screened, Positive).
- source - The source report (MOH 711 or MOH 745).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
screened <- get_cervical_hiv_screened(start_date = '2023-02-01', end_date = '2023-12-31')
screened
```

```output
# A tibble: 221 × 11
   value country element  category    period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>    <fct>       <date>     <ord> <dbl> <fct>   <fct>      
 1    35 Kenya   Screened <NA>        2023-06-01 June   2023 Q4      2022/2023  
 2    27 Kenya   Screened <NA>        2023-05-01 May    2023 Q4      2022/2023  
 3   510 Kenya   Screened <NA>        2023-07-01 July   2023 Q1      2023/2024  
 4   381 Kenya   Screened Routine Sc… 2023-12-01 Dece…  2023 Q2      2023/2024  
 5   567 Kenya   Screened Routine Sc… 2023-10-01 Octo…  2023 Q2      2023/2024  
 6    25 Kenya   Screened <NA>        2023-02-01 Febr…  2023 Q3      2022/2023  
 7   800 Kenya   Screened Routine Sc… 2023-11-01 Nove…  2023 Q2      2023/2024  
 8   650 Kenya   Screened <NA>        2023-09-01 Sept…  2023 Q1      2023/2024  
 9    28 Kenya   Positive Initial Sc… 2023-09-01 Sept…  2023 Q1      2023/2024  
10    43 Kenya   Positive Routine Sc… 2023-10-01 Octo…  2023 Q2      2023/2024  
# ℹ 211 more rows
# ℹ 2 more variables: age_group <fct>, source <fct>
```
