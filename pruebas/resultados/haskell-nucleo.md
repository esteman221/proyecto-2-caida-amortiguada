# Resultados de pruebas — Núcleo Haskell

## Resumen

Se ejecutaron las baterías de pruebas de RK4 y refinamiento
del impacto. Las 14 pruebas finalizaron correctamente.

| Batería | Ejecutadas | Aprobadas | Fallidas |
|---|---:|---:|---:|
| RK4 | 7 | 7 | 0 |
| Impacto | 7 | 7 | 0 |
| Total | 14 | 14 | 0 |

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

## Entorno y trazabilidad

- Sistema operativo: CachyOS.
- Compilador: GHC.
- Versión exacta de GHC: pendiente de registrar.
- Commit evaluado: pendiente de registrar.
- Fecha de ejecución: pendiente de registrar.

Los casos y sus tolerancias están documentados en:

- `../casos/haskell/rk4.md`
- `../casos/haskell/impacto.md`

## Alcance de la verificación

Los resultados confirman la aprobación de los casos enumerados.

No constituyen todavía una validación de:

- La evolución con resistencia durante muchos pasos.
- La convergencia al reducir el paso temporal.
- La simulación completa y búsqueda automática de beta.
- La integración con los módulos de la persona 2.