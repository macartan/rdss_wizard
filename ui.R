# -------------------------------------------------------------------
# UI for RDSS Live Designs Shiny app
# -------------------------------------------------------------------

library(shiny)
library(bslib)

# CSS for the app (kept in ui for self-containment of UI layer)
app_css <- function() {
  paste(
    ".design-chooser-grid {",
    "  display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));",
    "  gap: 1.25rem; margin-top: 1rem;",
    "}",
    ".family-box {",
    "  border-radius: 12px; padding: 1rem; min-height: 80px;",
    "  box-shadow: 0 2px 8px rgba(0,0,0,0.06); transition: transform 0.2s ease, box-shadow 0.2s ease;",
    "  border-left: none;",
    "}",
    ".family-box:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.12); }",
    ".family-label {",
    "  font-size: 0.7rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em;",
    "  margin-bottom: 0.6rem; opacity: 0.9;",
    "}",
    ".design-bubbles { display: flex; flex-wrap: wrap; gap: 0.5rem; align-items: flex-start; }",
    ".design-bubble {",
    "  border-radius: 999px; padding: 0.35rem 0.8rem; border: none;",
    "  background-color: rgba(255,255,255,0.9); color: #1e293b; cursor: pointer; font-size: 0.7rem;",
    "  line-height: 1.2; transition: all 0.2s ease; box-shadow: 0 1px 3px rgba(0,0,0,0.1);",
    "  min-width: fit-content; white-space: normal; text-align: center; font-weight: 500;",
    "}",
    ".design-bubble:hover {",
    "  transform: translateY(-2px); box-shadow: 0 4px 8px rgba(0,0,0,0.15);",
    "  background-color: #fff;",
    "}",
    ".design-bubble.active-bubble {",
    "  background-color: #1e293b; color: #ffffff; transform: scale(1.05);",
    "  box-shadow: 0 4px 12px rgba(0,0,0,0.25);",
    "}",
    ".design-bubble.active-bubble:hover { transform: scale(1.06) translateY(-1px); }",
    ".param-bubble, .diagnosand-bubble { font-size: 0.75rem; }",
    ".diagnosand-bubble-off { opacity: 0.45; background-color: rgba(255,255,255,0.5); }",
    ".diagnosand-bubble-off:hover { opacity: 0.7; }",
    ".section-box { margin-bottom: 1.5rem; }",
    ".section-box h3 { margin-top: 0; margin-bottom: 0.5rem; }",
    "pre.code-box {",
    "  background-color: #f8f9fa; padding: 0.75rem; border-radius: 0.5rem; font-size: 0.8rem;",
    "}",
    ".code-block-wrap { position: relative; }",
    ".code-copy-btn { position: absolute; top: 0.5rem; right: 0.5rem; z-index: 2; opacity: 0.85; padding: 0.25rem 0.4rem; min-width: auto; }",
    ".code-copy-btn:hover { opacity: 1; }",
    ".code-copy-btn.copied { opacity: 1; background-color: #198754; color: #fff; border-color: #198754; }",
    ".navbar .navbar-container { justify-content: space-between; }",
    ".nav-title-wrap { width: 100%; max-width: 100%; display: flex; align-items: center; justify-content: space-between; }",
    ".nav-link-header {",
    "  color: #e8dcc4 !important; text-decoration: none; font-weight: 600;",
    "  padding: 0.5rem 0.75rem; transition: opacity 0.2s ease; white-space: nowrap;",
    "}",
    ".nav-link-header:hover {",
    "  opacity: 1; text-decoration: underline; color: #f5f0e6 !important;",
    "}",
    ".nav-links-right { margin-left: auto; display: flex; align-items: center; gap: 0.5rem; flex-shrink: 0; }",
    "/* Keep tab links always visible and touch-friendly on mobile */",
    "#main_nav .navbar-collapse { display: flex !important; }",
    "#main_nav .navbar-nav { flex-wrap: wrap; gap: 0.25rem; }",
    "#main_nav .nav-link { min-height: 44px; display: inline-flex; align-items: center; padding: 0.5rem 0.75rem; font-weight: 600; }",
    "@media (max-width: 768px) {",
    "  #main_nav .navbar-nav { flex-direction: row; flex-wrap: wrap; justify-content: flex-start; }",
    "  #main_nav .nav-link { min-height: 44px; min-width: 44px; padding: 0.6rem 0.5rem; font-size: 0.95rem; }",
    "  #main_nav .navbar-brand { font-size: 0.9rem; }",
    "}",
    sep = "\n"
  )
}

