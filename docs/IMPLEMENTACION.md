# Decisiones de implementación — Proyecto 2

## 1. Propósito y alcance

Se implementarán dos programas equivalentes, uno en Haskell y otro
en Scheme, para simular la caída amortiguada de un paracaidista
y encontrar automáticamente el coeficiente de resistencia beta
que permita alcanzar la velocidad de aterrizaje objetivo.

Ambos programas utilizarán:

- El mismo modelo físico.
- Runge-Kutta de cuarto orden (RK4).
- Refinamiento del impacto mediante bisección temporal.
- Búsqueda de beta mediante construcción de un intervalo y bisección.
- Las mismas unidades, configuración y pruebas de aceptación.

Las decisiones de este documento son acuerdos de implementación
del equipo. No todas corresponden a exigencias explícitas del
enunciado.

Este documento será la referencia común para las interfaces.
Los cambios posteriores deberán documentarse y aplicarse
coordinadamente en ambos lenguajes.

## 2. Lenguajes y herramientas

| Aspecto | Decisión | Justificación |
|---|---|---|
| Haskell | Compilador GHC. | Permite compilar el programa y ejecutar pruebas del código Haskell. |
| Dependencias Haskell | Utilizar inicialmente solo `base`. | El problema no requiere bibliotecas externas de cálculo numérico. |
| Scheme | GNU Guile, familia 3.0. | Se fija una implementación concreta para evitar diferencias de módulos y bibliotecas entre intérpretes. |
| Dependencias Scheme | Bibliotecas incluidas con Guile. | Reduce los requisitos de instalación. |
| Interfaz | Aplicación de consola. | Satisface las entradas y salidas del problema sin agregar una interfaz gráfica. |
| Codificación | UTF-8. | Permite documentación y mensajes en español. |
| Rama principal | `main`. | Mantiene la convención establecida por el equipo. |

Las versiones exactas instaladas de GHC y Guile se registrarán
en las instrucciones de ejecución y en las evidencias de pruebas.

No se afirmará compatibilidad con versiones que no se hayan probado.

## 3. Enfoque funcional

El núcleo numérico estará formado por funciones puras:
recibirá parámetros y devolverá nuevos resultados.

Se acuerda:

- No utilizar variables globales mutables.
- No imprimir mensajes desde las funciones matemáticas.
- No leer datos dentro de la simulación o la búsqueda de beta.
- Representar cada avance mediante un nuevo estado.
- Implementar las repeticiones mediante recursión.
- Mantener contadores y acumuladores explícitos.
- Propagar los errores mediante resultados explícitos.

En Scheme se evitarán `set!` y las modificaciones de registros
en el núcleo numérico.

En Haskell se utilizarán acumuladores estrictos donde sea necesario
para evitar acumular cálculos pendientes durante simulaciones largas.

Justificación: el número de pasos puede ser elevado. La implementación
debe mantener un consumo de memoria acotado y permitir probar el
cálculo sin depender de la consola.

## 4. Modelo físico y unidades

Se conserva el modelo del Proyecto 1:

- Caída vertical.
- Reposo inicial.
- Paracaídas abierto desde el inicio.
- Resistencia lineal con la velocidad.
- Sentido positivo hacia abajo.

La masa total es:

$$
m=m_{\text{persona}}+m_{\text{equipo}}
$$

Las ecuaciones son:

$$
x'=v
$$

$$
v'=g-\frac{\beta}{m}v
$$

Las condiciones iniciales son:

$$
x(0)=0,\qquad v(0)=0
$$

| Magnitud | Unidad |
|---|---|
| Masa | kg |
| Distancia y altura | m |
| Tiempo | s |
| Velocidad interna | m/s |
| Gravedad | m/s² |
| Beta | kg/s |

Aunque el enunciado denomina “peso” a las entradas en kilogramos,
el programa las interpretará como masas.

`x` es la distancia descendida desde el punto de salto.
El suelo se alcanza cuando `x = altura`.

