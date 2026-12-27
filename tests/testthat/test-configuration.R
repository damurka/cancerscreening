test_that("with_cancerscreening_quiet scopes the quiet option to the call", {
  withr::local_options(list(cancerscreening_quiet = FALSE))

  expect_false(isTRUE(getOption("cancerscreening_quiet")))

  observed <- with_cancerscreening_quiet(getOption("cancerscreening_quiet"))
  expect_true(observed)

  expect_false(isTRUE(getOption("cancerscreening_quiet")))
})

test_that("local_cancerscreening_quiet scopes the quiet option to the environment", {
  withr::local_options(list(cancerscreening_quiet = FALSE))

  observe_in_scope <- function() {
    local_cancerscreening_quiet()
    getOption("cancerscreening_quiet")
  }

  expect_true(observe_in_scope())
  expect_false(isTRUE(getOption("cancerscreening_quiet")))
})

test_that("cancerscreening_bullets emits bullets when not quiet", {
  withr::local_options(list(cancerscreening_quiet = FALSE))

  expect_message(
    cancerscreening:::cancerscreening_bullets(c('i' = 'hello world')),
    'hello world'
  )
})

test_that("quote_if_no_color leaves x unquoted when the terminal supports color", {
  testthat::local_mocked_bindings(num_ansi_colors = function() 8, .package = 'cli')

  expect_identical(cancerscreening:::quote_if_no_color('abc'), 'abc')
})
