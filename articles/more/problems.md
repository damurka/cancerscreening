# Fix a problem

Answers for when you can't sign in, coverage is missing or over 100%, a chart stops with an error, or the numbers don't match.

## Signing in

**Missing credentials**

Run [`khis_login()`](../../reference/authorization-credentials/khis-login.md) once each time you start R. [Sign in](https://cancerscreening.damurka.com/articles/start-here/set-your-credentials.md)

**Failed to retrieve user profile**

The name, password or token isn't right, or your account is locked. Try them on [the KHIS website](https://hiskenya.dha.go.ke).

**"Which does not look like the KHIS server"**

You signed in somewhere else. This package only knows Kenya's server. Use [`khis_login()`](../../reference/authorization-credentials/khis-login.md) and leave out `server`.

## Coverage

**There's no coverage column**

You got data for sub-counties, wards or clinics. There's no target below a county. Sum it up to counties:

```r
summarise_cervical_screening(data, .by = c(county, year))
```

**Coverage is over 100%**

It can be right. Common reasons are:

- Women come from other counties
- A woman was tested twice, or came back for a repeat test
- A campaign tested more women than one year's target

**Coverage is very low**

Check that:

- You didn't use `organisations` for a few clinics. The target is still for the whole county
- Every clinic sent its reports: [`get_screening_reporting_analytics()`](../../reference/analytics-table-data/get-screening-reporting-analytics.md)
- The latest months are in. Reports come in late

**The numbers don't match KHIS**

[`summarise_cervical_screening()`](../../reference/cervical-cancer-screening/summarise-cervical-screening.md) counts only women aged 25 to 49, as the target does. KHIS may be showing you every age.

## Charts

**The chart stops with an error about several places**

The charts over time are for one place. Keep one county first:

```r
by_year |>
  dplyr::filter(county == "Nakuru") |>
  plot_cervical_trend()
```

**I want to change the chart**

It's a ggplot, so you can add to it:

```r
plot_cervical_trend(by_year) +
  ggplot2::labs(title = "My county")
```

**I want to save the chart**

```r
ggplot2::ggsave("coverage.png", width = 9, height = 5)
```

## Speed

Clinics for five years is a very big question. Ask for counties, or for one year at a time. Then save it:

``` r
data <- get_cervical_screening_data("2024-01-01", "2024-12-31", level = "county")
saveRDS(data, "cervical-2024.rds")

data <- readRDS("cervical-2024.rds")
```

## Too many messages

``` r
options(cancerscreening_quiet = TRUE)
```

## Still stuck?

[Open an issue](https://github.com/damurka/cancerscreening/issues) with the message and your code. Leave out your password.
