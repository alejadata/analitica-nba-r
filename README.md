# Analítica NBA en R: rating Elo y efecto del descanso

Dos preguntas: ¿cuánto se puede anticipar un partido de la NBA con un rating Elo? y ¿pesa jugar dos días seguidos?

## Resultado principal

En 3.693 partidos de temporada regular (2023-24 a 2025-26) el modelo acertó el ganador en el **66,9 %** de los casos. Pronosticar con la ventaja de local histórica acertó el 54,7 %.

| Temporada | Pronóstico | Partidos | Acierto | Brier | Log-pérdida |
|---|---|---|---|---|---|
| 2023-24 | Modelo Elo | 1.231 | 65,2 % | 0,214 | 0,615 |
| 2023-24 | Ventaja local histórica | 1.231 | 54,3 % | 0,248 | 0,690 |
| 2024-25 | Modelo Elo | 1.231 | 66,5 % | 0,212 | 0,612 |
| 2024-25 | Ventaja local histórica | 1.231 | 54,3 % | 0,248 | 0,690 |
| 2025-26 | Modelo Elo | 1.231 | 69,0 % | 0,206 | 0,599 |
| 2025-26 | Ventaja local histórica | 1.231 | 55,5 % | 0,247 | 0,687 |
| Las tres | Modelo Elo | 3.693 | 66,9 % | 0,211 | 0,609 |
| Las tres | Ventaja local histórica | 3.693 | 54,7 % | 0,248 | 0,689 |

En Brier y log-pérdida, un número menor es mejor.

## Calibración

![Calibración del modelo Elo](salidas/calibracion.png)

Cuando el modelo dio menos de 50 % al local (1.203 partidos), pronosticó en promedio 37,8 % y el local ganó el 31,3 %: en ese tramo sobrestima al equipo de casa.

## Descanso

| Situación | Partidos (2021-22 a 2025-26) | Ganó el local | Esperado por Elo |
|---|---|---|---|
| Ambos jugaron ayer | 299 | 55,5 % | 56,8 % |
| Ninguno jugó ayer | 4.315 | 55,9 % | 57,9 % |
| Solo el local jugó ayer | 679 | 45,9 % | 58,0 % |
| Solo el visitante jugó ayer | 860 | 60,0 % | 57,2 % |

En una regresión logística sobre 2022-23 a 2024-25, que parte de la probabilidad del Elo, jugar el día anterior se asocia con menos victorias del equipo que lo hace (coeficiente del local -0,36, intervalo 95 % de -0,55 a -0,17; del visitante, a favor del local, 0,41, de 0,22 a 0,59).

Al probarlo en 2025-26, agregar el descanso **no mejoró** el pronóstico:

| Modelo | Acierto | Brier | Log-pérdida |
|---|---|---|---|
| Elo recalibrado | 69,4 % | 0,2042 | 0,5954 |
| Elo + descanso | 69,2 % | 0,2051 | 0,5967 |

## Diez mejores ratings al cierre de la temporada regular 2025-26

| Posición | Equipo | Rating |
|---|---|---|
| 1 | SA | 1706 |
| 2 | OKC | 1690 |
| 3 | BOS | 1672 |
| 4 | DET | 1669 |
| 5 | DEN | 1638 |
| 6 | NY | 1628 |
| 7 | CHA | 1624 |
| 8 | CLE | 1602 |
| 9 | HOU | 1599 |
| 10 | LAL | 1585 |

## Método

- Elo con actualización según el margen de victoria y regreso parcial a 1500 entre temporadas.
- 2021-22 inicia los ratings. Los parámetros se eligieron con 2022-23: `k = 15`, ventaja de local `60`, regresión `0,45`.
- Cada probabilidad se calcula antes de conocer el resultado del partido.

## Cómo ejecutarlo

Necesitas R 4.2 o posterior, sin paquetes adicionales. Desde la carpeta del repositorio:

```bash
Rscript tests/pruebas.R
Rscript scripts/01_backtest.R
Rscript scripts/02_descanso.R
```

## Datos

Marcadores por equipo publicados por [SportsDataverse](https://github.com/sportsdataverse/sportsdataverse-data), con origen en ESPN. El repositorio no los incluye: se descargan al ejecutar y se rigen por las condiciones de sus fuentes. Si la fuente corrige datos, las cifras pueden variar un poco.

## Limitaciones

- No considera lesiones, descanso programado de jugadores, viajes ni alineaciones.
- Los partidos en sede neutral se tratan como de local.
- Incluye la final de la copa de la NBA, que la fuente marca como temporada regular.
- Es un ejercicio estadístico, no una recomendación de apuestas.

## Autoría

Proyecto de Alejandra González, analista de datos y estadística. Más sobre mi trabajo: [alejadata.pro](https://alejadata.pro/).

## Más analítica deportiva

- [Fútbol: modelo de goles Dixon-Coles](https://github.com/alejadata/analitica-futbol-r)
- [Modelo de pronósticos y medición de aciertos](https://github.com/alejadata/pronosticos-y-aciertos-r)
- [Béisbol MLB: expectativa pitagórica](https://github.com/alejadata/analitica-beisbol-mlb-r)
