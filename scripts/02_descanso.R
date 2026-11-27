source("R/datos.R"); source("R/modelo.R"); source("R/metricas.R")
descargar_datos()
dir.create("salidas", showWarnings = FALSE)
v <- read.csv("salidas/validacion_2022-23.csv"); mejor <- v[which.min(v$log_perdida), ]
r <- elo_nba(leer_partidos(), mejor$k, mejor$localia, mejor$regresion, mejor$usar_margen)
r <- agregar_descanso(r)

# Porcentaje de victorias locales según quién llega con partido el día anterior.
situacion <- with(r, ifelse(b2b_local & b2b_visitante, "Ambos jugaron ayer",
            ifelse(b2b_local == 1, "Solo el local jugó ayer",
            ifelse(b2b_visitante == 1, "Solo el visitante jugó ayer", "Ninguno jugó ayer"))))
tabla <- data.frame(situacion = names(table(situacion)),
  partidos = as.vector(table(situacion)),
  gana_local = as.vector(tapply(r$gana_local, situacion, mean)),
  esperado_elo = as.vector(tapply(r$p_local, situacion, mean)))
write.csv(tabla, "salidas/descanso.csv", row.names = FALSE)
print(tabla, digits = 3, row.names = FALSE)

# ¿El descanso agrega información al Elo? Ajuste en 2022-23 a 2024-25, prueba en 2025-26.
r$logit_elo <- qlogis(r$p_local)
entrena <- r[r$temporada %in% 2023:2025, ]; prueba <- r[r$temporada == 2026, ]
solo <- glm(gana_local ~ logit_elo, binomial, entrena)
con <- glm(gana_local ~ logit_elo + b2b_local + b2b_visitante, binomial, entrena)
s <- summary(con)$coefficients
coef_tabla <- data.frame(termino = rownames(s), coeficiente = s[, 1], error = s[, 2],
                         li_95 = s[, 1] - 1.96 * s[, 2], ls_95 = s[, 1] + 1.96 * s[, 2],
                         valor_p = s[, 4], row.names = NULL)
write.csv(coef_tabla, "salidas/descanso_coeficientes.csv", row.names = FALSE)
print(coef_tabla, digits = 3, row.names = FALSE)
comparacion <- rbind(
  cbind(modelo = "Elo recalibrado", resumir(predict(solo, prueba, type = "response"), prueba$gana_local)),
  cbind(modelo = "Elo + descanso", resumir(predict(con, prueba, type = "response"), prueba$gana_local)))
write.csv(comparacion, "salidas/descanso_prueba_2025-26.csv", row.names = FALSE)
print(comparacion, digits = 4, row.names = FALSE)
