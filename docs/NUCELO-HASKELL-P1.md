# Núcleo numérico en Haskell — Persona 1

## 1. Alcance

El núcleo numérico implementa:

- Representación del estado y de los resultados.
- Cálculo de derivadas.
- Avance mediante Runge-Kutta de cuarto orden.
- Refinamiento del impacto mediante bisección temporal.

Sus módulos son:

| Archivo | Responsabilidad |
|---|---|
| `src/haskell/Tipos.hs` | Tipos compartidos. |
| `src/haskell/Modelo.hs` | Derivadas del modelo físico. |
| `src/haskell/RK4.hs` | Integración de un paso temporal. |
| `src/haskell/Impacto.hs` | Localización del impacto dentro de un paso. |

La simulación completa, la búsqueda de beta y la interacción
con el usuario corresponden a la persona 2.

Este documento describe el núcleo. La descripción matemática
del programa completo debe incorporar también esas operaciones.

## 2. Estado y parámetros

El estado del paracaidista se representa mediante:

$$
s=(x,v)
$$

Donde:

- $x$ es la distancia descendida, en metros.
- $v$ es la velocidad hacia abajo, en m/s.

Los parámetros físicos son:

- $m>0$: masa total, en kg.
- $\beta\geq0$: coeficiente de resistencia, en kg/s.
- $g>0$: aceleración gravitatoria, en m/s².

El tiempo no forma parte de `Estado`.
La simulación completa mantiene su propio acumulador temporal.

En Haskell:

```haskell
Estado
    { distancia :: Double
    , velocidad :: Double
    }
```

## 3. Función de derivadas

La resistencia del aire es:

$$
R=\beta v
$$

La fuerza neta, tomando hacia abajo como dirección positiva, es:

$$
F=mg-\beta v
$$

Por la segunda ley de Newton:

$$
m\frac{dv}{dt}=mg-\beta v
$$

Dividiendo entre la masa:

$$
\frac{dv}{dt}=g-\frac{\beta}{m}v
$$

La derivada de la distancia es la velocidad:

$$
\frac{dx}{dt}=v
$$

Por tanto, la función vectorial de derivadas es:

$$
f_{g,m,\beta}(x,v)
=
\left(v,\ g-\frac{\beta}{m}v\right)
$$

### Correspondencia con Haskell

```haskell
calcularDerivadas
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Derivadas
```

Orden de los parámetros:

1. Configuración.
2. Masa total.
3. Beta.
4. Velocidad actual.

La función no recibe la posición porque las derivadas de este
modelo no dependen de ella.

Devuelve:

- `derivadaPosicion`: velocidad.
- `derivadaVelocidad`: aceleración.

Esta función interna presupone parámetros válidos.
El módulo RK4 comprueba los parámetros que utiliza y la finitud
de las pendientes calculadas.

## 4. Operador de avance RK4

Se define el operador:

$$
\Phi_{g,m,\beta,h}(s)
$$

como el estado aproximado después de avanzar un intervalo
de duración $h>0$ desde el estado $s$.

Las cuatro pendientes son:

$$
k_1=f_{g,m,\beta}(s)
$$

$$
k_2=f_{g,m,\beta}\left(s+\frac{h}{2}k_1\right)
$$

$$
k_3=f_{g,m,\beta}\left(s+\frac{h}{2}k_2\right)
$$

$$
k_4=f_{g,m,\beta}(s+hk_3)
$$

El nuevo estado se obtiene mediante:

$$
\Phi_{g,m,\beta,h}(s)
=
s+\frac{h}{6}(k_1+2k_2+2k_3+k_4)
$$

Las sumas y multiplicaciones se realizan componente a componente.

### Convención utilizada

Las pendientes $k_i$ no incluyen el factor $h$.

Este factor aparece en las estimaciones intermedias y en
la combinación final.

No debe mezclarse esta convención con otra en la que cada
$k_i$ ya representa un incremento multiplicado por $h$.

### Simplificación del modelo

Como $f$ no depende de $x$, para evaluar las pendientes basta
con calcular las velocidades intermedias:

$$
v_2=v+\frac{h}{2}k_{1v}
$$

$$
v_3=v+\frac{h}{2}k_{2v}
$$

$$
v_4=v+hk_{3v}
$$

Después se actualizan las dos componentes:

$$
x_{\text{nuevo}}
=
x+\frac{h}{6}(k_{1x}+2k_{2x}+2k_{3x}+k_{4x})
$$

$$
v_{\text{nuevo}}
=
v+\frac{h}{6}(k_{1v}+2k_{2v}+2k_{3v}+k_{4v})
$$

Esta simplificación conserva el procedimiento RK4.

### Correspondencia con Haskell

```haskell
pasoRK4
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Estado
    -> Either ErrorCalculo Estado
```

Orden de los parámetros:

