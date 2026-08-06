# -------------------------------------------------------------------
# Utilities and metadata for RDSS Live Designs Shiny app
# All paths are relative to the app directory (shiny folder).
# -------------------------------------------------------------------

`%||%` <- function(x, y) if (is.null(x)) y else x

# Find app directory (folder containing server.R). When the app is run by a web
# server (Shiny Server, Connect), getwd() may not be the app dir; this tries
# several ways so diagnoses and assets are found.
get_app_dir <- function() {
  wd <- getwd()
  if (is.null(wd) || is.na(wd)) wd <- "."
  # 1. Explicit env var (set in server config if needed)
  for (env in c("SHINY_APP_DIR", "R_APP_DIR", "DECLAREDESIGN_APP_DIR")) {
    env_path <- Sys.getenv(env, NA_character_)
    if (!is.na(env_path) && nzchar(env_path)) {
      path <- normalizePath(env_path, mustWork = FALSE, winslash = "/")
      if (file.exists(file.path(path, "server.R"))) return(path)
    }
  }
  # 2. getwd() if it contains server.R
  path <- normalizePath(wd, mustWork = FALSE, winslash = "/")
  if (file.exists(file.path(path, "server.R"))) return(path)
  # 3. Walk up from getwd() looking for server.R
  current <- path
  for (i in 1:15) {
    if (file.exists(file.path(current, "server.R"))) return(current)
    parent <- dirname(current)
    if (parent == current) break
    current <- parent
  }
  # 4. Fallback: getwd()
  normalizePath(wd, mustWork = FALSE, winslash = "/")
}

APP_DIR <- get_app_dir()

# Packages used by designs / app. Kept in sync with global.R and assets/prep.qmd.
APP_PACKAGES <- c(
  # Shiny app
  "shiny", "bslib", "markdown", "DT", "patchwork", "tidyverse", "htmltools",
  # DeclareDesign stack (fabricatr before DeclareDesign; estimatr/randomizr independent)
  "fabricatr", "DeclareDesign", "estimatr", "randomizr", "DesignLibrary", "rdss",
  "ggplot2", "dplyr", "tidyr", "readr", "purrr", "tibble", "stringr",
  # Declarations (same as assets/prep.qmd)
  "broom", "metafor", "spdep", "rdrobust", "margins", "lme4",
  "CausalQueries", "MatchIt", "cjoint", "bbmle", "rstanarm", 
  "DIDmultiplegt",
  # "interference",
  # Used in declarations but not in prep.qmd
  "grf", "MASS"
)

# If dddag is not installed, install from GitHub (DeclareDesign/dddag)
install_dddag_if_needed <- function() {
  if (suppressPackageStartupMessages(requireNamespace("dddag", quietly = TRUE))) return(invisible(TRUE))
  if (!suppressPackageStartupMessages(requireNamespace("remotes", quietly = TRUE))) {
    warning("Package 'remotes' not available; cannot install dddag. Install with install.packages(\"remotes\").")
    return(invisible(FALSE))
  }
  tryCatch({
    remotes::install_github("DeclareDesign/dddag")
    invisible(requireNamespace("dddag", quietly = TRUE))
  }, error = function(e) {
    warning("Installing dddag failed: ", conditionMessage(e))
    invisible(FALSE)
  })
}

# Ensure packages are installed and attached; return character vector of missing packages
# If dddag is requested but not available, attempts install via remotes::install_github("DeclareDesign/dddag")
ensure_packages_attached <- function(pkgs) {
  missing <- character(0)
  for (p in unique(pkgs)) {
    if (!nzchar(p) || is.na(p)) next
    has <- suppressPackageStartupMessages(requireNamespace(p, quietly = TRUE))
    if (!has && p == "dddag") {
      install_dddag_if_needed()
      has <- suppressPackageStartupMessages(requireNamespace("dddag", quietly = TRUE))
    }
    if (!has) {
      missing <- c(missing, p)
    } else {
      suppressPackageStartupMessages(suppressWarnings(
        library(p, character.only = TRUE, quietly = TRUE)
      ))
    }
  }
  missing
}

# Group order for sidebar (used in server)
GROUP_ORDER <- c(
  "Experimental causal",
  "Observational causal",
  "Experimental descriptive",
  "Observational descriptive",
  "Complex designs",
  "Other"
)

