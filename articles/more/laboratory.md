# Laboratory results

Get Kenya's pathology laboratory data for fluids, tissue, fine-needle samples, smears and bone marrow, and sum it up.

Screening finds people who may have cancer. The laboratory finds out. These numbers come from the monthly laboratory form, MOH 706.

- **Fluid** [`get_lab_fluid_cytology()`](../../reference/download-laboratory-diagnostic-data/get-lab-fluid-cytology.md): around the lungs, in the belly, round the brain, and urine
- **Tissue** [`get_lab_tissue_histology()`](../../reference/download-laboratory-diagnostic-data/get-lab-tissue-histology.md): breast, bowel, prostate, skin and nine more
- **Needle** [`get_lab_fna()`](../../reference/download-laboratory-diagnostic-data/get-lab-fna.md): breast, liver, lymph node, thyroid
- **Smear** [`get_lab_smears()`](../../reference/download-laboratory-diagnostic-data/get-lab-smears.md): Pap smears, tissue impressions, touch preparations
- **Marrow** [`get_lab_bone_marrow()`](../../reference/download-laboratory-diagnostic-data/get-lab-bone-marrow.md)

## Get it

``` r
tissue <- get_lab_tissue_histology(
  "2024-01-01", "2024-12-31",
  level = "county"
)
```

## See what's in it

`element` says what was tested, and `category` how the number is split. Look at both first, because each kind of sample has its own:

``` r
dplyr::count(tissue, element, category)
```

## Sum it up

For each thing tested:

``` r
tissue |>
  dplyr::summarise(samples = sum(value), .by = c(element, category))
```

For one of them, month by month. Take the name from the list you just made:

``` r
tissue |>
  dplyr::filter(element == "the name you chose") |>
  dplyr::summarise(samples = sum(value), .by = c(period, category))
```

## Put them all together

The columns are the same, so you can join them:

``` r
year <- function(get) get("2024-01-01", "2024-12-31", level = "county")

everything <- dplyr::bind_rows(
  Fluid = year(get_lab_fluid_cytology),
  Tissue = year(get_lab_tissue_histology),
  Needle = year(get_lab_fna),
  Smear = year(get_lab_smears),
  .id = "kind"
)
```

> **Where the laboratory is, not the patient**
>
> A sample is counted where it was tested. Counties with a big hospital have high numbers, because others send their samples there.

> **There's no target**
>
> Nobody sets how many samples there should be, so there's no coverage to work out here.
