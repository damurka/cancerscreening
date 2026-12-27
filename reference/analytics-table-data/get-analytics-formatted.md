# Retrieves Analytics Table Data from KHIS


`get_analytics_formatted()` fetches data from the KHIS analytics data tables for a given period and data element(s), without performing any aggregation.

## Usage

```r
get_analytics_formatted(
  element_ids,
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
| `element_ids` | A vector of data element IDs for which to retrieve data. Required. |
| `start_date` | The start date to retrieve data. It is required and in the format `YYYY-MM-dd`. |
| `end_date` | The ending date for data retrieval (default is the current date). |
| `level` | The desired data granularity: `"country"` (the default), `"county"`, `"subcounty"`, `"ward"`, or `"facility"`. |
| `organisations` | A list of organization units ids to be filtered. |
| `...` | Other options that can be passed onto KHIS API. |

## Value

A tibble with detailed information, including:

- Geographical identifiers (country, county, subcounty, ward, facility, depending on level)
- Reporting period (month, year, fiscal year)
- Data element names
- Category options
- Reported values

## Details

- Retrieves data directly from KHIS analytics tables.
- Supports optional arguments for providing organization lists, data elements, and categories.
- Allows specifying KHIS session objects, retry attempts, and logging verbosity.

## Examples

``` r
# Clinical Breast Examination data elements
# XEX93uLsAm2 = CBE Abnormal
# cXe64Yk0QMY = CBE Normal
element_id = c('cXe64Yk0QMY', 'XEX93uLsAm2')

# Download data from February to December 2023
data <- get_analytics_formatted(element_ids = element_id,
                                start_date = '2023-02-01', end_date = '2023-12-31')
data
```

```output
# A tibble: 110 × 9
   value country element     category period     month  year quarter fiscal_year
   <dbl> <chr>   <chr>       <chr>    <date>     <ord> <dbl> <fct>   <fct>      
 1   137 Kenya   CBE-Abnorm… 35-39 y… 2023-06-01 June   2023 Q4      2022/2023  
 2   156 Kenya   CBE-Abnorm… 35-39 y… 2023-05-01 May    2023 Q4      2022/2023  
 3   150 Kenya   CBE-Abnorm… 35-39 y… 2023-07-01 July   2023 Q1      2023/2024  
 4   119 Kenya   CBE-Abnorm… 35-39 y… 2023-04-01 April  2023 Q4      2022/2023  
 5   100 Kenya   CBE-Abnorm… 35-39 y… 2023-08-01 Augu…  2023 Q1      2023/2024  
 6   116 Kenya   CBE-Abnorm… 35-39 y… 2023-02-01 Febr…  2023 Q3      2022/2023  
 7 11438 Kenya   CBE-Normal  35-39 y… 2023-12-01 Dece…  2023 Q2      2023/2024  
 8 21763 Kenya   CBE-Normal  25-34 y… 2023-09-01 Sept…  2023 Q1      2023/2024  
 9    56 Kenya   CBE-Abnorm… 35-39 y… 2023-09-01 Sept…  2023 Q1      2023/2024  
10    97 Kenya   CBE-Abnorm… 35-39 y… 2023-03-01 March  2023 Q3      2022/2023  
# ℹ 100 more rows
```
