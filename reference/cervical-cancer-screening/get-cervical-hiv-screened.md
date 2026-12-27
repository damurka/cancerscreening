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
# Download data from February 2023 to current date
screened <- get_cervical_hiv_screened(start_date = '2023-02-01')
screened
```
