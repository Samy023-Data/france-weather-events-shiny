# ==============================================================================
# Application Shiny R — Cartographie interactive des événements météo en France
# Architecture moderne : shiny + leaflet + dplyr + ggplot2 (packages CRAN maintenus)
# ==============================================================================

library(shiny)
library(leaflet)
library(dplyr)
library(ggplot2)

# Chargement du jeu de données nettoyé (7 916 événements, 2016–2022)
weather_df <- read.csv("data/weather_events_france.csv", stringsAsFactors = FALSE) %>%
  mutate(
    date_event = as.Date(date_event),
    latitude   = as.numeric(latitude),
    longitude  = as.numeric(longitude),
    no_injured = as.integer(no_injured),
    no_killed  = as.integer(no_killed),
    has_casualties = as.integer(has_casualties)
  )

event_types <- sort(unique(weather_df$type_event))
departments <- c("Tous les départements", sort(unique(weather_df$department)))

event_palette <- colorFactor(
  palette = c(
    "AVALANCHE" = "#1f78b4",
    "DEVIL"     = "#b15928",
    "HAIL"      = "#33a02c",
    "LIGHTNING" = "#ff7f00",
    "PRECIP"    = "#6a3d9a",
    "SNOW"      = "#a6cee3",
    "TORNADO"   = "#e31a1c",
    "WIND"      = "#fb9a99"
  ),
  domain = event_types
)

ui <- navbarPage(
  title = "Météo Extrême France (2016–2022)",
  id    = "nav",

  # --- ONGLET 1 : CARTOGRAPHIE INTERACTIVE ---
  tabPanel(
    "Carte interactive",
    sidebarLayout(
      sidebarPanel(
        width = 3,
        h4("Filtres d'exploration"),
        dateRangeInput(
          "date_range", "Période :",
          start  = min(weather_df$date_event),
          end    = max(weather_df$date_event),
          min    = min(weather_df$date_event),
          max    = max(weather_df$date_event),
          format = "yyyy-mm-dd"
        ),
        checkboxGroupInput(
          "event_types", "Types d'événements :",
          choices  = event_types,
          selected = event_types
        ),
        selectInput(
          "department", "Département :",
          choices  = departments,
          selected = "Tous les départements"
        ),
        radioButtons(
          "casualty_filter", "Gravité humaine :",
          choices = c(
            "Tous les événements"            = "all",
            "Avec victimes (blessés/décès)"  = "casualties",
            "Sans victime recensée"          = "none"
          ),
          selected = "all"
        ),
        hr(),
        h5("Indicateurs sur la sélection"),
        verbatimTextOutput("kpi_summary")
      ),
      mainPanel(
        width = 9,
        leafletOutput("weather_map", height = "620px")
      )
    )
  ),

  # --- ONGLET 2 : TENDANCES & CLASSEMENTS ---
  tabPanel(
    "Tendances & Statistiques",
    fluidRow(
      column(6, plotOutput("plot_by_type", height = "380px")),
      column(6, plotOutput("plot_by_year", height = "380px"))
    ),
    hr(),
    fluidRow(
      column(12, plotOutput("plot_top_depts", height = "360px"))
    )
  ),

  # --- ONGLET 3 : PROFIL DE RISQUE PAR DÉPARTEMENT ---
  tabPanel(
    "Analyse du risque",
    sidebarLayout(
      sidebarPanel(
        width = 3,
        h4("Simulateur de risque historique"),
        selectInput(
          "risk_event", "Phénomène étudié :",
          choices  = event_types,
          selected = "AVALANCHE"
        ),
        sliderInput(
          "risk_top_n", "Nombre de départements affichés :",
          min = 5, max = 25, value = 12
        ),
        p("Classe les départements selon la fréquence historique, le nombre de victimes recensées et la saisonnalité du phénomène sélectionné.")
      ),
      mainPanel(
        width = 9,
        plotOutput("plot_risk_seasonality", height = "300px"),
        hr(),
        tableOutput("risk_table")
      )
    )
  )
)

