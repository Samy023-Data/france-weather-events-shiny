packages <- c("shiny", "leaflet", "dplyr", "ggplot2")
installed <- rownames(installed.packages())
to_install <- setdiff(packages, installed)
if (length(to_install) > 0) {
  install.packages(to_install)
}
message("Tous les packages requis sont prêts.")
