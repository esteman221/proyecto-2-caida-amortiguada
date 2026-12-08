# Resultados de pruebas — Programa completo en Haskell

## Resumen

| Batería | Ejecutadas | Aprobadas | Fallidas |
|---|---:|---:|---:|
| RK4 (`PruebaRK4.hs`) | 7 | 7 | 0 |
| Impacto (`PruebaImpacto.hs`) | 7 | 7 | 0 |
| Múltiples pasos y convergencia (`PruebaConvergencia.hs`) | 4 | 4 | 0 |
| Validación y lectura (`PruebaValidacion.hs`) | 11 | 11 | 0 |
| Simulación (`PruebaSimulacion.hs`) | 4 | 4 | 0 |
| Búsqueda de beta (`PruebaBusqueda.hs`) | 8 | 8 | 0 |
| **Total** | **41** | **41** | **0** |

Todas las baterías y el programa principal (`src/haskell/Main.hs`) compilaron
con `ghc -O2 -Wall` (y `-Wall` en las baterías del núcleo) sin errores ni
advertencias, devolviendo código de salida `0`.

## Entorno y trazabilidad

- **Fecha**: 7 de diciembre de 2026.
- **Sistema**: Windows (PowerShell).
- **Compilador**: GHC `9.6.7` (`The Glorious Glasgow Haskell Compilation System, version 9.6.7`, instalado vía GHCup).
- **Rama de trabajo**: `haskell-integracion` (creada desde `main`, commit base `1060dde`).
- **Configuración**: la de `docs/IMPLEMENTACION.md` §10, salvo los cambios explícitos indicados en `pruebas/casos/casos-de-prueba.md`.

## Ejecución del programa completo (`build/haskell/paracaidista.exe`)

### Caso de referencia (`PROG-01`: 80 kg, 50 kg, 1500 m)

Comando (PowerShell):

```powershell
"80`n50`n1500" | .\build\haskell\paracaidista.exe
```

Salida obtenida (código de salida `0`):

```text
Resultados de la simulacion:
  Coeficiente beta:      573.885154724 kg/s
  Tiempo de caida:       675.226708140 s
  Distancia descendida:  1499.999999991 m
  Velocidad de impacto:  2.222221623 m/s
  Velocidad de impacto:  7.999997843 km/h
  Pasos de integracion:  33762
```

- Diferencia de distancia respecto a `1500 m`: `9e-9 m` (`<= 1e-6 m`).
- Diferencia de velocidad respecto a `8/3.6 m/s`: `5.99e-7 m/s` (`<= 1e-6 m/s`).
- Coincidencia con la salida registrada de Scheme (`pruebas/resultados/resultados-scheme.md`): idéntica en las 9 cifras decimales mostradas y en la cantidad de pasos (`33762`), cumpliendo holgadamente el criterio $|a - b| \le 10^{-6}\max(1, |a|, |b|)$.

### Otros casos válidos (`PROG-02` a `PROG-04`)

| Caso | Entradas (persona, equipo, altura) | Beta (kg/s) | Tiempo (s) | Distancia (m) | Velocidad (m/s) | Velocidad (km/h) | Pasos | Código |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| PROG-02 | 80, 0, 1500 | 353.160095215 | 675.226708140 | 1499.999999991 | 2.222221623 | 7.999997843 | 33762 | 0 |
| PROG-03 | 70, 20, 500 | 397.305107117 | 225.226586824 | 500.000000005 | 2.222221623 | 7.999997843 | 11262 | 0 |
| PROG-04 | 100, 30, 50 | 573.885154724 | 22.726532226 | 50.000000000 | 2.222221623 | 7.999997843 | 1137 | 0 |

### Casos de error en consola

| Caso | Entrada | Salida en `stderr` | Código de salida | Estado |
|---|---|---|---:|---|
| VAL-01 | `abc`, `50`, `1500` | `Error [ERROR_LECTURA]: Formato numerico invalido para la masa del paracaidista: "abc".` | 1 | Aprobado |
| VAL-09 | `80`, `50` (EOF prematuro) | `Error [ERROR_LECTURA]: Fin de entrada prematuro al leer la altura del salto.` | 1 | Aprobado |
| BUS-01 | `80`, `50`, `0.2` | `Error [OBJETIVO_INALCANZABLE]: La velocidad objetivo supera la velocidad de caida libre para esa altura.` | 1 | Aprobado |

## Regresión del núcleo numérico

Las 18 pruebas entregadas por la Persona 1 (`PruebaRK4.hs`, `PruebaImpacto.hs`,
`PruebaConvergencia.hs`) se recompilaron y ejecutaron sobre la rama
`haskell-integracion` sin modificaciones a sus archivos y aprobaron en su
totalidad (`18/18`).
