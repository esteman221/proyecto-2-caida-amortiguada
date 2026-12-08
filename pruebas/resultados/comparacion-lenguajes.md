# Comparación de resultados entre Haskell y Scheme

Consolidación de la comparación entre la implementación completa en **Haskell**
(Personas 1 y 2) y la implementación completa en **Scheme** (Personas 3 y 4),
conforme a `docs/CONTEXTO-Y-DISTRIBUCION.md` §12, `docs/IMPLEMENTACION.md` §18.4
y `pruebas/casos/casos-de-prueba.md` §4.4.

## 1. Entornos y versiones evaluadas

| Aspecto | Haskell (Personas 1 y 2) | Scheme (Personas 3 y 4) |
|---|---|---|
| Compilador / intérprete | GHC `9.6.7` | GNU Guile `3.0.11` |
| Dependencias | Solo `base` | Solo módulos incluidos con Guile |
| Sistema de ejecución | Windows (PowerShell) | Windows con WSL2 (Ubuntu) |
| Commit evaluado | `56dc682` (`haskell-integracion`) | `505a7cd` / `1060dde` (`scheme-integracion` en `main`) |
| Configuración numérica | `docs/IMPLEMENTACION.md` §10 | `docs/IMPLEMENTACION.md` §10 |
| Baterías aprobadas | 41 / 41 (6 baterías) | 47 / 47 (7 baterías) |
| Registro de evidencias | `pruebas/resultados/resultados-haskell.md` | `pruebas/resultados/resultados-scheme.md` |

## 2. Criterio de comparación

Para cada magnitud numérica $(a, b)$ obtenida en las mismas unidades del
Sistema Internacional:

$$
|a - b| \le 10^{-6}\max(1, |a|, |b|)
$$

Además, todos los códigos de error de las familias `VAL` y `BUS` deben coincidir
exactamente en ambos lenguajes, y el programa completo debe devolver código de
salida `0` en éxito y distinto de `0` en fallo.

## 3. Comparación del caso de referencia (`PROG-01`: 80 kg, 50 kg, 1500 m)

Ambos programas se ejecutaron con exactamente las mismas entradas (`80`, `50`,
`1500`) y la misma configuración predeterminada:

| Magnitud | Haskell (GHC 9.6.7) | Scheme (Guile 3.0.11) | Diferencia $\|a - b\|$ | Tolerancia permitida | Estado |
|---|---:|---:|---:|---:|---|
| Coeficiente $\beta$ (kg/s) | `573.885154724` | `573.885154724` | `0.000000000` | `5.74e-4` | Aprobado |
| Tiempo de caída (s) | `675.226708140` | `675.226708140` | `0.000000000` | `6.75e-4` | Aprobado |
| Distancia descendida (m) | `1499.999999991` | `1499.999999991` | `0.000000000` | `1.50e-3` | Aprobado |
| Velocidad de impacto (m/s) | `2.222221623` | `2.222221623` | `0.000000000` | `2.22e-6` | Aprobado |
| Velocidad de impacto (km/h) | `7.999997843` | `7.999997843` | `0.000000000` | `8.00e-6` | Aprobado |
| Pasos de integración | `33762` | `33762` | `0` | — | Idéntico |

Observaciones:

- Las salidas de ambos lenguajes coinciden en las **9 cifras decimales**
  presentadas y realizan exactamente la misma cantidad de pasos exteriores
  (`33762`).
- Respecto a las referencias analíticas de `pruebas/casos/casos-de-prueba.md`:
  - Error de velocidad frente a $8/3.6\ \text{m/s}$: `5.99e-7 m/s` ($\le 10^{-6}\ \text{m/s}$).
  - Error de distancia frente a `1500 m`: `9e-9 m` ($\le 10^{-6}\ \text{m}$).
  - Error relativo de $\beta$ frente a `573.885 kg/s`: `2.70e-7` ($\le 10^{-5}$).
  - Error de tiempo frente a `675.226526 s`: `1.82e-4 s` ($\le 5\times 10^{-4}\ \text{s}$).

## 4. Casos adicionales de búsqueda (`PROG-02` a `PROG-04` y `BUS-04`)