1. Configuración.
2. Masa total.
3. Beta.
4. Paso temporal.
5. Estado actual.

Resultado:

- `Right estado`: avance calculado.
- `Left error`: parámetros o cálculo inválidos.

RK4 no decide cuándo detener la caída.
Tampoco selecciona el paso temporal ni acumula el tiempo total.

Esas responsabilidades pertenecen a la simulación.

## 5. Refinamiento del impacto

Sea $H$ la altura inicial y $s_0=(x_0,v_0)$ el estado
inmediatamente anterior al cruce del suelo.

Se requiere:

$$
x_0<H
$$

y que un paso completo alcance o supere el suelo:

$$
\pi_x\left(\Phi_{g,m,\beta,h}(s_0)\right)\geq H
$$

La función $\pi_x$ selecciona la componente de distancia
de un estado.

Se define el residuo numérico:

$$
q(\delta)
=
\pi_x\left(\Phi_{g,m,\beta,\delta}(s_0)\right)-H
$$

El refinamiento busca un tiempo $\delta$ dentro de $[0,h]$
para el que ese residuo sea próximo a cero.

En el extremo inicial se considera:

$$
\Phi_{g,m,\beta,0}(s_0)=s_0
$$

Esta identidad permite definir matemáticamente el intervalo.
La función pública `pasoRK4` exige un paso estrictamente positivo;
el refinamiento no necesita llamarla en el extremo cero.

### Bisección temporal

Inicialmente:

$$
a_0=0,\qquad b_0=h
$$

En cada iteración:

$$
c_n=a_n+\frac{b_n-a_n}{2}
$$

Si $q(c_n)<0$, el estado candidato todavía no alcanza el suelo:

$$
a_{n+1}=c_n,\qquad b_{n+1}=b_n
$$

En caso contrario:

$$
a_{n+1}=a_n,\qquad b_{n+1}=c_n
$$

El criterio de terminación es:

$$
b_n-a_n\leq\varepsilon_t
$$

Entonces se devuelve:

$$
\widehat{\delta}=a_n+\frac{b_n-a_n}{2}
$$

$$
s_{\text{impacto}}
=
\Phi_{g,m,\beta,\widehat{\delta}}(s_0)
$$

Todas las evaluaciones parten de $s_0$.
Los estados candidatos no se encadenan entre sí.

### Alcance de la tolerancia

La tolerancia controla la amplitud del intervalo temporal
de la búsqueda numérica.

No garantiza por sí sola un error físico total de ese tamaño:
también intervienen el error de integración y el redondeo.

La distancia final no se reemplaza artificialmente por $H$.
Se conserva el valor calculado para poder comprobar la diferencia.

La estrategia presupone un cruce adecuado de la trayectoria
numérica dentro del paso. La simulación debe utilizar la política
de paso acordada y validar el comportamiento mediante pruebas.

### Correspondencia con Haskell

```haskell
refinarImpacto
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Double
    -> Estado
    -> Either ErrorCalculo Impacto
```

Orden de los parámetros:

1. Configuración.
2. Masa total.
3. Beta.
4. Altura inicial.
5. Duración del paso que cruza el suelo.
6. Estado anterior al cruce.

El resultado `Impacto` contiene:

- `incrementoTiempo`: tiempo transcurrido desde el estado previo.
- `estadoImpacto`: distancia y velocidad calculadas.

`incrementoTiempo` no es el tiempo total de caída.

## 6. Errores del núcleo

| Código | Significado |
|---|---|
| `PARAMETRO_NO_FINITO` | Una entrada utilizada contiene NaN o infinito. |
| `PARAMETRO_INVALIDO` | Se incumple una restricción de signo o un límite requerido. |
| `DERIVADA_NO_FINITA` | RK4 produjo alguna pendiente no finita. |
| `ESTADO_NO_FINITO` | El estado calculado no es finito. |
| `INTERVALO_IMPACTO_INVALIDO` | El estado previo ya alcanzó el suelo o el paso completo no lo alcanza. |
| `LIMITE_IMPACTO` | No se cumplió la tolerancia dentro del máximo de iteraciones. |
| `ESTANCAMIENTO_IMPACTO` | El punto medio coincide con un extremo antes de converger. |

La persona 2 debe propagar los fallos.

No debe sustituir un fallo por un estado cero, ignorarlo
ni utilizar un resultado parcial para ajustar beta.

## 7. Integración con la persona 2

### 7.1. Configuración

La persona 2 implementará `Configuracion.hs` utilizando
exactamente los campos definidos en `Tipos.hs`.

No debe crear una segunda definición incompatible de
`Estado`, `Configuracion` o los resultados.

### 7.2. Paso de simulación

Desde un tiempo acumulado $t$ y un estado $s$:

1. Calcular `pasoRK4 configuracion masa beta h s`.
2. Si falla, propagar el error.
3. Si la distancia nueva es menor que la altura:
   aceptar el estado nuevo y actualizar el tiempo a $t+h$.
