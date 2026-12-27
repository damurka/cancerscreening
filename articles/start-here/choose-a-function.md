# Choose a function

Which cancerscreening function gives you what, for each kind of cancer, with the columns you get back.

Most work goes through three steps:

```mermaid
flowchart LR
  A[Get<br>get_…_screening_data] --> B[Sum up<br>summarise_…_screening]
  B --> C[Draw<br>plot_…]
```

You get the data once. Then you can sum it up and draw it in as many ways as you like, without asking the server again.

#### Cervical

| You want | Use |
|---|---|
| Everything, ready to sum up | [`get_cervical_screening_data()`](../../reference/cervical-cancer-screening/get-cervical-screening-data.md) |
| Women screened | [`get_cervical_screened()`](../../reference/cervical-cancer-screening/get-cervical-screened.md) |
| Women with a positive result | [`get_cervical_positive()`](../../reference/cervical-cancer-screening/get-cervical-positive.md) |
| Women treated | [`get_cervical_treated()`](../../reference/cervical-cancer-screening/get-cervical-treated.md) |
| Women living with HIV | [`get_cervical_hiv_screened()`](../../reference/cervical-cancer-screening/get-cervical-hiv-screened.md) |
| The target | [`get_cervical_target_population()`](../../reference/target-population/target-population.md) |

#### Breast

| You want | Use |
|---|---|
| Everything, ready to sum up | [`get_breast_screening_data()`](../../reference/breast-cancer-screening/get-breast-screening-data.md) |
| Breast examinations | [`get_breast_cbe()`](../../reference/breast-cancer-screening/get-breast-cbe.md) |
| Mammograms | [`get_breast_mammogram()`](../../reference/breast-cancer-screening/get-breast-mammogram.md) |
| Ultrasounds | [`get_breast_ultrasound()`](../../reference/breast-cancer-screening/get-breast-ultrasound.md) |
| The targets | [`get_breast_cbe_target_population()`](../../reference/target-population/target-population.md), [`get_breast_mammogram_target_population()`](../../reference/target-population/target-population.md) |

Ultrasound has no target, because the national guidelines don't use it to screen everybody.

#### Colorectal

| You want | Use |
|---|---|
| Everything, ready to sum up | [`get_colorectal_screening_data()`](../../reference/colorectal-cancer-screening/get-colorectal-screening-data.md) |
| Stool tests | [`get_colorectal_fobt()`](../../reference/colorectal-cancer-screening/get-colorectal-fobt.md) |
| Colonoscopies | [`get_colorectal_colonoscopy()`](../../reference/colorectal-cancer-screening/get-colorectal-colonoscopy.md) |
| The target | [`get_colorectal_target_population()`](../../reference/target-population/target-population.md) |

#### Laboratory

| You want | Use |
|---|---|
| Fluids, such as urine | [`get_lab_fluid_cytology()`](../../reference/download-laboratory-diagnostic-data/get-lab-fluid-cytology.md) |
| Tissue | [`get_lab_tissue_histology()`](../../reference/download-laboratory-diagnostic-data/get-lab-tissue-histology.md) |
| Fine-needle samples | [`get_lab_fna()`](../../reference/download-laboratory-diagnostic-data/get-lab-fna.md) |
| Smears | [`get_lab_smears()`](../../reference/download-laboratory-diagnostic-data/get-lab-smears.md) |
| Bone marrow | [`get_lab_bone_marrow()`](../../reference/download-laboratory-diagnostic-data/get-lab-bone-marrow.md) |

[More on laboratory data](https://cancerscreening.damurka.com/articles/more/laboratory.md)

## They all ask the same things

``` r
get_cervical_screened(
  start_date = "2024-01-01",
  end_date = "2024-12-31",
  level = "county"
)
```

Here is what each part means:

| You give | What it means | If you leave it out |
|---|---|---|
| `start_date` | The first day | You have to give it |
| `end_date` | The last day | Today |
| `level` | `"country"`, `"county"`, `"subcounty"`, `"ward"` or `"facility"` | The whole country |
| `organisations` | The IDs of the places you want | Everywhere |

## They give the same columns

| Column | What's in it |
|---|---|
| `country`, `county`, `subcounty`, … | The place, down to your level |
| `period`, `month`, `quarter`, `year` | When |
| `fiscal_year` | Kenya's financial year, July to June |
| `age_group` | Such as `25-49` |
| `element` | The test, the result or the treatment |
| `category` | Why, such as a first test or a repeat |
| `value` | How many |

A function leaves out the columns it doesn't need.

> **quarter follows the financial year**
>
> `Q1` is July to September, not January to March.

## Only some places

First, find the ID:

``` r
get_organisation_units(metadata_filter("name", "ilike", "nakuru"))
```

Then give it in `organisations`:

``` r
get_cervical_screened(
  "2024-01-01", "2024-12-31",
  level = "facility",
  organisations = "the-id-you-found"
)
```

## Who sent in their reports?

Screening is reported on a form called MOH 745. To see how many clinics sent it:

``` r
get_screening_reporting_analytics("2024-01-01", "2024-12-31", level = "county")
```

Look at this before you compare counties. A county with few reports looks as if it screened few people.
