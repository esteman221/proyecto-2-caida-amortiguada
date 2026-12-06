# Núcleo numérico en Scheme — Persona 3

## 1. Alcance

El núcleo numérico de Scheme implementa:

- Representación del estado, de los resultados y de los fallos.
- Cálculo de derivadas.
- Avance mediante Runge-Kutta de cuarto orden.
- Refinamiento del impacto mediante bisección temporal.

| Archivo | Módulo | Responsabilidad |
|---|---|---|
| `src/scheme/caida/tipos.scm` | `(caida tipos)` | Registros, éxito/fallo y auxiliares numéricos. |
| `src/scheme/caida/modelo.scm` | `(caida modelo)` | `calcular-derivadas`. |
| `src/scheme/caida/rk4.scm` | `(caida rk4)` | `paso-rk4`. |
| `src/scheme/caida/impacto.scm` | `(caida impacto)` | `refinar-impacto`. |

La configuración predeterminada, la simulación completa, la búsqueda
de beta y la entrada/salida corresponden a la persona 4.

Implementación objetivo: GNU Guile 3.0, solo con bibliotecas incluidas
(SRFI-9 para registros).

## 2. Enfoque funcional

- Todos los registros se definen con SRFI-9 **sin modificadores**.
- No se usa `set!` ni estado global mutable.
- Cada paso devuelve un estado nuevo; el estado recibido no cambia.
- La bisección del impacto es una recursión de cola con contador
  explícito de iteraciones.
- Los fallos se devuelven como valores, nunca como excepciones
  ni como valores especiales (`-1`, `NaN`).
- Ninguna función del núcleo lee ni imprime.

## 3. Representación de datos

### 3.1. Registros

| Registro | Constructor | Accesores |
|---|---|---|
| Estado | `(crear-estado x v)` | `estado-x`, `estado-v` |
| Derivadas | `(crear-derivadas dx dv)` | `derivadas-dx`, `derivadas-dv` |
| DatosEntrada | `(crear-datos-entrada masa-persona masa-equipo altura)` | `datos-entrada-masa-persona`, `datos-entrada-masa-equipo`, `datos-entrada-altura` |
| DatosValidados | `(crear-datos-validados masa-total altura)` | `datos-validados-masa-total`, `datos-validados-altura` |
| Impacto | `(crear-impacto dt estado)` | `impacto-dt`, `impacto-estado` |
| Simulacion | `(crear-simulacion tiempo estado pasos)` | `simulacion-tiempo`, `simulacion-estado`, `simulacion-pasos` |
| SolucionBeta | `(crear-solucion-beta beta simulacion)` | `solucion-beta`, `solucion-simulacion` |
| Configuracion | `(crear-configuracion ...)`, 11 campos en el orden de `docs/IMPLEMENTACION.md` §10 | `configuracion-gravedad`, `configuracion-velocidad-objetivo`, `configuracion-paso-maximo`, `configuracion-factor-escala-temporal`, `configuracion-tolerancia-temporal`, `configuracion-tolerancia-velocidad`, `configuracion-max-pasos-simulacion`, `configuracion-max-iteraciones-impacto`, `configuracion-max-duplicaciones-beta`, `configuracion-max-iteraciones-beta`, `configuracion-tiempo-referencia-beta` |

Cada registro tiene además su predicado (`estado?`, `impacto?`, …).

Los campos numéricos reales deben ser inexactos (`1.0`, no `1`).
Los límites de iteraciones y pasos son enteros exactos.

### 3.2. Éxito y fallo

Equivalen a `Either ErrorCalculo a` de Haskell:

| Scheme | Haskell |
|---|---|
| `(exito valor)`, `exito?`, `exito-valor` | `Right valor` |
| `(fallo codigo mensaje)`, `fallo?`, `fallo-codigo`, `fallo-mensaje` | `Left (ErrorCalculo codigo mensaje)` |
| `(encadenar resultado procedimiento)` | `resultado >>= procedimiento` |

`codigo` es una cadena con los mismos nombres que en Haskell,
para que la comparación entre lenguajes clasifique igual los errores.

### 3.3. Auxiliares

- `(real-finito? valor)`: real que no es NaN ni infinito.
- `(todos-finitos? lista)`: todos los elementos cumplen `real-finito?`.

## 4. Contratos

### 4.1. `calcular-derivadas`

```scheme
(calcular-derivadas configuracion masa beta velocidad) ; -> derivadas
```

$$
f(v)=\left(v,\; g-\frac{\beta}{m}v\right)
$$

Precondiciones: $m>0$, $\beta\geq0$, valores finitos. No valida:
es una operación interna; `paso-rk4` valida antes de llamarla.

### 4.2. `paso-rk4`

```scheme
(paso-rk4 configuracion masa beta h estado) ; -> (exito estado) | (fallo ...)
```

$$
\begin{aligned}
k_1&=f(v)\\
k_2&=f\!\left(v+\tfrac{h}{2}k_{1,v}\right)\\
k_3&=f\!\left(v+\tfrac{h}{2}k_{2,v}\right)\\
k_4&=f\!\left(v+hk_{3,v}\right)\\
(x,v)_{\text{nuevo}}&=(x,v)+\tfrac{h}{6}(k_1+2k_2+2k_3+k_4)
\end{aligned}
$$

