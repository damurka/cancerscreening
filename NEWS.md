# cancerscreening (development version)

## Breaking changes

* Population projections for `get_cervical_target_population()`,
  `get_breast_cbe_target_population()`,
  `get_breast_mammogram_target_population()`,
  `get_colorectal_target_population()` and `get_filtered_population()` now
  come from the [kpp2019](https://cran.r-project.org/package=kpp2019)
  package's county-level KNBS projections, replacing the previous bundled
  2019 census data grown with a fixed annual growth formula. Projections
  are only available for 2020-2035; years outside that range are clamped
  to the nearest bound. One consequence: `get_cervical_target_population()`'s
  `year` argument no longer changes the result -- it always targets the
  female population aged 25-49 projected for 2030, per the WHO Cervical
  Cancer Elimination Strategy 2030 goal.

* `level = 'subcounty'` is no longer supported by the target population
  functions or `get_filtered_population()`, since kpp2019 has no
  subcounty-level projections; only `'country'` and `'county'` remain.
  Data-retrieval functions such as `get_cervical_screened()` are
  unaffected and still support `subcounty`, `ward` and `facility` via the
  live KHIS API.

* `get_filtered_population()` no longer accepts a `rate` argument, since
  projections now come directly from kpp2019 instead of being computed
  from a growth formula.

* KHIS moved to a new server, <https://hiskenya.dha.go.ke>. `khis_login()`
  (see below) already defaults to it.

## New features

* New plotting functions covering all three cancer types, all built on
  `summarise_*_screening()`'s output:
  - Cervical: `plot_cervical_trend()`, `plot_cervical_county_coverage()`,
    `plot_cervical_method_mix()`, `plot_cervical_positivity()`,
    `plot_cervical_treatment_rate()` and
    `plot_cervical_treatment_rate_by_county()` -- teal, the international
    cervical cancer awareness colour, with VIA/HPV/Pap Smear in three
    clearly distinct hues. `plot_cervical_trend()` puts coverage on the
    primary axis against a dashed WHO-target reference line (`0.70` by
    default), with screening volume as bars deliberately compressed into
    a band along the bottom so a bar's height is never mistaken for
    meaning something about that period's coverage.
  - Breast: `plot_breast_cbe_trend()`, `plot_breast_cbe_county_coverage()`,
    `plot_breast_mammogram_trend()`, `plot_breast_mammogram_county_coverage()`
    and `plot_breast_abnormal_rate()` -- pink, the international breast
    cancer awareness colour. There is no `plot_breast_ultrasound_*()`: per
    the national screening guidelines, ultrasound has no population-level
    target and is not recommended for routine screening, so it isn't
    fetched or aggregated at all.
  - Colorectal: `plot_colorectal_fobt_trend()`,
    `plot_colorectal_fobt_county_coverage()`,
    `plot_colorectal_colonoscopy_rate()` and
    `plot_colorectal_colonoscopy_rate_by_county()` -- blue, the
    international colorectal cancer awareness colour.

  CBE/mammogram/FOBT coverage is already a ratio against that year's
  *phased* target population (5% of the eligible population targeted in
  2021, ramping to 42% by 2030), so their reference line/tier cut-off
  defaults to `1` (100% of that year's phased target) rather than a fixed
  percentage the way cervical's charts default to the WHO 70%/90%
  targets.

  All of these give an actionable error rather than a cryptic one if
  `data` covers more than one place, or is missing a `coverage` column
  (e.g. it was fetched below county level, where there's no population to
  compute coverage against), and name the place and year in the title
  when it's unambiguous -- e.g. "Positivity rate by screening method --
  Hamisi (2025)".

* Three new pkgdown articles -- "Cervical Cancer Screening Charts",
  "Breast Cancer Screening Charts" and "Colorectal Cancer Screening
  Charts" -- each walking through that cancer type's `plot_*()` functions
  with example output and the code to produce it.

* New `get_cervical_screening_data()`, `get_breast_screening_data()` and
  `get_colorectal_screening_data()`, which fetch once from KHIS and pair
  with `summarise_cervical_screening()`/`summarise_breast_screening()`/
  `summarise_colorectal_screening()` to reshape the same fetch as many
  ways as you like (a different `.by`, say) without re-fetching. They
  work at `level = "subcounty"` and `"ward"`/`"facility"` too, not just
  `"country"`/`"county"`; target population and coverage are only
  available at `"country"` or `"county"` (kpp2019 has no population below
  county level), so at finer levels the summary is screening
  volumes/rates only -- unless `.by` re-aggregates the data back up to
  `country` or `county` (e.g. `.by = c(county, year, month)`), in which
  case target/coverage are derived on the fly for the counties present.
  `.by` doesn't have to name an organisation unit column at all: leaving
  it out entirely (`.by = NULL`, the default) keeps the full granularity
  the data was fetched at, but naming period columns only -- e.g. `.by =
  year` on data fetched at `level = "county"` -- rolls it all the way up
  to a single national total per period instead, summing a pre-fetched
  county-level target down to match. Whenever `.by` includes `year`, the
  target is also re-derived separately for each year present rather than
  reusing a single pre-fetched snapshot for every year -- a pre-fetched
  target is always anchored to just the calendar year of the `start_date`
  it was fetched with, so without this it would otherwise silently
  understate or overstate coverage for every year but that one. A new
  `.filter` argument on each `summarise_*_screening()` -- an unquoted
  logical expression, like `dplyr::filter()`'s condition -- restricts the
  raw data before aggregating rather than the aggregated result
  afterwards, e.g. `.filter = subcounty == 'Hamisi'`.

* New `khis_login()`, now the recommended way to authenticate. It wraps
  `khisr::khis_cred()` and defaults `server` to the current KHIS server,
  so you no longer need to pass it yourself. `khis_cred()` is still
  re-exported, unmodified, for pointing cancerscreening at a different
  DHIS2 instance.

* cancerscreening now re-exports several general-purpose metadata lookup
  functions from khisr: `get_metadata()`, `get_organisation_units()`,
  `get_data_elements()`, `get_data_sets()`, `get_category_option_combos()`
  and `metadata_filter()` -- use these to look up ids to pass to arguments
  like `organisations`, without separately loading khisr.

* The pkgdown site now has a light/dark mode switch, and uses Inter
  (headings/body) and JetBrains Mono (code) from Google Fonts.

## Improvements

* The data-retrieval functions now warn (without blocking the call) if
  the credentials in use were set for a server other than KHIS, since the
  data element and dataset ids they use are specific to KHIS.

## Bug fixes

* Fixed a bug where five counties' target population went silently
  missing (`NA` target, `NA` coverage) at `level = 'county'`, because
  kpp2019 and KHIS spell some county names differently (hyphens vs
  spaces, and "Nairobi" vs "Nairobi City"). County names are now aligned
  before joining, matched on letters only so punctuation/spacing
  differences don't matter.

* `get_colorectal_target_population()` now includes people aged 75, as the
  guidelines and the KHIS age groups do. It stopped at 74, so targets are
  about 1% higher. The projections group ages in fives, so a fifth of the
  people aged 75-79 are counted.

# cancerscreening 1.1.1

* This release streamlines the `khisr` package by focusing on its core functionality: 
  retrieving screening data for the MOH 745 screening tool.

* **Refactored Functionality:** Previously available functions for retrieving data 
  element metadata, organization unit metadata, and formatted datasets have been 
  migrated to the dedicated `khisr` package. This enhances code organization and 
  avoids redundancy.
  
* **New Function:** We've introduced the `get_screening_reporting_analytics()`
  function to retrieve reporting metrics associated with the MOH 745 screening 
  tool.

# cancerscreening 1.1.0

### Improved data retrieval efficiency

* Updated `get_data_elements_metadata()` and `get_organisation_units_metadata()` to retrieve only necessary data, enhancing performance.
 
* Introduced levels (`country`, `county`, `subcounty`, `ward`, `facility`) to functions, allowing users to specify the scope of data retrieval.

### Enhanced functionality:

* Upgraded the package to utilize the `khisr` package for data retrieval.

* Renamed `get_analytics()` to `get_analytics_formatted()` to avoid conflicts with `khisr`.

* Added `get_data_sets_formatted()` for data set reporting metrics retrieval.

* Consolidated functionalities in `get_data_elements_metadata()`: retrieves data elements, categories, and removes the need for `get_category_options_metadata()`.

* Implemented functions to retrieve laboratory diagnostics data:
  - `get_lab_fluid_cytology()`
  - `get_lab_tissue_histology()`
  - `get_lab_bone_marrow()`
  - `get_lab_fna()`
  - `get_lab_smears()`
  
### Streamlined API:

* Removed unnecessary `elements` and `categories` parameters from functions due to optimized data retrieval.

* Repurposed `organizations` parameter to control the retrieved organizations using organization IDs.

# cancerscreening 1.0.2

* Initial CRAN submission.
