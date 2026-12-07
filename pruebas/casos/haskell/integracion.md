# Casos de prueba — Integración Haskell (Persona 2)

Estos casos complementan las baterías del núcleo (`rk4.md`, `impacto.md` y
`convergencia.md`) y se corresponden con la definición compartida en
`pruebas/casos/casos-de-prueba.md`.

Las evidencias reales de ejecución se registran en
`pruebas/resultados/resultados-haskell.md`.

## 1. Validación y lectura (`PruebaValidacion.hs`)

| Caso | Entrada | Resultado esperado |
|---|---|---|
| VAL-01 | `abc`, `50`, `1500` | Error `ERROR_LECTURA` |
| VAL-02 | `0`, `50`, `1500` | Error `MASA_PERSONA_INVALIDA` |
| VAL-03 | `-80`, `50`, `1500` | Error `MASA_PERSONA_INVALIDA` |
| VAL-04 | `80`, `-1`, `1500` | Error `MASA_EQUIPO_INVALIDA` |
| VAL-05 | `80`, `50`, `0` | Error `ALTURA_INVALIDA` |
| VAL-06a | `80`, `50`, `inf` o `nan` (texto) | Error `ERROR_LECTURA` |
| VAL-06b | `80`, `50`, `1/0` o `0/0` (puro) | Error `PARAMETRO_NO_FINITO` |
| VAL-07 | `1/2`, `50`, `1500` | Error `ERROR_LECTURA` |
| VAL-08 | ` 1e2 `, ` 5.0e1 `, ` 1.5e3 ` | Válido: masa total `150`, altura `1500` (tol. `1e-12`) |
| VAL-09 | Fin de entrada tras dos líneas | Error `ERROR_LECTURA` |
| VAL-extra | `1+2i`, `80 kg`, `1e500` | `ERROR_LECTURA` para formato inválido; `PARAMETRO_NO_FINITO` para desbordamiento |

## 2. Simulación con beta fijo (`PruebaSimulacion.hs`)

| Caso | Entrada | Resultado esperado | Tolerancia |
|---|---|---|---|
| SIM-01 | `m=130`, `H=100`, `beta=0` | Tiempo $\sqrt{2H/g}$, distancia $H$, velocidad $\sqrt{2gH}$ | Tiempo `1e-8` s; distancia `1e-6` m; velocidad `1e-7` m/s |
| SIM-02 | `m=130`, `H=50`, `beta=130` | Distancia $H$ y coincidencia con solución analítica $(x(t), v(t))$ | Distancia a $H$ `1e-6` m; error analítico `1e-7` |
| BUS-03 | `m=130`, `H=1500`, `beta=0`, `maxPasosSimulacion=10` | Error `LIMITE_SIMULACION` | No aplica |
| SIM-03 | Masa 0, altura 0, beta -1, beta NaN, `pasoMaximo=0` | `PARAMETRO_INVALIDO` o `PARAMETRO_NO_FINITO` | No aplica |

## 3. Búsqueda automática de beta (`PruebaBusqueda.hs`)

Criterios para `PROG-01` a `PROG-04` y `BUS-04`:

- Velocidad de impacto: $|v - 8/3.6| \le 10^{-6}\ \text{m/s}$.
- Distancia de impacto: $|x - H| \le 10^{-6}\ \text{m}$.
- Beta: error relativo $\le 10^{-5}$ respecto a la referencia analítica.
- Tiempo: error absoluto $\le 5\times 10^{-4}\ \text{s}$ respecto a la referencia analítica.

| Caso | Masa total (kg) | Altura (m) | Resultado esperado |
|---|---:|---:|---|
| PROG-01 | 130 | 1500 | $\beta \approx 573.885$ kg/s, $T \approx 675.226526$ s |
| PROG-02 | 80 | 1500 | $\beta \approx 353.16$ kg/s, $T \approx 675.226526$ s |
| PROG-03 | 90 | 500 | $\beta \approx 397.305$ kg/s, $T \approx 225.226526$ s |
| PROG-04 | 130 | 50 | $\beta \approx 573.885$ kg/s, $T \approx 22.726526$ s |
| BUS-01 | 130 | 0.2 | Error `OBJETIVO_INALCANZABLE` |
| BUS-02 | 130 | 1500 (`maxIteracionesBeta=1`) | Error `LIMITE_BETA` |
| BUS-04 | 130 | 1500 (`pasoMaximo=0.01`, `factorEscalaTemporal=0.1`) | Mismos criterios de `PROG-01` |
| BUS-extra | 130 | 10 (`velocidadObjetivo = sqrt(2gH)`) | $\beta = 0$ y $|v - v_{\text{libre}}| \le 10^{-6}\ \text{m/s}$ |
