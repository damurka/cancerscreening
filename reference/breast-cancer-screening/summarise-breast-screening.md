# Summarise Breast Cancer Screening Data Already Fetched


`summarise_breast_screening()` does the aggregation, joining and coverage calculation for a bundle fetched with [`get_breast_screening_data()`](./get-breast-screening-data.md), from Clinical Breast Examination (CBE) and mammography data. CBE (target ages 25-74) and mammography (target ages 40-74) cover different eligible populations, so each gets its own `*_target`, `*_months` and `*_coverage`; there is no single combined coverage figure. Fetch once with [`get_breast_screening_data()`](./get-breast-screening-data.md), then call this as many times as you like -- e.g. with a different `.by` -- without re-fetching from KHIS.

## Usage

```r
summarise_breast_screening(data, .by = NULL, .filter = NULL)
```

## Arguments

- `data`: A list as returned by [`get_breast_screening_data()`](./get-breast-screening-data.md): a `cbe_target`, `mammogram_target`, `cbe` and `mammogram` tibble, with the organisation unit level fetched recorded in a `"level"` attribute.
- `.by`: Optional, unquoted column name(s) to additionally group by, e.g. `.by = fiscal_year` or `.by = c(fiscal_year, quarter)`. Defaults to `NULL`, which aggregates across the whole range covered by `data`, at the full organisation unit granularity `data` was fetched at (e.g. one row per facility, if fetched at `level = "facility"`), as a single period.

  `.by` can also name organisation unit columns (`county`, `subcounty`, `ward`, `facility`) to re-aggregate `data` at a coarser level than it was fetched at -- e.g. `data` fetched at `level = "facility"`, then `.by = c(county, subcounty, year, month)` to collapse `ward` and `facility` away, grouping by county and subcounty instead.

  Naming `.by` at all but leaving out every organisation unit column -- e.g. `.by = year` alone -- rolls `data` all the way up to a single national total per period, regardless of the level it was fetched at; this is different from leaving `.by` as `NULL`, which keeps the full fetched granularity.

  If `data` already has `cbe_target`/`mammogram_target` (fetched at `level = "country"` or `"county"`), `.by` can still go coarser than that -- e.g. `.by = year` alone, or `.by = country` explicitly, on data fetched at `level = "county"` -- and the target is summed down to match, rather than staying at county granularity. It cannot go finer, since kpp2019 has no population data below county level. If `data` has no targets (fetched at `level = "subcounty"`, `"ward"` or `.by` re-aggregates it back up to `country` or `county` level, they are derived on the fly instead -- see Details.
- `.filter`: Optional, an unquoted logical expression used to filter `cbe` and `mammogram` (not `cbe_target`/`mammogram_target`) before aggregating, e.g. `.filter = subcounty == 'Hamisi'`. Works like [`dplyr::filter()`](https://cran.r-project.org/web/packages/dplyr/refman/dplyr.html#rdfile+filter)'s condition, evaluated with `data`'s columns in scope (any organisation unit, period, `age_group`, `element` or `category` column). The targets are left as-is, matching how the `organisations` argument of [`get_breast_screening_data()`](./get-breast-screening-data.md) does not reduce them either -- see its Details.

## Value

A tibble with one row per organisation unit grouping (see `.by`), and the following columns: the organisation unit columns present in `data` (`country`, and `county`, `subcounty`, `ward`, `facility` as applicable), any `.by` period columns, `cbe_target`, `cbe_months`, `cbe_screened`, `cbe_coverage`, `cbe_normal`, `cbe_abnormal`, `cbe_abnormal_rate`, `mammogram_target`, `mammogram_months`, `mammogram_screened`, `mammogram_coverage`, `mammogram_birads_0_3`, `mammogram_birads_4`, `mammogram_birads_5`, `mammogram_birads_6`, `mammogram_normal`, `mammogram_abnormal`, `mammogram_abnormal_rate`. `*_target`, `*_months` and `*_coverage` are omitted only when `data` has no `cbe_target`/`mammogram_target` and `.by` does not narrow the organisation unit grouping down to `country` or `county` either (see `.by` and Details).

## Details

`*_coverage` = `*_screened / (*_target / 12 * *_months)`, where `*_months` is the number of distinct months of data underlying that test's row -- so a range shorter than a year is compared against a proportionally smaller target rather than the full annual one. The CBE and mammography targets ramp up over 2021-2030 (see [`get_breast_cbe_target_population()`](../target-population/target-population.md)).

When `data` has no `cbe_target`/`mammogram_target` but `.by` narrows the organisation unit grouping down to `country` or `county` (see `.by`), they are fetched lazily via [`get_breast_cbe_target_population()`](../target-population/target-population.md) and [`get_breast_mammogram_target_population()`](../target-population/target-population.md): a single target each, anchored to the earliest year present in `data`, unless `year` is itself one of the columns named in `.by` -- in which case a separate target is derived for each year present.

## Examples

``` r
breast_data <- get_breast_screening_data('2025-01-01', '2025-12-31', timeout = 300)
summarise_breast_screening(breast_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 20
  country fiscal_year cbe_target cbe_months cbe_screened cbe_coverage cbe_normal
  <chr>   <fct>            <dbl>      <int>        <dbl>        <dbl>      <dbl>
1 Kenya   2025/2026     2305627.          6      323591         0.281    318533 
2 Kenya   2024/2025     2305627.          6      293799.        0.255    289375.
# ℹ 13 more variables: cbe_abnormal <dbl>, cbe_abnormal_rate <dbl>,
#   mammogram_target <dbl>, mammogram_months <int>, mammogram_screened <dbl>,
#   mammogram_coverage <dbl>, mammogram_birads_0_3 <dbl>,
#   mammogram_birads_4 <dbl>, mammogram_birads_5 <dbl>,
#   mammogram_birads_6 <dbl>, mammogram_normal <dbl>, mammogram_abnormal <dbl>,
#   mammogram_abnormal_rate <dbl>
```

```r title="Not run"
# Fetched at facility level, then re-aggregated up to county/subcounty
facility_data <- get_breast_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_breast_screening(facility_data, .by = c(county, subcounty, year, month))

# Re-aggregated up to county instead -- targets/coverage are derived on
# the fly, even though facility_data itself has no targets
summarise_breast_screening(facility_data, .by = c(county, year, month))

# Restrict to one subcounty, instead of filtering the result afterwards
summarise_breast_screening(
  facility_data,
  .by = c(county, subcounty, year, month),
  .filter = subcounty == 'Hamisi'
)
```
