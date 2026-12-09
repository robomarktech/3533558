# GUIA 2 - Actividad 2.4.1
# Aprendiz: Mario Alexander Perez Sandoval
# Ficha: 3533558
# Analisis exploratorio de datos - airquality

data("airquality")

aire <- data.frame(airquality)

aire$Mes <- factor(aire$Month,
                   levels = 5:9,
                   labels = c("May", "Jun", "Jul", "Ago", "Sep"))

View(aire)


#----------------------------------------
# FASE 1: Conocer los datos
#----------------------------------------

head(aire)
tail(aire)
dim(aire)
str(aire)
summary(aire)

# Identificar columnas con datos faltantes
colSums(is.na(aire))

# Pregunta guia:
# Como se relacionan la temperatura, el viento,
# la radiacion solar y el mes con los niveles de ozono?

# Justificacion:
# Queremos conocer como las condiciones ambientales
# se relacionan con los niveles de ozono.



# Interpretacion de la fase 1
# Cada fila representa un dia. Ozone, Solar.R, Month y Day son enteros; Wind es numerica decimal; Temp es entera; Mes es factor. Ozone y Solar.R tienen NA.

#----------------------------------------
# FASE 2: Calidad y limpieza de los datos
#----------------------------------------

# Cantidad de valores faltantes
colSums(is.na(aire))

# Porcentaje de valores faltantes
round(colMeans(is.na(aire))*100, 1)

# Cantidad de filas incompletas
sum(!complete.cases(aire))

# Filas duplicadas
sum(duplicated(aire))

# Crear una copia limpia
aire_limpio <- na.omit(aire)

# Porcentaje de filas perdidas
cat("Filas originales:", nrow(aire),
    "Filas completas:", nrow(aire_limpio),
    "Perdimos:",
    round((1-nrow(aire_limpio)/nrow(aire))*100, 1), "%")


# Interpretacion de la fase 2
# Hay 37 NA en Ozone y 7 en Solar.R. Se conservan 111 de 153 filas (72.55%); se pierde 27.45%. La copia limpia permite PCA y correlaciones con las mismas filas, pero se conserva la original para evitar perder mediciones utiles.

#----------------------------------------
# FASE 3: Resumen estadistico numerico
#----------------------------------------

variables <- aire[, c("Ozone", "Solar.R", "Wind", "Temp")]

resumen <- data.frame(
  n = colSums(!is.na(variables)),
  media = sapply(variables, mean, na.rm = TRUE),
  mediana = sapply(variables, median, na.rm = TRUE),
  desviacion = sapply(variables, sd, na.rm = TRUE),
  minimo = sapply(variables, min, na.rm = TRUE),
  Q1 = sapply(variables, quantile, 0.25, na.rm = TRUE),
  Q3 = sapply(variables, quantile, 0.75, na.rm = TRUE),
  maximo = sapply(variables, max, na.rm = TRUE),
  IQR = sapply(variables, IQR, na.rm = TRUE)
)

# Coeficiente de variacion
resumen$CV <- (resumen$desviacion / resumen$media)*100

round(resumen, 2)

View(resumen)

# Calcular la media por mes

aggregate(cbind(Ozone, Temp, Wind) ~ Mes,
          data = aire, FUN = mean,
          na.action = na.pass, na.rm = TRUE)

# Calcular la mediana por mes

aggregate(cbind(Ozone, Temp, Wind) ~ Mes,
          data = aire, FUN = median,
          na.action = na.pass, na.rm = TRUE)

# Funcion para calcular la moda

moda <- function(x) {
  frecuencia <- table(x)
  names(frecuencia)[frecuencia == max(frecuencia)]
}

# Calcular la moda por mes

tapply(aire$Ozone, aire$Mes, moda)
tapply(aire$Temp, aire$Mes, moda)
tapply(aire$Wind, aire$Mes, moda)



# Interpretacion de la fase 3
# El ozono tiene media 42.13 y mediana 31.5; su variabilidad relativa es alta. El CV permite comparar dispersion relativa entre escalas, aunque la temperatura Fahrenheit tiene cero arbitrario. Julio y agosto muestran niveles de ozono mas altos que mayo; comparar las tablas mensuales para precisar las diferencias.

#----------------------------------------
# FASE 4: Analisis univariado
#----------------------------------------

# Histograma del ozono

hist(aire$Ozone,
     probability = TRUE,
     col = "lightblue",
     main = "Distribucion del ozono",
     xlab = "Nivel de ozono",
     ylab = "Densidad")

# Curva de densidad
lines(density(na.omit(aire$Ozone)), col = "blue")

# Media y mediana
abline(v = mean(aire$Ozone, na.rm = TRUE),
       col = "red", lwd = 2)

abline(v = median(aire$Ozone, na.rm = TRUE),
       col = "green", lwd = 2)

legend("topright",
       legend = c("Media", "Mediana"),
       col = c("red", "green"),
       lwd = 2)
# Histogramas de ozono por mes

par(mfrow = c(2, 3))

