# Resultados de pruebas — Núcleo Scheme

## Resumen

| Batería | Ejecutadas | Aprobadas | Fallidas |
|---|---:|---:|---:|
| Derivadas | 3 | 3 | 0 |
| RK4 | 9 | 9 | 0 |
| Impacto | 8 | 8 | 0 |
| Múltiples pasos y convergencia | 4 | 4 | 0 |
| Total | 24 | 24 | 0 |

Comando: `sh pruebas/scheme/ejecutar-pruebas.sh` (código de salida 0).

## Entorno y trazabilidad

- Fecha: 5 de diciembre de 2026.
- Sistema: Windows 11 con WSL2 (Ubuntu), kernel 6.18.58.1-microsoft-standard-WSL2.
- Intérprete: GNU Guile 3.0.11.
- Rama: `scheme-nucleo`.
- Código evaluado: commit `c89d4ba` (v0.3.7 — Núcleo numérico en Scheme).
- Configuración: la de `docs/IMPLEMENTACION.md` §10, salvo los cambios
  que cada caso indica en `pruebas/casos/casos-de-prueba.md`.

## Derivadas

- [x] DER-01: derivadas desde el reposo.
- [x] DER-02: derivadas con resistencia.
- [x] DER-03: aceleración nula en velocidad terminal.

## RK4

- [x] RK4-01: caída libre desde reposo.
- [x] RK4-02: caída libre con estado inicial no nulo.
- [x] RK4-03: resistencia comparada con solución analítica.
- [x] RK4-04: rechazo de masa cero.
- [x] RK4-05: rechazo de paso cero.
- [x] RK4-06: rechazo de beta negativo.
- [x] RK4-07: rechazo de estado con NaN.
- [x] RK4-08: detección de estado no finito por desbordamiento.
- [x] RK4-09: el estado original no se modifica.

## Impacto

- [x] IMP-01: impacto en caída libre.
- [x] IMP-02: impacto con resistencia.
- [x] IMP-03: rechazo de un paso que no alcanza el suelo.
- [x] IMP-04: rechazo de estado previo en el suelo.
- [x] IMP-05: detección del límite de iteraciones.
- [x] IMP-06: rechazo de tolerancia temporal cero.
- [x] IMP-07: propagación del error de masa desde RK4.
- [x] IMP-08: detección de estancamiento numérico.

## Múltiples pasos y convergencia

- [x] CONV-01: posición después de 100 pasos.
- [x] CONV-02: velocidad después de 100 pasos.
- [x] CONV-03: convergencia de posición.
- [x] CONV-04: convergencia de velocidad.

Salida del programa de pruebas:

| Caso | Error de posición (m) | Error de velocidad (m/s) |
|---|---:|---:|
| t=2, h=0.02 (100 pasos) | 3.599886611027614e-9 | 3.599886611027614e-9 |
| t=1, h=0.1 | 3.269094760227631e-6 | 3.2690947593394526e-6 |
| t=1, h=0.05 | 1.9596551403822104e-7 | 1.9596551492639946e-7 |
| t=1, h=0.025 | 1.1995098248007707e-8 | 1.1995097359829288e-8 |

Cocientes de reducción del error: 16.682 y 16.337 (posición y
velocidad), compatibles con el orden global cuatro de RK4.

## Comparación con el núcleo Haskell

Los errores de convergencia coinciden con los registrados en
`pruebas/resultados/haskell-nucleo.md` (rama `haskell-nucleo`)
en todas las cifras que ese registro muestra. Esto indica que ambos
núcleos realizan las mismas operaciones de punto flotante. No
sustituye la comparación con las referencias analíticas, que sí se
realizó en cada caso.

## Comprobación del ejecutor

Se forzó una prueba fallida con `informar-pruebas`: mostró `[FALLO]`
y terminó con código de salida 1.

## Pendiente

- Integración con la simulación y la búsqueda de beta (persona 4).
- Casos PROG, VAL y BUS de `casos-de-prueba.md` sobre el programa completo.