4. Si alcanza o supera la altura:
   llamar a `refinarImpacto` con el estado original $s$.
5. Si el refinamiento tiene éxito:
   devolver el tiempo $t+\text{incrementoTiempo}$ y el estado
   refinado.

No se debe pasar al refinamiento el estado que ya cruzó el suelo.

Tampoco se debe sumar primero el paso completo y después
el incremento refinado, porque se contaría tiempo de más.

### 7.3. Selección del paso

La simulación debe utilizar la política acordada:

$$
h=h_{\max}\quad\text{si }\beta=0
$$

$$
h=\min\left(h_{\max},0.2\frac{m}{\beta}\right)
\quad\text{si }\beta>0
$$

El factor 0.2 se obtiene de `factorEscalaTemporal`,
para que pueda modificarse en las pruebas de convergencia.

### 7.4. Búsqueda de beta

Cada candidato de beta inicia una simulación nueva:

$$
t=0,\qquad s=(0,0)
$$

El núcleo no conserva estados entre simulaciones.

### 7.5. Contador de pasos

`pasosRealizados` contará los pasos de la simulación exterior,
incluido el paso que detecta el cruce del suelo.

Las evaluaciones internas del refinamiento no se sumarán
a ese contador.

## 8. Programación funcional

Las operaciones del núcleo:

- Reciben todos sus parámetros explícitamente.
- Devuelven valores nuevos.
- No realizan entrada/salida.
- No modifican variables globales.
- No alteran los estados recibidos.

La recursión de la bisección representa la evolución
del intervalo de búsqueda.

El uso de `do` con `Either` encadena cálculos que pueden fallar.
No implica por sí mismo entrada/salida.

## 9. Pruebas disponibles

| Ejecutable de prueba | Casos |
|---|---|
| `PruebaRK4.hs` | Caída libre, estado inicial no nulo, resistencia y entradas inválidas. |
| `PruebaImpacto.hs` | Impacto analítico, intervalo inválido, límites y propagación de errores. |

Las definiciones de los casos se encuentran en:

- `pruebas/casos/haskell/rk4.md`
- `pruebas/casos/haskell/impacto.md`

Las pruebas tienen su propio `main`.
No sustituyen al `Main.hs` del programa completo.

### Compilación y ejecución de RK4

```bash
mkdir -p build/pruebas-rk4

ghc -Wall -isrc/haskell \
    -outputdir build/pruebas-rk4 \
    pruebas/haskell/PruebaRK4.hs \
    -o build/pruebas-rk4/prueba-rk4

./build/pruebas-rk4/prueba-rk4
```

### Compilación y ejecución de impacto

```bash
mkdir -p build/pruebas-impacto

ghc -Wall -isrc/haskell \
    -outputdir build/pruebas-impacto \
    pruebas/haskell/PruebaImpacto.hs \
    -o build/pruebas-impacto/prueba-impacto

./build/pruebas-impacto/prueba-impacto
```

Se utilizan directorios de compilación separados porque ambos
archivos de prueba definen un módulo llamado `Main`.

## 10. Validación y entrega

El núcleo Haskell de la persona 1 cuenta con:

- Tipos compartidos.
- Cálculo de derivadas.
- Paso RK4.
- Refinamiento del impacto.
- Documentación matemática e interfaces.
- Pruebas y evidencias de ejecución.

### Verificaciones realizadas

- [x] Comprobación de sintaxis y tipos de los módulos iniciales.
- [x] Compilación de los ejecutables de pruebas.
- [x] Siete pruebas de RK4 aprobadas.
- [x] Siete pruebas de impacto aprobadas.
- [x] Cuatro pruebas de múltiples pasos y convergencia aprobadas.
- [x] Identificación del compilador: GHC 9.6.7.

Los resultados y la referencia del repositorio se encuentran en
`../pruebas/resultados/haskell-nucleo.md`.

### Entrega a la persona 2

Los módulos disponibles son:

- `Tipos`
- `Modelo`
- `RK4`
- `Impacto`

La persona 2 debe reutilizar los tipos y respetar las interfaces
descritas en este documento.

Al refinar el impacto debe proporcionar el estado anterior
al cruce del suelo y sumar únicamente el incremento temporal
refinado al tiempo acumulado anterior.

Los resultados `Left` deben propagarse como fallos.

### Pendientes de integración conjunta

- [ ] Conectar el núcleo con Configuracion.hs y Simulacion.hs.
- [ ] Comprobar la simulación completa hasta el suelo.
- [ ] Comprobar la búsqueda automática de beta.
- [ ] Ejecutar el caso completo del enunciado.

Estas comprobaciones dependen de los componentes de la persona 2.
La aprobación de las pruebas del núcleo no implica que el
programa completo ya esté integrado o validado.