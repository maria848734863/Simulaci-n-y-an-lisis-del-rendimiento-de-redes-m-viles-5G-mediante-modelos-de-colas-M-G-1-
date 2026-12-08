
# Simulación y análisis del rendimiento de redes móviles 5G mediante modelos de colas M/G/1 multiclase: evolución desde el 3G

## Descripción del proyecto

Este proyecto se desarrolla en el marco de la asignatura Rendimiento en Redes de Nueva Generación (RRNG), durante el curso académico 2026-2027.

Consiste en el desarrollo de un simulador en MATLAB basado en modelos de colas M/G/1 multiclase, cuyo objetivo es analizar el rendimiento de las redes de comunicaciones móviles desde el 3G hasta el 5G.

El simulador permite estudiar la influencia de la congestión, la distancia de los usuarios a la estación base y las diferentes políticas de planificación de recursos sobre el rendimiento de la red.

El trabajo toma como referencia el documento *M/G/1 queue, scheduling and applications*, de Pasi Lassila, de la Universidad de Aalto.

## Objetivos

- Estudiar la evolución de las redes móviles desde el 3G hasta el 5G.
- Modelar el comportamiento de una estación base con múltiples usuarios.
- Analizar la influencia de la distancia y la congestión sobre la velocidad de transmisión.
- Implementar y comparar los algoritmos FIFO, PS, SRPT y DPS.
- Evaluar los tiempos medios de descarga y el rendimiento de las diferentes clases de usuarios.
- Validar los resultados de la simulación mediante modelos matemáticos.
- Desarrollar una interfaz gráfica para modificar los parámetros y visualizar los resultados.

## Tecnologías utilizadas

- MATLAB.
- Simulación de eventos discretos.
- Teoría de colas M/G/1 multiclase.
- Modelos probabilísticos de generación de tráfico.

## Arquitectura del software

| Archivo | Descripción |
|---|---|
| `main.m` | Programa principal que coordina la simulación. |
| `configuracion.m` | Definición de los parámetros iniciales. |
| `escenarioRed.m` | Modelado de la estación base y sus zonas de cobertura. |
| `usuarios.m` | Generación y clasificación de los usuarios. |
| `trafico.m` | Generación de solicitudes de descarga y tiempos de servicio. |
| `modeloMG1.m` | Simulación del modelo de colas M/G/1 multiclase. |
| `planificador.m` | Implementación de los algoritmos de planificación. |
| `metricas.m` | Cálculo de los indicadores de rendimiento. |
| `visualizacion.m` | Representación gráfica de los resultados (simulado, teórico e IC 95 %). |
| `modeloTeorico.m` | Resultados analíticos de FIFO, PS, SRPT y DPS para validar la simulación. |
| `experimentos.m` | Barridos de carga, tecnología, pesos DPS y distribución del tamaño (figuras y CSV en `resultados/`). |
| `interfaz.m` | Interfaz gráfica interactiva para cambiar parámetros y ver resultados. |
| `tStudent975.m` | Cuantil de la t de Student para los intervalos de confianza (sin toolboxes). |
| `informe/` | Informe final en LaTeX: `informe.tex` (formato extenso) e `informe_ieee.tex` (formato IEEE). |

## Modelo de simulación

Se considera una célula circular con una única estación base y tres clases de usuarios, clasificadas según su distancia a la antena:

- Clase 1: usuarios cercanos.
- Clase 2: usuarios intermedios.
- Clase 3: usuarios alejados.

Las solicitudes de descarga llegan siguiendo un proceso de Poisson y presentan tamaños de archivo aleatorios. La estación base es un único servidor que reparte su tiempo de transmisión entre las descargas activas: una descarga de la clase *k* que recibe la fracción *f* de los recursos avanza a *f·C_k*. El tiempo de servicio de una solicitud es, por tanto, *S = 8X / C_k* (X en MB, C_k en Mbps) y la carga es *ρ = Σ λ_k E[S_k]*.

El tamaño de los archivos puede seguir tres distribuciones con la misma media (10 MB por defecto):

| Distribución | Parámetros | CV² |
|---|---|---:|
| `uniforme` | entre `tamanoMin` y `tamanoMax` | 0,08 |
| `exponencial` | media `(tamanoMin+tamanoMax)/2` | 1 |
| `hiperexponencial` | H2 de medias equilibradas, `cv2` | `cv2` |

La carga puede fijarse con `rho` (se calcula λ) o con la demanda `lambdaFija` en solicitudes/s (se calcula ρ); esta segunda opción permite comparar las tecnologías ante la misma demanda.

El simulador utiliza las siguientes capacidades de transmisión como hipótesis iniciales:

| Tecnología | Clase 1 | Clase 2 | Clase 3 |
|---|---:|---:|---:|
| 3G | 10 Mbps | 5 Mbps | 2 Mbps |
| 4G | 100 Mbps | 50 Mbps | 20 Mbps |
| 5G | 500 Mbps | 250 Mbps | 100 Mbps |

Estas capacidades son valores representativos hipotéticos utilizados con fines didácticos y no corresponden a mediciones reales.

## Algoritmos de planificación

| Algoritmo | Descripción |
|---|---|
| FIFO | Atiende las solicitudes por orden de llegada. |
| PS | Reparte equitativamente los recursos entre los usuarios activos. |
| SRPT | Prioriza las solicitudes con menor tiempo de servicio restante. |
| DPS | Distribuye los recursos en función de los pesos asignados a cada clase. |

## Modelo teórico (validación)