# Load designs metadata from assets/ (paths relative to APP_DIR = shiny folder)
meta_path <- file.path(APP_DIR, "assets", "designs_metadata.csv")
if (file.exists(meta_path)) {
  designs_meta <- readr::read_csv(meta_path, show_col_types = FALSE)
  if ("display_label" %in% names(designs_meta) && !("label" %in% names(designs_meta))) {
    designs_meta <- dplyr::rename(designs_meta, label = display_label)
  }
  if (!"include_in_shiny" %in% names(designs_meta)) {
    designs_meta$include_in_shiny <- TRUE
  }
  if (!"description" %in% names(designs_meta)) {
    designs_meta$description <- NA_character_
  }
  if (!"packages" %in% names(designs_meta)) {
    designs_meta$packages <- NA_character_
  }
  # design_name = declaration filename without .R (used for assets/declarations/ and assets/diagnoses/)
  designs_meta$design_name <- sub("\\.R$", "", basename(designs_meta$declaration_file))
} else {
  stop(
    "assets/designs_metadata.csv not found under app directory (", APP_DIR, "). ",
    "If running under a web server, set env var DECLAREDESIGN_APP_DIR to the folder containing server.R."
  )
}

# Packages required for a design: APP_PACKAGES plus any design-specific (comma-separated in metadata)
# design_name: e.g. "declaration_18.10"
get_packages_for_design <- function(design_name) {
  pkgs <- APP_PACKAGES
  row <- designs_meta |> dplyr::filter(design_name == !!design_name) |> dplyr::slice(1)
  if (nrow(row) && "packages" %in% names(row)) {
    extra <- row$packages[[1]]
    if (!is.na(extra) && nzchar(trimws(extra))) {
      extra <- strsplit(extra, "\\s*,\\s*")[[1]]
      pkgs <- c(pkgs, extra)
    }
  }
  unique(pkgs)
}

# Read a file as a single character string
read_file_text <- function(path) {
  if (!file.exists(path)) return(NULL)
  paste(readLines(path, warn = FALSE), collapse = "\n")
}

# Declaration code from assets/declarations/<design_name>.R
get_declaration_code <- function(design_name) {
  if (is.null(design_name) || !nzchar(design_name)) return(NULL)
  path <- file.path(APP_DIR, "assets", "declarations", paste0(design_name, ".R"))
  read_file_text(path)
}

# Load design from assets/declarations/<design_name>.R; returns the design object
load_design <- function(design_name) {
  if (is.null(design_name) || !nzchar(design_name)) return(NULL)
  path <- file.path(APP_DIR, "assets", "declarations", paste0(design_name, ".R"))
  if (!file.exists(path)) return(NULL)
  pkgs <- get_packages_for_design(design_name)
  missing <- ensure_packages_attached(pkgs)
  if (length(missing) > 0) {
    warning("Design ", design_name, " may need packages not installed: ", paste(missing, collapse = ", "))
  }
  env <- new.env(parent = globalenv())
  source(path, local = env)
  if (!exists(design_name, envir = env, inherits = FALSE)) return(NULL)
  get(design_name, envir = env, inherits = FALSE)
}

# Drop parameters that are functions, lists, or data frames (too hard to modify via text).
# Returns the same structure as objs but with those rows removed.
filter_modifiable_params <- function(objs) {
  if (is.null(objs) || nrow(objs) == 0) return(objs)
  keep <- logical(nrow(objs))
  for (i in seq_len(nrow(objs))) {
    name <- objs$name[i]
    env <- objs$env[[i]]
    val <- tryCatch(
      if (!is.null(env)) get(name, envir = env) else NULL,
      error = function(e) NULL
    )
    if (!is.null(val) && (is.symbol(val) || is.name(val))) {
      val <- tryCatch(eval(val, envir = env), error = function(e) NULL)
    }
    if (is.null(val)) {
      keep[i] <- TRUE
      next
    }
    keep[i] <- !is.function(val) && !is.list(val)
  }
  objs <- objs[keep, , drop = FALSE]
  # find_all_objects can return the same parameter from multiple steps; keep one per name
  if (nrow(objs) > 0L && "name" %in% names(objs)) {
    objs <- objs[!duplicated(objs$name), , drop = FALSE]
  }
  objs
}

# Suggest placeholder and default value for Modify-design "Values" input by argument class.
# objs: data frame from DeclareDesignZero:::find_all_objects(design) (has name, value_str, env).
# Returns list(placeholder = string, value = string).
# Default suggestion for an integer: scalar (current value), not a range
integer_suggestion <- function(v) {
  v <- as.integer(round(v))
  if (v < 1L) return(NULL)
  list(placeholder = sprintf("e.g. %d (or c(...) for range)", v), value = as.character(v))
}

