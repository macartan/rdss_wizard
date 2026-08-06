# Server requirements

For the app to run on a deployment server, install these R packages with at least the versions below.

| Package    | Minimum version | Notes |
|-----------|-----------------|--------|
| **shiny** | (current CRAN)  | Core app framework |
| **bslib** | **0.9.0**      | Needed for `navbar_options()` (non-collapsible navbar on mobile). Older bslib will error on startup. |
| **markdown** | (current CRAN) | Renders About content from `www/about.md` |

## One-time setup on the server

In R on the server (or in your deployment config):

```r
install.packages(c("shiny", "bslib", "markdown"))
# Or to ensure a recent bslib:
install.packages("bslib", repos = "https://cloud.r-project.org")
```

If you use **renv** or a **DESCRIPTION** for the project, pin `bslib` to `>= 0.9.0`.

## Check from R

```r
packageVersion("bslib")   # should be >= 0.9.0
packageVersion("markdown")
```
