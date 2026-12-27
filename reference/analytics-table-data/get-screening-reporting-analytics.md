# Retrieves Reporting Metrics for Screening Tool


`get_screening_reporting_analytics()` It fetches the reporting metrics for the screening tool (MOH 745).

## Usage

```r
get_screening_reporting_analytics(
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

A tibble with the reporting metrics.

## Examples

``` r
# Download screening metric from February to December 2023
data <- get_screening_reporting_analytics(start_date = '2023-02-01', end_date = '2023-12-31')
data
```

```output
# A tibble: 11 × 12
   country dataset  period     month  year reporting_rate reporting_rate_on_time
   <chr>   <chr>    <date>     <ord> <dbl>          <dbl>                  <dbl>
 1 Kenya   MoH 745… 2023-03-01 March  2023           67.5                   60.3
 2 Kenya   MoH 745… 2023-02-01 Febr…  2023           68.2                   57.5
 3 Kenya   MoH 745… 2023-04-01 April  2023           63.7                   56.9
 4 Kenya   MoH 745… 2023-07-01 July   2023           69.0                   61.7
 5 Kenya   MoH 745… 2023-10-01 Octo…  2023           67.4                   63.6
 6 Kenya   MoH 745… 2023-06-01 June   2023           68.1                   63.7
 7 Kenya   MoH 745… 2023-08-01 Augu…  2023           68.5                   64.5
 8 Kenya   MoH 745… 2023-05-01 May    2023           66.0                   62.2
 9 Kenya   MoH 745… 2023-09-01 Sept…  2023           68.5                   63.8
10 Kenya   MoH 745… 2023-11-01 Nove…  2023           64.9                   60.2
11 Kenya   MoH 745… 2023-12-01 Dece…  2023           64.0                   60.7
# ℹ 5 more variables: actual_reports <dbl>, actual_reports_on_time <dbl>,
#   expected_reports <dbl>, quarter <fct>, fiscal_year <fct>
```