Justificación: utilizar unidades del Sistema Internacional evita
mezclar las ecuaciones físicas con conversiones de presentación.

## 5. Entradas y velocidad objetivo

El programa solicitará exactamente tres valores, uno por línea:

1. Masa de la persona.
2. Masa del equipo.
3. Altura inicial.

La velocidad objetivo será una constante de configuración:

$$
v_{\text{objetivo}}=\frac{8}{3.6}\ \text{m/s}
$$

No se solicitará beta al usuario.

Justificación: beta es el resultado de la búsqueda automática,
mientras que el enunciado especifica tres parámetros de entrada.

Las pruebas internas sí podrán proporcionar beta, paso temporal
y velocidad objetivo directamente.

## 6. Representación de datos

### 6.1. Números

En Haskell se utilizará `Double`.

En Guile se utilizarán números reales inexactos de doble precisión.
Las entradas válidas se convertirán a esa representación antes
de iniciar el cálculo.

Justificación: los racionales exactos pueden crecer innecesariamente
durante RK4 y no son necesarios para esta solución numérica.

### 6.2. Registros compartidos conceptualmente

| Tipo | Campos |
|---|---|
| `Estado` | `x`, `v`. |
| `Derivadas` | `dx`, `dv`. |
| `DatosEntrada` | `masaPersona`, `masaEquipo`, `altura`. |
| `DatosValidados` | `masaTotal`, `altura`. |
| `Impacto` | `dt`, `estado`. |
| `Simulacion` | `tiempo`, `estado`, `pasos`. |
| `SolucionBeta` | `beta`, `simulacion`. |
| `ErrorCalculo` | `codigo`, `mensaje`. |
| `Configuracion` | Constantes, tolerancias y límites indicados en este documento. |

En Haskell se utilizarán tipos algebraicos con campos identificados.

En Scheme se utilizarán registros mediante SRFI-9, sin modificadores
para los registros del núcleo numérico.

No se utilizarán listas posicionales sin nombres para representar
todos los resultados.

Justificación: los campos identificados reducen las confusiones
entre posición, velocidad, tiempo y coeficiente.

### 6.3. Éxito y error

En Haskell:

`Either ErrorCalculo a`

- `Left`: fallo.
- `Right`: resultado válido.

En Scheme se definirán dos variantes mediante registros:

- `Exito(valor)`.
- `Fallo(codigo, mensaje)`.

Los fallos previstos no dependerán de excepciones ni de valores
especiales como `-1` o `NaN`.

Justificación: un fallo debe distinguirse de un resultado numérico.

## 7. Arquitectura de archivos

### 7.1. Haskell

| Ruta | Responsabilidad | Responsable |
|---|---|---|
| `src/haskell/Tipos.hs` | Tipos compartidos y representación de errores. | Persona 1, coordinada con persona 2. |
| `src/haskell/Configuracion.hs` | Configuración predeterminada. | Persona 2. |
| `src/haskell/Modelo.hs` | Derivadas del modelo. | Persona 1. |
| `src/haskell/RK4.hs` | Paso RK4. | Persona 1. |
| `src/haskell/Impacto.hs` | Refinamiento temporal del impacto. | Persona 1. |
| `src/haskell/Simulacion.hs` | Simulación de una caída con beta fijo. | Persona 2. |
| `src/haskell/Busqueda.hs` | Búsqueda automática de beta. | Persona 2. |
| `src/haskell/Validacion.hs` | Validación pura de las entradas. | Persona 2. |
| `src/haskell/EntradaSalida.hs` | Lectura y presentación. | Persona 2. |
| `src/haskell/Main.hs` | Función `main` y coordinación. | Persona 2. |

### 7.2. Scheme

Los módulos estarán bajo el nombre común `caida`.

