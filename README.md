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

## Links Utiles:

### Respecto al Uso de la IA:

- [Uso de IA — Persona 1](docs/USO-IA-P1.md)
- [Uso de IA — Persona 2](docs/USO-IA-P2.md)
- [Uso de IA — Persona 3](docs/USO-IA-P3.md)
- [Uso de IA — Persona 4](docs/USO-IA-P4.md)

### Documentacion a partes realizadas:

- [Núcleo numérico en Haskell — Persona 1](docs/NUCELO-HASKELL-P1.md)
- [Integración Haskell — guía para la Persona 2](docs/INTEGRACION-P2.md)
- [Ejecución en Haskell — Persona 2](docs/ejecucion-haskell.md)
- [Función matemática de los programas](docs/funcion-matematica.md)
- [Núcleo numérico en Scheme — Persona 3](docs/NUCLEO-SCHEME-P3.md)
- [Ejecución en Scheme — Persona 4](docs/ejecucion-scheme.md)

### Pruebas:

- [Casos de prueba compartidos](pruebas/casos/casos-de-prueba.md)
- [Resultados completos en Haskell](pruebas/resultados/resultados-haskell.md)
- [Resultados completos en Scheme](pruebas/resultados/resultados-scheme.md)
- [Comparación entre Haskell y Scheme](pruebas/resultados/comparacion-lenguajes.md)
- Núcleo Scheme (Guile 3.0, desde la raíz): `sh pruebas/scheme/ejecutar-pruebas.sh`

## Versionamiento

### v0.7.0 — Comparación entre lenguajes (Haskell vs Scheme)

- Consolidación de la comparación numérica, de errores y de arquitectura entre
  Haskell (GHC 9.6.7) y Scheme (GNU Guile 3.0.11) en
  `pruebas/resultados/comparacion-lenguajes.md`.
- Verificación de coincidencia de 9 cifras decimales y `33762` pasos en el caso
  de referencia (`PROG-01`), así como paridad 1 a 1 en códigos de error de
  `VAL`, `SIM` y `BUS`.

### v0.6.0 — Integración completa en Haskell (Persona 2)

- Implementación de `Configuracion.hs`, `Validacion.hs`, `Simulacion.hs`,
  `Busqueda.hs`, `EntradaSalida.hs` y `Main.hs` en `src/haskell/` usando
  únicamente `base`.
- Compilación sin advertencias con GHC 9.6.7 (`-O2 -Wall`).
- 41 de 41 pruebas aprobadas (18 de regresión del núcleo + 23 de validación,
  simulación y búsqueda) registradas en `pruebas/resultados/resultados-haskell.md`.
- Caso de referencia (`80`, `50`, `1500`) verificado con coincidencia de 9
  cifras decimales frente a la implementación en Scheme.
- Incorporación de `docs/ejecucion-haskell.md`, `docs/funcion-matematica.md`,
  `docs/USO-IA-P2.md` y `pruebas/casos/haskell/integracion.md`.
- Pendiente: comparación formal consolidada entre lenguajes (`comparacion-lenguajes.md`)
  y revisión final de cierre.

### v0.3.7 — Núcleo numérico en Scheme

- Tipos SRFI-9 inmutables, derivadas, paso RK4 y refinamiento
  del impacto en `src/scheme/caida/`, con los mismos contratos
  y códigos de error que el núcleo Haskell.
- 24 pruebas aprobadas con GNU Guile 3.0.11
  (`pruebas/resultados/scheme-nucleo.md`).
- Casos de prueba compartidos consolidados, con referencias
  analíticas para la búsqueda de beta.
- Pendiente: simulación, búsqueda de beta y programa (persona 4).

### v0.3.6 — Cierre de la entrega del núcleo Haskell

- Consolidación de los módulos de la persona 1:
  tipos, derivadas, RK4 y refinamiento del impacto.
- Registro de 18 pruebas aprobadas y evidencias de convergencia.
- Documentación matemática, interfaces y trazabilidad con GHC 9.6.7.
- Actualización del registro de asistencia de IA.
- Incorporación de docs/Integracion-P2.md con el orden de trabajo,
  módulos, interfaces y pruebas necesarias para que la persona 2
  complete la aplicación Haskell.

### v0.3.5 — Pruebas y Documentacion

- Incorporación de pruebas de evolución durante múltiples pasos
  y convergencia de RK4 al reducir el paso temporal.
- Pendiente: ejecutar y registrar las cuatro comprobaciones nuevas.

### v0.3.5 — Respecto a la Documentacion (nuevamente)

- Aprobación de 14 pruebas del núcleo Haskell: siete de RK4
  y siete de refinamiento del impacto.
- Registro de resultados en pruebas/resultados/haskell-nucleo.md.
- Pendiente: comprobación de múltiples pasos, convergencia
  e integración con la persona 2.

### v0.3.4 — Respecto a la Documentacion

- Documentación matemática de las derivadas, el operador RK4
  y el refinamiento del impacto.
- Definición de las interfaces y responsabilidades para integrar
  el núcleo de Haskell con la simulación de la persona 2.
- Pendiente: Validaciones finales y documentacion matematica. 

### v0.3.3 — Respecto al Uso de la IA

- Incorporación de USO-IA-P1.md con el alcance de la asistencia
  de IA, la secuencia de solicitudes y las verificaciones
  registradas para la persona 1 del Proyecto 2.
- Pendiente: Documentos de Integracion respecto a la Persona 2 y documentacion matematica (modelo y explicaciones). 

### v0.3.2 — Refinamiento del calculo del impacto y pruebas

- Definición de tipos compartidos y derivadas en Haskell.
- Implementación del paso RK4 con manejo de errores.
- Implementación del refinamiento del impacto mediante
  bisección temporal.
- Incorporación de pruebas de RK4 e impacto con referencias
  analíticas y casos de error.
- Organización de los casos de prueba de Haskell en
  pruebas/casos/haskell/.
- Pendiente: confirmar y registrar la ejecución de las pruebas,
  completar la documentación de la persona 1 y revisar
  la integración con la persona 2.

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