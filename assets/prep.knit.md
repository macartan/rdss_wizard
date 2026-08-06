---
title: "Shiny declarations verification"
format:
  html:
    toc: true
    toc-depth: 2
    toc-location: left
---

Running with `DeclareDesignZero`

## Purpose

This report runs each declaration that has `include_in_shiny = TRUE`, saves a diagnosis object, and reports any failures so the run continues.



## Scripts to run



::: {.cell}

```{.r .cell-code}

designs_meta <- readr::read_csv("designs_metadata.csv", show_col_types = FALSE)

to_run <- designs_meta %>%
  filter(include_in_shiny %in% c(TRUE, "TRUE", "true")) %>%
  mutate(
    decl_path = declaration_file,
    design_name = sub("\\.R$", "", basename(declaration_file))
  )

```
:::


## Run each declaration in turn

Each design has a heading below (in the TOC). On error we report and continue.


```{.r .cell-code}
caseload <- sort(to_run$design_name)

# caseload <- c("declaration_7.1", "declaration_18.2")
sims <- 500

for (i in caseload) {
  cat("\n## ", i, "\n\n", sep = "")
  out <- tryCatch(
    {
      source(paste0("declarations/", i, ".R"))
      design <- get(i)
      diagnosis <- diagnose_design(design, sims = sims)
      readr::write_rds(diagnosis, paste0("diagnoses/diagnosis_", i, ".rds"))
      "OK"
    },
    error = function(e) paste0("**FAILED:** ", conditionMessage(e))
  )
  cat(out, "\n\n")
}
```


## declaration_11.2

OK 


## declaration_11.5

OK 


## declaration_15.1

OK 


## declaration_15.2

OK 


## declaration_15.3

OK 


## declaration_15.4

```
## Warning: package 'rdss' was built under R version 4.3.3
## Loading required namespace: marginaleffects
```

OK 


## declaration_15.6

OK 


## declaration_16.1b

OK 


## declaration_16.2

OK 


## declaration_16.3

OK 


## declaration_16.4

OK 


## declaration_16.6

OK 


## declaration_17.1

OK 


## declaration_17.2

OK 


## declaration_17.3

OK 


## declaration_17.4

OK 


## declaration_17.5

OK 


## declaration_17.6

OK 


## declaration_18.1

OK 


## declaration_18.10

OK 


## declaration_18.12

OK 


## declaration_18.2

OK 


## declaration_18.3

OK 


## declaration_18.4

OK 


## declaration_18.5

OK 


## declaration_18.6

OK 


## declaration_18.7

OK 


## declaration_18.8

OK 


## declaration_19.1

```
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
## Warning in sqrt(diag(vcov_fit$Vcov_hat)): NaNs produced
```

OK 


## declaration_19.2

```
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
## Warning in (function (minuslogl, start, method, optimizer, fixed = NULL, :
## convergence failure: code=52 (ERROR: ABNORMAL_TERMINATION_IN_LNSRCH)
```

OK 


## declaration_19.3

OK 


## declaration_19.4

OK 


## declaration_7.1

OK 


## declaration_9.5

OK 