| Caso | Entradas (kg, kg, m) | Referencia analítica ($\beta$, $T$) | Haskell (salida registrada) | Scheme (`prueba-busqueda.scm`) | Estado |
|---|---|---|---|---|---|
| PROG-02 | 80, 0, 1500 | `353.16 kg/s`, `675.226526 s` | `353.160095215 kg/s`, `675.226708140 s`, `7.999997843 km/h`, `33762` pasos | Aprobado bajo las mismas tolerancias | Aprobado en ambos |
| PROG-03 | 70, 20, 500 | `397.305 kg/s`, `225.226526 s` | `397.305107117 kg/s`, `225.226586824 s`, `7.999997843 km/h`, `11262` pasos | Aprobado bajo las mismas tolerancias | Aprobado en ambos |
| PROG-04 | 100, 30, 50 | `573.885 kg/s`, `22.726526 s` | `573.885154724 kg/s`, `22.726532226 s`, `7.999997843 km/h`, `1137` pasos | Aprobado bajo las mismas tolerancias | Aprobado en ambos |
| BUS-04 | 80, 50, 1500 ($h_{\max}=0.01$, $c=0.1$) | Mismos criterios de `PROG-01` | Aprobado (`PruebaBusqueda.hs`) | Aprobado (`prueba-busqueda.scm`) | Aprobado en ambos |

> **Nota metodológica:** En `pruebas/resultados/resultados-scheme.md` se registró
> la salida impresa detallada de consola para `PROG-01` y la aprobación completa
> de la batería `prueba-busqueda.scm` (`8/8`, que incluye `PROG-02`, `PROG-03`,
> `PROG-04` y `BUS-04`). Conforme a `docs/CONTEXTO-Y-DISTRIBUCION.md` §14.4, no se
> transcriben ni suponen decimales individuales de Scheme para `PROG-02`..`PROG-04`
> sin haberlos capturado en consola; en un entorno con GNU Guile 3.0 instalado
> pueden verificarse directamente con:
>
> ```sh
> printf "80\n0\n1500\n" | guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
> printf "70\n20\n500\n" | guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
> printf "100\n30\n50\n" | guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
> ```

## 5. Comparación del núcleo numérico (múltiples pasos y convergencia)

De `pruebas/resultados/haskell-nucleo.md` y `pruebas/resultados/scheme-nucleo.md`
(caso $m = \beta = 130$, $g = 9.81$, desde el reposo):

| Caso | Error posición Haskell (m) | Error posición Scheme (m) | Error velocidad Haskell (m/s) | Error velocidad Scheme (m/s) |
|---|---:|---:|---:|---:|
| $t=2$, $h=0.02$ (100 pasos) | `3.599886611028e-9` | `3.599886611027614e-9` | `3.599886611028e-9` | `3.599886611027614e-9` |
| $t=1$, $h=0.100$ | `3.269094760228e-6` | `3.269094760227631e-6` | `3.269094759339e-6` | `3.2690947593394526e-6` |
| $t=1$, $h=0.050$ | `1.959655140382e-7` | `1.9596551403822104e-7` | `1.959655149264e-7` | `1.9596551492639946e-7` |
| $t=1$, $h=0.025$ | `1.199509824801e-8` | `1.1995098248007707e-8` | `1.199509735983e-8` | `1.1995097359829288e-8` |

En ambos lenguajes los cocientes de reducción del error son `16.68` y `16.34`,
compatibles con el orden global 4 de RK4, y las diferencias en doble precisión
IEEE 754 coinciden en todas las cifras reportadas.

## 6. Comparación de clasificación de errores (`VAL`, `SIM` y `BUS`)

Todos los casos de validación y fallos de cálculo producen exactamente el mismo
código de error y código de salida distinto de cero en ambos lenguajes:

