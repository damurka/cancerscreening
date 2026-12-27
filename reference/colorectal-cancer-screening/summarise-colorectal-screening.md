# Summarise Colorectal Cancer Screening Data Already Fetched


`summarise_colorectal_screening()` does the aggregation, joining and coverage calculation for a bundle fetched with [`get_colorectal_screening_data()`](./get-colorectal-screening-data.md), from Faecal Occult Blood Test (FOBT) and colonoscopy data. FOBT drives `coverage` against the target population, since it is the primary test for the average-risk target population; `colonoscopy_follow_up_rate` reports colonoscopy as a follow-up rate against FOBT positives (see Details), rather than treating the two as independent, additive screening volumes. Fetch once with [`get_colorectal_screening_data()`](./get-colorectal-screening-data.md), then call this as many times as you like -- e.g. with a different `.by` -- without re-fetching from KHIS.

## Usage

```r
summarise_colorectal_screening(data, .by = NULL, .filter = NULL)
```

## Arguments

- `data`: A list as returned by [`get_colorectal_screening_data()`](./get-colorectal-screening-data.md): a `target`, `fobt` and `colonoscopy` tibble, with the organisation unit level fetched recorded in a `"level"` attribute.
- `.by`: Optional, unquoted column name(s) to additionally group by, e.g. `.by = fiscal_year` or `.by = c(fiscal_year, quarter)`. Defaults to `NULL`, which aggregates across the whole range covered by `data`, at the full organisation unit granularity `data` was fetched at (e.g. one row per facility, if fetched at `level = "facility"`), as a single period.

  `.by` can also name organisation unit columns (`county`, `subcounty`, `ward`, `facility`) to re-aggregate `data` at a coarser level than it was fetched at -- e.g. `data` fetched at `level = "facility"`, then `.by = c(county, subcounty, year, month)` to collapse `ward` and `facility` away, grouping by county and subcounty instead.

  Naming `.by` at all but leaving out every organisation unit column -- e.g. `.by = year` alone -- rolls `data` all the way up to a single national total per period, regardless of the level it was fetched at; this is different from leaving `.by` as `NULL`, which keeps the full fetched granularity.

  If `data` already has a `target` (fetched at `level = "country"` or `"county"`), `.by` can still go coarser than that -- e.g. `.by = year` alone, or `.by = country` explicitly, on `data` fetched at `level = "county"` -- and sums the county-level `target` down to a single national total instead of staying at county granularity. It cannot go finer, since kpp2019 has no population data below county level. If `data` has no `target` (fetched at `level = "subcounty"`, `"ward"` or `"facility"`) but `.by` re-aggregates it back up to `country` or `county` level, it is derived on the fly instead -- see Details.
- `.filter`: Optional, an unquoted logical expression used to filter `fobt` and `colonoscopy` (not `target`) before aggregating, e.g. `.filter = subcounty == 'Hamisi'`. Works like [`dplyr::filter()`](https://cran.r-project.org/web/packages/dplyr/refman/dplyr.html#rdfile+filter)'s condition, evaluated with `data`'s columns in scope (any organisation unit, period, `age_group` or `element` column). `target` is left as-is, matching how the `organisations` argument of [`get_colorectal_screening_data()`](./get-colorectal-screening-data.md) does not reduce it either -- see its Details.

## Value

A tibble with one row per organisation unit grouping (see `.by`), and the following columns: the organisation unit columns present in `data` (`country`, and `county`, `subcounty`, `ward`, `facility` as applicable), any `.by` period columns, `target`, `months`, `fobt_screened`, `coverage`, `fobt_positive`, `fobt_negative`, `fobt_positivity`, `colonoscopy_total`, `colonoscopy_follow_up_rate`, `no_abnormality`, `polyps`, `cancer`, `other_abnormalities`. `target`, `months` and `coverage` are omitted only when `data` has no `target` and `.by` does not narrow the organisation unit grouping down to `country` or `county` either (see `.by` and Details).

## Details

- `coverage` = `fobt_screened / (target / 12 * months)`, where `target` is [`get_colorectal_target_population()`](../target-population/target-population.md)'s ramped annual target and `months` is the number of distinct months of data underlying the row -- so a range shorter than a year is compared against a proportionally smaller target rather than the full annual one.
- `colonoscopy_follow_up_rate` = `colonoscopy_total / fobt_positive`: of those with a positive FOBT, how many received a follow-up colonoscopy. `colonoscopy_total` also includes colonoscopies for increased/high-risk clients screened directly (not preceded by an FOBT), so this rate can exceed 1.

When `data` has no `target` but `.by` narrows the organisation unit grouping down to `country` or `county` (see `.by`), the target population is fetched lazily via [`get_colorectal_target_population()`](../target-population/target-population.md): a single target, anchored to the earliest year present in `data`, unless `year` is itself one of the columns named in `.by` -- in which case a separate target is derived for each year present.

## Examples

``` r
colorectal_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', timeout = 300)
summarise_colorectal_screening(colorectal_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 15
  country fiscal_year   target months fobt_screened coverage fobt_positive
  <chr>   <fct>          <dbl>  <int>         <dbl>    <dbl>         <dbl>
1 Kenya   2025/2026   1484743.      6           739 0.000995           408
2 Kenya   2024/2025   1484743.      6           834 0.00112            533
# ℹ 8 more variables: fobt_negative <dbl>, fobt_positivity <dbl>,
#   colonoscopy_total <dbl>, colonoscopy_follow_up_rate <dbl>,
#   no_abnormality <dbl>, polyps <dbl>, cancer <dbl>, other_abnormalities <dbl>
```

```r title="Not run"
# Fetched at facility level, then re-aggregated up to county/subcounty
facility_data <- get_colorectal_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_colorectal_screening(facility_data, .by = c(county, subcounty, year, month))

# Re-aggregated up to county instead -- target/coverage are derived on
# the fly, even though facility_data itself has no target
summarise_colorectal_screening(facility_data, .by = c(county, year, month))

# Restrict to one subcounty, instead of filtering the result afterwards
summarise_colorectal_screening(
  facility_data,
  .by = c(county, subcounty, year, month),
  .filter = subcounty == 'Hamisi'
)
```