get_mod_suggestion <- function(objs, param) {
  default_placeholder <- "e.g. 1"
  out <- list(placeholder = default_placeholder, value = "")
  if (is.null(objs) || nrow(objs) == 0 || is.null(param)) return(out)
  # Match param case-insensitively (e.g. n_subjects vs N_subjects)
  row <- which(tolower(objs$name) == tolower(param))[1]
  if (length(row) == 0) return(out)
  actual_name <- objs$name[row]
  env <- objs$env[[row]]
  if (is.null(env)) return(out)
  val <- tryCatch(get(actual_name, envir = env), error = function(e) NULL)
  # If value is a symbol/name (unresolved), evaluate in env
  if (!is.null(val) && (is.symbol(val) || is.name(val))) {
    val <- tryCatch(eval(val, envir = env), error = function(e) NULL)
  }
  if (is.null(val)) {
    # Fallback: parse value_str from find_all_objects (e.g. "500", "500L")
    value_str <- if ("value_str" %in% names(objs)) objs$value_str[row] else ""
    if (nzchar(value_str)) {
      parsed <- tryCatch(
        eval(parse(text = value_str), envir = baseenv()),
        error = function(e) NULL
      )
      if (is.numeric(parsed) && length(parsed) >= 1L) {
        v <- parsed[1L]
        if (length(parsed) == 1L && v > 1 && abs(v - round(v)) < 1e-6) {
          sug <- integer_suggestion(v)
          if (!is.null(sug)) return(sug)
        }
        # Use first element as default (scalar), even when value_str is seq(...)
        return(list(
          placeholder = sprintf("e.g. %s", if (abs(v - round(v)) < 1e-6) as.character(round(v)) else as.character(round(v, 2))),
          value = as.character(if (abs(v - round(v)) < 1e-6) round(v) else round(v, 2))
        ))
      }
    }
    return(out)
  }
  if (is.function(val)) {
    return(list(placeholder = "current function (leave or use param name)", value = param))
  }
  # Single number: treat as integer if it rounds to itself and is >= 1
  if (is.numeric(val) && length(val) == 1L) {
    v <- val[1]
    is_effective_int <- (v >= 1 && abs(v - round(v)) < 1e-6)
    if (is_effective_int) {
      sug <- integer_suggestion(v)
      if (!is.null(sug)) return(sug)
    }
    return(list(
      placeholder = sprintf("e.g. %s", round(v, 2)),
      value = as.character(round(v, 2))
    ))
  }
  if (is.integer(val) && length(val) == 1L) {
    sug <- integer_suggestion(val[1L])
    if (!is.null(sug)) return(sug)
  }
  # Numeric or atomic vector (any length): default to first element as scalar
  if (is.numeric(val) && length(val) >= 1L) {
    v <- val[1L]
    return(list(
      placeholder = sprintf("e.g. %s", if (abs(v - round(v)) < 1e-6) as.character(round(v)) else as.character(round(v, 2))),
      value = as.character(if (abs(v - round(v)) < 1e-6) round(v) else round(v, 2))
    ))
  }
  if (is.atomic(val) && length(val) >= 1L) {
    scalar_val <- as.character(val[1L])
    return(list(placeholder = paste("e.g.", scalar_val), value = scalar_val))
  }
  # Last resort: use value_str from find_all_objects
  if ("value_str" %in% names(objs)) {
    value_str <- trimws(objs$value_str[row])
    if (nzchar(value_str)) {
      parsed <- tryCatch(
        eval(parse(text = value_str), envir = baseenv()),
        error = function(e) NULL
      )
      if (is.numeric(parsed) && length(parsed) >= 1L) {
        v <- parsed[1L]
        return(list(
          placeholder = sprintf("e.g. %s", if (abs(v - round(v)) < 1e-6) as.character(round(v)) else as.character(round(v, 2))),
          value = as.character(if (abs(v - round(v)) < 1e-6) round(v) else round(v, 2))
        ))
      }
    }
  }
  out
}

# Interpret "100 200 400" or "100, 200; 400" etc. as c(100, 200, 400) for parameter values
normalize_value_expression <- function(str) {
  str <- trimws(str %||% "")
  if (!nzchar(str)) return(str)
  # Split by commas, semicolons, or whitespace
  parts <- strsplit(str, "[,;\\s]+")[[1]]
  parts <- trimws(parts)
  parts <- parts[nzchar(parts)]
  if (length(parts) < 2L) return(str)
  # If every part parses as valid R, wrap in c(...)
  parses_ok <- vapply(parts, function(p) {
    tryCatch({
      eval(parse(text = p), envir = baseenv())
      TRUE
    }, error = function(e) FALSE)
  }, logical(1L))
  if (all(parses_ok)) return(paste0("c(", paste(parts, collapse = ", "), ")"))
  str
}

# Figure/diagnosis scripts no longer used; diagnosis comes from assets/diagnoses/*.rds only