for (mes in levels(aire$Mes)) {
  
  hist(aire$Ozone[aire$Mes == mes],
       breaks = seq(0, 180, 20),
       xlim = c(0, 180),
       ylim = c(0, 20),
       col = "lightblue",
       main = mes,
       xlab = "Ozono",
       ylab = "Frecuencia")
}

par(mfrow = c(1, 1))


# Registros validos por mes

validos <- tapply(!is.na(aire$Ozone),
                  aire$Mes, sum)

barras <- barplot(validos,
                  col = "skyblue",
                  main = "Registros validos de ozono",
                  xlab = "Mes",
                  ylab = "Cantidad",
                  ylim = c(0, 35))

text(barras, validos,
     labels = validos, pos = 3)

# Registros faltantes por mes

faltantes <- tapply(is.na(aire$Ozone),
                    aire$Mes, sum)

barras <- barplot(faltantes,
                  col = "orange",
                  main = "Registros faltantes de ozono",
                  xlab = "Mes",
                  ylab = "Cantidad",
                  ylim = c(0, 30))

text(barras, faltantes,
     labels = faltantes, pos = 3)

boxplot(aire$Ozone,
        horizontal = TRUE,
        col = "lightblue",
        main = "Distribucion global del ozono",
        xlab = "Ozono")

fivenum(aire$Ozone, na.rm = TRUE)

IQR(aire$Ozone, na.rm = TRUE)

boxplot(Ozone ~ Mes,
        data = aire,
        col = c("skyblue", "green", "yellow",
                "orange", "pink"),
        main = "Ozono por mes",
        xlab = "Mes",
        ylab = "Ozono")
variables_estandarizadas <- scale(variables)

boxplot(variables_estandarizadas,
        col = "lightblue",
        main = "Variables estandarizadas",
        ylab = "Valor estandarizado")


# Interpretacion de la fase 4
# El histograma global tiene cola hacia la derecha. Julio y agosto muestran mayor centro y dispersion que mayo. Los registros validos por mes son 26, 9, 26, 26 y 29; los faltantes son 5, 21, 5, 5 y 1. Junio tiene menor cobertura. Los boxplots muestran extremos y la estandarizacion permite comparar escalas.

#----------------------------------------
# FASE 5: Valores atipicos
#----------------------------------------

# Funcion para identificar valores atipicos

atipicos <- function(x) {
  x <- na.omit(x)
  
  Q1 <- quantile(x, 0.25)
  Q3 <- quantile(x, 0.75)
  rango <- IQR(x)
  
  inferior <- Q1 - 1.5 * rango
  superior <- Q3 + 1.5 * rango
  
  sum(x < inferior | x > superior)
}

# Cantidad de atipicos por variable
sapply(variables, atipicos)

# Cantidad de atipicos de ozono por mes
tapply(aire$Ozone, aire$Mes, atipicos)


# Diagrama de caja por mes

boxplot(Ozone ~ Mes,
        data = aire,
        col = c("skyblue", "green", "yellow",
                "orange", "pink"),
        main = "Valores atipicos de ozono",
        xlab = "Mes",
        ylab = "Ozono",
        outcol = "red")

# Identificar el mayor valor de ozono

aire[which.max(aire$Ozone), ]
# Conservamos los valores atipicos porque pueden
# representar condiciones ambientales reales.
# No tenemos evidencia de errores de medicion.


# Interpretacion de la fase 5
# El mayor ozono es 168 ppb, el 25 de agosto. El viento bajo y la temperatura elevada son compatibles con un episodio real, pero no prueban su causa. No se eliminan extremos sin evidencia de error.

#----------------------------------------
# FASE 6: Analisis bivariado
#----------------------------------------

colores <- c("blue", "green", "orange",
             "red", "purple")

plot(aire$Temp, aire$Ozone,
     col = colores[aire$Mes],
     pch = 19,
     main = "Temperatura y ozono",
     xlab = "Temperatura (F)",
     ylab = "Ozono (ppb)")

# Recta de tendencia

abline(lm(Ozone ~ Temp, data = aire),
       col = "black", lwd = 2)

legend("topleft",
       legend = levels(aire$Mes),
       col = colores,
       pch = 19)

# Coeficiente de correlacion

cor(aire$Temp, aire$Ozone,
    use = "complete.obs")

pairs(variables,
      col = colores[aire$Mes],
      pch = 19,
      main = "Matriz de dispersion")


# Calcular correlaciones

correlaciones <- cor(variables,
                     use = "complete.obs")

round(correlaciones, 2)



# Mapa de calor de correlaciones

image(1:4, 1:4, correlaciones,
      col = colorRampPalette(
        c("blue", "white", "red"))(100),
      zlim = c(-1, 1),
      axes = FALSE,
      xlab = "", ylab = "",
      main = "Mapa de correlaciones")

axis(1, at = 1:4, labels = names(variables))
axis(2, at = 1:4, labels = names(variables))

# Mostrar valores dentro de cada celda

for (i in 1:4) {
  for (j in 1:4) {
    text(i, j, round(correlaciones[i, j], 2))
  }
}

# Se utilizan registros completos para comparar
# las correlaciones con las mismas observaciones.



