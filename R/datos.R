# Resultados de la NBA publicados por SportsDataverse (origen: ESPN).
# El repositorio no incluye los datos: se descargan al ejecutar.
TEMPORADAS <- 2022:2026   # 2026 = temporada 2025-26
EQUIPOS <- c("ATL", "BKN", "BOS", "CHA", "CHI", "CLE", "DAL", "DEN", "DET", "GS",
             "HOU", "IND", "LAC", "LAL", "MEM", "MIA", "MIL", "MIN", "NO", "NY",
             "OKC", "ORL", "PHI", "PHX", "POR", "SA", "SAC", "TOR", "UTAH", "WSH")

descargar_datos <- function(carpeta = "datos") {
  dir.create(carpeta, showWarnings = FALSE)
  for (t in TEMPORADAS) {
    destino <- file.path(carpeta, sprintf("team_box_%d.csv", t))
    if (file.exists(destino)) next
    url <- sprintf(paste0("https://github.com/sportsdataverse/sportsdataverse-data/releases/",
                          "download/espn_nba_team_boxscores/team_box_%d.csv"), t)
    temporal <- paste0(destino, ".parcial")
    download.file(url, temporal, mode = "wb", quiet = TRUE)
    file.rename(temporal, destino)
  }
}

# Una fila por partido de temporada regular (season_type 2) entre franquicias NBA.
# Incluye la final de la copa de la NBA, que la fuente marca como temporada regular.
leer_partidos <- function(carpeta = "datos") {
  todo <- do.call(rbind, lapply(TEMPORADAS, function(t) {
    d <- read.csv(file.path(carpeta, sprintf("team_box_%d.csv", t)))
    d <- d[d$season_type == 2 & d$team_home_away == "home" &
           d$team_abbreviation %in% EQUIPOS & d$opponent_team_abbreviation %in% EQUIPOS, ]
    data.frame(id = d$game_id, temporada = t, fecha = as.Date(d$game_date),
               local = d$team_abbreviation, visitante = d$opponent_team_abbreviation,
               puntos_local = d$team_score, puntos_visitante = d$opponent_team_score)
  }))
  todo <- todo[order(todo$fecha, todo$id), ]
  todo$gana_local <- as.integer(todo$puntos_local > todo$puntos_visitante)
  rownames(todo) <- NULL
  todo
}
