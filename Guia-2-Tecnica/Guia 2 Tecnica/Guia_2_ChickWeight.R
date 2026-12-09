# GUIA 2 - Actividad 2.4.2
# Aprendiz: Mario Alexander Perez Sandoval
# Ficha: 3533558
# Analisis exploratorio de datos - ChickWeight

data("ChickWeight")

pollitos <- data.frame(ChickWeight)

View(pollitos)



#----------------------------------------
# FASE 1: Conocer los datos
#----------------------------------------

head(pollitos)
tail(pollitos)
dim(pollitos)
str(pollitos)
summary(pollitos)

# Cantidad de pollitos al inicio por dieta

table(pollitos$Diet[pollitos$Time == 0])

# Pregunta guia:
# Que dieta genera mayor crecimiento al finalizar
# las tres semanas?

# Justificacion:
# Queremos identificar que dieta produce mayor
# crecimiento y que tan uniformes son los resultados.



# Interpretacion de la fase 1
# Cada fila representa una medicion de peso en gramos de un pollito en un dia. weight y Time son numericas; Chick es factor ordenado y Diet es factor. Hay 578 filas y 50 pollitos: 20, 10, 10 y 10 por dieta.

#----------------------------------------
# FASE 2: Calidad y limpieza
#----------------------------------------

# Valores faltantes

colSums(is.na(pollitos))

# Registros duplicados

sum(duplicated(pollitos))

# Cantidad de mediciones por pollito

mediciones <- table(pollitos$Chick)

mediciones

# Identificar pollitos completos

completos <- names(mediciones[mediciones == 12])

# Crear base de pollitos completos

pl <- pollitos[pollitos$Chick %in% completos, ]

# Crear base del dia 21

d21 <- pl[pl$Time == 21, ]

# Comparar identificadores

setequal(completos, as.character(d21$Chick))

# Pollitos excluidos

excluidos <- names(mediciones[mediciones < 12])

excluidos

# Porcentaje de filas eliminadas

round((1-nrow(pl)/nrow(pollitos))*100, 2)

# Porcentaje de pollitos excluidos

round(length(excluidos)/length(mediciones)*100, 2)

# Comparacion por dieta

table(pollitos$Diet[pollitos$Time == 0])

table(d21$Diet)

# Crear una fila por pollito completo

por_pollito <- d21[, c("Chick", "Diet")]

# Asignar correctamente los pesos por identificador

for (dia in c(0, 10, 21)) {
  datos_dia <- pl[pl$Time == dia, ]
  por_pollito[[paste0("peso", dia)]] <-
    datos_dia$weight[match(por_pollito$Chick,
                           datos_dia$Chick)]
}

por_pollito$ganancia <- por_pollito$peso21 -
  por_pollito$peso0

View(por_pollito)



# Interpretacion de la fase 2
# Se conservan 45 pollitos con 12 mediciones (540 filas). Se excluyen 5 pollitos (10%) y 38 filas (6.57%). La dieta 1 pierde 4 individuos y la 4 pierde 1; las dietas 2 y 3 conservan todos. El filtro permite comparar trayectorias completas, pero puede introducir sesgo.

#----------------------------------------
# FASE 3: Resumen estadistico numerico
#----------------------------------------

peso <- pl$weight

resumen_peso <- data.frame(
  n = length(peso),
  media = mean(peso),
  mediana = median(peso),
  desviacion = sd(peso),
  CV = sd(peso)/mean(peso)*100,
  minimo = min(peso),
  Q1 = quantile(peso, 0.25),
  Q3 = quantile(peso, 0.75),
  maximo = max(peso),
  IQR = IQR(peso)
)

round(resumen_peso, 2)

View(resumen_peso)

# Dias de medicion

sort(unique(pl$Time))



# Estadisticas por dieta

resumen_dietas <- data.frame(
  n = tapply(d21$weight, d21$Diet, length),
  media = tapply(d21$weight, d21$Diet, mean),
  mediana = tapply(d21$weight, d21$Diet, median),
  desviacion = tapply(d21$weight, d21$Diet, sd)
)

# Coeficiente de variacion

resumen_dietas$CV <-
  resumen_dietas$desviacion /
  resumen_dietas$media * 100

# Diferencia respecto a la dieta 1

resumen_dietas$diferencia_gramos <-
  resumen_dietas$media - resumen_dietas$media[1]

resumen_dietas$diferencia_porcentual <-
  resumen_dietas$diferencia_gramos /
  resumen_dietas$media[1] * 100

round(resumen_dietas, 2)

View(resumen_dietas)