# Interpretacion de la fase 6
# La relacion temperatura-ozono es positiva (r cercano a 0.70). Con casos completos, Ozone se asocia con Temp (0.70), Wind (-0.61) y Solar.R (0.35), aproximadamente. La dispersion muestra que no todos los dias siguen una recta; correlacion no implica causalidad.

#----------------------------------------
# FASE 7: Analisis multivariado
#----------------------------------------

plot(aire$Temp, aire$Ozone,
     col = colores[aire$Mes],
     cex = aire$Wind / 5,
     pch = 19,
     main = "Temperatura, ozono y viento",
     xlab = "Temperatura (F)",
     ylab = "Ozono (ppb)")

legend("topleft",
       legend = levels(aire$Mes),
       col = colores,
       pch = 19)

# El tamano de los puntos representa el viento.

# Correlacion global

cor(aire$Temp, aire$Ozone,
    use = "complete.obs")

# Correlacion por mes

for (mes in levels(aire$Mes)) {
  
  datos_mes <- aire[aire$Mes == mes, ]
  
  cat(mes, ":",
      cor(datos_mes$Temp, datos_mes$Ozone,
          use = "complete.obs"), "\n")
}

# Seleccionar variables de la base limpia

datos_pca <- aire_limpio[, c("Ozone", "Solar.R",
                             "Wind", "Temp")]

# Calcular PCA

pca <- prcomp(datos_pca, scale. = TRUE)

# Varianza explicada

summary(pca)

# Cargas de los componentes

round(pca$rotation, 3)

# Porcentaje de varianza por componente

varianza <- pca$sdev^2 / sum(pca$sdev^2) * 100

round(varianza, 2)

# Varianza acumulada de PC1 y PC2

sum(varianza[1:2])

# Estandarizamos porque las variables tienen
# diferentes unidades y escalas de medicion.

plot(pca$x[, 1], pca$x[, 2],
     col = colores[aire_limpio$Mes],
     pch = 19,
     main = "Analisis de componentes principales",
     xlab = "PC1",
     ylab = "PC2")

legend("topright",
       legend = levels(aire$Mes),
       col = colores,
       pch = 19)


# Interpretacion de la fase 7
# PC1 explica 59.00% y PC2 22.37%; juntos explican 81.36% de la varianza. Las cargas permiten interpretar el contraste entre viento y condiciones asociadas al ozono; el signo de un componente puede invertirse. En el grafico hay solapamiento entre meses, no grupos perfectamente separados. Las correlaciones mensuales se comparan con la global; mezclar meses puede modificar la asociacion.

#----------------------------------------
# FASE 8: Analisis de sensibilidad
#----------------------------------------

promedio_original <- colMeans(variables,
                              na.rm = TRUE)

promedio_limpio <- colMeans(datos_pca)

comparacion <- data.frame(
  original = promedio_original,
  limpia = promedio_limpio
)

# Diferencia porcentual

comparacion$diferencia_porcentual <-
  ((comparacion$limpia - comparacion$original) /
     comparacion$original) * 100

round(comparacion, 2)

View(comparacion)


# Tabla de valores faltantes por mes

tabla_faltantes <- table(
  aire$Mes,
  is.na(aire$Ozone)
)

colnames(tabla_faltantes) <- c("Validos", "Faltantes")

tabla_faltantes

# Porcentajes por mes

round(prop.table(tabla_faltantes, 1)*100, 2)



# Interpretacion de la fase 8
# Los promedios cambian poco: Ozone -0.07%, Solar.R -0.61%, Wind -0.18% y Temp -0.11%. Sin embargo, junio tiene 21 de 30 mediciones de ozono faltantes (70%), frente a 1 de 30 en septiembre (3.33%). No se puede asumir que los faltantes sean completamente aleatorios.

#----------------------------------------
# FASE 9: Conclusiones
#----------------------------------------

# Media y mediana del ozono

mean(aire$Ozone, na.rm = TRUE)
median(aire$Ozone, na.rm = TRUE)

# Promedio de ozono por mes

tapply(aire$Ozone, aire$Mes,
       mean, na.rm = TRUE)

# Correlaciones

round(correlaciones, 2)

# Valores atipicos

sapply(variables, atipicos)

# Porcentaje de registros eliminados

round((1-nrow(aire_limpio)/nrow(aire))*100, 2)

# Comparacion antes y despues de la limpieza

round(comparacion, 2)

# Interpretacion de la fase 9
# 1. El ozono tiene media 42.13 y mediana 31.5, lo que concuerda con asimetria positiva.
# 2. Julio y agosto presentan valores elevados; junio tiene solo 9 mediciones validas.
# 3. En casos completos, las correlaciones de ozono con temperatura, viento y radiacion son aproximadamente 0.70, -0.61 y 0.35.
# 4. El maximo es 168 ppb el 25 de agosto; se conserva por falta de evidencia de error.
# 5. Se pierde 27.45% de filas al limpiar, aunque los cuatro promedios cambian menos de 1%.
# Limitaciones: faltantes desiguales por mes, datos observacionales de un periodo limitado y ausencia de evidencia causal.