| Ruta | Responsabilidad | Responsable |
|---|---|---|
| `src/scheme/caida/tipos.scm` | Registros y resultados de éxito o fallo. | Persona 3, coordinada con persona 4. |
| `src/scheme/caida/configuracion.scm` | Configuración predeterminada. | Persona 4. |
| `src/scheme/caida/modelo.scm` | Derivadas del modelo. | Persona 3. |
| `src/scheme/caida/rk4.scm` | Paso RK4. | Persona 3. |
| `src/scheme/caida/impacto.scm` | Refinamiento temporal del impacto. | Persona 3. |
| `src/scheme/caida/simulacion.scm` | Simulación con beta fijo. | Persona 4. |
| `src/scheme/caida/busqueda.scm` | Búsqueda automática de beta. | Persona 4. |
| `src/scheme/caida/validacion.scm` | Validación pura. | Persona 4. |
| `src/scheme/caida/entrada-salida.scm` | Lectura y presentación. | Persona 4. |
| `src/scheme/main.scm` | Procedimiento `main` y coordinación. | Persona 4. |

### 7.3. Documentación y pruebas

| Ruta | Contenido |
|---|---|
| `docs/CONTEXTO-Y-DISTRIBUCION.md` | Alcance y reparto de responsabilidades. |
| `docs/IMPLEMENTACION.md` | Decisiones e interfaces de implementación. |
| `docs/modelo-matematico.md` | Modelo físico y soluciones analíticas. |
| `docs/funcion-matematica.md` | Descripción matemática de los programas. |
| `docs/ejecucion-haskell.md` | Instalación, compilación, ejecución y pruebas. |
| `docs/ejecucion-scheme.md` | Instalación, ejecución y pruebas. |
| `docs/prompts/` | Registro de prompts por integrante. |
| `pruebas/casos/` | Casos compartidos y resultados esperados. |
| `pruebas/haskell/` | Código de pruebas de Haskell. |
| `pruebas/scheme/` | Código de pruebas de Scheme. |
| `pruebas/resultados/` | Evidencias reales y comparación. |

`IMPLEMENTACION.md` ocupará el lugar del documento previamente
propuesto como `diseno-funcional.md`, para evitar mantener dos
archivos con las mismas decisiones.

## 8. Dependencias entre módulos

Se establece esta dirección de dependencias:

- RK4 utiliza Modelo.
- Impacto utiliza RK4.
- Simulacion utiliza RK4 e Impacto.
- Busqueda utiliza Simulacion.
- Main utiliza Validacion, Busqueda y EntradaSalida.
- Los módulos pueden utilizar Tipos.
- Main obtiene la configuración y la pasa a las operaciones.

No se permitirán dependencias circulares.

Las constantes serán inmutables. El núcleo recibirá la configuración
por parámetros, para permitir pruebas con pasos y límites distintos.

## 9. Contratos de las funciones

El orden conceptual de los parámetros será el mismo en ambos lenguajes.

| Función | Entradas, en orden | Resultado |
|---|---|---|
| `calcularDerivadas` | configuración, masa, beta, velocidad | Derivadas. |
| `pasoRK4` | configuración, masa, beta, h, estado | Estado nuevo o fallo. |
| `refinarImpacto` | configuración, masa, beta, altura, h, estado previo | Impacto o fallo. |
| `simularCaida` | configuración, masa, altura, beta | Simulacion o fallo. |
| `buscarBeta` | configuración, masa, altura | SolucionBeta o fallo. |
| `validarDatos` | DatosEntrada | DatosValidados o fallo. |

En Scheme se usarán los nombres equivalentes con guiones:

- `calcular-derivadas`
- `paso-rk4`
- `refinar-impacto`
- `simular-caida`
- `buscar-beta`
- `validar-datos`

`calcularDerivadas` será una operación interna con parámetros
previamente validados. RK4 comprobará que las pendientes y
el estado calculado sean finitos.

Las operaciones públicas de simulación y búsqueda validarán
sus parámetros y configuración antes de iniciar los ciclos.

## 10. Configuración predeterminada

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
| Máximo de duplicaciones del límite de beta | 60 |
| Máximo de iteraciones de bisección de beta | 80 |
| Tiempo de referencia para iniciar beta | 1 s |

