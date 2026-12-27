#' Log in to the Kenya Health Information System
#'
#' `khis_login()` sets the credentials for accessing the Kenya Health
#' Information System (KHIS), the only DHIS2 instance cancerscreening works
#' with. It wraps [khisr::khis_cred()], which does all of the actual
#' credential handling and storage, and is the recommended way to
#' authenticate with cancerscreening.
#'
#' Unlike [khisr::khis_cred()], `server` defaults to the current KHIS server,
#' `"https://hiskenya.dha.go.ke"`, so you do not need to pass it yourself.
#' This also future-proofs your code: khisr currently falls back to a
#' deprecated default server if `server` is omitted, but that fallback (and
#' the older `base_url` argument it replaced) will eventually be removed, at
#' which point `server` becomes mandatory for [khisr::khis_cred()]. Code
#' using `khis_login()` is unaffected either way.
#'
#' [khisr::khis_cred()] is still re-exported and works exactly as documented
#' there; use it directly only if you have a specific reason to point
#' cancerscreening at a different DHIS2 instance. The data-retrieval
#' functions in this package rely on data element and dataset ids specific
#' to KHIS, so results retrieved from another instance may come back empty
#' or incorrect; they will warn you if the configured server does not look
#' like KHIS, regardless of which of the two functions set the credentials.
#'
#' @param username The DHIS2 username. Only required if neither `config_path`
#'   nor `token` is provided.
#' @param password The DHIS2 password. Only required if neither `config_path`
#'   nor `token` is provided.
#' @param token A DHIS2 Personal Access Token, as an alternative to
#'   `username`/`password`.
#' @param server The server URL of the DHIS2 instance. Defaults to the
#'   current KHIS server, `"https://hiskenya.dha.go.ke"`.
#' @param api_version Optional. Pins requests to a specific DHIS2 API
#'   version, e.g. `"40"`.
#' @param config_path An optional path to a configuration file containing
#'   either `username`/`password` or a `token`, and optionally `server`. If
#'   the file specifies its own `server`, that takes precedence over the
#'   `server` argument.
#'
#' @return Auth object, invisibly. Called for side effects.
#'
#' @seealso [khisr::khis_cred()], which this wraps.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Uses https://hiskenya.dha.go.ke by default
#' khis_login(username = 'KHIS username', password = 'KHIS password')
#'
#' # Personal access token, as an alternative to username/password
#' khis_login(token = 'd2pat_...')
#'
#' # Set credentials using a configuration path
#' khis_login(config_path = 'path/to/secret.json')
#' }

khis_login <- function(username = NULL,
                       password = NULL,
                       token = NULL,
                       server = .khis_server,
                       api_version = NULL,
                       config_path = NULL) {

  # khisr:: kept explicit (not reduced) -- testthat's
  # local_mocked_bindings(.package = 'khisr') in test-khis_login.R only
  # reliably intercepts an explicit khisr::khis_cred() call site, not a
  # bare one resolved through cancerscreening's own import binding
  khisr::khis_cred(
    username = username,
    password = password,
    token = token,
    server = server,
    api_version = api_version,
    config_path = config_path
  )
}
