# Resultados de pruebas — Núcleo Haskell

## Resumen

Se ejecutaron las baterías de pruebas de RK4 y refinamiento
del impacto. Las 14 pruebas finalizaron correctamente.

| Batería | Ejecutadas | Aprobadas | Fallidas |
|---|---:|---:|---:|
| RK4 | 7 | 7 | 0 |
| Impacto | 7 | 7 | 0 |
| Múltiples pasos y convergencia | 4 | 4 | 0 |
| Total | 18 | 18 | 0 |

Realizado el dia Viernes 4 de Diciembre, a las 1:01pm. 

## Resultados de RK4

- [x] RK4-01: caída libre desde reposo.
- [x] RK4-02: caída libre con estado inicial no nulo.
- [x] RK4-03: resistencia comparada con solución analítica.
- [x] RK4-04: rechazo de masa cero.
- [x] RK4-05: rechazo de paso cero.
- [x] RK4-06: rechazo de beta negativo.
- [x] RK4-07: rechazo de estado con NaN.

Mensaje final del ejecutable:

> Todas las pruebas de RK4 pasaron.

## Resultados de impacto

- [x] IMP-01: impacto en caída libre.
- [x] IMP-02: impacto con resistencia.
- [x] IMP-03: rechazo de un paso que no alcanza el suelo.
- [x] IMP-04: rechazo de estado previo en el suelo.
- [x] IMP-05: detección del límite de iteraciones.
- [x] IMP-06: rechazo de tolerancia temporal cero.
- [x] IMP-07: propagación del error de masa desde RK4.

Mensaje final del ejecutable:

> Todas las pruebas de impacto pasaron.

## Resultados de múltiples pasos y convergencia

Las cuatro comprobaciones finalizaron correctamente:

- [x] CONV-01: posición después de 100 pasos.
- [x] CONV-02: velocidad después de 100 pasos.
- [x] CONV-03: convergencia de posición.
- [x] CONV-04: convergencia de velocidad.

### Evolución hasta t=2 s

Se realizaron 100 pasos de 0.02 segundos.

| Magnitud | Error absoluto |
|---|---:|
| Posición | 3.599886611028e-9 m |
| Velocidad | 3.599886611028e-9 m/s |

Ambos errores son inferiores a las tolerancias de 1e-7
en sus respectivas unidades.

### Convergencia hasta t=1 s

| Paso (s) | Error de posición (m) | Error de velocidad (m/s) |
|---|---:|---:|
| 0.100 | 3.269094760228e-6 | 3.269094759339e-6 |
| 0.050 | 1.959655140382e-7 | 1.959655149264e-7 |
| 0.025 | 1.199509824801e-8 | 1.199509735983e-8 |

Los cocientes de reducción del error son aproximadamente
16.68 y 16.34 para ambas magnitudes.

Estos resultados son compatibles con el orden global cuatro
de RK4 para el caso probado.

Mensaje final del ejecutable:

> Todas las pruebas de convergencia pasaron.

La compilación mostrada no presentó errores ni advertencias.

## Verificaciones pendientes

- Completar la identificación del entorno y del código evaluado.
- Comprobar la integración con la simulación de la persona 2.
- Validar el programa completo cuando estén disponibles
  la simulación y la búsqueda de beta.

## Entorno y trazabilidad

- Sistema operativo: CachyOS.
- Compilador: GHC 9.6.7.
- Fecha de registro de las evidencias: 4 de diciembre de 2026.
- Rama de trabajo: haskell-nucleo.
- Commit de referencia al cierre:
  aec1f4e97e36d8c2e57efaf0bdc5f55c1b3a816b.
- Descripción del commit: v0.3.5 — Pruebas y Documentacion.
- Árbol de trabajo limpio al consultar la referencia.

Las 18 pruebas fueron ejecutadas por el integrante y sus salidas
se incorporaron al registro.

El hash anterior identifica el repositorio al consultar la
trazabilidad. No se capturó un hash junto a cada ejecución
original de las pruebas.

## Alcance de la verificación

Los resultados confirman la aprobación de los casos enumerados.

No constituyen todavía una validación de:

- La evolución con resistencia durante muchos pasos.
- La convergencia al reducir el paso temporal.
- La simulación completa y búsqueda automática de beta.
- La integración con los módulos de la persona 2.