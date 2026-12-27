# Retrieves Cervical Cancer Precancerous Treatment Data


`get_cervical_treated()` retrieves cervical cancer precancerous treatment data for a specified period from the KHIS API server.

## Usage

```r
get_cervical_treated(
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

A tibble containing cervical cancer precancerous treatment data with the following columns:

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
- element - The treatment method (Cryotherapy, Thermoablation, LEEP or Other).
- source - The source report (MOH 711 or MOH 745).
- value - The number reported.

## Examples

``` r
# Download data from February to December 2023
treated <- get_cervical_treated(start_date = '2023-02-01', end_date = '2023-12-31')
treated
```

```output
# A tibble: 308 × 11
   value country element     category period     month  year quarter fiscal_year
   <dbl> <chr>   <fct>       <fct>    <date>     <ord> <dbl> <fct>   <fct>      
 1    43 Kenya   Cryotherapy <NA>     2023-08-01 Augu…  2023 Q1      2023/2024  
 2    50 Kenya   Cryotherapy <NA>     2023-07-01 July   2023 Q1      2023/2024  
 3    28 Kenya   Cryotherapy <NA>     2023-09-01 Sept…  2023 Q1      2023/2024  
 4     1 Kenya   LEEP        Routine… 2023-06-01 June   2023 Q4      2022/2023  
 5     3 Kenya   LEEP        Routine… 2023-07-01 July   2023 Q1      2023/2024  
 6     5 Kenya   Thermoabla… Initial… 2023-10-01 Octo…  2023 Q2      2023/2024  
 7     2 Kenya   Cryotherapy <NA>     2023-04-01 April  2023 Q4      2022/2023  
 8     5 Kenya   Cryotherapy Initial… 2023-11-01 Nove…  2023 Q2      2023/2024  
 9     3 Kenya   Cryotherapy <NA>     2023-05-01 May    2023 Q4      2022/2023  
10     1 Kenya   LEEP        Routine… 2023-02-01 Febr…  2023 Q3      2022/2023  
# ℹ 298 more rows
# ℹ 2 more variables: age_group <fct>, source <fct>
```