Los límites evitan ejecuciones indefinidas.
Al alcanzarlos sin cumplir el criterio de éxito, se devolverá un fallo.

La configuración válida requiere valores reales finitos,
tolerancias positivas y límites enteros positivos.
Para la búsqueda se requiere velocidad objetivo positiva.

## 11. Implementación de RK4

Se integrará conjuntamente el estado:

$$
y=(x,v)
$$

Se utilizarán pendientes que no incluyen el factor temporal:

$$
k_1=f(y)
$$

$$
k_2=f\left(y+\frac{h}{2}k_1\right)
$$

$$
k_3=f\left(y+\frac{h}{2}k_2\right)
$$

$$
k_4=f(y+hk_3)
$$

$$
y_{\text{nuevo}}
=
y+\frac{h}{6}(k_1+2k_2+2k_3+k_4)
$$

Las operaciones sobre el estado se realizan componente a componente.

Como las derivadas de este modelo no dependen de la posición
ni explícitamente del tiempo, basta con calcular las velocidades
intermedias para evaluar cada pendiente.

Justificación: esta simplificación conserva RK4 y evita cálculos
intermedios que no intervienen en las derivadas.

No se mezclarán estas pendientes con la convención que ya incluye
el factor `h` dentro de cada `k`.

## 12. Selección del paso temporal

Para beta igual a cero:

$$
h=h_{\max}
$$

Para beta positivo:

$$
h=\min\left(h_{\max},0.2\frac{m}{\beta}\right)
$$

El paso permanecerá constante dentro de cada simulación,
excepto durante el refinamiento del impacto.

Justificación: beta grande reduce la escala temporal del sistema.
Limitar el paso respecto a esa escala ayuda a mantener un
comportamiento numérico adecuado.

Este criterio no es un estimador formal del error de integración.
La precisión se comprobará también reduciendo el paso.

Se detectará como fallo un paso no finito, no positivo o incapaz
de producir avance temporal representable.

## 13. Simulación de una caída

Cada simulación comienza con:

- Tiempo igual a cero.
- Estado `(0, 0)`.
- Contador de pasos igual a cero.

En cada iteración:

1. Calcular el siguiente estado mediante RK4.
2. Comprobar que el resultado sea válido.
3. Si la distancia sigue por debajo de la altura, aceptar el paso.
4. Si alcanza o supera la altura, refinar el impacto.
5. Finalizar con éxito únicamente cuando el refinamiento termine.

No se almacenará toda la trayectoria por defecto.

Justificación: para buscar beta se necesitan los resultados finales
de muchas simulaciones; guardar todas las trayectorias aumentaría
el consumo de memoria sin ser necesario.

## 14. Refinamiento del impacto

Precondiciones:

- El estado previo está por encima del suelo: `x < altura`.
- Un paso completo alcanza o supera el suelo.
- El paso y la tolerancia temporal son positivos.

Se mantendrá un intervalo temporal `[a, b]`, inicialmente `[0, h]`.

En cada iteración:

1. Calcular `medio = a + (b - a) / 2`.
2. Evaluar RK4 desde el estado previo con duración `medio`.
3. Si la distancia es menor que la altura, actualizar `a`.
4. En caso contrario, actualizar `b`.

Se detendrá cuando:

`b - a <= toleranciaTemporal`

Se evaluará una última vez el punto medio del intervalo final
para obtener el estado de impacto.

Todas las evaluaciones parten del mismo estado previo.
No se encadenan los estados de los intentos de bisección.

Si el punto medio coincide con un extremo antes de cumplir
la tolerancia, se devolverá un fallo de estancamiento numérico.

No se forzará artificialmente la distancia final a ser exactamente
igual a la altura.

Justificación: conservar el resultado calculado permite medir
la diferencia real de localización del impacto.

## 15. Búsqueda automática de beta

### 15.1. Viabilidad

Se calculará la velocidad de impacto sin resistencia:

$$
v_{\text{libre}}=\sqrt{2gH}
$$

Si la velocidad objetivo supera esa velocidad por más de la
tolerancia, se devolverá un error de objetivo inalcanzable.

