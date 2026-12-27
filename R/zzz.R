.onLoad <- function(libname, pkgname) {

  # The documentation site is built with these two set, so that the examples
  # show results. Nobody else is signed in just by loading the package.
  token <- Sys.getenv('KHIS_TOKEN')
  if (identical(Sys.getenv('CANCERSCREENING_DOCS'), 'true') && nzchar(token)) {
    khisr::with_khis_quiet(khis_login(token = token))
  }

  invisible()
}