| Caso | Situación | Código en Haskell | Código en Scheme | Coincide |
|---|---|---|---|---|
| VAL-01 | Entrada no numérica (`abc`) | `ERROR_LECTURA` | `ERROR_LECTURA` | Sí |
| VAL-02 | Masa de persona igual a `0` | `MASA_PERSONA_INVALIDA` | `MASA_PERSONA_INVALIDA` | Sí |
| VAL-03 | Masa de persona negativa (`-80`) | `MASA_PERSONA_INVALIDA` | `MASA_PERSONA_INVALIDA` | Sí |
| VAL-04 | Masa de equipo negativa (`-1`) | `MASA_EQUIPO_INVALIDA` | `MASA_EQUIPO_INVALIDA` | Sí |
| VAL-05 | Altura igual a `0` | `ALTURA_INVALIDA` | `ALTURA_INVALIDA` | Sí |
| VAL-06a | Texto `inf` / `nan` en lectura | `ERROR_LECTURA` | `ERROR_LECTURA` | Sí |
| VAL-06b | `Inf` / `NaN` en validación pura | `PARAMETRO_NO_FINITO` | `PARAMETRO_NO_FINITO` | Sí |
| VAL-07 | Fracción `1/2` | `ERROR_LECTURA` | `ERROR_LECTURA` | Sí |
| VAL-08 | Notación científica (`1e2`, `5.0e1`, `1.5e3`) | Aceptado (`150`, `1500`) | Aceptado (`150`, `1500`) | Sí |
| VAL-09 | Fin de entrada prematuro (EOF) | `ERROR_LECTURA` | `ERROR_LECTURA` | Sí |
| VAL-extra | Complejos (`1+2i`), texto extra (`80 kg`) | `ERROR_LECTURA` | `ERROR_LECTURA` | Sí |
| BUS-01 | Altura `0.2 m` ($v_{\text{libre}} < v_{\text{obj}}$) | `OBJETIVO_INALCANZABLE` | `OBJETIVO_INALCANZABLE` | Sí |
| BUS-02 | `maxIteracionesBeta = 1` | `LIMITE_BETA` | `LIMITE_BETA` | Sí |
| BUS-03 | `maxPasosSimulacion = 10` | `LIMITE_SIMULACION` | `LIMITE_SIMULACION` | Sí |
| SIM-03 | Parámetros inválidos / no finitos | `PARAMETRO_INVALIDO` / `PARAMETRO_NO_FINITO` | `PARAMETRO_INVALIDO` / `PARAMETRO_NO_FINITO` | Sí |
| BUS-extra | Caso límite $v_{\text{obj}} = v_{\text{libre}}$ | Éxito con $\beta = 0$ | Éxito con $\beta = 0$ | Sí |

## 7. Comparación funcional y de diseño (Persona 2 vs Persona 4)

| Dimensión | Haskell (Persona 2) | Scheme (Persona 4) |
|---|---|---|
| Módulos de integración | `Configuracion`, `Validacion`, `Simulacion`, `Busqueda`, `EntradaSalida`, `Main` | `configuracion`, `validacion`, `simulacion`, `busqueda`, `entrada-salida`, `main.scm` |
| Representación de éxito / fallo | `Either ErrorCalculo a` (`Right` / `Left`) con notación `do` | Registros SRFI-9 `exito` / `fallo` encadenados con `encadenar` |
| Control de memoria en simulaciones largas | Recursión de cola con acumuladores estrictos (`seq` y campos `!Double` en `Tipos.hs`) | Recursión de cola garantizada por el estándar Scheme (sin `set!`) |
| Validación estricta de texto numérico | Gramática pura `normalizarNumero` + `Text.Read.readMaybe` (solo `base`) | Expresión regular `(ice-9 regex)` + `string->number` sin evaluar código (`eval`) |
| Formato de salida | `Numeric.showFFloat (Just 9)` en `stdout`; errores en `stderr` | `(ice-9 format)` con `~,9f` en `stdout`; errores en `current-error-port` |
| Cobertura de pruebas | 41 pruebas (18 núcleo + 23 integración) | 47 pruebas (24 núcleo + 23 integración) |

La diferencia de 6 pruebas entre ambos totales corresponde únicamente a los casos
adicionales del núcleo marcados con **(S)** en `pruebas/casos/casos-de-prueba.md`
(`DER-01`..`DER-03`, `RK4-08`, `RK4-09`, `IMP-08`) añadidos por la Persona 3;
en la capa de integración (Personas 2 y 4) ambos lenguajes cuentan exactamente
con **23 pruebas equivalentes** (11 de validación, 4 de simulación y 8 de
búsqueda de beta).

## 8. Conclusión

Ambas implementaciones funcionales (Haskell y Scheme) son equivalentes en modelo
matemático, algoritmo numérico, clasificación de errores y resultados:

- En el caso de referencia (`PROG-01`) coinciden en las **9 cifras decimales**
  y en el número exacto de pasos (`33762`), cumpliendo con holgura el criterio
  $|a - b| \le 10^{-6}\max(1, |a|, |b|)$ y las tolerancias frente a las
  referencias analíticas.
- Todos los códigos de error de `VAL`, `SIM` y `BUS` coinciden 1 a 1 entre
  Haskell y Scheme.
