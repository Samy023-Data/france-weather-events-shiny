# Météo Extrême France (2016–2022) — Application Web Interactive R Shiny & Leaflet

<!-- PORTFOLIO-HIGHLIGHTS:START -->
[![CI](https://github.com/Samy023-Data/france-weather-events-shiny/actions/workflows/ci.yml/badge.svg)](https://github.com/Samy023-Data/france-weather-events-shiny/actions/workflows/ci.yml) ![R](https://img.shields.io/badge/R-Shiny%20%2B%20Leaflet-276DC3?logo=r&logoColor=white) ![Python](https://img.shields.io/badge/Audit%20Data-Python%20%2F%20Pytest-3776AB?logo=python&logoColor=white)

## Chiffres clés (France métropolitaine, 2016–2022)

| Indicateur | Valeur mesurée |
|---|---|
| **Volume géolocalisé nettoyé** | **7 916 événements extrêmes** sur **96 départements** |
| **Phénomène le plus fréquent** | **Vents violents (`WIND`)** : **5 238 événements** (**66,2 %**), suivis de la grêle (`HAIL`, 1 328) et des précipitations extrêmes (`PRECIP`, 862) |
| **Année record** | **2022** avec **1 659 événements** recensés |
| **Département le plus touché** | **Aude** (**459 événements**) |
| **Bilan humain recensé** | **97 blessés** et **65 décès** sur la période |

## Aperçu visuel (Cartographie & Tendances)

![Cartographie des 7 916 événements météorologiques extrêmes en France](images/carte_evenements_france.png)

> **Ce que ce graphique prouve :** Après nettoyage des coordonnées corrompues (`5..067`), l'ensemble des **7 916 événements** se projette proprement sur la France métropolitaine et la Corse, révélant des couloirs climatiques nets (vents côtiers/méditerranéens, axes orageux et grêle du Sud-Ouest au Nord-Est). **Conclusion :** La cartographie permet d'identifier immédiatement les zones à forte récurrence pour le dimensionnement du risque météo.

![Tendances annuelles et répartition par phénomène météo](images/tendances_meteo_france.png)

> **Ce que ce graphique prouve :** Le suivi pluriannuel met en évidence la variabilité interannuelle (pic historique en **2022** avec **1 659 événements**) et la forte asymétrie entre phénomènes. **Conclusion :** Les **vents violents (`WIND`, 66,2 %)** et la **grêle (`HAIL`, 16,8 %)** concentrent à eux seuls plus de **83 %** des incidents recensés, guidant les filtres prioritaires de l'application R Shiny.
<!-- PORTFOLIO-HIGHLIGHTS:END -->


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