server <- function(input, output, session) {
  filtered_data <- reactive({
    req(input$date_range)
    df <- weather_df %>%
      filter(
        date_event >= input$date_range[1],
        date_event <= input$date_range[2],
        type_event %in% input$event_types
      )
    if (input$department != "Tous les départements") {
      df <- df %>% filter(department == input$department)
    }
    if (input$casualty_filter == "casualties") {
      df <- df %>% filter(has_casualties == 1)
    } else if (input$casualty_filter == "none") {
      df <- df %>% filter(has_casualties == 0)
    }
    df
  })

  output$kpi_summary <- renderText({
    df <- filtered_data()
    paste0(
      "Événements : ", nrow(df), "
",
      "Départements : ", n_distinct(df$department), "
",
      "Blessés : ", sum(df$no_injured, na.rm = TRUE), "
",
      "Décès : ", sum(df$no_killed, na.rm = TRUE)
    )
  })

  output$weather_map <- renderLeaflet({
    df <- filtered_data()
    leaflet(df) %>%
      addProviderTiles(providers$CartoDB.Positron) %>%
      setView(lng = 2.3, lat = 46.6, zoom = 6) %>%
      addCircleMarkers(
        lng         = ~longitude,
        lat         = ~latitude,
        radius      = ~ifelse(has_casualties == 1, 7, 4),
        color       = ~event_palette(type_event),
        fillOpacity = 0.75,
        stroke      = TRUE,
        weight      = 1,
        clusterOptions = markerClusterOptions(),
        popup = ~paste0(
          "<b>", type_event, "</b><br/>",
          "Date : ", date_event, "<br/>",
          "Département : ", department, "<br/>",
          "Blessés : ", no_injured, " | Décès : ", no_killed
        )
      ) %>%
      addLegend(
        position = "bottomright",
        pal      = event_palette,
        values   = event_types,
        title    = "Type d'événement"
      )
  })

  output$plot_by_type <- renderPlot({
    filtered_data() %>%
      count(type_event, sort = TRUE) %>%
      ggplot(aes(x = reorder(type_event, n), y = n, fill = type_event)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(title = "Répartition par type d'événement", x = NULL, y = "Nombre d'événements") +
      theme_minimal(base_size = 12)
  })

  output$plot_by_year <- renderPlot({
    filtered_data() %>%
      count(year) %>%
      ggplot(aes(x = factor(year), y = n, group = 1)) +
      geom_line(color = "#2a9d8f", linewidth = 1.2) +
      geom_point(color = "#264653", size = 3) +
      labs(title = "Évolution annuelle des événements sélectionnés", x = "Année", y = "Nombre d'événements") +
      theme_minimal(base_size = 12)
  })

  output$plot_top_depts <- renderPlot({
    filtered_data() %>%
      count(department, sort = TRUE) %>%
      slice_head(n = 15) %>%
      ggplot(aes(x = reorder(department, n), y = n)) +
      geom_col(fill = "#457b9d") +
      coord_flip() +
      labs(title = "Top 15 des départements les plus touchés", x = NULL, y = "Nombre d'événements") +
      theme_minimal(base_size = 12)
  })

  output$plot_risk_seasonality <- renderPlot({
    weather_df %>%
      filter(type_event == input$risk_event) %>%
      count(month) %>%
      ggplot(aes(x = factor(month, levels = sprintf("%02d", 1:12)), y = n)) +
      geom_col(fill = "#e76f51") +
      labs(
        title = paste("Saisonnalité mensuelle —", input$risk_event),
        x     = "Mois",
        y     = "Nombre d'occurrences (2016–2022)"
      ) +
      theme_minimal(base_size = 12)
  })

  output$risk_table <- renderTable({
    weather_df %>%
      filter(type_event == input$risk_event) %>%
      group_by(department) %>%
      summarise(
        Occurrences      = n(),
        Blesses          = sum(no_injured, na.rm = TRUE),
        Deces            = sum(no_killed, na.rm = TRUE),
        Part_nationale   = paste0(round(n() / sum(weather_df$type_event == input$risk_event) * 100, 1), " %"),
        .groups          = "drop"
      ) %>%
      arrange(desc(Occurrences)) %>%
      slice_head(n = input$risk_top_n)
  })
}

shinyApp(ui = ui, server = server)