Las pendientes no incluyen el factor $h$. Como $f$ no depende de $x$
ni de $t$, solo se calculan las velocidades intermedias.

| Código | Condición |
|---|---|
| `PARAMETRO_NO_FINITO` | masa, beta, h, g, x o v no son reales finitos |
| `PARAMETRO_INVALIDO` | $m\leq0$, $\beta<0$, $h\leq0$ o $g\leq0$ |
| `DERIVADA_NO_FINITA` | alguna pendiente no es finita |
| `ESTADO_NO_FINITO` | el estado calculado no es finito |

### 4.3. `refinar-impacto`

```scheme
(refinar-impacto configuracion masa beta altura h previo)
; -> (exito impacto) | (fallo ...)
```

Precondiciones comprobadas: `previo` antes del suelo ($x<H$),
un paso completo de duración $h$ alcanza $x\geq H$, y altura, $h$,
tolerancia temporal y límite de iteraciones positivos.

Algoritmo: intervalo $[a,b]=[0,h]$. Mientras $b-a>\varepsilon$:
$c=a+(b-a)/2$; se calcula `(paso-rk4 … c previo)`; si $x(c)<H$
entonces $a\leftarrow c$, si no $b\leftarrow c$. Al terminar se
evalúa el punto medio final y se devuelve
`(crear-impacto medio estado)`.

`impacto-dt` es relativo al estado previo. La simulación debe sumarlo
a su tiempo acumulado. La distancia final no se fuerza a valer $H$.

Todas las evaluaciones parten del mismo `previo`.

| Código | Condición |
|---|---|
| `PARAMETRO_NO_FINITO` | algún parámetro o el estado previo no es finito |
| `PARAMETRO_INVALIDO` | altura, h o tolerancia ≤ 0, o límite no entero positivo |
| `INTERVALO_IMPACTO_INVALIDO` | previo ya en el suelo, o el paso no alcanza el suelo |
| `LIMITE_IMPACTO` | se agotaron las iteraciones sin cumplir la tolerancia |
| `ESTANCAMIENTO_IMPACTO` | el punto medio coincide con un extremo |
| Códigos de `paso-rk4` | se propagan sin cambios |

## 5. Ejemplos de uso (para la persona 4)

```scheme
(use-modules (caida tipos) (caida rk4) (caida impacto))

(define config
  (crear-configuracion 9.81 (/ 8.0 3.6) 0.02 0.2 1e-8 1e-6
                       10000000 80 60 80 1.0))

;; Un paso desde el reposo.
(define r (paso-rk4 config 130.0 0.0 0.02 (crear-estado 0.0 0.0)))
(if (exito? r)
    (estado-x (exito-valor r))   ; => 0.001962
    (fallo-mensaje r))

;; Esqueleto de un ciclo de simulación con propagación de fallos.
(define (avanzar config masa beta altura h tiempo estado pasos)
  (encadenar
   (paso-rk4 config masa beta h estado)
   (lambda (siguiente)
     (if (< (estado-x siguiente) altura)
         (avanzar config masa beta altura h (+ tiempo h) siguiente (+ pasos 1))
         (encadenar
          (refinar-impacto config masa beta altura h estado)
          (lambda (impacto)
            (exito (crear-simulacion (+ tiempo (impacto-dt impacto))
                                     (impacto-estado impacto)
                                     (+ pasos 1)))))))))
```

El esqueleto anterior es solo ilustrativo: la simulación real debe
además validar parámetros, aplicar `max-pasos-simulacion` y
detectar falta de avance temporal (`docs/IMPLEMENTACION.md` §12–13).

## 6. Pruebas

Desde la raíz del repositorio, con Guile 3.0:

```sh
sh pruebas/scheme/ejecutar-pruebas.sh
```

O cada batería por separado:

```sh
guile --no-auto-compile -L src/scheme -L pruebas/scheme -s pruebas/scheme/prueba-rk4.scm
```

| Archivo | Casos |
|---|---|
| `pruebas/scheme/prueba-modelo.scm` | DER-01 a DER-03 |
| `pruebas/scheme/prueba-rk4.scm` | RK4-01 a RK4-09 |
| `pruebas/scheme/prueba-impacto.scm` | IMP-01 a IMP-08 |
| `pruebas/scheme/prueba-convergencia.scm` | CONV-01 a CONV-04 |
| `pruebas/scheme/comun.scm` | Configuración de prueba y utilidades |

Los casos y criterios están en `pruebas/casos/casos-de-prueba.md`;
las evidencias en `pruebas/resultados/scheme-nucleo.md`.

## 7. Diferencias con el núcleo Haskell

- Mismo orden de parámetros, mismas condiciones y mismos códigos.
- En Scheme el límite de iteraciones del impacto se valida además
  como entero exacto, porque el lenguaje no lo garantiza por tipos.
- Se añadieron casos DER-01–03, RK4-08–09 e IMP-08, no presentes
  en Haskell.
