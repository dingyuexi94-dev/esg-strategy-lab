library(shiny)
library(ggplot2)
library(plotly)
library(DT)

# The app reads only a CSV explicitly supplied in the browser.
required_fields <- c("firm_id", "year", "sector", "esg_score", "e_score", "s_score", "g_score", "tobin_q", "roa", "leverage")
numeric_fields <- c("year", "esg_score", "e_score", "s_score", "g_score", "tobin_q", "roa", "leverage")
score_fields <- c("esg_score", "e_score", "s_score", "g_score")

read_input <- function(path, scale_max) {
  d <- read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, colClasses = "character", na.strings = c("", "NA"), fileEncoding = "UTF-8-BOM")
  if (anyDuplicated(names(d))) stop("Column names must be unique.")
  missing <- setdiff(required_fields, names(d))
  if (length(missing)) stop(paste("Missing required columns:", paste(missing, collapse = ", ")))
  if (!nrow(d)) stop("The CSV has no data rows.")
  for (name in numeric_fields) {
    raw <- d[[name]]
    x <- suppressWarnings(as.numeric(raw))
    if (any(!is.na(raw) & (is.na(x) | !is.finite(x)))) stop(paste(name, "must contain finite numbers or blank values."))
    d[[name]] <- x
  }
  d$firm_id <- trimws(as.character(d$firm_id)); d$sector <- trimws(as.character(d$sector))
  if (any(is.na(d$firm_id) | d$firm_id == "") || any(is.na(d$sector) | d$sector == "")) stop("firm_id and sector are required on every row.")
  if (any(is.na(d$year) | d$year != floor(d$year) | d$year < 1900 | d$year > 2100)) stop("year must be a whole number between 1900 and 2100.")
  if (anyDuplicated(d[c("firm_id", "year")])) stop("Each firm_id and year pair must be unique.")
  for (name in score_fields) if (any(d[[name]] < 0 | d[[name]] > scale_max, na.rm = TRUE)) stop(paste(name, "must lie within the selected score scale."))
  d[, required_fields, drop = FALSE]
}
mean_or_na <- function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE)
fmt <- function(x, digits = 2) if (!length(x) || !is.finite(x)) "N/A" else format(round(x, digits), nsmall = digits, big.mark = ",")
firm_summary <- function(d) {
  if (!nrow(d)) return(data.frame())
  fields <- c(score_fields, "tobin_q", "roa", "leverage")
  groups <- split(d, d$firm_id)
  rows <- lapply(groups, function(z) {
    z <- z[order(z$year), , drop = FALSE]
    vals <- vapply(z[fields], mean_or_na, numeric(1))
    data.frame(firm_id = z$firm_id[1], sector = tail(z$sector, 1), years = nrow(z), as.list(vals), check.names = FALSE)
  })
  do.call(rbind, rows)
}
plot_theme <- function() theme_minimal(base_family = "sans", base_size = 12) + theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#e8eeec"), text = element_text(colour = "#243b38"), plot.title = element_text(face = "bold"), legend.position = "bottom")
empty_plot <- function(message) plotly_empty() %>% layout(annotations = list(list(text = message, x = 0.5, y = 0.5, showarrow = FALSE)), xaxis = list(visible = FALSE), yaxis = list(visible = FALSE))

