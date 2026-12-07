# Casos de prueba compartidos

Consolidación de la persona 3. Define qué se prueba, con qué
datos y qué resultado se espera en **ambas** implementaciones.

Los resultados esperados provienen de requisitos o de soluciones
analíticas del modelo. No se copiaron salidas de los programas.
Las evidencias reales de ejecución se registran en
`pruebas/resultados/`.

Los identificadores de RK4, impacto y convergencia coinciden con
los definidos por la persona 1 en `pruebas/casos/haskell/`.
Los casos marcados con **(S)** se añadieron en el núcleo Scheme;
se recomienda incorporarlos también a Haskell.

## 1. Configuración común

Salvo indicación contraria, todos los casos usan la configuración
de `docs/IMPLEMENTACION.md`, sección 10:

| Parámetro | Valor |
|---|---:|
| Gravedad | 9.81 m/s² |
| Velocidad objetivo | 8 / 3.6 m/s |
| Paso máximo | 0.02 s |
| Factor de escala temporal | 0.2 |
| Tolerancia temporal del impacto | 1e-8 s |
| Tolerancia de velocidad | 1e-6 m/s |
| Máximo de pasos de simulación | 10 000 000 |
| Máximo de iteraciones del impacto | 80 |
| Máximo de duplicaciones de beta | 60 |
| Máximo de iteraciones de beta | 80 |
| Tiempo de referencia para beta | 1 s |

## 2. Referencias analíticas

Desde el reposo, con $\tau=m/\beta$ y $v_t=g\tau$:

$$
v(t)=v_t\left(1-e^{-t/\tau}\right)
$$

$$
x(t)=v_t\left[t-\tau\left(1-e^{-t/\tau}\right)\right]
$$

Sin resistencia ($\beta=0$):

$$
v(t)=gt,\qquad x(t)=\tfrac{1}{2}gt^2,\qquad
T=\sqrt{2H/g},\qquad v_{\text{libre}}=\sqrt{2gH}
$$

Con $m=\beta=130$ resulta $\tau=1$ s y $v_t=9.81$ m/s, que es
el caso usado en las pruebas del núcleo.

## 3. Núcleo numérico

Responsables: personas 1 (Haskell) y 3 (Scheme).

### 3.1. Derivadas (`calcularDerivadas` / `calcular-derivadas`)

| Caso | Entrada (m, β, v) | Esperado (dx, dv) | Tolerancia |
|---|---|---|---|
| DER-01 **(S)** | 130, 13, 0 | (0, 9.81) | 1e-12 |
| DER-02 **(S)** | 130, 13, 10 | (10, 8.81) | 1e-12 |
| DER-03 **(S)** | 130, 13, 98.1 (velocidad terminal) | (98.1, 0) | 1e-12 |

### 3.2. Paso RK4 (`pasoRK4` / `paso-rk4`)

Tolerancias absolutas aplicadas por separado a distancia (m)
y velocidad (m/s).

| Caso | Entrada | Esperado | Tolerancia |
|---|---|---|---|
| RK4-01 | m=130, β=0, h=0.02, x=0, v=0 | x=0.001962; v=0.1962 | 1e-12 |
| RK4-02 | m=130, β=0, h=0.02, x=10, v=5 | x=10.101962; v=5.1962 | 1e-12 |
| RK4-03 | m=130, β=130, h=0.02, x=0, v=0 | Solución analítica en t=0.02 s | 1e-8 |
| RK4-04 | Masa igual a cero | `PARAMETRO_INVALIDO` | — |
| RK4-05 | Paso igual a cero | `PARAMETRO_INVALIDO` | — |
| RK4-06 | Beta negativo | `PARAMETRO_INVALIDO` | — |
| RK4-07 | Distancia inicial NaN | `PARAMETRO_NO_FINITO` | — |
| RK4-08 **(S)** | m=130, β=0, h=1e308, v=1e308 (desbordamiento) | `DERIVADA_NO_FINITA` o `ESTADO_NO_FINITO` | — |
| RK4-09 **(S)** | Paso desde (3, 4) | El estado original conserva sus valores | — |

RK4 es exacto para polinomios de grado ≤ 4; la caída libre es
cuadrática, por lo que RK4-01 y RK4-02 solo admiten error de redondeo.

### 3.3. Refinamiento del impacto (`refinarImpacto` / `refinar-impacto`)

Paso completo de 0.02 s desde el reposo, salvo indicación.

| Caso | Situación | Esperado |
|---|---|---|
| IMP-01 | Caída libre, altura 0.001 m | Tiempo y estado analíticos |
| IMP-02 | m=β=130; altura = x(0.015) | Tiempo 0.015 s y estado analítico |
| IMP-03 | Altura 100 m: el paso no alcanza el suelo | `INTERVALO_IMPACTO_INVALIDO` |
| IMP-04 | Estado previo (100, 5) con altura 100 m | `INTERVALO_IMPACTO_INVALIDO` |
| IMP-05 | Máximo de iteraciones igual a 1 | `LIMITE_IMPACTO` |
| IMP-06 | Tolerancia temporal igual a cero | `PARAMETRO_INVALIDO` |
| IMP-07 | Masa igual a cero | `PARAMETRO_INVALIDO` propagado desde RK4 |
| IMP-08 **(S)** | Tolerancia 1e-30, máximo 2000 iteraciones | `ESTANCAMIENTO_IMPACTO` |

