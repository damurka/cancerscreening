# Kenya's cancer screening data in R

An R package that gets cervical, breast and colorectal cancer screening data from the Kenya Health Information System, and charts it against the national targets.

## Who has been screened, and **who hasn't yet**

Get Kenya's cervical, breast and colorectal cancer screening data in R, and chart it against the national targets.

- [Get started](https://cancerscreening.damurka.com/articles/cancerscreening.md)
- [See the functions](https://cancerscreening.damurka.com/reference.md)

![People to screen each year from 2021 to 2030, in millions. By 2030: 5.6 for breast, 3.7 for colorectal and 2.0 for cervical cancer](https://cancerscreening.damurka.com/images/targets.svg)

## How many people to screen in 2030

- **2.0 million** women aged 25 to 49, for cervical cancer
- **5.6 million** women aged 25 to 74, for a breast examination
- **3.7 million** people aged 45 to 75, for colorectal cancer

These come from the package's own target functions, which use Kenya's census projections with WHO and national screening goals. [How they're worked out](https://cancerscreening.damurka.com/articles/start-here/targets.md)

## From data to a chart

#### Cervical

```r
data <- get_cervical_screening_data("2020-01-01", "2025-12-31")
by_year <- summarise_cervical_screening(data, .by = year)

plot_cervical_trend(by_year)
```

![Screening coverage by year as a line against the target, with the number of women screened as bars](https://cancerscreening.damurka.com/images/cervical.png)

This is example data, so don't quote it. [See every cervical chart](https://cancerscreening.damurka.com/articles/charts/cervical-charts.md)

#### Breast

```r
data <- get_breast_screening_data("2021-01-01", "2025-12-31")
by_year <- summarise_breast_screening(data, .by = year)

plot_breast_cbe_trend(by_year)
```

![Breast examination coverage by year as a line against the target, with the number of women screened as bars](https://cancerscreening.damurka.com/images/breast.png)

This is example data, so don't quote it. [See every breast chart](https://cancerscreening.damurka.com/articles/charts/breast-charts.md)

#### Colorectal

```r
data <- get_colorectal_screening_data("2021-01-01", "2025-12-31")
by_year <- summarise_colorectal_screening(data, .by = year)

plot_colorectal_fobt_trend(by_year)
```

![Stool test coverage by year as a line against the target, with the number of people screened as bars](https://cancerscreening.damurka.com/images/colorectal.png)

This is example data, so don't quote it. [See every colorectal chart](https://cancerscreening.damurka.com/articles/charts/colorectal-charts.md)

## Start in a minute

### 1. Install it
```r
install.packages("pak")
pak::pak("damurka/cancerscreening")

library(cancerscreening)
```

### 2. See who should be screened
This works without an account.

```r
targets <- get_cervical_target_population(2030, level = "county")

head(targets[order(-targets$target), ], 5)
```

```output
# A tibble: 5 × 3
  country county        target
  <chr>   <fct>          <dbl>
1 Kenya   Nairobi City 197292.
2 Kenya   Kiambu       112146.
3 Kenya   Nakuru        99596.
4 Kenya   Kakamega      75999.
5 Kenya   Bungoma       69804.
```

### 3. Sign in for the screening data
You need an account on the [Kenya Health Information System](https://hiskenya.dha.go.ke).

```r
khis_login(config_path = "path/to/secret.json")
```

[Other ways to sign in](https://cancerscreening.damurka.com/articles/start-here/set-your-credentials.md)

## Read more

- [Choose a function](https://cancerscreening.damurka.com/articles/start-here/choose-a-function.md): Which one gives you what.
- [The targets](https://cancerscreening.damurka.com/articles/start-here/targets.md): Who should be screened, and why it changes.
- [Work out coverage](https://cancerscreening.damurka.com/articles/start-here/screening-coverage.md): By county, year or quarter.
- [Laboratory results](https://cancerscreening.damurka.com/articles/more/laboratory.md): Fluids, tissue, smears and more.
- [Fix a problem](https://cancerscreening.damurka.com/articles/more/problems.md): Coverage over 100%, and other surprises.
- [khisr](https://khisr.damurka.com): The package underneath, for any DHIS2 data.
