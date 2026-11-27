# Métricas para pronósticos de dos resultados. y = 1 si gana el local.
acierto <- function(p, y) mean((p >= 0.5) == (y == 1))
brier <- function(p, y) mean((p - y)^2)
log_perdida <- function(p, y) -mean(y * log(p) + (1 - y) * log(1 - p))
resumir <- function(p, y)
  data.frame(partidos = length(y), acierto = acierto(p, y), brier = brier(p, y),
             log_perdida = log_perdida(p, y))