ui <- page_navbar(
  id = "main_nav",
  navbar_options = navbar_options(collapsible = FALSE),
  title = div(
    class = "nav-title-wrap",
    div(
      style = "display: flex; align-items: center; gap: 0.75rem; flex-shrink: 0;",
      tags$img(
        src = "favicon.png",
        alt = "DeclareDesign",
        style = "height: 32px; width: 32px;",
        height = "32",
        width = "32"
      ),
      "Research Design in the Social Sciences"
    ),
    div(
      class = "nav-links-right",
      span(style = "color: rgba(255,255,255,0.6); margin: 0 0.25rem;", "|"),
      tags$a(
        href = "#",
        onclick = "Shiny.setInputValue('show_help', Math.random(), {priority: 'event'}); return false;",
        class = "nav-link-header",
        "Help"
      ),
      span(style = "color: rgba(255,255,255,0.6); margin: 0 0.25rem;", "|"),
      tags$a(
        href = "#",
        onclick = "Shiny.setInputValue('show_about', Math.random(), {priority: 'event'}); return false;",
        class = "nav-link-header",
        "About"
      )
    )
  ),
  theme = bs_theme(version = 5, bootswatch = "sandstone"),
  header = tagList(
    tags$head(
      tags$link(rel = "icon", type = "image/png", href = "favicon.png"),
      tags$style(HTML(app_css())),
      tags$script(HTML("
        $(document).ready(function() {
          setTimeout(function() {
            Shiny.setInputValue('app_loaded', Math.random(), {priority: 'event'});
          }, 500);
        });
      "))
    ),
    uiOutput("app_error_banner")
  ),
  nav_panel(
    "Choose design",
    uiOutput("choose_design_panel")
  ),
  nav_panel(
    "Design declaration",
    div(
      style = "width: 96%; max-width: 1600px; margin: 0 auto; padding: 1.5rem 1rem;",
      uiOutput("declare_design_ui")
    )
  ),
  nav_panel(
    "Design diagnosis",
    div(
      style = "width: 96%; max-width: 1600px; margin: 0 auto; padding: 1.5rem 1rem;",
      uiOutput("diagnosis_title"),
      p("Saved diagnosis (to re-diagnose go to the Modify design tab)."),
      div(
        class = "section-box",
        div(
          style = "display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;",
          downloadButton("download_diagnosis_plot", "Download figure", class = "btn-sm")
        ),
        plotOutput("diagnosis_plot", height = "450px"),
        br(),
        uiOutput("diagnosis_plot_message"),
        br(),
        h4("Diagnosis table"),
        p("Reshaped diagnosis (from reshape_diagnosis)."),
        div(
          style = "display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.5rem;",
          downloadButton("download_diagnosis_table", "Download table (CSV)", class = "btn-sm")
        ),
        dataTableOutput("diagnosis_table")
      )
    )
  ),
  nav_panel(
    "Modify design",
    div(
      style = "width: 96%; max-width: 1600px; margin: 0 auto; padding: 1.5rem 1rem;",
      uiOutput("modify_title"),
      div(
        class = "section-box",
        p("Use the controls below to adjust modifiable parameters. You can replace as many parameters as you like with different values (e.g. N = 200, a = 2) and you can also provide a range of values for one parameter, for instance N = c(10, 100, 1000) or N = seq(from = 100, to = 200, by = 20). At most one parameter may be given a range; the plot will show that parameter on the x-axis."),
        uiOutput("mod_controls"),
        br(),
        textOutput("mod_diag_status"),
        br(),
        uiOutput("mod_diagnosand_filter_ui"),
        uiOutput("mod_diag_plot_ui"),
        br(),
        dataTableOutput("mod_diag_table")
      )
    )
  )
)
