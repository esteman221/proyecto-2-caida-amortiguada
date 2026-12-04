# Proyecto 2 — Simulación de caída amortiguada

Proyecto del curso IC4700 Lenguajes de Programación.

Implementación en Haskell y Scheme de un simulador de caída
de un paracaidista mediante Runge-Kutta de cuarto orden (RK4),
con búsqueda automática del coeficiente de resistencia para
alcanzar una velocidad de aterrizaje objetivo.

## Organización del repositorio

- `docs/`: documentación del proyecto.
- `src/haskell/`: implementación en Haskell.
- `src/scheme/`: implementación en Scheme.
- `pruebas/casos/`: casos de prueba compartidos.
- `pruebas/haskell/`: pruebas de la implementación en Haskell.
- `pruebas/scheme/`: pruebas de la implementación en Scheme.
- `pruebas/resultados/`: evidencias y comparación de resultados.

## Rama principal

La rama principal del repositorio es `main`.

## Versionamiento

### v0.3.1 — Implementacion de RK4

- Implementación del paso RK4 en Haskell con control de
  parámetros y resultados no finitos.
- Incorporación de siete pruebas de caída libre, resistencia
  lineal y manejo de entradas inválidas.
- Pendiente: ejecutar y registrar las pruebas, implementar
  el refinamiento del impacto y completar su documentación.

### v0.3 — Núcleo numérico (en desarrollo)

- Definición de tipos compartidos para estados, configuración,
  resultados y errores en Haskell.
- Implementación de las derivadas del modelo físico.
- Se creo la rama de haskell-nucleo, donde se desarrollara la parte de la Persona 1 (vista en CONTEXTO-Y-DISTRIBUCION.md)
- Comprobación de sintaxis y tipos de Tipos.hs y Modelo.hs
  completada con GHC, sin errores ni advertencias.
- Pendiente: paso RK4, refinamiento del impacto y pruebas
  numéricas de los núcleos de Haskell y Scheme.

### v0.2 — Planificación y decisiones de implementación

- Distribución del trabajo entre cuatro integrantes.
- Definición de módulos, interfaces y representación de datos.
- Selección de GHC para Haskell y GNU Guile para Scheme.
- Acuerdo de configuración numérica, manejo de errores y pruebas.
- Incorporación de docs/IMPLEMENTACION.md como referencia común.

### v0.1 — Estructura inicial

- Creación de las carpetas de código, documentación y pruebas.
- Separación de las implementaciones en Haskell y Scheme.
- Preparación de espacios para casos compartidos y resultados.
- Documentación del contexto y la distribución del trabajo.
- Definición de la arquitectura de código, documentación y pruebas.
- Separación entre casos compartidos, pruebas por lenguaje
  y evidencias de ejecución.
- Pendiente: acordar herramientas, interfaces y representación
  de datos para ambas implementaciones