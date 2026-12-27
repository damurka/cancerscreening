# Summarise Cervical Cancer Screening Data Already Fetched


`summarise_cervical_screening()` does the aggregation, joining and coverage calculation for a bundle fetched with [`get_cervical_screening_data()`](./get-cervical-screening-data.md), for the `25-49` target age group: eligible target population, screening volumes and method mix (VIA, HPV, Pap Smear), positivity rates, and precancerous treatment volumes and method mix (Thermoablation, Cryotherapy, LEEP, Other). Fetch once with [`get_cervical_screening_data()`](./get-cervical-screening-data.md), then call this as many times as you like -- e.g. with a different `.by` -- without re-fetching from KHIS.

## Usage

```r
summarise_cervical_screening(data, .by = NULL, .filter = NULL)
```

## Arguments

- `data`: A list as returned by [`get_cervical_screening_data()`](./get-cervical-screening-data.md): a `target`, `screened`, `positive` and `treated` tibble, with the organisation unit level fetched recorded in a `"level"` attribute.
- `.by`: Optional, unquoted column name(s) to additionally group by, e.g. `.by = fiscal_year` or `.by = c(fiscal_year, quarter)`. Defaults to `NULL`, which aggregates across the whole range covered by `data`, at the full organisation unit granularity `data` was fetched at (e.g. one row per facility, if fetched at `level = "facility"`), as a single period.

  `.by` can also name organisation unit columns (`county`, `subcounty`, `ward`, `facility`) to re-aggregate `data` at a coarser level than it was fetched at -- e.g. `data` fetched at `level = "facility"`, then `.by = c(county, subcounty, year, month)` to collapse `ward` and `facility` away, grouping by county and subcounty instead.

  Naming `.by` at all but leaving out every organisation unit column -- e.g. `.by = year` alone -- rolls `data` all the way up to a single national total per period, regardless of the level it was fetched at; this is different from leaving `.by` as `NULL`, which keeps the full fetched granularity.

  If `data` already has a `target` (fetched at `level = "country"` or `"county"`), `.by` can still go coarser than that -- e.g. `.by = year` alone, or `.by = country` explicitly, on `data` fetched at `level = "county"` -- and sums the county-level `target` down to a single national total instead of staying at county granularity. It cannot go finer, since kpp2019 has no population data below county level.

  If `data` has no `target` (fetched at `level = "subcounty"`, `"ward"` or `"facility"`) but `.by` re-aggregates it back up to `country` or `county` level, `target` (and `coverage`) is derived on the fly at that point instead of staying unavailable -- see Details.
- `.filter`: Optional, an unquoted logical expression used to filter `screened`, `positive` and `treated` (not `target`) before aggregating, e.g. `.filter = subcounty == 'Hamisi'` or `.filter = ward %in% c('Ward A', 'Ward B')`. Works like [`dplyr::filter()`](https://cran.r-project.org/web/packages/dplyr/refman/dplyr.html#rdfile+filter)'s condition, evaluated with `data`'s columns in scope (any organisation unit, period, `age_group` or `element` column). `target` is left as-is, matching how the `organisations` argument of [`get_cervical_screening_data()`](./get-cervical-screening-data.md) does not reduce it either -- see its Details.

## Value

A tibble with one row per organisation unit grouping (see `.by`), and the following columns: the organisation unit columns present in `data` (`country`, and `county`, `subcounty`, `ward`, `facility` as applicable), any `.by` period columns, `target`, `months`, `total_screened`, `coverage`, `via_screened`, `via_prop`, `hpv_screened`, `hpv_prop`, `pap_screened`, `pap_prop`, `via_positive`, `via_positivity`, `hpv_positive`, `hpv_positivity`, `pap_positive`, `pap_positivity`, `total_treated`, `treatment_rate`, `thermoablation`, `thermoablation_prop`, `cryotherapy`, `cryotherapy_prop`, `leep`, `leep_prop`, `other_treatment`, `other_treatment_prop`. `target`, `months` and `coverage` are omitted only when `data` has no `target` and `.by` does not narrow the organisation unit grouping down to `country` or `county` either (see `.by` and Details).

## Details

- `coverage` = `total_screened / (target / 12 * months)`, where `target` is the annual target described in [`get_cervical_target_population()`](../target-population/target-population.md) (the female population aged 25-49, divided by 5, using the population projected for 2025 or 2030 depending on the year) and `months` is the number of distinct months of data underlying each row -- so a range shorter than a year is compared against a proportionally smaller target rather than the full annual one.
- `via_positivity`, `hpv_positivity`, `pap_positivity` = positive results divided by the number screened by that method. Expected ranges are roughly 5-10% for VIA, 5-25% for HPV and 1-5% for Pap Smear.
- `treatment_rate` = `total_treated / via_positive`, since VIA is used for triage even for HPV-positive clients, so VIA positives approximate the population requiring treatment.

When `data` has no `target` but `.by` narrows the organisation unit grouping down to `country` or `county` (see `.by`), the target population is fetched lazily via [`get_cervical_target_population()`](../target-population/target-population.md): a single target, anchored to the earliest year present in `data`, unless `year` is itself one of the columns named in `.by` -- in which case a separate target is derived for each year present (since the target [kpp2019](https://cran.r-project.org/web/packages/kpp2019/refman/kpp2019.html#rdfile+pop1) gives differs by year), joined in alongside it.

## Examples

``` r
cervical_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', timeout = 300)
summarise_cervical_screening(cervical_data, .by = fiscal_year)
```

```output
# A tibble: 2 × 28
  country fiscal_year   target months total_screened coverage via_screened
  <chr>   <fct>          <dbl>  <int>          <dbl>    <dbl>        <dbl>
1 Kenya   2025/2026   1783454.      6        344503     0.386       303354
2 Kenya   2024/2025   1783454.      6        328059.    0.368       286835
# ℹ 21 more variables: via_prop <dbl>, hpv_screened <dbl>, hpv_prop <dbl>,
#   pap_screened <dbl>, pap_prop <dbl>, via_positive <dbl>,
#   via_positivity <dbl>, hpv_positive <dbl>, hpv_positivity <dbl>,
#   pap_positive <dbl>, pap_positivity <dbl>, total_treated <dbl>,
#   treatment_rate <dbl>, thermoablation <dbl>, thermoablation_prop <dbl>,
#   cryotherapy <dbl>, cryotherapy_prop <dbl>, leep <dbl>, leep_prop <dbl>,
#   other_treatment <dbl>, other_treatment_prop <dbl>
```

```r title="Not run"
# Fetched at facility level, then re-aggregated up to county/subcounty
facility_data <- get_cervical_screening_data('2025-01-01', '2025-12-31', level = 'facility')
summarise_cervical_screening(facility_data, .by = c(county, subcounty, year, month))

# Re-aggregated up to county instead -- target/coverage are derived on
# the fly, even though facility_data itself has no target
summarise_cervical_screening(facility_data, .by = c(county, year, month))

# Restrict to one subcounty, instead of filtering the result afterwards
summarise_cervical_screening(
  facility_data,
  .by = c(county, subcounty, year, month),
  .filter = subcounty == 'Hamisi'
)
```
