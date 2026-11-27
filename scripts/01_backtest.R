source("R/datos.R"); source("R/modelo.R"); source("R/metricas.R")
descargar_datos()
partidos <- leer_partidos()
dir.create("salidas", showWarnings = FALSE)
cat("Partidos por temporada:\n"); print(table(partidos$temporada))

# 1) 2021-22 calienta los ratings y 2022-23 sirve para elegir los parámetros.
validacion <- partidos[partidos$temporada <= 2023, ]
rejilla <- expand.grid(k = c(2, 4, 6, 10, 15, 20, 30), localia = c(40, 60, 80, 100),
                       regresion = c(0, 0.15, 0.3, 0.45, 0.6), usar_margen = c(TRUE, FALSE))
rejilla$log_perdida <- mapply(function(k, h, g, m) {
  r <- elo_nba(validacion, k, h, g, m)
  i <- r$temporada == 2023
  log_perdida(r$p_local[i], r$gana_local[i])
}, rejilla$k, rejilla$localia, rejilla$regresion, rejilla$usar_margen)
mejor <- rejilla[which.min(rejilla$log_perdida), ]
write.csv(rejilla, "salidas/validacion_2022-23.csv", row.names = FALSE)
cat("Parámetros elegidos:\n"); print(mejor, row.names = FALSE)

# 2) Prueba en 2023-24, 2024-25 y 2025-26.
r <- elo_nba(partidos, mejor$k, mejor$localia, mejor$regresion, mejor$usar_margen)
tabla <- do.call(rbind, lapply(c(2024, 2025, 2026), function(t) {
  i <- r$temporada == t
  base <- mean(r$gana_local[r$temporada < t])
  nombre <- sprintf("%d-%02d", t - 1, t %% 100)
  rbind(cbind(temporada = nombre, pronostico = "Modelo Elo",
              resumir(r$p_local[i], r$gana_local[i])),
        cbind(temporada = nombre, pronostico = "Ventaja local histórica",
              resumir(rep(base, sum(i)), r$gana_local[i])))
}))
i <- r$temporada >= 2024
base <- vapply(r$temporada[i], function(t) mean(r$gana_local[r$temporada < t]), 0)
tabla <- rbind(tabla,
  cbind(temporada = "Las tres", pronostico = "Modelo Elo",
        resumir(r$p_local[i], r$gana_local[i])),
  cbind(temporada = "Las tres", pronostico = "Ventaja local histórica",
        resumir(base, r$gana_local[i])))
write.csv(tabla, "salidas/resumen_aciertos.csv", row.names = FALSE)
print(tabla, digits = 4, row.names = FALSE)

# 3) Calibración en las temporadas de prueba.
grupo <- cut(r$p_local[i], seq(0, 1, 0.1), include.lowest = TRUE)
cal <- data.frame(intervalo = levels(grupo), partidos = as.vector(table(grupo)),
  probabilidad_media = as.vector(tapply(r$p_local[i], grupo, mean)),
  frecuencia_observada = as.vector(tapply(r$gana_local[i], grupo, mean)))
cal <- cal[cal$partidos > 0, ]
write.csv(cal, "salidas/calibracion.csv", row.names = FALSE)
print(cal, digits = 3, row.names = FALSE)
png("salidas/calibracion.png", width = 1100, height = 1000, res = 150)
par(mar = c(4.5, 4.5, 2, 1))
plot(c(0, 1), c(0, 1), type = "l", lty = 2, col = "grey60", main = "Calibración del modelo Elo",
     xlab = "Probabilidad pronosticada de victoria local", ylab = "Frecuencia observada")
ic <- 1.96 * sqrt(cal$frecuencia_observada * (1 - cal$frecuencia_observada) / cal$partidos)
segments(cal$probabilidad_media, cal$frecuencia_observada - ic,
         cal$probabilidad_media, cal$frecuencia_observada + ic, col = "#0072B2")
points(cal$probabilidad_media, cal$frecuencia_observada, pch = 16, col = "#0072B2")
text(cal$probabilidad_media, cal$frecuencia_observada, cal$partidos, pos = 4, cex = 0.65)
invisible(dev.off())

# 4) Ratings al cierre de la última temporada regular descargada.
fin <- attr(r, "ratings")
ratings <- data.frame(posicion = seq_along(fin), equipo = names(fin), rating = round(unname(fin)))
write.csv(ratings, "salidas/ratings_2025-26.csv", row.names = FALSE)
print(head(ratings, 10), row.names = FALSE)