# Interpretacion de la fase 3
# Al dia 21, las medias por dieta son 177.75, 214.70, 270.30 y 238.56 gramos. La dieta 3 supera la dieta 1 en 92.55 g (52.07%). La dieta 4 tiene el menor CV (18.17%), frente a 26.50% de la dieta 3; mayor peso no equivale a mayor homogeneidad.

#----------------------------------------
# FASE 4: Analisis univariado
#----------------------------------------

hist(pl$weight,
     probability = TRUE,
     col = "lightblue",
     main = "Distribucion del peso",
     xlab = "Peso en gramos",
     ylab = "Densidad")

# Curva de densidad

lines(density(pl$weight), col = "blue")

# Media y mediana

abline(v = mean(pl$weight),
       col = "red", lwd = 2)

abline(v = median(pl$weight),
       col = "green", lwd = 2)

legend("topright",
       legend = c("Media", "Mediana"),
       col = c("red", "green"),
       lwd = 2)




# Histogramas por dieta

par(mfrow = c(2, 2))

for (dieta in levels(d21$Diet)) {
  
  hist(d21$weight[d21$Diet == dieta],
       breaks = seq(0, 400, 50),
       xlim = c(0, 400),
       ylim = c(0, 20),
       col = "skyblue",
       main = paste("Dieta", dieta),
       xlab = "Peso en gramos",
       ylab = "Frecuencia")
}

par(mfrow = c(1, 1))




# Pollitos iniciales y completos

inicio <- table(pollitos$Diet[pollitos$Time == 0])

final <- table(d21$Diet)




comparacion_dietas <- rbind(inicio, final)

comparacion_dietas

barras <- barplot(comparacion_dietas,
                  beside = TRUE,
                  col = c("skyblue", "orange"),
                  main = "Pollitos iniciales y completos",
                  xlab = "Dieta",
                  ylab = "Cantidad de pollitos",
                  ylim = c(0, 25))

text(barras, comparacion_dietas,
     labels = comparacion_dietas, pos = 3)

legend("topright",
       legend = c("Iniciales", "Completos"),
       fill = c("skyblue", "orange"))
# Evaluar normalidad del peso al dia 21

qqnorm(d21$weight,
       main = "Grafico Q-Q del peso al dia 21",
       pch = 19,
       col = "blue")

qqline(d21$weight,
       col = "red", lwd = 2)
# CV para los dias 0, 10 y 21

for (dia in c(0, 10, 21)) {
  
  peso_dia <- pl$weight[pl$Time == dia]
  
  CV <- sd(peso_dia)/mean(peso_dia)*100
  
  cat("Dia:", dia,
      "CV:", round(CV, 2), "%\n")
  
  
  
}



boxplot(weight ~ Time,
        data = pl,
        col = "lightblue",
        main = "Evolucion del peso por dia",
        xlab = "Edad en dias",
        ylab = "Peso en gramos")




# Interpretacion de la fase 4
# El histograma global muestra asimetria positiva al mezclar edades. Los histogramas del dia 21 muestran mayor peso en dieta 3. Las barras muestran 16, 10, 10 y 9 pollitos completos. El Q-Q global sigue aproximadamente la recta, pero no demuestra normalidad por dieta. Los boxplots muestran mayor dispersion absoluta con la edad; el CV permite evaluar dispersion relativa.

#----------------------------------------
# FASE 5: Valores atipicos
#----------------------------------------

atipicos <- function(x) {
  
  Q1 <- quantile(x, 0.25, na.rm = TRUE)
  Q3 <- quantile(x, 0.75, na.rm = TRUE)
  rango <- IQR(x, na.rm = TRUE)
  
  inferior <- Q1 - 1.5 * rango
  superior <- Q3 + 1.5 * rango
  
  x < inferior | x > superior
}

# Cantidad de atipicos globales

sum(atipicos(d21$weight))

# Identificar los pollitos atipicos

d21[atipicos(d21$weight), ]

# Valores atipicos por dieta

for (dieta in levels(d21$Diet)) {
  
  grupo <- d21[d21$Diet == dieta, ]
  
  cat("Dieta:", dieta,
      "Atipicos:", sum(atipicos(grupo$weight)), "\n")
  
  print(grupo[atipicos(grupo$weight), ])
}



boxplot(weight ~ Diet,
        data = d21,
        col = c("skyblue", "green",
                "orange", "pink"),
        main = "Valores atipicos por dieta",
        xlab = "Dieta",
        ylab = "Peso en gramos",
        outcol = "red")

# Los valores extremos pueden representar
# diferencias biologicas entre los pollitos.
# No necesariamente son errores de medicion.
# La regla de Tukey tiene limitaciones cuando
# los grupos contienen pocos individuos.



# Interpretacion de la fase 5
# Las capturas muestran ausencia de atipicos por dieta segun Tukey. Los grupos pequenos limitan la sensibilidad de la regla; se conservan los pesos sin evidencia de error.

