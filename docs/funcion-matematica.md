# Función matemática de los programas — Proyecto 2

Este documento describe matemáticamente las transformaciones que realizan los
programas funcionales (Haskell y Scheme) desde las tres entradas del usuario
hasta la solución final o el error explícito. Incorpora el núcleo numérico
documentado por la Persona 1 (`docs/NUCELO-HASKELL-P1.md`) y completa la
formulación de la validación, la simulación con $\beta$ fijo, la búsqueda
automática de $\beta$ y la relación global entrada-salida.

## 1. Dominio de entradas y validación

El programa recibe tres números reales finitos en unidades del Sistema
Internacional:

$$
u = (m_{\text{persona}},\ m_{\text{equipo}},\ H) \in \mathbb{R}^3
$$

El conjunto de entradas admisibles es:

$$
\mathcal{D} = \left\{
(m_{\text{persona}}, m_{\text{equipo}}, H) \in \mathbb{R}^3
\;\middle|\;
m_{\text{persona}} > 0,\quad
m_{\text{equipo}} \ge 0,\quad
H > 0,\quad
m_{\text{persona}} + m_{\text{equipo}} < \infty
\right\}
$$

La función de validación $V$ transforma la entrada en el par de parámetros
físicos $(m, H)$ o en un error explícito $e \in \mathcal{E}$:

$$
V(m_{\text{persona}}, m_{\text{equipo}}, H) =
\begin{cases}
(m_{\text{persona}} + m_{\text{equipo}},\ H) & \text{si } (m_{\text{persona}}, m_{\text{equipo}}, H) \in \mathcal{D} \\
\text{Error}(e) & \text{en caso contrario}
\end{cases}
$$

## 2. Estado, parámetros y ecuaciones diferenciales

El estado instantáneo del paracaidista es un par ordenado:

$$
s = (x, v) \in \mathbb{R}^2
$$

donde:

- $x \ge 0$ es la distancia descendida desde el punto de salto (m),
- $v \ge 0$ es la velocidad de descenso en dirección positiva hacia abajo (m/s).

Con gravedad $g > 0$ (predeterminada $g = 9.81\ \text{m/s}^2$), masa total $m > 0$
(kg) y coeficiente de resistencia lineal $\beta \ge 0$ (kg/s), el modelo físico
está dado por el sistema autónomo de ecuaciones diferenciales ordinarias:

$$
\frac{dx}{dt} = v, \qquad \frac{dv}{dt} = g - \frac{\beta}{m}v
$$

con condiciones iniciales desde el reposo:

$$
s_0 = (x(0), v(0)) = (0, 0)
$$

La función vectorial de derivadas implementada (`calcularDerivadas` /
`calcular-derivadas`) es:

$$
f_{g,m,\beta}(x, v) = \left(v,\ g - \frac{\beta}{m}v\right)
$$

## 3. Operador de avance de un paso (RK4)

Para un paso temporal $h > 0$, el operador de Runge-Kutta de cuarto orden
$\Phi_{g,m,\beta,h} : \mathbb{R}^2 \to \mathbb{R}^2 \cup \mathcal{E}$
(`pasoRK4` / `paso-rk4`) evalúa cuatro pendientes sin factor $h$:

$$
\begin{aligned}
k_1 &= f_{g,m,\beta}(s) \\
k_2 &= f_{g,m,\beta}\!\left(s + \frac{h}{2}k_1\right) \\
k_3 &= f_{g,m,\beta}\!\left(s + \frac{h}{2}k_2\right) \\
k_4 &= f_{g,m,\beta}(s + h k_3)
\end{aligned}
$$

y produce el nuevo estado:

$$
\Phi_{g,m,\beta,h}(s) = s + \frac{h}{6}(k_1 + 2k_2 + 2k_3 + k_4)
$$

siempre que todos los parámetros, pendientes y componentes resultantes sean
finitos; en caso contrario devuelve un error explícito.

## 4. Criterio de impacto y refinamiento temporal

Sea $\pi_x(x, v) = x$ y $\pi_v(x, v) = v$. Dado un estado previo $s_{\text{prev}}$
que satisface $\pi_x(s_{\text{prev}}) < H$ y un paso $h > 0$ tal que
$\pi_x(\Phi_{g,m,\beta,h}(s_{\text{prev}})) \ge H$, se define el residuo:

