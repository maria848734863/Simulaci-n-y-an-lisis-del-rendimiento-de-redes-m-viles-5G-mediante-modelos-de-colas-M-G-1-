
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
| `visualizacion.m` | Representación gráfica de los resultados. |

## Modelo de simulación

Se considera una célula circular con una única estación base y tres clases de usuarios, clasificadas según su distancia a la antena:

- Clase 1: usuarios cercanos.
- Clase 2: usuarios intermedios.
- Clase 3: usuarios alejados.

Las solicitudes de descarga llegan siguiendo un proceso de Poisson y presentan tamaños de archivo aleatorios.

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

## Métricas de rendimiento

El simulador permite obtener los siguientes indicadores:

- Tiempo medio de descarga.
- Tiempo máximo y mínimo de descarga.
- Throughput global de la red.
- Throughput por clase de usuario.
- Utilización de los recursos.
- Carga de tráfico generada.
- Número medio de usuarios presentes en el sistema.
- Error relativo respecto al modelo teórico PS.

## Instrucciones de ejecución

1. Descargar los archivos del repositorio.
2. Abrir MATLAB.
3. Seleccionar la carpeta que contiene todos los archivos `.m`.
4. Abrir y ejecutar el archivo `main.m`.
5. Consultar las tablas y gráficas generadas.

Los parámetros de simulación pueden modificarse desde el archivo `configuracion.m`, incluyendo la tecnología móvil, la carga de tráfico, el número de solicitudes y los pesos del algoritmo DPS.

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
- [ ] Validación completa de los resultados.
- [ ] Interfaz gráfica interactiva.
- [ ] Informe final.

## Autores

- Jon Santurtun
- Josep Bertran
- María Davila

## Información académica

- **Asignatura:** Rendimiento en Redes de Nueva Generación (RRNG).
- **Curso académico:** 2026-2027.

## Referencias bibliográficas

Lassila, P. *M/G/1 queue, scheduling and applications*. Department of Communications and Networking, Aalto University.
