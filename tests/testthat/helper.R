# For tests that get data from KHIS. They run only when the environment variable
# KHIS_TOKEN has a personal access token. Each one signs in for itself, because
# other tests sign out.
skip_if_no_cred <- function(env = parent.frame()) {
  token <- Sys.getenv("KHIS_TOKEN")
  testthat::skip_if_not(nzchar(token), "No KHIS credentials")
  khisr::with_khis_quiet(khis_login(token = token))
  withr::defer(khis_cred_clear(), envir = env)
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