$$
q(\delta) = \pi_x\!\left(\Phi_{g,m,\beta,\delta}(s_{\text{prev}})\right) - H,
\qquad \delta \in [0, h]
$$

El operador de refinamiento $R_{g,m,\beta,H,h}(s_{\text{prev}})$
(`refinarImpacto` / `refinar-impacto`) aplica bisección sobre $[a_0, b_0] = [0, h]$:

$$
c_n = a_n + \frac{b_n - a_n}{2}, \qquad
(a_{n+1}, b_{n+1}) =
\begin{cases}
(c_n, b_n) & \text{si } q(c_n) < 0 \\
(a_n, c_n) & \text{si } q(c_n) \ge 0
\end{cases}
$$

evaluando siempre desde el mismo estado $s_{\text{prev}}$. Al cumplirse
$b_n - a_n \le \varepsilon_t$ (con $\varepsilon_t = 10^{-8}\ \text{s}$) dentro del
límite $N_{\text{imp}} = 80$ iteraciones y sin estancamiento de punto flotante,
devuelve:

$$
\widehat{\delta} = a_n + \frac{b_n - a_n}{2}, \qquad
s_{\text{imp}} = \Phi_{g,m,\beta,\widehat{\delta}}(s_{\text{prev}})
$$

## 5. Simulación completa para un $\beta$ fijo

Dada la configuración $\theta$, la masa total $m > 0$, la altura $H > 0$ y un
coeficiente $\beta \ge 0$, la simulación selecciona un paso temporal constante:

$$
h(m, \beta) =
\begin{cases}
h_{\max} & \text{si } \beta = 0 \\
\min\!\left(h_{\max},\ c\,\dfrac{m}{\beta}\right) & \text{si } \beta > 0
\end{cases}
$$

con $h_{\max} = 0.02\ \text{s}$ y $c = 0.2$.

A partir de $t_0 = 0$, $s_0 = (0, 0)$ y contador $n = 0$, se define la secuencia:

$$
s_{n+1} = \Phi_{g,m,\beta,h}(s_n), \qquad t_{n+1} = t_n + h
$$

Sea $N$ el primer índice entero positivo ($1 \le N \le N_{\max}$, con
$N_{\max} = 10^7$) tal que $\pi_x(s_N) \ge H$. Entonces el paso $N$ cruza el
suelo desde $s_{N-1}$ (con $\pi_x(s_{N-1}) < H$) y se invoca el refinamiento:

$$
(\widehat{\delta},\ s_{\text{imp}}) = R_{g,m,\beta,H,h}(s_{N-1})
$$

La función de simulación $S_{\theta,m,H}(\beta)$ (`simularCaida` /
`simular-caida`) devuelve la terna:

$$
S_{\theta,m,H}(\beta) = \left(T(\beta),\ s_{\text{imp}}(\beta),\ N\right),
\qquad T(\beta) = t_{N-1} + \widehat{\delta}
$$

siempre que no se alcance el límite de pasos, no ocurra estancamiento temporal
en punto flotante y ninguna llamada interna devuelva error.

A partir de $S_{\theta,m,H}(\beta)$ se induce la función escalar de velocidad
de impacto:

$$
v_{\text{imp}}(\beta) = \pi_v\!\left(s_{\text{imp}}(\beta)\right)
$$

la cual es estrictamente decreciente con respecto a $\beta \ge 0$ para el modelo
físico continuo (mayor resistencia reduce la velocidad de llegada al suelo).

## 6. Condición y búsqueda automática de $\beta$

Dada la velocidad objetivo $v_{\text{obj}} > 0$ (predeterminada
$v_{\text{obj}} = \frac{8}{3.6}\ \text{m/s}$) y la tolerancia
$\varepsilon_v = 10^{-6}\ \text{m/s}$, el algoritmo busca un coeficiente
$\beta^* \ge 0$ que satisfaga la condición de aceptación:

$$
\left|v_{\text{imp}}(\beta^*) - v_{\text{obj}}\right| \le \varepsilon_v
$$

El procedimiento `buscarBeta` / `buscar-beta` opera en tres fases:

