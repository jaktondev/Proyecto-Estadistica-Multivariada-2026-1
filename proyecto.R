# 1. Cargar datos
dataset <- read.csv("final_dataset.csv")

# LIMPIEZA: Eliminar duplicados
dataset <- dataset[order(dataset$name, -dataset$number_of_users), ] # Ordenar
dataset <- dataset[!duplicated(dataset$name), ] # Eliminar duplicado


# 2. Selección de variables para el modelo
# Vamos a predecir 'number_of_jobs' usando usuarios, repositorios y libros
modelo_rlm <- lm(number_of_jobs ~ number_of_users + num_repos + book_count + is_open_source, 
                 data = dataset)

library(lmtest)

# Realizar el test de Breusch-Pagan
test_bp <- bptest(modelo_rlm)
print(test_bp)

# Experimento: ¿Influye el ser Open Source en cómo los usuarios generan empleos?
modelo_interaccion <- lm(number_of_jobs ~ number_of_users * is_open_source, data = dataset)

# Modelo enfocado en GitHub
modelo_tecnico <- lm(number_of_jobs ~ count_issues + count_prs + num_repos, data = dataset)

# Crear una variable simplificada: ¿Es un lenguaje de programación real o otro tipo?
dataset$is_pl <- ifelse(dataset$type == "pl", TRUE, FALSE)

modelo_categorico <- lm(number_of_jobs ~ number_of_users + is_pl, data = dataset)

# 3. Ver resultados
summary(modelo_rlm)
summary(modelo_interaccion)
summary(modelo_tecnico)
summary(modelo_categorico)

# --- EXPERIMENTO: HERENCIA SINTÁCTICA ---

# 1. Agrupar los tokens en 3 grandes familias
dataset$syntax_family <- "Other" # Por defecto (--, ;, REM, etc.)
dataset$syntax_family[dataset$line_comment_token == "//"] <- "C_Style"
dataset$syntax_family[dataset$line_comment_token == "#"] <- "Hash_Style"
dataset$syntax_family[is.na(dataset$line_comment_token)] <- "None_NA"

# 2. Convertir a Factor (variable categórica para R)
dataset$syntax_family <- as.factor(dataset$syntax_family)

# 3. Nuevo Modelo de Regresión con Herencia Sintáctica
# (Usaremos el dataset filtrado sin los gigantes para que sea más real)
modelo_sintaxis <- lm(number_of_jobs ~ number_of_users + syntax_family, 
                      data = dataset)

summary(modelo_sintaxis)

# --- Final Experimento

# 4. Diagnóstico rápido (Gráficos de residuos)
plot(modelo_rlm)
#
#
#
#
print("Done")


# Instalar si no la tienes
#install.packages("aplpack")
library(aplpack)


# 5. Seleccionamos los lenguajes de interes por indice
# 20: Crystal, 26: Elixir, 79: Python, 89: Rust, 9: C, 81: R, 93: SQL, 42: HTML, 46: Java
indices <- c(20, 26, 79, 89, 9, 81, 93, 42, 46)
dataset <- read.csv("final_dataset.csv")
dataset <- dataset[order(dataset$name, -dataset$number_of_users), ] # Ordenar
dataset <- dataset[!duplicated(dataset$name), ] # Eliminar duplicado
muestra_lenguajes <- dataset[indices, ]

# 6. Preparamos los nombres para que aparezcan debajo de cada cara
row.names(muestra_lenguajes) <- muestra_lenguajes$name

# 7. Seleccionamos solo las variables numéricas que queremos mapear a la cara
# Usaremos: issues, prs, repos, users, jobs y book_count
datos_caras <- muestra_lenguajes[, c("count_issues", "count_prs", "num_repos", 
                                     "number_of_users", "number_of_jobs", "book_count")]
# 8. Normalizar para la visualizacion
datos_normalizados <- scale(datos_caras)

# Generar el gráfico
faces(datos_caras, labels = row.names(datos_caras), main = "Caritas de Chernoff: Comparativa de Lenguajes")

# 9. Seleccionar variables numéricas y escalar
datos_pca <- dataset[, c("count_issues", "count_prs", "num_repos", 
                         "number_of_users", "number_of_jobs", "book_count")]

pca_resultado <- prcomp(datos_pca, scale. = TRUE)

# 10. Ver cuánta varianza explicamos (Scree Plot)
summary(pca_resultado)
plot(pca_resultado, type = "l", main = "Scree Plot: Varianza por Componente")

# 11. El plot
#install.packages("factoextra")
library(factoextra)

fviz_contrib(pca_resultado, choice = "var", axes = 1, top = 10)
fviz_contrib(pca_resultado, choice = "var", axes = 2, top = 10)
# 12. Determinar el número óptimo de clusters (Método del Codo)
set.seed(201804) # Para que los resultados sean reproducibles

datos_cl <- scale(dataset[, c("count_issues", "count_prs", "num_repos", 
                              "number_of_users", "number_of_jobs", "book_count")])
rownames(datos_cl) <- dataset$name

fviz_nbclust(datos_cl, kmeans, method = "wss") +
  labs(title = "Método del Codo para K-means")

# 13. Aplicar K-means (Para 3 grupos)
modelo_kmeans3 <- kmeans(scale(datos_cl), centers = 3, nstart = 25)

# 14. Visualizar los clusters sobre el mapa del PCA
fviz_cluster(modelo_kmeans3, data = datos_cl,
             palette = "jco",
             ellipse.type = "convex", 
             ggtheme = theme_minimal(),
             main = "Clustering de Lenguajes de Programación")

