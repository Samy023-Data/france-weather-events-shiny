# Météo Extrême France (2016–2022) — Application Web Interactive R Shiny & Leaflet

Application web interactive en **R (`Shiny` + `Leaflet` + `ggplot2` + `dplyr`)** permettant d'explorer, cartographier et analyser **7 916 événements météorologiques extrêmes** recensés en France métropolitaine entre **janvier 2016 et décembre 2022**.

> **Modernisation technique :** le projet a été entièrement refactorisé en une application autonome `app.R` s'appuyant uniquement sur des packages CRAN maintenus, et le jeu de données brut a été nettoyé (encodage UTF-8, dates ISO, correction des coordonnées mal formatées du type `5..067`).

---

## 1. Fonctionnalités de l'application (`app.R`)

1. **Onglet *Carte interactive*** :
   - Carte **Leaflet** interactive avec clustering dynamique des marqueurs, code couleur par phénomène et popups détaillés (date, département, blessés, décès).
   - Filtres combinables : plage de dates, types d'événements (`WIND`, `HAIL`, `PRECIP`, `LIGHTNING`, `TORNADO`, `DEVIL`, `AVALANCHE`, `SNOW`), département (96 départements couverts) et filtre victimes.
   - Compteurs KPI réactifs en temps réel.
2. **Onglet *Tendances & Statistiques*** :
   - Distribution par type d'événement, évolution annuelle (2016–2022) et Top 15 des départements les plus exposés.
3. **Onglet *Analyse du risque*** :
   - Profil mensuel de saisonnalité par phénomène (pic hivernal des avalanches, pic estival de la grêle/foudre) et classement des départements à plus fort risque historique.

---

## 2. Chiffres clés du jeu de données (`data/weather_events_france.csv`)

- **Volume :** `7 916` événements géolocalisés sur **96 départements** (100 % des coordonnées validées en France métropolitaine).
- **Période :** du `11 janvier 2016` au `5 décembre 2022`.
- **Principaux phénomènes :** Vents violents (`5 238`), Grêle (`1 328`), Précipitations intenses (`862`), Foudre (`247`), Tornades (`155`), Avalanches (`32`).
- **Bilan humain recensé :** `97` blessés et `65` décès.
- **Top 5 des départements les plus touchés :** Aude (`459`), Haute-Corse (`456`), Var (`333`), Morbihan (`297`), Alpes-Maritimes (`254`).

---

## 3. Structure du dépôt

```text
france-weather-events-shiny/
├── .github/workflows/ci.yml        # CI GitHub Actions (contrôle qualité CSV & intégrité app.R)
├── app.R                           # Application Shiny complète (UI + Server)
├── install_packages.R              # Script d'installation des 4 packages CRAN requis
├── data/
│   └── weather_events_france.csv   # Données nettoyées (7 916 lignes, UTF-8, dates ISO)
├── src/
│   └── audit_weather_data.py       # Script d'audit rapide Python
├── tests/
│   └── test_weather_data.py        # Tests unitaires sur le dataset et app.R
├── .gitignore
└── README.md
```

## 4. Lancement en local

```r
# 1. Installer les dépendances (shiny, leaflet, dplyr, ggplot2)
source("install_packages.R")

# 2. Lancer l'application interactive
shiny::runApp("app.R")
```
