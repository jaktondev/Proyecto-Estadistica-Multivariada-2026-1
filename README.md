# Proyecto de Estadistica Multivariada 2026-1
Este repositorio contiene el código y los datos utilizados en el proyecto de Estadística Multivariada para el semestre 2026-1.
## Contenido
csv recopilados:
- issues.csv: Datos de issues de GitHub.        ---\
- prs.csv: Datos de pull requests de GitHub.    ---|
- repos.csv: Datos de repositorios de GitHub.   --------- Estos 3 obtenidos de https://www.kaggle.com/datasets/isaacwen/github-programming-languages-data
- languages.csv: Datos de lenguajes de programación utilizados en los repositorios. --- obtenido de https://www.kaggle.com/datasets/sujaykapadnis/programming-languages

Este repositorio incluye scripts en Python y R para el análisis estadístico multivariado de los datos recopilados.

data_preparation.py: Script para la limpieza y preparación de los datos para su analisis en R, necesita tener instaladas las libreria de pandas

proyecto.R: Script principal en R que realiza el análisis estadístico multivariado utilizando RLM, PCA y clustering. Ademas de mostrar varias graficas al ejecutarse. Necesita tener instaladas las librerias lmtest, aplpack y factoextra.

proyecto_mini.R: Script en R que realiza un análisis estadístico multivariado eliminando filas especificas para observar diferencias en los resultados. Necesita tener instaladas las librerias lmtest, aplpack y factoextra.

