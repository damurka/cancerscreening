# Sign in

Sign in to the Kenya Health Information System from R with a file, a token or a password, and keep them out of your code.

The screening data is on the [Kenya Health Information System](https://hiskenya.dha.go.ke), or KHIS. You need an account there. The [targets](https://cancerscreening.damurka.com/articles/start-here/targets.md) work without one.

#### A file (best)

Your password stays out of your code.

### 1. Make a file called secret.json

```json {secret.json}
{
  "credentials": {
    "username": "your-username",
    "password": "your-password"
  }
}
```

### 2. Tell the package where it is

```r
library(cancerscreening)
khis_login(config_path = "path/to/secret.json")
```

#### A token

A token is a password for scripts. You can turn it off without changing your own, so it's best for a report that runs by itself.

Make one in your KHIS account settings, then:

```r
khis_login(token = "d2pat_...")
```

You can also put it in the file, as `"token"`, in place of the name and password.

#### In the code

Fine for a quick try. Take it out before you share the file.

```r
khis_login(username = "your-username", password = "your-password")
```

> **Don't put secret.json on GitHub**
>
> Anyone who finds it can sign in as you. In a project that uses Git, add it to `.gitignore`:
>
> ```r
> usethis::use_git_ignore("secret.json")
> ```

You sign in once each time you start R.

## Check that it worked

[`khis_login()`](../../reference/authorization-credentials/khis-login.md) stops with a message if the details are wrong. To see who you're signed in as:

```r
khis_has_cred()
khis_username()
```

With a token, [`khis_username()`](../../reference/authorization-credentials/reexports.md) gives you nothing. That's normal.

## Sign out

```r
khis_cred_clear()
```

**Stay on one version of KHIS**

KHIS is upgraded now and then. To keep asking the same version:

```r
khis_login(config_path = "path/to/secret.json", api_version = "40")
```

**Use another DHIS2 server**

This package looks for KHIS's own IDs, so another server will give you empty or wrong tables. Use [khisr](https://khisr.damurka.com) for those.

For a copy of KHIS, such as a training server, use [`khis_cred()`](../../reference/authorization-credentials/reexports.md) and give the address:

```r
khis_cred(config_path = "path/to/secret.json", server = "https://training.example.org")
```