Si ambas coinciden dentro de la tolerancia, se probará beta cero
mediante una simulación y se comprobará su resultado.

### 15.2. Construcción del intervalo

Se utilizará:

$$
\beta_{\text{inferior}}=0
$$

$$
\beta_{\text{superior}}=\frac{m}{t_{\text{referencia}}}
$$

Para el límite superior:

- Simular la caída.
- Si alcanza el objetivo dentro de la tolerancia, terminar.
- Si la velocidad es inferior al objetivo, el intervalo queda formado.
- Si es superior, duplicar el límite y repetir.

Se comprobarán finitud y límite de duplicaciones.

Justificación: esta estrategia encuentra un intervalo sin introducir
como respuesta el beta del caso del enunciado.

### 15.3. Bisección

Se evaluará:

$$
\beta_{\text{medio}}
=
\beta_{\text{inferior}}
+
\frac{\beta_{\text{superior}}-\beta_{\text{inferior}}}{2}
$$

Para cada candidato se ejecutará una simulación nueva desde el reposo.

Si la velocidad es demasiado alta, se aumentará el límite inferior.
Si es demasiado baja, se reducirá el límite superior.

El criterio de éxito será:

$$
|v_{\text{impacto}}-v_{\text{objetivo}}|
\leq 10^{-6}\ \text{m/s}
$$

Primero se comprobará la tolerancia y después el signo del error.

Una amplitud pequeña del intervalo de beta no será suficiente
para declarar éxito si la velocidad no cumple el criterio.

Si una simulación falla, la búsqueda propagará el error.
No utilizará resultados parciales para actualizar el intervalo.

## 16. Lectura y validación

Se leerá una línea completa por dato.
Se eliminarán los espacios iniciales y finales.

Se aceptarán números decimales y notación científica con punto
decimal. No se aceptarán expresiones, fracciones como `1/2`,
números complejos ni texto adicional.

En Scheme la entrada no se evaluará como código.

Después de convertir, se comprobará:

- Todos los valores son finitos.
- Masa de persona mayor que cero.
- Masa de equipo mayor o igual que cero.
- Altura mayor que cero.
- Masa total finita.

Ante una entrada inválida o fin de entrada prematuro, se mostrará
el motivo y terminará la ejecución con código de salida distinto
de cero.

Justificación: una ejecución con fallo explícito es sencilla
de reproducir y automatizar en las pruebas.

## 17. Presentación de resultados

Los resultados exitosos mostrarán:

- Beta, en kg/s.
- Tiempo de impacto, en segundos.
- Distancia descendida, en metros.
- Velocidad de impacto, en m/s.
- Velocidad de impacto, en km/h.

La conversión será:

$$
v_{\text{km/h}}=3.6v_{\text{m/s}}
$$

Se mostrarán al menos nueve cifras después del punto decimal
para los resultados numéricos ordinarios.

El redondeo solo se aplicará al presentar resultados.
Los cálculos posteriores y las pruebas utilizarán los valores
internos sin redondearlos.

El programa terminará con código cero cuando tenga éxito
y con código distinto de cero cuando falle.

## 18. Pruebas y aceptación

### 18.1. Organización

`pruebas/casos/casos-de-prueba.md` definirá las entradas,
referencias y criterios de aceptación.

`pruebas/haskell/` y `pruebas/scheme/` contendrán las pruebas
ejecutables correspondientes.

`pruebas/resultados/` contendrá las evidencias reales:
caso, configuración, versión evaluada, resultado y aprobación
o fallo.

### 18.2. Casos mínimos

- RK4 sin resistencia.
- Evolución con beta fijo positivo.
- Refinamiento del impacto.
- Caso de 80 kg, 50 kg y 1500 m.
- Masa del equipo igual a cero.
- Entradas inválidas y no finitas.
- Objetivo inalcanzable.
- Límites de cálculo reducidos deliberadamente.
- Comparación con un paso temporal menor.

### 18.3. Referencias independientes

