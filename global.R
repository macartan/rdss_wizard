# -------------------------------------------------------------------
# Startup: ensure packages for the app and all declarations
# Package list mirrors assets/prep.qmd setup, plus Shiny UI deps and
# declaration extras (rdss, grf) used in assets/declarations/.
# -------------------------------------------------------------------

if (!requireNamespace("pacman", quietly = TRUE)) {
  install.packages("pacman")
}

# GitHub-only (install once if missing):
# remotes::install_github("DeclareDesign/rdss")
# remotes::install_github("szonszein/interference")  # not loaded; declaration_18.13 off in shiny

pacman::p_load(
  # Shiny app
  shiny, bslib, markdown, DT, patchwork, tidyverse, htmltools,
  # DeclareDesign stack (fabricatr before DeclareDesign; estimatr/randomizr independent)
  fabricatr, DeclareDesign, estimatr, randomizr, DesignLibrary, rdss,
  # Declarations (same as assets/prep.qmd)
  broom, metafor, spdep, rdrobust, readr, dplyr, purrr, margins, lme4,
  CausalQueries, MatchIt, cjoint, bbmle, rstanarm, DIDmultiplegt, tidyr,
  # Used in declarations but not in prep.qmd
  grf, MASS
)