1. **Verificación de viabilidad física:** se calcula la velocidad de impacto sin
   resistencia:
   $$
   v_{\text{libre}} = \sqrt{2gH}
   $$
   - Si $v_{\text{obj}} > v_{\text{libre}} + \varepsilon_v$, el objetivo es
     físicamente inalcanzable (`OBJETIVO_INALCANZABLE`).
   - Si $|v_{\text{obj}} - v_{\text{libre}}| \le \varepsilon_v$, se evalúa
     $S_{\theta,m,H}(0)$ y se acepta $\beta^* = 0$ únicamente si
     $|v_{\text{imp}}(0) - v_{\text{obj}}| \le \varepsilon_v$.

2. **Construcción del intervalo de acotamiento:** se fija $\beta_{\text{inf}} = 0$
   y se genera la sucesión de límites superiores:
   $$
   \beta_{\text{sup}}^{(0)} = \frac{m}{t_{\text{ref}}}, \qquad
   \beta_{\text{sup}}^{(k+1)} = 2\,\beta_{\text{sup}}^{(k)}
   $$
   con $t_{\text{ref}} = 1\ \text{s}$ y como máximo $K_{\text{dup}} = 60$
   duplicaciones. En cada candidato se evalúa $S_{\theta,m,H}(\beta_{\text{sup}}^{(k)})$:
   - Si $|v_{\text{imp}}(\beta_{\text{sup}}^{(k)}) - v_{\text{obj}}| \le \varepsilon_v$,
     se acepta $\beta^* = \beta_{\text{sup}}^{(k)}$.
   - Si $v_{\text{imp}}(\beta_{\text{sup}}^{(k)}) < v_{\text{obj}}$, queda formado
     el intervalo $[\beta_0^-, \beta_0^+] = [0, \beta_{\text{sup}}^{(k)}]$.

3. **Bisección sobre $\beta$:** partiendo de $[\beta_0^-, \beta_0^+]$ y con un
   máximo de $K_{\text{beta}} = 80$ iteraciones:
   $$
   \beta_j = \beta_j^- + \frac{\beta_j^+ - \beta_j^-}{2}
   $$
   Cada candidato $\beta_j$ ejecuta una simulación independiente desde el reposo.
   Primero se comprueba $|v_{\text{imp}}(\beta_j) - v_{\text{obj}}| \le \varepsilon_v$.
   Si aún no converge:
   $$
   (\beta_{j+1}^-, \beta_{j+1}^+) =
   \begin{cases}
   (\beta_j,\ \beta_j^+) & \text{si } v_{\text{imp}}(\beta_j) > v_{\text{obj}} \\
   (\beta_j^-,\ \beta_j) & \text{si } v_{\text{imp}}(\beta_j) < v_{\text{obj}}
   \end{cases}
   $$
   Si el límite de iteraciones o el estancamiento de punto flotante ocurre antes
   de satisfacer $|v_{\text{imp}}(\beta_j) - v_{\text{obj}}| \le \varepsilon_v$,
   se devuelve un fallo explícito sin emitir resultados parciales.

## 7. Función global del programa

Componiendo la validación $V$, la búsqueda $B_\theta$ y la conversión de
presentación, el programa completo implementa la función parcial:

$$
P_\theta(m_{\text{persona}}, m_{\text{equipo}}, H) =
\begin{cases}
\bigl(\beta^*,\ T^*,\ x^*,\ v^*,\ 3.6\,v^*,\ N\bigr)
  & \text{si } V(u) = (m, H) \text{ y } B_\theta(m, H) = (\beta^*, (T^*, (x^*, v^*), N)) \\
\text{Error}(e)
  & \text{si ocurre cualquier fallo de lectura, validación o cálculo}
\end{cases}
$$

donde:

- $\beta^*$ es el coeficiente de resistencia encontrado (kg/s),
- $T^*$ es el tiempo de caída hasta el impacto (s),
- $x^*$ es la distancia descendida calculada por RK4 y refinamiento (m),
- $v^*$ es la velocidad de impacto en m/s, y $3.6\,v^*$ su conversión a km/h,
- $N$ es la cantidad de pasos exteriores de integración realizados.

Todo el cálculo interno se efectúa en precisión doble (`Double` / reales
inexactos IEEE 754) sin redondeo intermedio; el formato a 9 cifras decimales se
aplica exclusivamente en la capa de presentación.