Las pruebas numéricas se compararán con las soluciones
analíticas del modelo.

La coincidencia entre Haskell y Scheme no será evidencia suficiente:
ambos podrían compartir el mismo error.

Las soluciones analíticas se utilizarán para verificar,
no para sustituir RK4 en el programa.

### 18.4. Criterios iniciales

| Comprobación | Criterio |
|---|---|
| Paso sin resistencia desde reposo, h = 0.02 s | Error absoluto de posición y velocidad menor o igual a 1e-12 en sus unidades. |
| Resultado exitoso de búsqueda | Error de velocidad menor o igual a 1e-6 m/s. |
| Distancia de impacto del caso de referencia | Diferencia con la altura menor o igual a 1e-6 m. |
| Comparación entre lenguajes | Diferencia menor o igual a `1e-6 × max(1, abs(a), abs(b))` para cada magnitud expresada en las unidades acordadas. |

Cada caso analítico adicional tendrá una tolerancia explícita
en su definición.

Para la convergencia se repetirá el cálculo reduciendo a la mitad
tanto el paso máximo como el factor de escala temporal.
Así se reduce realmente el paso incluso cuando beta lo limita.

Se contrastará el resultado refinado con la referencia analítica.
No se exigirá un factor exacto de mejora cuando predominen el
redondeo o la tolerancia de impacto.

## 19. Compilación y ejecución

Los comandos se ejecutarán desde la raíz del repositorio.

### Haskell

Compilación prevista:

`mkdir -p build/haskell`

`ghc -O2 -Wall -isrc/haskell -outputdir build/haskell src/haskell/Main.hs -o build/haskell/paracaidista`

Ejecución:

`./build/haskell/paracaidista`

### Scheme

Ejecución prevista:

`guile --no-auto-compile -L src/scheme -s src/scheme/main.scm`

El archivo `main.scm` definirá e invocará el procedimiento `main`.

Estos comandos se verificarán cuando existan los módulos.
No representan pruebas ya ejecutadas.

Los productos de compilación no se incorporarán a Git.

## 20. Documentación de IA y función matemática

Cada integrante registrará sus prompts desde el inicio.

La nota técnica indicará los asistentes utilizados, modalidad
de acceso y datos de consumo y costo disponibles conforme
al enunciado.

No se inventarán tokens, costos ni pruebas realizadas.

La función matemática del programa describirá:

- El estado.
- La función de derivadas.
- El operador de avance RK4.
- La simulación hasta el impacto.
- La condición utilizada para buscar beta.
- La relación entre las tres entradas y la solución final.

La documentación debe corresponder al programa implementado.

## 21. Coordinación y entregas

Las personas 1 y 3 entregarán primero los tipos compartidos
y las interfaces del núcleo.

Las personas 2 y 4 podrán desarrollar entrada, validación
y coordinación mientras se completa el núcleo.

Cada persona será responsable de:

- Implementar su componente.
- Probarlo.
- Documentarlo.
- Registrar su uso de IA.
- Corregir los fallos encontrados.

Antes de integrar en `main`, cada pareja comprobará que su
programa compila o carga correctamente y que sus pruebas pasan.

La integración final incluirá la comparación entre lenguajes
y la revisión de la documentación.

## 22. Relación con el Proyecto 1

Se reutilizan el modelo, las unidades y las estrategias
numéricas diseñadas en el Proyecto 1.

No se trasladará automáticamente la organización imperativa
de sus programas.

Los diagramas anteriores sirven como referencia de la lógica.
La implementación funcional y su descripción matemática serán
los entregables específicos del Proyecto 2.

Los resultados previos solo se utilizarán como referencias
complementarias cuando hayan sido comprobados.

## 23. Versionamiento

Este documento completa la definición de las decisiones
de implementación previstas para la versión v0.2.

La versión describe diseño y acuerdos; no significa que
los programas ya estén implementados o probados.

El siguiente hito será la v0.3: núcleos numéricos implementados
y comprobados en ambos lenguajes.