ui <- fluidPage(
  tags$head(tags$title("ESG Strategy Lab"), tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"), tags$style(HTML('
    :root{--ink:#102b29;--muted:#617773;--green:#16584e;--accent:#9bd4b7;--paper:#f2f6f4} body{background:var(--paper);color:var(--ink);font-family:"DM Sans",sans-serif} .container-fluid{padding:0} .topbar{background:#102e2b;color:white;padding:20px 5%;display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid #34544c}.brand{font:800 19px Manrope,sans-serif;letter-spacing:-.4px}.brand span{color:#acd7bf}.topnote{font-size:11px;letter-spacing:1.5px;color:#b7d3c5;text-transform:uppercase}.page{max-width:1500px;margin:auto;padding:36px 5% 60px}.eyebrow{text-transform:uppercase;letter-spacing:2px;font-size:10px;font-weight:700;color:#43806b}.hero{display:flex;align-items:flex-end;justify-content:space-between;gap:20px;margin-bottom:28px}.hero h1{font:800 34px Manrope,sans-serif;letter-spacing:-1.2px;margin:8px 0}.hero p{color:var(--muted);margin:0;font-size:14px;max-width:740px;line-height:1.6}.badge-soft{display:inline-flex;align-items:center;gap:8px;white-space:nowrap;background:#e0eee7;color:#336b57;padding:9px 13px;border-radius:20px;font-size:11px;font-weight:700}.status-dot{display:inline-block;width:9px;height:9px;border-radius:50%;background:#33835f;flex-shrink:0}.field-guide{margin:12px 0 16px;padding:11px 12px;border:1px solid #dbe6df;border-radius:8px;background:#f8fbf9}.field-guide summary{font-size:12px;font-weight:700;color:#16584e;cursor:pointer}.field-guide p{margin:10px 0 5px}.field-guide code{font-size:10px;overflow-wrap:anywhere;color:#285d50;background:#e7f1eb}.empty-icon .fa{font-size:28px}.empty-icon{display:inline-flex;align-items:center;justify-content:center;width:54px;height:54px;border-radius:50%;background:#e2efe7}.layout{display:grid;grid-template-columns:270px minmax(0,1fr);gap:22px}.side,.panel-card,.metric{background:white;border:1px solid #e0eae5;border-radius:13px;box-shadow:0 5px 20px rgba(19,54,46,.035)}.side{padding:22px;height:fit-content}.side h3,.panel-card h3{font:700 15px Manrope,sans-serif;margin:0 0 8px}.side p,.panel-card p{font-size:12px;line-height:1.55;color:var(--muted)}.section-label{font-size:10px;color:#789089;text-transform:uppercase;letter-spacing:1.4px;font-weight:700;margin:24px 0 12px}.side .form-group{margin-bottom:16px}.side label{font-size:12px;color:#385850}.btn-default{border-color:#d7e4dd;color:#27564a}.well{background:#f6faf7;border-color:#e2ece6}.nav-tabs{border:0;display:flex;gap:8px;flex-wrap:wrap;margin:0 0 20px}.nav-tabs>li>a{border:0!important;color:#627b72;border-radius:8px;font-weight:700;font-size:12px;padding:11px 14px}.nav-tabs>li.active>a,.nav-tabs>li.active>a:hover{background:#dcece2!important;color:#16584e!important}.metrics{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-bottom:16px}.metric{padding:19px}.metric .labelx{font-size:10px;letter-spacing:1px;text-transform:uppercase;color:#718980;font-weight:700}.metric .value{font:800 25px Manrope,sans-serif;margin:9px 0 4px}.metric .hint{font-size:11px;color:#91a39c}.panel-card{padding:22px;margin-bottom:16px}.panel-title{display:flex;justify-content:space-between;gap:10px;align-items:start}.tag{font-size:10px;color:#43816b;background:#edf7f0;padding:6px 9px;border-radius:6px;white-space:nowrap}.empty{padding:54px 20px;text-align:center;border:1px dashed #bfd3c8;border-radius:10px;background:#f8fbf9;margin:16px 0 0}.empty .empty-icon{font-size:24px;color:#588f78}.empty h4{font:700 16px Manrope,sans-serif;margin:12px 0 7px}.empty p{max-width:420px;margin:auto}.note{font-size:11px;color:#71877d;line-height:1.6}.alert{border-radius:8px}.footer{color:#8a9d94;font-size:11px;padding-top:14px}.plot-container{min-height:200px}.shiny-output-error{color:#9b423a}.selectize-input,.form-control{border-color:#dbe6df;border-radius:7px;box-shadow:none}.irs-bar,.irs-bar-edge{background:#2b8068;border-color:#2b8068}@media(max-width:900px){.layout{grid-template-columns:1fr}.metrics{grid-template-columns:repeat(2,1fr)}.hero{align-items:flex-start;flex-direction:column}}@media(max-width:480px){.metrics{grid-template-columns:1fr}.page{padding:25px 5%}.hero h1{font-size:27px}}
  '))),
  div(class="topbar", div(class="brand", "ESG ", span("/"), " STRATEGY LAB"), div(class="topnote", "Research analytics / Interactive workspace")),
  div(class="page", div(class="hero", div(div(class="eyebrow", "Sustainable finance  /  Research toolkit"), h1("From ESG data to strategic insight."), p("Explore firm-level ESG scores and financial indicators through a transparent, interactive analysis workflow.")), div(class="badge-soft", span(class="status-dot", `aria-hidden`="true"), "Local analysis workspace")),
      div(class="layout", tags$aside(class="side", h3("Data workspace"), p("Bring your own firm-year CSV to begin. Data is used for the current session."),
        div(class="section-label", "01  /  Import"), fileInput("file", "Firm-year dataset", accept=c(".csv", "text/csv"), buttonLabel="Choose CSV", placeholder="No file"),
        selectInput("scale", "ESG score scale", choices=c("0-10"="10", "0-100"="100"), selected="10"), uiOutput("data_status"),
        tags$details(
          class="field-guide",
          tags$summary(icon("info-circle"), " CSV field guide"),
          p("Required header (one row per firm and year):"),
          tags$code(paste(required_fields, collapse=", ")),
          p("Use the same ESG scale in all four score columns. Keep firm IDs as text. See DATA_SPEC.md for units and missing-value rules.")
        ),
        div(class="section-label", "02  /  Explore"), uiOutput("sector_ui"), uiOutput("year_ui"), p(class="note", "One row per firm and year. Filters apply across all views. Missing observations are excluded where a measure is required.")),
        tags$main(
          tabsetPanel(id="view", type="tabs",
            tabPanel("Executive Overview", uiOutput("overview_ui")),
            tabPanel("ESG Strategic Matrix", uiOutput("matrix_ui")),
            tabPanel("Firm Clustering", uiOutput("cluster_ui")),
            tabPanel("Scenario Analysis", uiOutput("scenario_ui"))
          ), div(class="footer", "ESG STRATEGY LAB  /  Exploratory analysis / Not investment advice")
        )
      )
  )
)

server <- function(input, output, session) {
  imported <- reactive({
    req(input$file)
    tryCatch(list(data=read_input(input$file$datapath, as.numeric(input$scale)), error=NULL), error=function(e) list(data=NULL, error=conditionMessage(e)))
  })
  output$data_status <- renderUI({
    if (is.null(input$file)) return(div(class="note", "Awaiting a CSV file."))
    x <- imported()
    if (!is.null(x$error)) return(div(class="alert alert-danger", x$error))
    div(class="note", paste(format(nrow(x$data), big.mark=","), "rows loaded /", length(unique(x$data$firm_id)), "firms"))
  })
  output$sector_ui <- renderUI({ req(input$file, imported()$data); d <- imported()$data; selectizeInput("sectors", "Sectors", choices=sort(unique(d$sector)), selected=sort(unique(d$sector)), multiple=TRUE, options=list(placeholder="Select sectors")) })
  output$year_ui <- renderUI({ req(input$file, imported()$data); years <- sort(unique(imported()$data$year)); if (length(years)==1) return(div(class="note", paste("Year:", years))); sliderInput("years", "Year range", min=min(years), max=max(years), value=range(years), sep="") })
  filtered <- reactive({
    req(input$file, imported()$data)
    d <- imported()$data
    if (is.null(input$sectors) || !length(input$sectors)) {
      return(d[0, , drop=FALSE])
    }
    d <- d[d$sector %in% input$sectors, , drop=FALSE]
    years <- unique(imported()$data$year)
    if (length(years)>1) { req(input$years); d <- d[d$year >= input$years[1] & d$year <= input$years[2], , drop=FALSE] }
    d
  })
  empty_state <- function() div(class="panel-card", div(class="empty", div(class="empty-icon", icon("upload")), h4("Your analysis starts here"), p("Upload a valid firm-year CSV to unlock the dashboard. No data or financial results are generated automatically.")))
  has_data <- reactive(!is.null(input$file) && !is.null(imported()$data))
  metric <- function(label, value, hint) div(class="metric", div(class="labelx", label), div(class="value", value), div(class="hint", hint))
  output$overview_ui <- renderUI({ if (!has_data()) return(empty_state()); tagList(uiOutput("metrics"), div(class="panel-card", div(class="panel-title", div(h3("ESG profile over time"), p("Mean pillar scores across selected firm-year observations.")), span(class="tag", "TIME SERIES")), plotlyOutput("trend", height="340px")), div(class="panel-card", div(class="panel-title", div(h3("Selected observations"), p("Review the records currently included in the analysis.")), span(class="tag", "DATA EXPLORER")), DTOutput("data_table"))) })
  output$metrics <- renderUI({ d <- filtered(); div(class="metrics", metric("Firms", format(length(unique(d$firm_id)), big.mark=","), "Distinct identifiers"), metric("Observations", format(nrow(d), big.mark=","), "Firm-year records"), metric("Average ESG", fmt(mean_or_na(d$esg_score)), paste("Selected scale: 0-", input$scale, sep="")), metric("Average Valuation Ratio", fmt(mean_or_na(d$tobin_q)), "Descriptive mean")) })
  output$trend <- renderPlotly({ d <- filtered(); if (!nrow(d)) return(empty_plot("No observations match the selected filters.")); fields <- c("e_score", "s_score", "g_score"); z <- do.call(rbind, lapply(fields, function(f) { v <- aggregate(d[[f]], list(year=d$year), mean_or_na); names(v)[2] <- "score"; v$pillar <- switch(f,e_score="Environmental",s_score="Social",g_score="Governance"); v })); if (all(is.na(z$score))) return(empty_plot("No pillar scores are available.")); ggplotly(ggplot(z, aes(year, score, colour=pillar, group=pillar)) + geom_line(linewidth=1) + geom_point(size=2) + scale_colour_manual(values=c("#2b8068", "#ba8d55", "#647fa2")) + labs(x=NULL,y="Mean score",colour=NULL) + plot_theme(), tooltip=c("x","y","colour")) })
  output$data_table <- renderDT({ datatable(filtered()[, required_fields, drop=FALSE], rownames=FALSE, options=list(pageLength=5, scrollX=TRUE, lengthChange=FALSE)) })
  output$matrix_ui <- renderUI({
    if (!has_data()) return(empty_state())
    div(class="panel-card",
        div(class="panel-title", div(h3("ESG strategic matrix"), p("Firm-level means over the selected period, with configurable descriptive thresholds.")), span(class="tag", "EXPLORATORY")),
        fluidRow(column(6, selectInput("matrix_cut_mode", "Threshold method", choices=c("Manual"="manual", "Median of plotted firms"="median"), selected="manual")),
                 column(6, selectInput("matrix_axis", "Horizontal axis", choices=c("Linear"="linear", "Logarithmic (positive values only)"="log"), selected="linear"))),
        conditionalPanel("input.matrix_cut_mode == 'manual'", fluidRow(
          column(6, numericInput("esg_cut", "ESG threshold", value=as.numeric(input$scale)/2, min=0, max=as.numeric(input$scale))),
          column(6, numericInput("q_cut", "Valuation Ratio threshold", value=1)))),
        uiOutput("matrix_note"), plotlyOutput("matrix", height="430px"),
        p(class="note", "Medians use the complete firm means shown in the current view. Log scale excludes non-positive valuation ratios from this plot only. The matrix is descriptive, not a causal or investment recommendation."))
  })
  matrix_data <- reactive({
    req(input$matrix_axis)
    d <- firm_summary(filtered())
    if (!nrow(d)) return(list(data=d, nonpositive=0L))
    d <- d[is.finite(d$esg_score) & is.finite(d$tobin_q), , drop=FALSE]
    n_nonpositive <- sum(d$tobin_q <= 0)
    if (input$matrix_axis == "log") d <- d[d$tobin_q > 0, , drop=FALSE]
    list(data=d, nonpositive=n_nonpositive)
  })
  matrix_thresholds <- reactive({
    req(input$matrix_cut_mode, input$matrix_axis)
    d <- matrix_data()$data
    if (!nrow(d)) return(NULL)
    if (input$matrix_cut_mode == "median") return(list(esg=median(d$esg_score), q=median(d$tobin_q)))
    req(input$esg_cut, input$q_cut)
    if (!is.finite(input$esg_cut) || !is.finite(input$q_cut)) return(NULL)
    list(esg=input$esg_cut, q=input$q_cut)
  })
  output$matrix_note <- renderUI({
    req(input$matrix_axis, input$matrix_cut_mode)
    data <- matrix_data(); cuts <- matrix_thresholds()
    text <- if (input$matrix_axis == "log") paste0("Log view: ", data$nonpositive, " firm(s) with non-positive mean valuation ratio excluded from this plot. ") else "Linear view includes non-positive mean valuation ratio. "
    if (!is.null(cuts)) text <- paste0(text, "Current thresholds: ESG ", fmt(cuts$esg), "; Valuation Ratio ", fmt(cuts$q), ".")
    if (!is.null(cuts) && input$matrix_axis == "log" && cuts$q <= 0) text <- paste0(text, " Enter a positive valuation ratio threshold for log scale.")
    p(class="note", text)
  })
  output$matrix <- renderPlotly({
    req(input$matrix_axis, input$matrix_cut_mode)
    d <- matrix_data()$data
    if (!nrow(d)) return(empty_plot(if (input$matrix_axis == "log") "No complete firms with positive mean valuation ratio." else "No complete ESG and Valuation Ratio values."))
    cuts <- matrix_thresholds(); req(cuts)
    if (input$matrix_axis == "log" && cuts$q <= 0) return(empty_plot("Enter a positive valuation ratio threshold for log scale."))
    d$group <- ifelse(d$esg_score >= cuts$esg, ifelse(d$tobin_q >= cuts$q,"Higher ESG / higher valuation","Higher ESG / lower valuation"), ifelse(d$tobin_q >= cuts$q,"Lower ESG / higher valuation","Lower ESG / lower valuation"))
    p <- ggplot(d, aes(tobin_q, esg_score, colour=group, text=paste("Firm:",htmltools::htmlEscape(firm_id),"<br>Sector:",htmltools::htmlEscape(sector),"<br>Mean Valuation Ratio:",round(tobin_q,2),"<br>Mean ESG:",round(esg_score,2)))) +
      geom_vline(xintercept=cuts$q, linetype="dashed", colour="#9baea4") + geom_hline(yintercept=cuts$esg, linetype="dashed", colour="#9baea4") + geom_point(size=3, alpha=.8) +
      scale_colour_manual(values=c("#217761","#6e9f8b","#bd905a","#9ca9a0")) + labs(x="Mean Valuation Ratio", y="Mean ESG score", colour=NULL) + plot_theme()
    if (input$matrix_axis == "log") p <- p + scale_x_log10()
    ggplotly(p, tooltip="text")
  })
  output$cluster_ui <- renderUI({ if (!has_data()) return(empty_state()); div(class="panel-card", div(class="panel-title", div(h3("Firm clustering"), p("K-means on standardized firm-level mean E, S, G and Valuation Ratio.")), span(class="tag", "UNSUPERVISED")), sliderInput("k", "Number of clusters", min=2, max=6, value=3, step=1), plotlyOutput("clusters", height="430px"), p(class="note", "The chart projects standardized features onto the first two principal components. Clusters are descriptive and depend on filters and chosen k.")) })
  output$clusters <- renderPlotly({ req(input$k); d <- firm_summary(filtered()); fields <- c("e_score","s_score","g_score","tobin_q"); if (!nrow(d)) return(empty_plot("No firms match the selected filters.")); d <- d[complete.cases(d[, fields]), , drop=FALSE]; if (nrow(d) <= input$k) return(empty_plot("Select more complete firms than the number of clusters.")); x <- as.matrix(d[,fields]); if (any(apply(x,2,sd)==0)) return(empty_plot("Each clustering feature must vary across firms.")); x <- scale(x); if (nrow(unique(x)) < input$k) return(empty_plot("Not enough distinct firm profiles for this cluster count.")); set.seed(4710); fit <- tryCatch(kmeans(x, centers=input$k, nstart=20), error=function(e) NULL); if (is.null(fit)) return(empty_plot("Clustering could not be fitted to this selection.")); pc <- prcomp(x, center=FALSE, scale.=FALSE); d$pc1 <- pc$x[,1]; d$pc2 <- pc$x[,2]; d$cluster <- factor(fit$cluster); explained <- 100*pc$sdev^2/sum(pc$sdev^2); ggplotly(ggplot(d, aes(pc1,pc2,colour=cluster,text=paste("Firm:",htmltools::htmlEscape(firm_id),"<br>Sector:",htmltools::htmlEscape(sector),"<br>Cluster:",cluster))) + geom_point(size=3,alpha=.8) + scale_colour_manual(values=c("#1d765e","#b6844d","#6885a8","#a2b5aa","#825e82","#cc9b91")) + labs(x=paste0("PC1 (",round(explained[1],1),"%)"), y=paste0("PC2 (",round(explained[2],1),"%)"), colour="Cluster") + plot_theme(), tooltip="text") })
  output$scenario_ui <- renderUI({ if (!has_data()) return(empty_state()); div(class="panel-card", div(class="panel-title", div(h3("Scenario analysis"), p("Apply a hypothetical score change to the current selection.")), span(class="tag", "WHAT-IF")), sliderInput("delta", "Change in ESG score (points)", min=-as.numeric(input$scale)/2, max=as.numeric(input$scale)/2, value=0, step=as.numeric(input$scale)/100), uiOutput("scenario_summary"), plotlyOutput("scenario_plot", height="330px"), p(class="note", "This arithmetic illustration clips scores to the selected scale. It does not predict Valuation Ratio, returns, or the effects of ESG changes.")) })
  output$scenario_summary <- renderUI({ d <- filtered(); x <- d$esg_score[is.finite(d$esg_score)]; req(input$delta); if (!length(x)) return(div(class="empty", "No ESG scores available for this selection.")); adjusted <- pmin(as.numeric(input$scale), pmax(0,x+input$delta)); div(class="metrics", metric("Baseline mean",fmt(mean(x)),"Observed input"), metric("Scenario mean",fmt(mean(adjusted)),"After score adjustment"), metric("Change",fmt(mean(adjusted)-mean(x)),"Mean score points"), metric("Observations",length(x),"Non-missing scores")) })
  output$scenario_plot <- renderPlotly({ d <- filtered(); x <- d$esg_score[is.finite(d$esg_score)]; req(input$delta); if (!length(x)) return(empty_plot("No ESG scores available for this selection.")); z <- data.frame(case=c("Baseline","Hypothetical"),score=c(mean(x),mean(pmin(as.numeric(input$scale),pmax(0,x+input$delta))))); ggplotly(ggplot(z,aes(case,score,fill=case)) + geom_col(width=.45,show.legend=FALSE) + scale_fill_manual(values=c("#9fc7b0","#246e5b")) + coord_cartesian(ylim=c(0,as.numeric(input$scale))) + labs(x=NULL,y="Mean ESG score") + plot_theme(), tooltip=c("x","y")) })
}

shinyApp(ui, server)
