# 1. Cargar librerías
library(aplpack)    # Caritas
library(factoextra) # PCA y Clustering
library(ggplot2)

# 2. Cargar y Limpiar Datos
dataset_raw <- read.csv("final_dataset.csv")

# Eliminar duplicados (Solución al error de 'Pawn')
dataset_clean <- dataset_raw[order(dataset_raw$name, -dataset_raw$number_of_users), ]
dataset_clean <- dataset_clean[!duplicated(dataset_clean$name), ]

# 3. FILTRAR LOS GIGANTES (Los que dominan la varianza)
gigantes <- c("Python", "Java", "JavaScript", "PHP", "HTML", "CSS", "C", "C++", "SQL")
dataset <- dataset_clean[!(dataset_clean$name %in% gigantes), ]

# --- SECCIÓN 1: REGRESIÓN LINEAL MÚLTIPLE (Sin gigantes) ---
# ¿Cómo se comportan los empleos en lenguajes normales/emergentes?
modelo_filtrado <- lm(number_of_jobs ~ number_of_users + num_repos + count_prs, 
                      data = dataset)
summary(modelo_filtrado)

library(lmtest)

# Realizar el test de Breusch-Pagan
test_bp <- bptest(modelo_filtrado)
print(test_bp)

# --- SECCIÓN 2: CARITAS DE CHERNOFF (Tus favoritos) ---
# Seleccionamos lenguajes de tu interés que ahora sí se podrán comparar
interes <- c("Rust", "Elixir", "Crystal", "Dart", "Go", "Kotlin", "Swift", "Haskell")
datos_caras <- dataset[dataset$name %in% interes, ]
rownames(datos_caras) <- datos_caras$name

# Rasgos: issues, prs, repos, users, jobs, books
faces(datos_caras[, c(2,3,4,6,7,10)], labels = rownames(datos_caras), 
      main = "Caritas: Lenguajes en la misma escala")

# --- SECCIÓN 3: PCA (Sin el sesgo de Python) ---
datos_pca <- dataset[, c("count_issues", "count_prs", "num_repos", 
                         "number_of_users", "number_of_jobs", "book_count")]
rownames(datos_pca) <- make.unique(dataset$name)

pca_filtrado <- prcomp(datos_pca, scale. = TRUE)
fviz_contrib(pca_filtrado, choice = "var", axes = 1, top = 10)
fviz_contrib(pca_filtrado, choice = "var", axes = 2, top = 10)
summary(pca_filtrado)

# --- SECCIÓN 4: CLUSTERING (K-means) ---
set.seed(201804)

# Metodo del codo
fviz_nbclust(datos_pca, kmeans, method = "wss") +
  labs(title = "Método del Codo para K-means")

# Probamos con 3 clusters para este nuevo subgrupo
clusters_nuevos <- kmeans(scale(datos_pca), centers = 3, nstart = 25)

fviz_cluster(clusters_nuevos, data = datos_pca, repel = TRUE,
             main = "Clusters dentro del grupo de Innovación")