Criterios de IMP-01 e IMP-02:

- Error absoluto de tiempo ≤ 1e-8 s.
- Error absoluto de distancia ≤ 1e-8 m.
- Error absoluto de velocidad ≤ 1e-7 m/s.

En IMP-08 la tolerancia es menor que la separación entre números
de doble precisión cercanos al instante de impacto (~1.7e-18 s),
de modo que el punto medio termina coincidiendo con un extremo.

### 3.4. Múltiples pasos y convergencia

m=β=130 desde el reposo.

| Caso | Situación | Criterio |
|---|---|---|
| CONV-01 | 100 pasos de 0.02 s, distancia en t=2 | Error ≤ 1e-7 m |
| CONV-02 | 100 pasos de 0.02 s, velocidad en t=2 | Error ≤ 1e-7 m/s |
| CONV-03 | Distancia en t=1 con h = 0.1, 0.05, 0.025 | El error disminuye y cada cociente está entre 12 y 20 |
| CONV-04 | Velocidad en t=1 con h = 0.1, 0.05, 0.025 | El error disminuye y cada cociente está entre 12 y 20 |

El cociente esperado es cercano a 16 (orden global 4).
La banda 12–20 vale para este experimento concreto.

## 4. Simulación, búsqueda y programa completo

Responsables: personas 2 (Haskell) y 4 (Scheme).
Los valores siguientes son referencias analíticas calculadas
de forma independiente; deben comprobarse con cada programa.

### 4.1. Referencias de búsqueda de beta

En estos casos $\tau=m/\beta\approx0.23$ s es mucho menor que el
tiempo de caída, por lo que la velocidad de impacto coincide con
la terminal en doble precisión y $\beta\approx mg/v_{\text{objetivo}}$.

| Caso | Persona (kg) | Equipo (kg) | Altura (m) | β esperado (kg/s) | Tiempo esperado (s) |
|---|---:|---:|---:|---:|---:|
| PROG-01 (enunciado) | 80 | 50 | 1500 | 573.885 | 675.226526 |
| PROG-02 (equipo cero) | 80 | 0 | 1500 | 353.16 | 675.226526 |
| PROG-03 | 70 | 20 | 500 | 397.305 | 225.226526 |
| PROG-04 | 100 | 30 | 50 | 573.885 | 22.726526 |

Criterios:

- Velocidad de impacto: $|v-8/3.6|\leq10^{-6}$ m/s.
- Distancia de impacto: $|x-H|\leq10^{-6}$ m.
- β: error relativo ≤ 1e-5 respecto a la referencia.
- Tiempo: error absoluto ≤ 5e-4 s respecto a la referencia.

Las tolerancias de β y tiempo son más amplias que la de velocidad
porque, cerca de la velocidad terminal, una variación pequeña de
la velocidad implica una variación relativa igual de β
($\partial\beta/\beta\approx-\partial v/v$), y el tiempo acumula
el error de integración de toda la caída.

### 4.2. Validación de entradas

| Caso | Entrada (persona, equipo, altura) | Esperado |
|---|---|---|
| VAL-01 | `abc`, 50, 1500 | Fallo de lectura; código de salida ≠ 0 |
| VAL-02 | 0, 50, 1500 | Masa de persona inválida |
| VAL-03 | -80, 50, 1500 | Masa de persona inválida |
| VAL-04 | 80, -1, 1500 | Masa de equipo inválida |
| VAL-05 | 80, 50, 0 | Altura inválida |
| VAL-06 | 80, 50, `inf` o `nan` | Valor no finito |
| VAL-07 | `1/2`, 50, 1500 | Rechazado (no se aceptan fracciones) |
| VAL-08 | `1e2`, `5.0e1`, `1.5e3` | Aceptado; equivalente a PROG-01 con persona 100 |
| VAL-09 | Fin de entrada antes del tercer dato | Fallo de lectura; código ≠ 0 |

### 4.3. Fallos de cálculo

| Caso | Situación | Esperado |
|---|---|---|
| BUS-01 | Altura 0.2 m ($v_{\text{libre}}\approx1.9809$ m/s < 2.2222) | Objetivo inalcanzable |
| BUS-02 | Máximo de iteraciones de beta igual a 1 | Fallo por límite; sin resultado parcial |
| BUS-03 | Máximo de pasos de simulación igual a 10 | Fallo por límite de pasos |
| BUS-04 | PROG-01 con paso máximo y factor de escala a la mitad | Resultados dentro de las tolerancias de PROG-01 |

### 4.4. Comparación entre lenguajes

Para cada magnitud de PROG-01 a PROG-04:

$$
|a-b|\leq10^{-6}\max(1,|a|,|b|)
$$

Los códigos de error de VAL y BUS deben coincidir en ambos lenguajes.
