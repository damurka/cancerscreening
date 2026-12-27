#' Create a Theme for Messages with Bullets
#'
#' @noRd

cancerscreening_theme <- function() {
  list(
    span.field = list(transform = single_quote_if_no_color),
    span.fun = list(color = "cyan"),
    # since we're using color so much elsewhere, I think
    # the standard bullet should be "normal" color
    ".bullets .bullet-*" = list(
      "text-exdent" = 2,
      before = function(x) paste0(symbol$bullet, " ")
    )
  )
}

#' Write Messages with Bullets
#'
#' @noRd

cancerscreening_bullets <- function(text, .envir = parent.frame()) {
  quiet <- cancerscreening_quiet() %|% is_testing()
  if (quiet) {
    return(invisible())
  }
  cli_div(theme = cancerscreening_theme())
  cli_bullets(text = text, .envir = .envir)
}

#' Abort/Error Message with Bullets
#'
#' @noRd

cancerscreening_abort <- function(message, ..., .envir = parent.frame(), call = caller_env()) {
  cli_div(theme = cancerscreening_theme())
  cli_abort(message = message, ..., .envir = .envir, call = call)
}

#' Warning Message with Bullets
#'
#' @noRd

cancerscreening_warn <- function(message, ..., .envir = parent.frame(), call = caller_env()) {
  cli_div(theme = cancerscreening_theme())
  cli_warn(message = message, ..., .envir = .envir, call = call)
}

single_quote_if_no_color <- function(x) quote_if_no_color(x, "'")

quote_if_no_color <- function(x, quote = "'") {
  # TODO: if a better way appears in cli, use it
  # @gabor says: "if you want to have before and after for the no-color case
  # only, we can have a selector for that, such as:
  # span.field::no-color
  # (but, at the time I write this, cli does not support this yet)
  # cli:: kept explicit (not reduced) -- testthat's
  # local_mocked_bindings(.package = 'cli') only reliably intercepts an
  # explicit cli::num_ansi_colors() call site, not a bare one resolved
  # through cancerscreening's own import binding
  if (cli::num_ansi_colors() > 1) {
    x
  } else {
    paste0(quote, x, quote)
  }
}

is_testing <- function() {
  identical(Sys.getenv("TESTTHAT"), "true")
}

#' Making cancerscreening quiet vs. loud ----
#'
#' @noRd

cancerscreening_quiet <- function() {
  getOption("cancerscreening_quiet", default = NA)
}

#' @export
#' @rdname cancerscreening-configuration
#' @param code Code to execute quietly
#' @return No return value, called for side effects
#' @examples
#'
#' \dontrun{
#'   # message: "The credentials have been set."
#'   khis_cred(username = 'username', password = 'password')
#'
#'   # suppress messages for a small amount of code
#'   with_cancerscreening_quiet(
#'     khis_cred(username = 'username', password = 'password')
#'   )
#' }

with_cancerscreening_quiet <- function(code) {
  # withr::, not rlang:: -- both packages export with_options() with
  # different semantics, and rlang is fully imported
  withr::with_options(list(cancerscreening_quiet = TRUE), code = code)
}

#' @export
#' @rdname cancerscreening-configuration
#' @param env The environment to use for scoping
#' @return No return value, called for side effects
#' @examples
#'
#' \dontrun{
#'   # message: "The credentials have been set."
#'   khis_cred(username = 'username', password = 'password')
#'
#'   # suppress messages for a in a specific scope
#'   local_cancerscreening_quiet()
#'
#'   # no message
#'   khis_cred(username = 'username', password = 'password')
#'
#'   # clear credentials
#'   khis_cred_clear()
#' }

local_cancerscreening_quiet <- function(env = parent.frame()) {
  # withr::, not rlang:: -- both packages export local_options() with
  # different semantics, and rlang is fully imported
  withr::local_options(list(cancerscreening_quiet = TRUE), .local_envir = env)
}