#----------------------------------------
# FASE 6: Analisis bivariado
#----------------------------------------

colores <- c("blue", "green", "orange", "red")

plot(pl$Time, pl$weight,
     col = colores[pl$Diet],
     pch = 19,
     main = "Relacion entre edad y peso",
     xlab = "Edad en dias",
     ylab = "Peso en gramos")

# Recta de tendencia

abline(lm(weight ~ Time, data = pl),
       col = "black", lwd = 2)

legend("topleft",
       legend = paste("Dieta", 1:4),
       col = colores,
       pch = 19)

# Coeficiente de correlacion

cor(pl$Time, pl$weight)

# Las mediciones de cada pollito se repiten.
# La correlacion es descriptiva y no constituye
# una prueba estadistica de independencia.



variables_peso <- por_pollito[, c("peso0",
                                  "peso10",
                                  "peso21",
                                  "ganancia")]

pairs(variables_peso,
      col = colores[por_pollito$Diet],
      pch = 19,
      main = "Matriz de dispersion del peso")


correlaciones <- cor(variables_peso)

round(correlaciones, 2)


image(1:4, 1:4, correlaciones,
      col = colorRampPalette(
        c("blue", "white", "red"))(100),
      zlim = c(-1, 1),
      axes = FALSE,
      xlab = "",
      ylab = "",
      main = "Mapa de correlaciones del peso")

axis(1, at = 1:4,
     labels = names(variables_peso))

axis(2, at = 1:4,
     labels = names(variables_peso))

for (i in 1:4) {
  for (j in 1:4) {
    text(i, j, round(correlaciones[i, j], 2))
  }
}

# La ganancia total depende matematicamente
# del peso final y del peso inicial.



# Interpretacion de la fase 6
# La relacion edad-peso es positiva y fuerte, con dispersion creciente. El peso del dia 10 se relaciona con el final (r cercano a 0.69); el peso inicial muestra asociacion debil y negativa con el final (cerca de -0.30). La ganancia tiene correlacion casi perfecta con el peso final por su definicion. Las mediciones repetidas no son independientes.

#----------------------------------------
# FASE 7: Analisis multivariado
#----------------------------------------

crecimiento <- aggregate(weight ~ Time + Diet,
                         data = pl, FUN = mean)

View(crecimiento)

# Grafico de crecimiento

plot(0, 0,
     type = "n",
     xlim = c(0, 21),
     ylim = c(0, max(crecimiento$weight)),
     main = "Crecimiento promedio por dieta",
     xlab = "Edad en dias",
     ylab = "Peso promedio en gramos")

for (dieta in 1:4) {
  
  grupo <- crecimiento[crecimiento$Diet == dieta, ]
  
  lines(grupo$Time, grupo$weight,
        type = "b",
        col = colores[dieta],
        lwd = 2, pch = 19)
}

legend("topleft",
       legend = paste("Dieta", 1:4),
       col = colores,
       lwd = 2, pch = 19)



# Tabla de pesos promedio por dia y dieta

tabla_crecimiento <- tapply(pl$weight,
                            list(pl$Time, pl$Diet),
                            mean)

round(tabla_crecimiento, 2)

# Comparar con la dieta 1

diferencias <- sweep(tabla_crecimiento, 1,
                     tabla_crecimiento[, 1], "/")

diferencias <- (diferencias - 1)*100

round(diferencias, 2)

# Identificar cuando la diferencia supera el 10%

for (dieta in 2:4) {
  
  dias <- rownames(diferencias)[
    abs(diferencias[, dieta]) > 10]
  
  cat("Dieta:", dieta,
      "Primer dia:", head(dias, 1), "\n")
}

# Se utiliza el 10% como criterio descriptivo
# para identificar diferencias de crecimiento.



# Crear tabla para el PCA

datos_pca <- por_pollito[, c("Chick", "Diet")]

for (dia in c(0, 8, 14, 21)) {
  
  grupo <- pl[pl$Time == dia, ]
  
  datos_pca[[paste0("peso", dia)]] <-
    grupo$weight[match(datos_pca$Chick,
                       grupo$Chick)]
}

View(datos_pca)

# Ejecutar PCA

pca <- prcomp(datos_pca[, 3:6],
              scale. = TRUE)

summary(pca)

# Cargas de los componentes

round(pca$rotation, 3)

# Varianza explicada

varianza <- pca$sdev^2 / sum(pca$sdev^2)*100

round(varianza, 2)

sum(varianza[1:2])



plot(pca$x[, 1], pca$x[, 2],
     col = colores[datos_pca$Diet],
     pch = 19,
     main = "PCA del crecimiento de pollitos",
     xlab = "PC1",
     ylab = "PC2")

