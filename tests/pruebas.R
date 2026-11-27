source("R/datos.R"); source("R/modelo.R"); source("R/metricas.R")
descargar_datos()
p <- leer_partidos()
# Datos: 30 equipos, sin partidos repetidos, sin empates y temporadas completas.
stopifnot(setequal(c(p$local, p$visitante), EQUIPOS), !anyDuplicated(p$id),
          p$puntos_local != p$puntos_visitante,
          table(p$temporada) %in% c(1230, 1231))
for (t in TEMPORADAS) {
  s <- p[p$temporada == t, ]
  stopifnot(table(c(s$local, s$visitante)) %in% c(82, 83))
}
# Métricas.
stopifnot(brier(c(1, 0), c(1, 0)) == 0, acierto(c(0.8, 0.3), c(1, 0)) == 1,
          abs(log_perdida(0.5, 1) - log(2)) < 1e-12)
# Elo: suma constante, probabilidades válidas y sin fuga de información.
r <- elo_nba(p)
stopifnot(abs(sum(attr(r, "ratings")) - 30 * 1500) < 1e-6, r$p_local > 0, r$p_local < 1)
alterado <- p; f <- alterado$fecha >= as.Date("2025-01-01")
alterado$gana_local[f] <- 1L - alterado$gana_local[f]
a <- elo_nba(alterado)
primero <- which(f)[1]
stopifnot(identical(r$p_local[seq_len(primero)], a$p_local[seq_len(primero)]))
# Descanso: comprobación con un calendario pequeño.
mini <- data.frame(temporada = 1, fecha = as.Date("2030-01-01") + c(0, 1, 3),
                   local = c("A", "B", "A"), visitante = c("B", "C", "C"))
m <- agregar_descanso(mini)
stopifnot(identical(m$b2b_local, c(0L, 1L, 0L)), identical(m$b2b_visitante, c(0L, 0L, 0L)),
          identical(m$descanso_local, c(NA, 1, 3)), identical(m$descanso_visitante, c(NA, NA, 2)))
cat("Todas las pruebas pasaron.\n")