| Algoritmo | Tiempo medio de descarga de la clase *k* | Validez |
|---|---|---|
| FIFO | Pollaczek-Khinchin: E[T_k] = E[S_k] + Σ_j λ_j E[S_j²] / (2(1−ρ)) | Exacta |
| PS | E[T_k] = E[S_k] / (1−ρ) (insensible a la distribución) | Exacta |
| SRPT | Schrage-Miller, integrada numéricamente sobre la mezcla de clases | Exacta |
| DPS | Sistema lineal de Fayolle, Mitrani e Iasnogorodski | Exacta con tamaños exponenciales (o pesos iguales); aproximación en otro caso |

El throughput de flujo teórico de la clase *k* es 8E[X]/E[T_k] (con PS, *C_k(1−ρ)*) y el número medio de usuarios E[N] = λE[T] (ley de Little).

Valores teóricos de referencia con la configuración por defecto (5G, ρ = 0,7, tamaño uniforme, pesos DPS [3 2 1]), en segundos:

| Algoritmo | Cercana | Intermedia | Alejada |
|---|---:|---:|---:|
| FIFO | 0,918 | 1,078 | 1,558 |
| PS | 0,533 | 1,067 | 2,667 |
| SRPT | 0,185 | 0,433 | 1,837 |
| DPS (aprox.) | 0,323 | 0,796 | 2,817 |

En la simulación se descarta el 10 % inicial de solicitudes (transitorio) en todas las métricas. En una ejecución individual (`main`, `interfaz`) los intervalos de confianza del 95 % se calculan por medias por lotes (20 lotes). En `experimentos` cada punto es la media de 5 réplicas independientes y el intervalo se calcula entre réplicas; con carga alta (ρ = 0,8 y 0,9) se simulan 2 y 3 veces más solicitudes, y en E5 cinco veces más, porque con tamaños muy variables la media converge despacio.

## Métricas de rendimiento

El simulador permite obtener los siguientes indicadores:

- Tiempo medio de descarga.
- Tiempo máximo y mínimo de descarga.
- Throughput global de la red.
- Throughput por clase de usuario.
- Utilización de los recursos.
- Carga de tráfico generada.
- Número medio de usuarios presentes en el sistema.
- Intervalo de confianza del 95 % del tiempo medio (global y por clase).
- Retardo normalizado (E[T]/E[S]) por clase.
- Índice de equidad de Jain sobre el throughput de las clases.
- Error relativo respecto al modelo teórico de cada algoritmo (FIFO, PS, SRPT y DPS).

## Instrucciones de ejecución

Requisitos: MATLAB R2020a o posterior. No se necesita ninguna toolbox.

1. Descargar los archivos del repositorio y seleccionar su carpeta en MATLAB.
2. Ejecutar `main` para una simulación con los cuatro algoritmos: tablas de resultados, validación teórica y figura de resultados.
3. Ejecutar `experimentos` para los barridos del informe (puede tardar 10-15 minutos; `experimentos(5000, 2)` es una versión rápida para pruebas). Las figuras PNG y las tablas CSV se guardan en `resultados/`, dentro de la carpeta del proyecto:
   - E1: tiempo medio frente a la carga, simulación frente a teoría.
   - E2: influencia de la distancia y la congestión en el throughput de cada clase.
   - E3: evolución 3G → 4G → 5G ante la misma demanda y demanda máxima admisible.
   - E4: efecto del peso de los usuarios alejados en DPS y en la equidad.
   - E5: sensibilidad a la distribución del tamaño (PS es insensible, FIFO no).
4. Ejecutar `interfaz` para abrir la interfaz gráfica.
5. Compilar el informe (`informe/informe.tex` o `informe/informe_ieee.tex`) con pdflatex o en Overleaf. Las figuras se leen de `resultados/`, por lo que se actualizan al volver a ejecutar `experimentos`. Los valores de simulación citados en el texto corresponden a la ejecución de `experimentos` con los parámetros por defecto; si se cambian, hay que revisarlos.

Los parámetros por defecto están en `configuracion.m` y se pueden cambiar sin editar el archivo:

```matlab
cfg = configuracion('tecnologia','4G','rho',0.9);
cfg = configuracion('distribucion','hiperexponencial','cv2',10);
cfg = configuracion('lambdaFija',2,'pesosDPS',[1 1 4]);
```

## Estado del proyecto

Proyecto en desarrollo.

- [x] Definición del modelo de simulación.
- [x] Arquitectura del software.
- [x] Generación de usuarios y tráfico.
- [x] Implementación del modelo M/G/1 multiclase.
- [x] Implementación de FIFO, PS, SRPT y DPS.
- [x] Programación de las métricas de rendimiento.
- [x] Programación de la visualización gráfica.
- [x] Programación del módulo principal.
- [x] Validación teórica de FIFO, PS, SRPT y DPS con intervalos de confianza.
- [x] Experimentos de carga, tecnología, distancia, pesos DPS y distribución del tamaño.
- [x] Interfaz gráfica interactiva.
- [x] Réplicas independientes e intervalos de confianza en todos los experimentos.
- [x] Borrador del informe final (formato extenso e IEEE).
- [x] Ejecución de `experimentos` con réplicas (MATLAB R2024b) y revisión de los valores del informe.
- [ ] Informe final.

## Autores

- Jon Santurtun
- Josep Bertran
- María Davila

## Información académica

- **Asignatura:** Rendimiento en Redes de Nueva Generación (RRNG).
- **Curso académico:** 2026-2027.

## Referencias bibliográficas

- Lassila, P. *M/G/1 queue, scheduling and applications*. Department of Communications and Networking, Aalto University.
- Schrage, L. E. y Miller, L. W. (1966). The queue M/G/1 with the shortest remaining processing time discipline. *Operations Research*, 14(4), 670-684.
- Fayolle, G., Mitrani, I. e Iasnogorodski, R. (1980). Sharing a processor among many job classes. *Journal of the ACM*, 27(3), 519-532.