legend("topright",
       legend = paste("Dieta", 1:4),
       col = colores,
       pch = 19)

# Estandarizamos los pesos porque presentan
# diferentes niveles de variabilidad.
# No incluimos la ganancia porque depende
# directamente del peso inicial y final.



# Interpretacion de la fase 7
# Las curvas empiezan con pesos similares y se separan durante el crecimiento. El criterio de 10% es descriptivo, no una prueba de significancia. La dieta 3 termina con mayor peso. El PCA muestra solapamiento entre dietas; las cargas de los pesos posteriores permiten interpretar crecimiento y las del peso inicial ayudan a distinguir el punto de partida.

#----------------------------------------
# FASE 8: Analisis de sensibilidad
#----------------------------------------

comparacion <- data.frame(
  original = tapply(pollitos$weight,
                    pollitos$Diet, mean),
  limpia = tapply(pl$weight,
                  pl$Diet, mean)
)

comparacion$diferencia_porcentual <-
  (comparacion$limpia - comparacion$original) /
  comparacion$original * 100

round(comparacion, 2)

View(comparacion)


for (dia in c(10, 20)) {
  
  original_dia <- pollitos[pollitos$Time == dia, ]
  limpio_dia <- pl[pl$Time == dia, ]
  
  tabla <- data.frame(
    original = tapply(original_dia$weight,
                      original_dia$Diet, mean),
    limpia = tapply(limpio_dia$weight,
                    limpio_dia$Diet, mean)
  )
  
  tabla$diferencia_porcentual <-
    (tabla$limpia - tabla$original) /
    tabla$original * 100
  
  cat("Dia:", dia, "\n")
  
  print(round(tabla, 2))
}

# Comparar solamente el dia 21 no permite
# evaluar el efecto de excluir pollitos que
# abandonaron antes de finalizar el estudio.



for (id in excluidos) {
  
  grupo <- pollitos[pollitos$Chick == id, ]
  
  ultimo <- grupo[which.max(grupo$Time), ]
  
  promedio <- mean(pollitos$weight[
    pollitos$Diet == ultimo$Diet &
      pollitos$Time == ultimo$Time
  ])
  
  cat("Pollito:", id,
      "Dieta:", as.character(ultimo$Diet),
      "Ultimo dia:", ultimo$Time,
      "Peso:", ultimo$weight,
      "Promedio dieta:", round(promedio, 2),
      "Diferencia:", round(ultimo$weight -
                             promedio, 2), "\n")
  
  
  
  
}

# Interpretacion de la fase 8
# La exclusion afecta sobre todo a las dietas 1 y 4, que pierden individuos. Las dietas 2 y 3 no cambian al conservar todos sus pollitos. Los ultimos pesos de excluidos se comparan con su dieta a igual edad; esto permite detectar posible sesgo, sin demostrar el motivo de abandono. El promedio final de dieta 3 sigue siendo el mayor entre quienes completaron el estudio.

#----------------------------------------
# FASE 9: Conclusiones
#----------------------------------------

# Peso promedio inicial por dieta

tapply(por_pollito$peso0,
       por_pollito$Diet, mean)

# Peso promedio final por dieta

tapply(por_pollito$peso21,
       por_pollito$Diet, mean)

# Ganancia promedio por dieta

tapply(por_pollito$ganancia,
       por_pollito$Diet, mean)

# Ganancia promedio diaria en gramos

tapply(por_pollito$ganancia / 21,
       por_pollito$Diet, mean)

# Correlacion entre edad y peso

cor(pl$Time, pl$weight)

# Comparacion estadistica por dieta

round(resumen_dietas, 2)

# Impacto de la limpieza

round(comparacion, 2)

# Porcentaje de pollitos excluidos

length(excluidos)/length(mediciones)*100

# Limitaciones:
# Pocos pollitos por dieta.
# Mediciones repetidas y no independientes.
# Posible sesgo por registros incompletos.
# Precaucion al generalizar los resultados.

# Interpretacion de la fase 9
# 1. Los pollitos aumentan su peso con la edad; las medias al dia 21 van de 177.75 a 270.30 g.
# 2. La dieta 3 supera a la dieta 1 en 52.07% al dia 21. La ganancia diaria se calcula dividiendo la ganancia total entre 21.
# 3. La dieta 4 tiene CV de 18.17%, menor que el de dieta 3 (26.50%); no se detectaron atipicos por dieta con Tukey.
# 4. Se excluyen 5 de 50 pollitos (10%), cuatro de dieta 1 y uno de dieta 4; la comparacion puede favorecer a los sobrevivientes.
# Limitaciones: pocos individuos por dieta, mediciones repetidas y posible sesgo de abandono; no generalizar sin estudios adicionales.

