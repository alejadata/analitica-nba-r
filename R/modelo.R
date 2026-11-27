# Rating Elo para la NBA.
#   p(gana local) = 1 / (1 + 10^(-(rating_local + localia - rating_visitante) / 400))
# Entre temporadas cada rating regresa una fracción hacia 1500.
# El margen de victoria puede amplificar la actualización.
elo_nba <- function(partidos, k = 20, localia = 70, regresion = 0.25, usar_margen = TRUE) {
  equipos <- sort(unique(c(partidos$local, partidos$visitante)))
  r <- setNames(rep(1500, length(equipos)), equipos)
  p <- numeric(nrow(partidos))
  actual <- partidos$temporada[1]
  for (i in seq_len(nrow(partidos))) {
    if (partidos$temporada[i] != actual) {
      r <- r + regresion * (1500 - r); actual <- partidos$temporada[i]
    }
    l <- partidos$local[i]; v <- partidos$visitante[i]
    dif <- r[[l]] + localia - r[[v]]
    p[i] <- 1 / (1 + 10^(-dif / 400))     # probabilidad ANTES de jugar
    gana <- partidos$gana_local[i]
    factor <- 1
    if (usar_margen) {
      margen <- abs(partidos$puntos_local[i] - partidos$puntos_visitante[i])
      dif_ganador <- if (gana == 1) dif else -dif
      factor <- (margen + 3)^0.8 / (7.5 + 0.006 * dif_ganador)
    }
    cambio <- k * factor * (gana - p[i])
    r[[l]] <- r[[l]] + cambio; r[[v]] <- r[[v]] - cambio
  }
  partidos$p_local <- p
  attr(partidos, "ratings") <- sort(r, decreasing = TRUE)
  partidos
}

# Días desde el partido anterior de cada equipo dentro de la temporada.
# b2b = 1 cuando el equipo jugó el día anterior.
agregar_descanso <- function(partidos) {
  largo <- data.frame(fila = rep(seq_len(nrow(partidos)), 2),
                      lado = rep(c("local", "visitante"), each = nrow(partidos)),
                      equipo = c(partidos$local, partidos$visitante),
                      temporada = rep(partidos$temporada, 2), fecha = rep(partidos$fecha, 2))
  largo <- largo[order(largo$equipo, largo$temporada, largo$fecha), ]
  clave <- paste(largo$equipo, largo$temporada)
  anterior <- c(as.Date(NA), head(largo$fecha, -1))
  anterior[!duplicated(clave)] <- NA
  largo$descanso <- as.numeric(largo$fecha - anterior)
  for (lado in c("local", "visitante")) {
    s <- largo[largo$lado == lado, ]
    d <- s$descanso[order(s$fila)]
    partidos[[paste0("descanso_", lado)]] <- d
    partidos[[paste0("b2b_", lado)]] <- as.integer(!is.na(d) & d == 1)
  }
  partidos
}
