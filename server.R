# -------------------------------------------------------------------
# Server for RDSS Live Designs Shiny app
# -------------------------------------------------------------------

library(shiny)
library(DeclareDesignZero)
library(tidyverse)
library(stringr)
library(readr)
library(DT)
library(patchwork)

# Load metadata and helper functions (designs_meta, load_design, etc.)
source("utils.R", local = FALSE)

# -------------------------------------------------------------------
# Server
# -------------------------------------------------------------------

server <- function(input, output, session) {

  # App directory (folder containing server.R); use get_app_dir() so it works when
  # the web server runs with a different getwd() (e.g. set DECLAREDESIGN_APP_DIR in server config)
  app_dir <- get_app_dir()

  # Store last error so it can be shown in UI when accessing from web (instead of generic message)
  last_app_error <- reactiveVal(NULL)
  # Capture any uncaught error so it appears in the banner instead of only in logs
  old_shiny_error <- getOption("shiny.error")
  options(shiny.error = function() {
    last_app_error(geterrmessage())
    if (is.function(old_shiny_error)) old_shiny_error()
  })

  # Start with no design selected so the right panel is blank
  selected_design <- reactiveVal(NA_character_)

  output$app_error_banner <- renderUI({
    err <- last_app_error()
    if (is.null(err) || !nzchar(err)) return(NULL)
    div(
      style = "margin: 0.5rem 1rem; padding: 0.5rem 1rem; background: #f8d7da; color: #721c24; border-radius: 4px;",
      tags$strong("Error: "),
      err
    )
  })

  observeEvent(input$selected_design, {
    if (!is.null(input$selected_design)) {
      last_app_error(NULL)
      selected_design(input$selected_design)
      updateNavbarPage(session, "main_nav", selected = "Design declaration")
    }
  }, ignoreNULL = TRUE)

  # About: single HTML string to avoid writeImpl "length-one character vector" error (includeMarkdown/tags can trigger it)
  about_modal <- function() {
    about_path <- file.path(app_dir, "www", "about.md")
    about_part <- if (file.exists(about_path)) {
      raw <- markdown::markdownToHTML(about_path, output = NULL, fragment.only = TRUE, encoding = "UTF-8")
      paste(as.character(raw), collapse = "\n")
    } else {
      "<p>About content not found.</p>"
    }
    env_part <- paste0(
      "<p style=\"font-size: 0.9em; color: #6c757d;\">",
      "<strong>App environment (this process):</strong><br/>",
      "R ", getRversion(),
      " | DeclareDesign ", as.character(utils::packageVersion("DeclareDesign")),
      " | App dir: <code>", htmltools::htmlEscape(app_dir), "</code>",
      "<br/><span style=\"font-size: 0.85em;\">",
      "If diagnoses or assets are missing when using the app via the web, set ",
      "<code>DECLAREDESIGN_APP_DIR</code> to the app directory in your server config.",
      "</span></p>"
    )
    body <- paste0("<div style=\"max-width: 100%;\">", about_part, "<hr/>", env_part, "</div>")
    modalDialog(
      title = "About",
      HTML(body),
      size = "l",
      easyClose = TRUE,
      footer = modalButton("Close")
    )
  }

  observeEvent(input$show_about, {
    showModal(about_modal())
  }, ignoreNULL = TRUE)

  # -----------------------------------------------------------------
  # Current design
  # -----------------------------------------------------------------

  current_design <- reactive({
    design_name <- selected_design()
    req(!is.na(design_name))
    load_design(design_name)
  })

  # -----------------------------------------------------------------
  # Choose design tab (all bubbles, unfurled)
  # -----------------------------------------------------------------

  # Single Sandstone-friendly color for all design family boxes
  family_bg <- "#f4f0e8"
  family_label_color <- "#6b5b4f"

  output$design_chooser <- renderUI({
    req(nrow(designs_meta) > 0)
    current <- selected_design()
    filtered <- designs_meta %>%
      dplyr::filter(include_in_shiny %in% c(TRUE, "TRUE", "true")) %>%
      mutate(
        group_order = match(group, GROUP_ORDER),
        group_order = ifelse(is.na(group_order), 99L, group_order)
      ) %>%
      arrange(group_order, chapter, design_name)
    filtered$group <- factor(filtered$group, levels = GROUP_ORDER)

    groups <- split(filtered, filtered$group)
    sections <- lapply(names(groups), function(grp) {
      df <- groups[[grp]]
      tags$div(
        class = "family-box",
        style = sprintf("background: %s;", family_bg),
        tags$div(class = "family-label", style = sprintf("color: %s;", family_label_color), grp),
        tags$div(
          class = "design-bubbles",
          lapply(seq_len(nrow(df)), function(i) {
            dname <- df$design_name[[i]]
            label <- df$label[[i]] %||% dname
            is_active <- identical(dname, current)
            classes <- paste(
              "design-bubble",
              if (is_active) "active-bubble" else ""
            )
            tags$button(
              type = "button",
              class = classes,
              onclick = sprintf(
                "Shiny.setInputValue('selected_design', '%s', {priority: 'event'})",
                dname
              ),
              HTML(label)
            )
          })
        )
      )
    })

    tags$div(class = "design-chooser-grid", do.call(tagList, sections))
  })

  # Help / tour content (shown on app load and when user clicks Help)
  help_tour_modal <- function() {
    modalDialog(
      title = "How to use this app",
      tags$p("Follow these steps to explore research designs:", style = "margin-bottom: 0.75rem;"),
      tags$ol(
        style = "padding-left: 1.25rem; margin-bottom: 0; line-height: 1.7;",
        tags$li("Choose a design from the grid on the ", tags$strong("Choose design"), " tab."),
        tags$li("View its code in the ", tags$strong("Design declaration"), " tab."),
        tags$li("View saved diagnosis in the ", tags$strong("Design diagnosis"), " tab."),
        tags$li("Modify parameters and re-run diagnosis in the ", tags$strong("Modify design"), " tab.")
      ),
      size = "m",
      easyClose = TRUE,
      footer = modalButton("Got it")
    )
  }

  help_tour_shown <- reactiveVal(FALSE)

  observeEvent(input$app_loaded, {
    if (!help_tour_shown()) {
      showModal(help_tour_modal())
      help_tour_shown(TRUE)
    }
  }, ignoreNULL = TRUE)

  observeEvent(input$show_help, {
    showModal(help_tour_modal())
  }, ignoreNULL = TRUE)

  output$choose_design_panel <- renderUI({
    tags$div(
      style = "max-width: 1100px; margin: 0 auto; padding: 1.5rem 1rem;",
      p("Pick a design from the grid below, then explore its code, diagnosis, and modifications.", style = "color: #64748b; margin-bottom: 0;"),
      uiOutput("design_chooser")
    )
  })

  # -----------------------------------------------------------------
  # Run this design
  # -----------------------------------------------------------------

  run_output <- reactiveVal(NULL)

  observeEvent(input$run_design_now, {
    design_name <- selected_design()
    design <- current_design()
    req(!is.na(design_name), !is.null(design))
    txt <- character()
    txt <- c(txt, paste0(design_name, " "), "")
    # print(design) already includes a summary with one run and "Parameters in design:"; no need to add it again
    txt <- c(txt, capture.output(print(design)), "")
    run_output(paste(txt, collapse = "\n"))
  })

  output$run_output <- renderText({
    run_output() %||% "Click 'Run this design once' to generate output."
  })

  # -----------------------------------------------------------------
  # Modify (redesign + diagnosis)
  # -----------------------------------------------------------------

  modifiable_params <- reactive({
    design <- current_design()
    req(!is.null(design))
    objs <- tryCatch(
      DeclareDesignZero:::find_all_objects(design),
      error = function(e) NULL
    )
    if (is.null(objs)) return(NULL)
    filter_modifiable_params(objs)
  })

  output$mod_controls <- renderUI({
    objs <- modifiable_params()
    if (is.null(objs) || nrow(objs) == 0) {
      return(helpText("No modifiable parameters in this design (or only lists/functions/data frames)."))
    }
    current_param <- selected_mod_param()
    if (is.null(current_param) || !current_param %in% objs$name) current_param <- objs$name[1]
    sug <- get_mod_suggestion(objs, current_param)
    entries <- mod_entries$entries
    # Current modifications as chips (param = value) with remove
    chips <- if (length(entries) > 0) {
      lapply(seq_along(entries), function(i) {
        e <- entries[[i]]
        tags$span(
          class = "badge bg-secondary mod-chip",
          style = "margin-right: 0.5rem; margin-bottom: 0.35rem; padding: 0.35rem 0.5rem; font-weight: 500;",
          paste0(e$param, " = ", e$value),
          tags$button(
            type = "button",
            class = "btn btn-sm",
            style = "margin-left: 0.35rem; padding: 0 0.25rem; font-size: 0.85rem; line-height: 1; vertical-align: middle;",
            onclick = sprintf("Shiny.setInputValue('mod_remove_index', %d, {priority: 'event'})", i),
            "×"
          )
        )
      })
    } else {
      NULL
    }
    param_bubbles <- lapply(objs$name, function(pname) {
      is_active <- identical(pname, current_param)
      tags$button(
        type = "button",
        class = paste("design-bubble param-bubble", if (is_active) "active-bubble" else ""),
        style = "margin-right: 0.35rem; margin-bottom: 0.35rem;",
        onclick = sprintf("Shiny.setInputValue('mod_param_click', '%s', {priority: 'event'})", gsub("'", "\\\\'", pname, fixed = TRUE)),
        pname
      )
    })
    tagList(
      if (length(entries) > 0) {
        tagList(
          tags$div(style = "margin-bottom: 0.5rem; font-size: 0.9rem; color: #555;", "Current modifications:"),
          tags$div(class = "mod-chips-wrap", style = "margin-bottom: 1rem; min-height: 2rem;", chips)
        )
      },
      tags$div(style = "margin-bottom: 0.5rem; font-size: 0.9rem; color: #555;", "Parameter (click to select):"),
      tags$div(class = "mod-param-bubbles", style = "margin-bottom: 0.75rem; display: flex; flex-wrap: wrap; gap: 0.35rem;", param_bubbles),
      tags$div(
        style = "display: flex; flex-wrap: wrap; align-items: flex-start; gap: 0.5rem; margin-bottom: 0.75rem;",
        div(style = "min-width: 200px; flex: 1;", textInput("mod_values", "Value (R expression)", placeholder = sug$placeholder, value = sug$value, width = "100%")),
        div(
          style = "font-size: 0.85rem; color: #6c757d; align-self: center; max-width: 320px;",
          "e.g. 100 or 100, 200, 400 or c(10, 100, 1000)"
        ),
        div(style = "align-self: flex-end;", actionButton("add_mod", "Add", class = "btn-sm"))
      ),
      tags$div(
        style = "display: flex; align-items: center; gap: 0.5rem; margin-bottom: 1rem;",
        tags$span(style = "font-weight: 500;", "Simulations:"),
        numericInput("mod_sims", NULL, value = 50, min = 1, step = 1, width = "100px")
      ),
      actionButton("run_redesign_diag", "Run redesign and diagnosis")
    )
  })

  observeEvent(input$add_mod, {
    param <- selected_mod_param()
    val <- trimws(input$mod_values %||% "")
    if (is.null(param) || !nzchar(val)) return()
    mod_entries$entries <- c(mod_entries$entries, list(list(param = param, value = val)))
    # Clear value for next entry
    objs <- modifiable_params()
    if (!is.null(objs) && nrow(objs) > 0 && !is.null(param)) {
      sug <- get_mod_suggestion(objs, param)
      updateTextInput(session, "mod_values", value = "", placeholder = sug$placeholder)
    }
  }, ignoreNULL = TRUE)

  observeEvent(input$mod_remove_index, {
    i <- as.integer(input$mod_remove_index)
    if (is.na(i) || i < 1L) return()
    entries <- mod_entries$entries
    if (i > length(entries)) return()
    mod_entries$entries <- entries[-i]
  }, ignoreNULL = TRUE)

  # Keep selected_mod_param in sync with available params (e.g. when design changes)
  observe({
    objs <- modifiable_params()
    if (is.null(objs) || nrow(objs) == 0) return()
    current <- selected_mod_param()
    if (is.null(current) || !current %in% objs$name) selected_mod_param(objs$name[1])
  })

  observeEvent(input$mod_param_click, {
    param <- input$mod_param_click
    objs <- modifiable_params()
    if (!is.null(objs) && nrow(objs) > 0 && param %in% objs$name) {
      selected_mod_param(param)
      sug <- get_mod_suggestion(objs, param)
      updateTextInput(session, "mod_values", placeholder = sug$placeholder, value = sug$value)
    }
  }, ignoreNULL = TRUE)

  mod_diag <- reactiveVal(NULL)
  mod_diag_status <- reactiveVal("Set parameter values above (optional), then click 'Run redesign and diagnosis' to run.")
  last_mod_param_names <- reactiveVal(character(0))
  last_range_param <- reactiveVal(NULL)
  # Selected parameter for modification (set by clicking a parameter bubble)
  selected_mod_param <- reactiveVal(NULL)
  # Selected diagnosands for plot (all by default; unclick to filter out)
  selected_diagnosands <- reactiveVal(character(0))

  # -----------------------------------------------------------------
  # Diagnosis: from assets (read-only) or from session run
  # -----------------------------------------------------------------

  # Shared: reshape diagnosis for table display (used by both Design diagnosis and Modify design tabs)
  diagnosis_table_from_diag <- function(diag) {
    if (is.null(diag)) return(NULL)
    out <- tryCatch(DeclareDesignZero:::reshape_diagnosis(diag), error = function(e) NULL)
    if (is.null(out) || nrow(out) == 0) return(out)
    keep <- vapply(seq_len(ncol(out)), function(j) {
      col <- out[[j]]
      if (is.character(col)) return(any(!is.na(col) & nzchar(trimws(col))))
      if (is.list(col) && !inherits(col, "data.frame")) return(TRUE)
      any(!is.na(col))
    }, logical(1))
    out[, keep, drop = FALSE]
  }

  # Session-only diagnosis results (app does not write to assets)
  session_diagnosis_results <- reactiveValues()

  # Invalidate when we want to re-read from assets (e.g. after external update)
  diag_revalidated <- reactiveVal(0L)

  # Candidate paths for this design (so we can show them when not found)
  diagnosis_candidate_paths <- reactive({
    design_name <- selected_design()
    diag_revalidated()
    if (is.na(design_name)) return(character(0))
    base <- paste0("diagnosis_", design_name, ".rds")
    candidates <- file.path(app_dir, "assets", "diagnoses", base)
    if (grepl("^declaration_", design_name)) {
      id_part <- sub("^declaration_", "", design_name)
      candidates <- c(candidates, file.path(app_dir, "assets", "diagnoses", paste0("diagnosis_", id_part, ".rds")))
    }
    candidates
  })

  saved_diagnosis_path <- reactive({
    for (path in diagnosis_candidate_paths()) {
      if (file.exists(path)) return(path)
    }
    character(0)
  })

  # List of { param, value } modifications for the Modify tab (user adds via "Add")
  mod_entries <- reactiveValues(entries = list())

  observeEvent(selected_design(), {
    run_output(NULL)
    mod_diag(NULL)
    mod_diag_status("Set parameter values above (optional), then click 'Run redesign and diagnosis' to run.")
    last_mod_param_names(character(0))
    last_range_param(NULL)
    selected_diagnosands(character(0))
    mod_entries$entries <- list()
  })

  # Current diagnosis object: session run for this design if present, else from assets (read-only)
  current_diagnosis_obj <- reactive({
    design_name <- selected_design()
    diag_revalidated()
    req(!is.na(design_name))
    if (!is.null(session_diagnosis_results[[design_name]])) {
      return(session_diagnosis_results[[design_name]])
    }
    path <- saved_diagnosis_path()
    if (length(path) == 0L) return(NULL)
    tryCatch(readr::read_rds(path), error = function(e) NULL)
  })

  observeEvent(input$run_redesign_diag, {
    design <- current_design()
    design_name <- selected_design()
    req(!is.null(design), !is.na(design_name))
    # Immediate feedback that run has started
    mod_diag_status("Running redesign and diagnosis... (this may take a while)")
    showNotification("Running redesign and diagnosis...", duration = NULL, id = "redesign_running", type = "message")
    on.exit({
      removeNotification(id = "redesign_running")
    }, add = TRUE)
    entries <- mod_entries$entries
    if (length(entries) == 0) {
      param <- selected_mod_param()
      vals_expr <- trimws(input$mod_values %||% "")
      if (is.null(param) || !nzchar(vals_expr)) {
        # No modifications: run diagnosis on base design only, store in session for Design diagnosis tab
        sims <- as.integer(input$mod_sims %||% 50L)
        if (is.na(sims) || sims < 1L) sims <- 50L
        res <- tryCatch(
          {
            withProgress(message = "Diagnosing design...", value = 0, {
              setProgress(0.3, detail = "Running simulations...")
              diag <- DeclareDesignZero:::diagnose_design(design, sims = sims)
              setProgress(1)
            })
            session_diagnosis_results[[design_name]] <- diag
            mod_diag(NULL)
            last_mod_param_names(character(0))
            last_range_param(NULL)
            paste0("Diagnosis run for base design (", sims, " sims). View on the Design diagnosis tab.")
          },
          error = function(e) paste0("Diagnosis failed: ", conditionMessage(e))
        )
        mod_diag_status(res)
        return()
      }
      entries <- list(list(param = param, value = vals_expr))
    }
    sims <- input$mod_sims
    if (is.null(sims) || is.na(sims) || sims < 1L) sims <- 50L
    sims <- as.integer(sims)

    objs <- modifiable_params()
    args <- list(design)
    param_lengths <- integer(0)  # length of values per param for range check
    for (e in entries) {
      param <- e$param
      vals_expr <- trimws(e$value %||% "")
      if (!nzchar(vals_expr)) next
      row <- if (!is.null(objs) && nrow(objs) > 0 && param %in% objs$name) which(objs$name == param)[1] else integer(0)
      current_val <- NULL
      if (length(row) > 0) {
        env <- objs$env[[row]]
        if (!is.null(env)) current_val <- tryCatch(get(param, envir = env), error = function(e) NULL)
      }
      is_function_param <- is.function(current_val)
      if (is_function_param && (!nzchar(vals_expr) || vals_expr == param)) {
        vals <- current_val
      } else {
        vals_expr <- normalize_value_expression(vals_expr)
        vals <- tryCatch(
          eval(parse(text = vals_expr), envir = new.env(parent = globalenv())),
          error = function(e) e
        )
        if (inherits(vals, "error")) {
          mod_diag(NULL)
          mod_diag_status(paste("Could not parse values for ", param, ": ", vals$message, sep = ""))
          return()
        }
      }
      args[[param]] <- vals
      param_lengths[param] <- length(vals)
    }
    # At most one parameter may have a range (length > 1)
    range_params <- names(param_lengths)[param_lengths > 1]
    if (length(range_params) > 1) {
      mod_diag(NULL)
      last_range_param(NULL)
      mod_diag_status(paste("Only one parameter may be given a range of values. You have ranges for:", paste(range_params, collapse = ", ")))
      return()
    }
    withProgress(message = "Redesigning...", value = 0, {
      setProgress(0.2, detail = "Building designs...")
      designs <- tryCatch(do.call(DeclareDesignZero:::redesign, args), error = function(e) e)
    })
    if (inherits(designs, "error")) {
      mod_diag(NULL)
      mod_diag_status(paste("Redesign failed:", designs$message))
      return()
    }
    diagnosis <- tryCatch(
      withProgress(message = "Diagnosing...", value = 0, {
        setProgress(0.2, detail = "Running simulations...")
        DeclareDesignZero:::diagnose_design(designs, sims = sims)
      }),
      error = function(e) e
    )
    if (inherits(diagnosis, "error")) {
      mod_diag(NULL)
      mod_diag_status(paste("Diagnosis failed:", diagnosis$message))
      return()
    }
    mod_diag(diagnosis)
    last_mod_param_names(vapply(entries, function(e) e$param, character(1)))
    last_range_param(if (length(range_params) == 1) range_params[1] else NULL)
    mod_diag_status(sprintf("Redesign and diagnosis completed (%s simulations).", sims))
  })

  output$mod_diag_status <- renderText(mod_diag_status())

  output$mod_diagnosand_filter_ui <- renderUI({
    all_d <- mod_diagnosands_list()
    if (length(all_d) == 0) return(NULL)
    sel <- selected_diagnosands()
    bubbles <- lapply(all_d, function(d) {
      is_shown <- d %in% sel
      tags$button(
        type = "button",
        class = paste("design-bubble diagnosand-bubble", if (is_shown) "active-bubble" else "diagnosand-bubble-off"),
        style = "margin-right: 0.35rem; margin-bottom: 0.35rem;",
        onclick = sprintf("Shiny.setInputValue('mod_diagnosand_toggle', \"%s\", {priority: 'event'})", gsub("\\\\", "\\\\\\\\", gsub("\"", "\\\\\"", d))),
        d
      )
    })
    tagList(
      tags$div(style = "margin-bottom: 0.5rem; font-size: 0.9rem; color: #555;", "Show diagnosands (click to hide from plot):"),
      tags$div(class = "mod-diagnosand-bubbles", style = "margin-bottom: 1rem; display: flex; flex-wrap: wrap; gap: 0.35rem;", bubbles)
    )
  })

  output$mod_diag_table <- renderDataTable({
    diag <- mod_diag()
    if (is.null(diag)) return(NULL)
    df <- diagnosis_table_from_diag(diag)
    if (is.null(df) || nrow(df) == 0) return(NULL)
    df
  }, options = list(pageLength = 10, scrollX = TRUE))

  # Cached tidy(mod_diag()) so plot and facet count don't each call tidy() separately
  mod_diag_tidy <- reactive({
    diag <- mod_diag()
    if (is.null(diag)) return(NULL)
    # Use S3 tidy (generics/broom), not DeclareDesignZero:::tidy — ::: does not resolve the reexport
    tryCatch(generics::tidy(diag), error = function(e) NULL)
  })

  # List of diagnosand names (with pretty labels) for the current diagnosis; used for filter bubbles
  mod_diagnosands_list <- reactive({
    df <- mod_diag_tidy()
    if (is.null(df) || nrow(df) == 0 || !"diagnosand" %in% names(df)) return(character(0))
    df <- df %>% mutate(diagnosand = diagnosand_label(diagnosand))
    df %>%
      dplyr::group_by(diagnosand) %>%
      dplyr::summarise(has_est = any(!is.na(estimate) & is.finite(estimate)), .groups = "drop") %>%
      dplyr::filter(has_est) %>%
      dplyr::pull(diagnosand)
  })

  # When diagnosis data changes, default to bias and power when present; otherwise all
  observe({
    all_d <- mod_diagnosands_list()
    if (length(all_d) == 0) return()
    preferred <- c("bias", "power")
    default_sel <- intersect(preferred, all_d)
    if (length(default_sel) == 0) default_sel <- all_d
    selected_diagnosands(default_sel)
  })

  observeEvent(input$mod_diagnosand_toggle, {
    d <- input$mod_diagnosand_toggle
    current <- selected_diagnosands()
    if (d %in% current) {
      selected_diagnosands(setdiff(current, d))
    } else {
      selected_diagnosands(c(current, d))
    }
  }, ignoreNULL = TRUE)

  # Debounce selected diagnosands for plot so rapid clicks don't trigger many redraws
  selected_diagnosands_for_plot <- debounce(reactive(selected_diagnosands()), 200)

  # Number of facets (diagnosand panels) for redesign plot height; respects diagnosand filter
  mod_diag_plot_n_facets <- reactive({
    all_d <- mod_diagnosands_list()
    if (length(all_d) == 0) return(1L)
    sel <- selected_diagnosands_for_plot()
    n <- if (length(sel) > 0) length(intersect(all_d, sel)) else length(all_d)
    if (n == 0L) 1L else n
  })

  # Number of discrete Y-axis levels (estimators/terms) for row height; more levels need more space
  mod_diag_plot_n_y <- reactive({
    df <- mod_diag_tidy()
    if (is.null(df) || nrow(df) == 0) return(1L)
    if (!is.null(last_range_param()) && last_range_param() %in% names(df)) return(1L)
    est_col <- if ("estimator" %in% names(df)) "estimator" else if ("estimator_label" %in% names(df)) "estimator_label" else NULL
    term_col <- if ("term" %in% names(df)) "term" else if ("Term" %in% names(df)) "Term" else NULL
    n_est <- if (!is.null(est_col)) length(unique(df[[est_col]])) else 0L
    n_term <- if (!is.null(term_col)) length(unique(df[[term_col]])) else 0L
    if (n_est > 1L && n_term > 1L && !is.null(term_col)) return(max(1L, n_est * n_term))
    if (n_term > 1L && !is.null(term_col)) return(max(1L, n_term))
    if (n_est > 1L) return(max(1L, n_est))
    1L
  })

  mod_diag_plot_height <- reactive({
    n <- mod_diag_plot_n_facets()
    ncol <- 2L
    nrows <- max(1L, ceiling(n / ncol))
    n_y <- mod_diag_plot_n_y()
    # Base height per row; add extra when many Y-axis levels (estimators/terms)
    px_per_row <- 280L + max(0L, (n_y - 1L)) * 70L
    px_per_row <- min(600L, px_per_row)
    height_px <- nrows * px_per_row
    min(1200L, max(300L, height_px))
  })

  output$mod_diag_plot_ui <- renderUI({
    plotOutput("mod_diag_plot", height = paste0(mod_diag_plot_height(), "px"))
  })

  output$mod_diag_plot <- renderPlot({
    last_app_error(NULL)
    df <- mod_diag_tidy()
    if (is.null(df) || nrow(df) == 0) {
      par(mar = c(2, 2, 2, 2))
      plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "", xlim = c(0, 1), ylim = c(0, 1))
      text(0.5, 0.55, "Run redesign and diagnosis to see the plot here.", cex = 1.1, col = "#495057")
      text(0.5, 0.45, "Use the button above to run.", cex = 1, col = "#6c757d")
      return(invisible(NULL))
    }
    tryCatch({
    validate(need("diagnosand" %in% names(df), "Diagnosis data missing diagnosand column."))
    inquiry_col <- if ("inquiry" %in% names(df)) "inquiry" else if ("estimand" %in% names(df)) "estimand" else NULL
    est_col <- if ("estimator" %in% names(df)) "estimator" else if ("estimator_label" %in% names(df)) "estimator_label" else NULL
    term_col <- if ("term" %in% names(df)) "term" else if ("Term" %in% names(df)) "Term" else NULL
    n_est <- if (!is.null(est_col)) length(unique(df[[est_col]])) else 0L
    n_term <- if (!is.null(term_col)) length(unique(df[[term_col]])) else 0L
    df <- df %>% mutate(diagnosand = diagnosand_label(diagnosand))
    diagnosands_present <- df %>%
      dplyr::group_by(diagnosand) %>%
      dplyr::summarise(has_est = any(!is.na(estimate) & is.finite(estimate)), .groups = "drop") %>%
      dplyr::filter(has_est) %>%
      dplyr::pull(diagnosand)
    if (length(diagnosands_present) == 0L) return(NULL)
    sel <- selected_diagnosands_for_plot()
    if (length(sel) > 0) diagnosands_present <- intersect(diagnosands_present, sel)
    if (length(diagnosands_present) == 0L) return(NULL)
    scale_0_1 <- c("power", "coverage")
    scale_mean_bias <- c("mean(estimate)", "mean(estimand)", "bias")
    scale_rmse_sd <- c("rmse", "sd(estimate)")
    range_mean_bias <- range(df$estimate[df$diagnosand %in% scale_mean_bias], na.rm = TRUE, finite = TRUE)
    if (length(range_mean_bias) < 2L || !all(is.finite(range_mean_bias))) range_mean_bias <- c(0, 1)
    else { pad <- max(diff(range_mean_bias) * 0.05, 0.1); range_mean_bias <- range_mean_bias + c(-pad, pad) }
    range_rmse_sd <- range(df$estimate[df$diagnosand %in% scale_rmse_sd], na.rm = TRUE, finite = TRUE)
    if (length(range_rmse_sd) < 2L || !all(is.finite(range_rmse_sd))) range_rmse_sd <- c(0, 1)
    else { pad <- max(diff(range_rmse_sd) * 0.05, 0.1); range_rmse_sd <- range_rmse_sd + c(-pad, pad) }
    has_ci <- all(c("conf.low", "conf.high") %in% names(df))

    has_range <- !is.null(last_range_param()) && last_range_param() %in% names(df)

    if (!has_range) {
      # No range: same graph as Design diagnosis tab (estimate on x, estimator/term on y, horizontal error bars)
      if (is.null(est_col)) {
        df <- df %>% mutate(y_label = "estimate")
        y_col <- "y_label"
      } else if (n_est > 1L && n_term > 1L && !is.null(term_col)) {
        df <- df %>% mutate(y_label = paste(.data[[est_col]], "-", .data[[term_col]]))
        y_col <- "y_label"
      } else if (n_term > 1L && !is.null(term_col)) {
        y_col <- term_col
      } else {
        y_col <- est_col
      }
      get_xlim <- function(d) {
        if (d %in% scale_0_1) return(c(0, 1))
        if (d %in% scale_mean_bias) return(range_mean_bias)
        if (d %in% scale_rmse_sd) return(range_rmse_sd)
        r <- range(df$estimate[df$diagnosand == d], na.rm = TRUE, finite = TRUE)
        if (length(r) < 2L || !all(is.finite(r))) return(c(0, 1))
        pad <- max(diff(r) * 0.05, 0.1)
        r + c(-pad, pad)
      }
      plot_list <- lapply(diagnosands_present, function(d) {
        dd <- df %>% dplyr::filter(diagnosand == d)
        xlim <- get_xlim(d)
        if (!is.null(inquiry_col)) {
          p <- ggplot(dd, aes(estimate, .data[[y_col]], color = .data[[inquiry_col]]))
        } else {
          p <- ggplot(dd, aes(estimate, .data[[y_col]]))
        }
        p <- p + geom_point() + theme_bw() + coord_cartesian(xlim = xlim) + ggtitle(d) + xlab("")
        n_y <- length(unique(dd[[y_col]]))
        if (n_y <= 1L) {
          p <- p + ylab("") + ggplot2::theme(axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank())
        } else {
          p <- p + ylab("")
        }
        if (has_ci) p <- p + geom_errorbar(aes(xmin = conf.low, xmax = conf.high), orientation = "y", width = 0.4)
        p
      })
    } else {
      # Range: x = varying param on bottom, y = estimate, vertical error bars, lines
      x_param <- last_range_param()
      req(x_param %in% names(df))
      shape_col <- NULL
      if (n_est > 1L && !is.null(est_col)) shape_col <- est_col
      else if (n_term > 1L && !is.null(term_col)) shape_col <- term_col
      if (n_est > 1L && n_term > 1L && !is.null(est_col) && !is.null(term_col)) {
        df <- df %>% mutate(shape_label = paste(.data[[est_col]], .data[[term_col]], sep = " - "))
        shape_col <- "shape_label"
      }
      if (!is.null(shape_col) && !shape_col %in% names(df)) shape_col <- NULL
      if (!is.null(inquiry_col)) {
        df <- df %>% mutate(plot_group = interaction(.data[["diagnosand"]], if (!is.null(shape_col)) .data[[shape_col]] else 1, .data[[inquiry_col]]))
      } else if (!is.null(shape_col)) {
        df <- df %>% mutate(plot_group = interaction(.data[["diagnosand"]], .data[[shape_col]]))
      } else {
        df <- df %>% mutate(plot_group = .data[["diagnosand"]])
      }
      get_ylim <- function(d) {
        if (d %in% scale_0_1) return(c(0, 1))
        if (d %in% scale_mean_bias) return(range_mean_bias)
        if (d %in% scale_rmse_sd) return(range_rmse_sd)
        r <- range(df$estimate[df$diagnosand == d], na.rm = TRUE, finite = TRUE)
        if (length(r) < 2L || !all(is.finite(r))) return(c(0, 1))
        pad <- max(diff(r) * 0.05, 0.1)
        r + c(-pad, pad)
      }
      plot_list <- lapply(diagnosands_present, function(d) {
        dd <- df %>% dplyr::filter(diagnosand == d)
        ylim <- get_ylim(d)
        p <- ggplot(dd, aes(x = .data[[x_param]], y = estimate, group = plot_group))
        if (!is.null(inquiry_col)) p <- p + aes(color = .data[[inquiry_col]])
        if (!is.null(shape_col)) p <- p + aes(shape = .data[[shape_col]])
        n_per_group <- dd %>% dplyr::group_by(plot_group) %>% dplyr::summarise(n = dplyr::n(), .groups = "drop")
        use_lines <- nrow(n_per_group) > 0L && all(n_per_group$n > 1L)
        if (use_lines) p <- p + geom_line(linewidth = 0.8)
        p <- p + geom_point(size = 2.5)
        if (has_ci) p <- p + geom_errorbar(aes(ymin = conf.low, ymax = conf.high), linewidth = 0.5, width = 0)
        p <- p + theme_bw() + coord_cartesian(ylim = ylim) + ggtitle(d) + ylab("Estimate") + xlab(x_param)
        p
      })
    }
    combined <- patchwork::wrap_plots(plot_list, ncol = 2)
    combined + patchwork::plot_layout(guides = "collect") &
      ggplot2::theme(legend.position = "bottom")
    }, error = function(e) {
      last_app_error(conditionMessage(e))
      plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
      text(0.5, 0.5, paste0("Error: ", conditionMessage(e)), cex = 0.9, col = "red")
    })
  })

  # -----------------------------------------------------------------
  # Diagnose tab: plot (faceted by diagnosand, colored by inquiry)
  # -----------------------------------------------------------------

  # Pretty labels for diagnosand facet: mean_estimand -> mean(estimand), etc.
  diagnosand_label <- function(x) {
    dplyr::recode(
      x,
      mean_estimand = "mean(estimand)",
      mean_estimate = "mean(estimate)",
      sd_estimate = "sd(estimate)",
      .default = x
    )
  }

  # Returns the diagnosis plot as a ggplot/patchwork object, or NULL if no plottable data
  diagnosis_plot_obj <- reactive({
    diag <- current_diagnosis_obj()
    if (is.null(diag)) return(NULL)
    df <- tryCatch(generics::tidy(diag), error = function(e) NULL)
    if (is.null(df) || nrow(df) == 0) return(NULL)
    if (!"diagnosand" %in% names(df) || !"estimate" %in% names(df)) return(NULL)
    inquiry_col <- if ("inquiry" %in% names(df)) "inquiry" else if ("estimand" %in% names(df)) "estimand" else NULL
    est_col <- if ("estimator" %in% names(df)) "estimator" else if ("estimator_label" %in% names(df)) "estimator_label" else NULL
    if (is.null(est_col)) return(NULL)
    term_col <- if ("term" %in% names(df)) "term" else if ("Term" %in% names(df)) "Term" else NULL
    n_est <- length(unique(df[[est_col]]))
    n_term <- if (!is.null(term_col)) length(unique(df[[term_col]])) else 0L
    # Y aesthetic: both vary -> paste(estimator, "-", term); only estimator varies -> estimator; only term varies -> term
    if (n_est > 1L && n_term > 1L && !is.null(term_col)) {
      df <- df %>% mutate(y_label = paste(.data[[est_col]], "-", .data[[term_col]]))
      y_col <- "y_label"
    } else if (n_term > 1L && !is.null(term_col)) {
      y_col <- term_col
    } else {
      y_col <- est_col
    }
    df <- df %>% mutate(diagnosand = diagnosand_label(diagnosand))
    has_ci <- all(c("conf.low", "conf.high") %in% names(df))
    # Keep only diagnosands that have at least one non-NA, finite estimate (drop all-NA panels)
    diagnosands_present <- df %>%
      dplyr::group_by(diagnosand) %>%
      dplyr::summarise(has_est = any(!is.na(estimate) & is.finite(estimate)), .groups = "drop") %>%
      dplyr::filter(has_est) %>%
      dplyr::pull(diagnosand)
    if (length(diagnosands_present) == 0L) return(NULL)
    scale_0_1 <- c("power", "coverage")
    scale_mean_bias <- c("mean(estimate)", "mean(estimand)", "bias")
    scale_rmse_sd <- c("rmse", "sd(estimate)")
    range_01 <- c(0, 1)
    range_mean_bias <- range(df$estimate[df$diagnosand %in% scale_mean_bias], na.rm = TRUE, finite = TRUE)
    if (length(range_mean_bias) < 2L || !all(is.finite(range_mean_bias))) range_mean_bias <- c(0, 1)
    else { pad <- max(diff(range_mean_bias) * 0.05, 0.1); range_mean_bias <- range_mean_bias + c(-pad, pad) }
    range_rmse_sd <- range(df$estimate[df$diagnosand %in% scale_rmse_sd], na.rm = TRUE, finite = TRUE)
    if (length(range_rmse_sd) < 2L || !all(is.finite(range_rmse_sd))) range_rmse_sd <- c(0, 1)
    else { pad <- max(diff(range_rmse_sd) * 0.05, 0.1); range_rmse_sd <- range_rmse_sd + c(-pad, pad) }
    get_xlim <- function(d) {
      if (d %in% scale_0_1) return(range_01)
      if (d %in% scale_mean_bias) return(range_mean_bias)
      if (d %in% scale_rmse_sd) return(range_rmse_sd)
      r <- range(df$estimate[df$diagnosand == d], na.rm = TRUE, finite = TRUE)
      if (length(r) < 2L || !all(is.finite(r))) return(c(0, 1))
      pad <- max(diff(r) * 0.05, 0.1)
      r + c(-pad, pad)
    }
    plot_list <- lapply(diagnosands_present, function(d) {
      dd <- df %>% dplyr::filter(diagnosand == d)
      xlim <- get_xlim(d)
      if (!is.null(inquiry_col)) {
        p <- ggplot(dd, aes(estimate, .data[[y_col]], color = .data[[inquiry_col]]))
      } else {
        p <- ggplot(dd, aes(estimate, .data[[y_col]]))
      }
      p <- p + geom_point() + theme_bw() + coord_cartesian(xlim = xlim) + ggtitle(d) + xlab("")
      n_y <- length(unique(dd[[y_col]]))
      if (n_y <= 1L) {
        p <- p + ylab("") + ggplot2::theme(axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank())
      } else {
        p <- p + ylab("")
      }
      if (has_ci) p <- p + geom_errorbar(aes(xmin = conf.low, xmax = conf.high), orientation = "y", width = 0.4)
      p
    })
    combined <- patchwork::wrap_plots(plot_list, ncol = 2)
    combined + patchwork::plot_layout(guides = "collect") &
      ggplot2::theme(legend.position = "bottom")
  })

  output$diagnosis_plot <- renderPlot({
    last_app_error(NULL)
    tryCatch({
      design_name <- selected_design()
      req(!is.na(design_name))
      obj <- diagnosis_plot_obj()
      if (!is.null(obj)) {
        print(obj)
      } else {
        plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
        text(0.5, 0.7, "No diagnosis yet for this design.\nRun from the Modify design tab to see results.", cex = 1.2)
        # Always show where we looked when there's no diagnosis (so user can fix path/filename)
        candidates <- diagnosis_candidate_paths()
        path <- saved_diagnosis_path()
        if (length(candidates) > 0L) {
          msg <- paste0("App dir: ", app_dir, "  |  Looked for: ", paste(candidates, collapse = " ; "))
          if (length(path) > 0L) msg <- paste0(msg, "  (file found but failed to load)")
          wrapped <- strwrap(msg, width = 78)
          text(0.5, 0.35, paste(wrapped, collapse = "\n"), cex = 0.6, col = "gray30")
        }
      }
    }, error = function(e) {
      last_app_error(conditionMessage(e))
      plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
      text(0.5, 0.5, paste0("Error: ", conditionMessage(e)), cex = 0.9, col = "red")
    })
  })

  diagnosis_table_df <- reactive(diagnosis_table_from_diag(current_diagnosis_obj()))

  output$diagnosis_table <- renderDataTable({
    df <- diagnosis_table_df()
    if (is.null(df) || nrow(df) == 0) return(NULL)
    df
  }, options = list(pageLength = 10, scrollX = TRUE))

  output$download_diagnosis_plot <- downloadHandler(
    filename = function() {
      paste0("diagnosis_", selected_design(), ".png")
    },
    content = function(file) {
      obj <- diagnosis_plot_obj()
      if (!is.null(obj)) {
        ggplot2::ggsave(file, plot = obj, width = 10, height = 8, dpi = 150)
      } else {
        png(file, width = 400, height = 300)
        plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
        text(0.5, 0.5, "No diagnosis to export.")
        dev.off()
      }
    }
  )

  output$download_diagnosis_table <- downloadHandler(
    filename = function() {
      paste0("diagnosis_", selected_design(), ".csv")
    },
    content = function(file) {
      df <- diagnosis_table_df()
      if (!is.null(df) && nrow(df) > 0) {
        readr::write_csv(df, file)
      } else {
        readr::write_csv(tibble::tibble(message = "No diagnosis table available."), file)
      }
    }
  )

  output$diagnosis_plot_message <- renderUI({
    design_name <- selected_design()
    if (is.na(design_name)) {
      return(tags$p("Choose a design in the 'Choose design' tab to see its diagnosis.", class = "text-muted"))
    }
    if (!is.null(session_diagnosis_results[[design_name]])) return(NULL)
    # Show diagnostic whenever there's no diagnosis to display (file missing or failed to load)
    obj <- current_diagnosis_obj()
    if (!is.null(obj)) return(NULL)
    candidates <- diagnosis_candidate_paths()
    path <- saved_diagnosis_path()
    title_msg <- if (length(path) == 0L) "No diagnosis file found for this design." else "Diagnosis file found but failed to load."
    tags$div(
      class = "alert alert-warning",
      style = "margin-top: 0.5rem;",
      role = "alert",
      tags$strong(title_msg),
      tags$p(
        style = "margin: 0.5rem 0 0 0; font-size: 0.9em;",
        "Design: ", tags$code(design_name), " — App directory: ", tags$code(app_dir)
      ),
      tags$p(
        style = "margin: 0.25rem 0 0 0; font-size: 0.9em; word-break: break-all;",
        "Looked for: ", tags$code(paste(candidates, collapse = ", "))
      ),
      tags$p(
        style = "margin: 0.5rem 0 0 0; font-size: 0.9em;",
        "Put the .rds file in ", tags$code("assets/diagnoses/"), " with one of those names, or run a diagnosis from the Modify design tab."
      )
    )
  })

  # -----------------------------------------------------------------
  # Titles for diagnosis/modify tabs (include design label)
  # -----------------------------------------------------------------

  output$diagnosis_title <- renderUI({
    design_name <- selected_design()
    if (is.na(design_name)) {
      return(h2("Design diagnosis", style = "margin: 0 0 1rem 0;"))
    }
    meta_row <- designs_meta |>
      dplyr::filter(design_name == !!design_name) |>
      dplyr::slice(1)
    label <- if (nrow(meta_row) && !is.null(meta_row$label[[1]]) && !is.na(meta_row$label[[1]]) && nzchar(meta_row$label[[1]])) {
      meta_row$label[[1]]
    } else {
      design_name
    }
    h2(
      list("Diagnosis design (", tags$strong(label), ")"),
      style = "margin: 0 0 1rem 0;"
    )
  })

  output$modify_title <- renderUI({
    design_name <- selected_design()
    if (is.na(design_name)) {
      return(h2("Modify design", style = "margin: 0 0 1rem 0;"))
    }
    meta_row <- designs_meta |>
      dplyr::filter(design_name == !!design_name) |>
      dplyr::slice(1)
    label <- if (nrow(meta_row) && !is.null(meta_row$label[[1]]) && !is.na(meta_row$label[[1]]) && nzchar(meta_row$label[[1]])) {
      meta_row$label[[1]]
    } else {
      design_name
    }
    h2(
      list("Modify design (", tags$strong(label), ")"),
      style = "margin: 0 0 1rem 0;"
    )
  })

  # -----------------------------------------------------------------
  # Declare tab content (title + description + declaration code)
  # -----------------------------------------------------------------

  output$declare_design_ui <- renderUI({
    design_name <- selected_design()
    if (is.na(design_name)) {
      return(tags$p("Choose a design in the 'Choose design' tab to see its declaration.", class = "text-muted"))
    }
    meta_row <- designs_meta |>
      dplyr::filter(design_name == !!design_name) |>
      dplyr::slice(1)
    if (!nrow(meta_row)) {
      return(tags$p("Metadata not found for this design.", class = "text-muted"))
    }
    title_label <- meta_row$label[[1]] %||% design_name
    desc <- meta_row$description[[1]]

    tags$div(
      h2(title_label, style = "margin: 0 0 1rem 0;"),
      if (!is.null(desc) && !is.na(desc) && nzchar(desc)) {
        tags$p(
          style = "font-size: 1rem;",
          desc,
          if (!is.na(meta_row$book_link) && nzchar(meta_row$book_link[[1]])) {
            tags$span(" See discussion in ", tags$a(
              href = meta_row$book_link[[1]],
              target = "_blank",
              style = "color: #005b96; text-decoration: none; font-size: 1rem;",
              "RDSS"
            ), ".")
          }
        )
      } else if (!is.na(meta_row$book_link) && nzchar(meta_row$book_link[[1]])) {
        tags$p(
          style = "font-size: 1rem;",
          "See discussion in ",
          tags$a(
            href = meta_row$book_link[[1]],
            target = "_blank",
            style = "color: #005b96; text-decoration: none; font-size: 1rem;",
            "RDSS"
          ),
          "."
        )
      },
      tags$div(
        class = "section-box",
        h3("Declaration code"),
        div(
          class = "code-block-wrap",
          style = "position: relative;",
          tags$button(
            type = "button",
            class = "btn btn-default btn-sm code-copy-btn",
            title = "Copy code",
            onclick = "var pre = this.nextElementSibling; if (pre) { navigator.clipboard.writeText(pre.innerText).then(function(){ var btn = document.querySelector('.code-copy-btn'); if (btn) { btn.classList.add('copied'); setTimeout(function(){ btn.classList.remove('copied'); }, 800); } }).catch(function(){ alert('Copy failed.'); }); }",
            HTML("<span aria-hidden='true'>📋</span>")
          ),
          tags$pre(id = "decl_code_pre", class = "code-box", style = "margin-top: 0; padding-right: 2.5rem;", get_declaration_code(design_name) %||% "")
        )
      ),
      tags$div(
        class = "section-box",
        actionButton("run_design_now", "Run this design once"),
        br(), br(),
        verbatimTextOutput("run_output")
      )
    )
  })
}
