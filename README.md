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

## Núcleo Scheme (persona 3)

- Documentación: [docs/NUCLEO-SCHEME-P3.md](docs/NUCLEO-SCHEME-P3.md)
- Uso de IA: [docs/USO-IA-P3.md](docs/USO-IA-P3.md)
- Casos compartidos: [pruebas/casos/casos-de-prueba.md](pruebas/casos/casos-de-prueba.md)
- Pruebas (Guile 3.0, desde la raíz): `sh pruebas/scheme/ejecutar-pruebas.sh`

## Versionamiento

### v0.3.7 — Núcleo numérico en Scheme

- Tipos SRFI-9 inmutables, derivadas, paso RK4 y refinamiento
  del impacto en `src/scheme/caida/`, con los mismos contratos
  y códigos de error que el núcleo Haskell.
- 24 pruebas aprobadas con GNU Guile 3.0.11
  (`pruebas/resultados/scheme-nucleo.md`).
- Casos de prueba compartidos consolidados, con referencias
  analíticas para la búsqueda de beta.
- Pendiente: simulación, búsqueda de beta y programa (persona 4).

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