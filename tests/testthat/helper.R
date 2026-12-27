auth_sucess <- tryCatch(
  khisr:::khis_cred_testing(),
  khis_cred_internal_error = function(e) NULL
)
if(!isTRUE(auth_sucess)) {
  cancerscreening:::cancerscreening_bullets(c(
    "!" = "Internal auth failed; calling {.fun khis_cred_clear}."
  ))
  khis_cred_clear()
}

skip_if_no_cred <- function() {
  testthat::skip_if_not(khisr::khis_has_cred(), "No KHIS credentials")
}

# A stand-in for what get_analytics_formatted() returns, used to unit test
# the raw get_*() functions' element/category recoding without a live KHIS
# connection: one row per `elements` value, all otherwise identical.
fake_analytics_rows <- function(elements, category = 'Initial Screening', value = seq_along(elements)) {
  tibble::tibble(
    country = 'Kenya',
    period = as.Date('2023-08-15'),
    year = 2023,
    month = 'August',
    fiscal_year = factor('2023/2024'),
    category = category,
    element = elements,
    value = value
  )
}
