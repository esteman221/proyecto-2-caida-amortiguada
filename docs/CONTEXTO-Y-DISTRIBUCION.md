# Proyecto 2 — Contexto y distribución del trabajo

## 1. Propósito

Resolver el problema de la caída amortiguada de un paracaidista
mediante dos implementaciones basadas en programación funcional:

- Haskell.
- Scheme.

Ambas implementaciones deben utilizar el método de Runge-Kutta
de cuarto orden (RK4) y encontrar automáticamente el coeficiente
de resistencia necesario para alcanzar una velocidad de
aterrizaje objetivo.

El Proyecto 2 reutiliza el problema físico y el modelo matemático
del Proyecto 1, adaptando su implementación al enfoque funcional.

## 2. Problema que se debe resolver

Se considera un paracaidista que:

- Inicia la caída desde el reposo.
- Cae verticalmente.
- Tiene el paracaídas abierto desde el inicio.
- Experimenta una resistencia del aire proporcional a su velocidad.

El programa debe aceptar tres datos del usuario:

1. Masa del paracaidista, en kilogramos.
2. Masa del equipo, en kilogramos.
3. Altura del salto, en metros.

Aunque el enunciado utiliza el término “peso” para los valores
expresados en kilogramos, en los cálculos estos se interpretarán
como masas.

La masa total es:

$$
m = m_{\text{persona}} + m_{\text{equipo}}
$$

La resistencia del aire se modela mediante:

$$
R = \beta v
$$

Donde:

- $R$: fuerza de resistencia, en newtons.
- $\beta$: coeficiente de resistencia, en kg/s.
- $v$: velocidad de descenso, en m/s.

Tomando la dirección hacia abajo como positiva:

$$
\frac{dx}{dt} = v
$$

$$
\frac{dv}{dt} = g - \frac{\beta}{m}v
$$

Con condiciones iniciales:

$$
x(0)=0,\qquad v(0)=0
$$

Se utilizará $g=9.81\ \text{m/s}^2$.

La variable $x$ representa la distancia descendida desde el
punto de salto. El impacto ocurre cuando alcanza la altura
inicial $H$:

$$
x(T)=H
$$

## 3. Caso de referencia

El caso de investigación heredado del Proyecto 1 es:

| Parámetro | Valor |
|---|---:|
| Masa de la persona | 80 kg |
| Masa del equipo | 50 kg |
| Masa total | 130 kg |
| Altura inicial | 1500 m |
| Velocidad de aterrizaje objetivo | Aproximadamente 8 km/h |

La velocidad objetivo en unidades del Sistema Internacional es:

$$
v_{\text{objetivo}}=\frac{8}{3.6}\ \text{m/s}
$$

Beta debe encontrarse mediante el algoritmo, evaluando
simulaciones de caída. No debe introducirse como una respuesta
fija calculada previamente.

Para mantener las tres entradas del enunciado, la velocidad
objetivo será un valor de configuración del programa.

La velocidad terminal y la velocidad de impacto son conceptos
diferentes. La búsqueda debe utilizar la velocidad obtenida al
llegar al suelo.

## 4. Alcance funcional de los programas

Cada implementación debe realizar el siguiente proceso:

1. Leer los datos del usuario.
2. Validar las entradas.
3. Calcular la masa total.
4. Comprobar la viabilidad de la velocidad objetivo.
5. Buscar un intervalo adecuado para beta.
6. Evaluar candidatos de beta mediante simulaciones completas.
7. Integrar posición y velocidad mediante RK4.
8. Refinar el instante de impacto dentro del último paso.
9. Ajustar beta mediante bisección.
10. Mostrar los resultados o explicar el motivo del fallo.

La salida de una ejecución exitosa debe incluir:

- Coeficiente beta encontrado, en kg/s.
- Tiempo de caída, en segundos.
- Distancia descendida, en metros.
- Velocidad de impacto, en m/s y km/h.

Una ejecución fallida debe mostrar un motivo claro y no
presentar resultados parciales como si fueran una solución válida.

## 5. Qué se reutilizará del Proyecto 1

| Elemento | Forma de reutilización |
|---|---|
| Planteamiento físico | Se conservan los supuestos de la caída. |
| Modelo matemático | Se conservan las ecuaciones y unidades. |
| RK4 | Se conserva el procedimiento numérico. |
| Refinamiento del impacto | Se conserva la estrategia de localizar el impacto dentro del último paso. |
| Búsqueda de beta | Se conserva la construcción del intervalo y la bisección. |
| Contratos de funciones | Se utilizan como base para acordar entradas y resultados. |
| Diagramas existentes | Se consultan como referencia de la lógica. |
| Casos de prueba documentados | Se reutilizan cuando sus resultados de referencia estén comprobados. |
| Programas del Proyecto 1 | Si están terminados y validados, pueden servir como comparación adicional. |

No se considerará probado un componente únicamente porque
haya sido diseñado o escrito en el Proyecto 1.

Las soluciones analíticas del modelo también se utilizarán
como referencia independiente para verificar los resultados
numéricos.

## 6. Qué debe adaptarse al enfoque funcional

La implementación debe expresar el cálculo mediante funciones
que reciban datos y devuelvan resultados.

Se buscará:

- Mantener el núcleo matemático libre de entrada y salida.
- Evitar variables globales mutables.
- Representar cada avance como un nuevo estado.
- Utilizar recursión u otras construcciones funcionales adecuadas.
- Representar explícitamente los resultados exitosos y los errores.
- Separar la interacción con el usuario de las operaciones numéricas.

No se requiere que Haskell y Scheme tengan una organización
interna idéntica. Sí deben aplicar el mismo modelo, algoritmo
y criterios de aceptación.

Los diagramas del Proyecto 1 son una referencia reutilizable;
el apartado del Proyecto 2 no solicita explícitamente elaborar
nuevos diagramas Nassi-Schneiderman.

## 7. Distribución entre cuatro personas

| Persona | Área | Entregable principal |
|---|---|---|
| 1 | Núcleo numérico en Haskell | Derivadas, RK4 y refinamiento del impacto, con pruebas. |
| 2 | Simulación e integración en Haskell | Programa Haskell completo. |
| 3 | Núcleo numérico en Scheme | Derivadas, RK4 y refinamiento del impacto, con pruebas. |
| 4 | Simulación e integración en Scheme | Programa Scheme completo. |

### Persona 1 — Núcleo numérico en Haskell

Responsabilidades:

- Acordar con la persona 2 la representación de los datos.
- Definir los tipos de estado y resultado del impacto.
- Implementar `calcular_derivadas`.
- Implementar `paso_rk4`.
- Implementar `refinar_impacto`.
- Comprobar el núcleo con casos sin resistencia y con beta fijo.
- Documentar los contratos de sus funciones.
- Describir matemáticamente el estado, las derivadas y el paso RK4.
- Registrar los prompts y asistentes utilizados en su trabajo.

Entrega a la persona 2:

- Núcleo numérico funcional.
- Interfaces acordadas.
- Ejemplos de uso.
- Pruebas y resultados de comprobación.

### Persona 2 — Simulación e integración en Haskell

Responsabilidades:

- Acordar con la persona 1 las interfaces del núcleo numérico.
- Implementar `simular_caida`.
- Implementar `buscar_beta`.
- Implementar lectura y validación de entradas.
- Implementar presentación de resultados y errores.
- Implementar el programa principal.
- Integrar el núcleo numérico de la persona 1.
- Ejecutar pruebas completas de Haskell.
- Documentar compilación y ejecución.
- Describir matemáticamente la simulación y la búsqueda de beta.
- Registrar los prompts y asistentes utilizados en su trabajo.

Entrega:

- Programa Haskell ejecutable.
- Instrucciones reproducibles de uso.
- Evidencias de las pruebas completas.

### Persona 3 — Núcleo numérico en Scheme

Responsabilidades:

- Acordar con la persona 4 la representación de los datos.
- Definir la representación del estado y del resultado del impacto.
- Implementar `calcular_derivadas`.
- Implementar `paso_rk4`.
- Implementar `refinar_impacto`.
- Comprobar el núcleo con casos sin resistencia y con beta fijo.
- Documentar los contratos de sus funciones.
- Consolidar los casos de prueba y valores de referencia comunes.
- Revisar la descripción matemática junto con la persona 1.
- Registrar los prompts y asistentes utilizados en su trabajo.

Entrega a la persona 4:

- Núcleo numérico funcional.
- Interfaces acordadas.
- Ejemplos de uso.
- Pruebas y resultados de comprobación.

### Persona 4 — Simulación e integración en Scheme

Responsabilidades:

- Acordar con la persona 3 las interfaces del núcleo numérico.
- Implementar `simular_caida`.
- Implementar `buscar_beta`.
- Implementar lectura y validación de entradas.
- Implementar presentación de resultados y errores.
- Implementar el programa principal.
- Integrar el núcleo numérico de la persona 3.
- Ejecutar pruebas completas de Scheme.
- Documentar la implementación de Scheme utilizada y su ejecución.
- Consolidar la comparación de resultados entre ambos lenguajes.
- Registrar los prompts y asistentes utilizados en su trabajo.

Entrega:

- Programa Scheme ejecutable.
- Instrucciones reproducibles de uso.
- Evidencias de las pruebas completas.

## 8. Acuerdos previos al desarrollo

Antes de implementar, el equipo debe acordar:

- Versión del compilador de Haskell.
- Implementación y versión de Scheme.
- Representación de números reales con precisión suficiente.
- Representación del estado: distancia y velocidad.
- Representación de resultados y errores.
- Parámetros de configuración.
- Interfaces entre el núcleo numérico y la simulación.
- Formato de entradas y resultados.
- Casos de prueba compartidos.

Las decisiones deben registrarse en
`docs/diseno-funcional.md`.

Cada pareja debe definir sus interfaces antes de trabajar
por separado. Los cambios posteriores deben comunicarse
al integrante que utiliza esas funciones.

## 9. Contratos comunes de las operaciones

Los nombres siguientes representan responsabilidades lógicas.
Su escritura puede adaptarse a las convenciones de cada lenguaje.

| Operación | Entradas principales | Resultado |
|---|---|---|
| `calcular_derivadas` | Velocidad, masa y beta | Derivadas de posición y velocidad. |
| `paso_rk4` | Estado, masa, beta y paso temporal | Nuevo estado. |
| `refinar_impacto` | Estado previo, masa, beta, altura y configuración del refinamiento | Incremento de tiempo y estado de impacto, o error. |
| `simular_caida` | Masa, altura, beta y configuración | Tiempo y estado de impacto, o error. |
| `buscar_beta` | Masa, altura, velocidad objetivo y configuración | Beta y resultado final, o error. |
| `leer_datos` | Entrada del usuario | Datos interpretados o error de lectura. |
| `validar_datos` | Masas y altura | Datos válidos con masa total, o error. |
| `mostrar_resultados` | Beta y simulación exitosa | Presentación al usuario. |

El refinamiento del impacto siempre evalúa los tiempos candidatos
desde el mismo estado anterior al cruce del suelo.

Cada evaluación de beta debe iniciar una simulación nueva
desde el reposo.

## 10. Configuración numérica inicial

Se propone conservar la configuración del diseño previo:

| Parámetro | Valor inicial |
|---|---:|
| Gravedad | 9.81 m/s² |
| Paso temporal máximo | 0.02 s |
| Tolerancia temporal del refinamiento | 1e-8 s |
| Tolerancia de velocidad de la búsqueda | 1e-6 m/s |
| Máximo de pasos de simulación | 10 000 000 |
| Máximo de iteraciones del refinamiento | 80 |
| Máximo de duplicaciones del límite superior de beta | 60 |
| Máximo de iteraciones de bisección de beta | 80 |

Para beta positivo, el paso de cada simulación se selecciona como:

$$
h=\min\left(h_{\max},0.2\frac{m}{\beta}\right)
$$

Para beta igual a cero se utiliza el paso máximo.

Estos valores son decisiones del diseño del equipo, no valores
impuestos por el enunciado. Deben comprobarse mediante pruebas
y mantenerse iguales en ambas implementaciones.

La tolerancia de la búsqueda controla la diferencia entre la
velocidad simulada y la objetivo. Por sí sola no garantiza que
el error total de integración sea menor que esa tolerancia.

## 11. Validaciones y manejo de errores

Se deben contemplar, como mínimo:

- Entradas que no puedan interpretarse como números.
- Valores no finitos.
- Masa de la persona menor o igual a cero.
- Masa del equipo negativa.
- Altura menor o igual a cero.
- Suma de masas no finita.
- Paso temporal inválido.
- Resultados numéricos no finitos.
- Falta de avance por precisión numérica.
- Límites de iteraciones o pasos alcanzados.
- Imposibilidad de encerrar una solución de beta.
- Velocidad objetivo físicamente inalcanzable.

Los errores se propagan hasta la capa que presenta los mensajes
al usuario. Las funciones matemáticas no deben imprimir mensajes
durante las simulaciones internas.

## 12. Plan de pruebas

### Pruebas del núcleo

- Derivadas con velocidad inicial cero.
- Paso RK4 sin resistencia, comparado con caída libre.
- Evolución con beta fijo, comparada con la solución analítica.
- Refinamiento del impacto dentro de un paso.

### Pruebas de los programas completos

- Caso de referencia: 80 kg, 50 kg y 1500 m.
- Otras combinaciones válidas de masa y altura.
- Entradas inválidas.
- Casos de objetivo inalcanzable.
- Manejo de límites de cálculo.
- Repetición con pasos menores para evaluar convergencia.

### Comparación entre lenguajes

Haskell y Scheme deben ejecutarse con los mismos datos y
la misma configuración.

Se compararán:

- Beta encontrado.
- Tiempo de caída.
- Distancia descendida.
- Velocidad de impacto.
- Clasificación de errores.

No se exigirá igualdad textual o exacta de todos los decimales.
Se utilizarán tolerancias de comparación documentadas y
justificadas.

La coincidencia entre ambos programas no sustituye las pruebas
contra resultados matemáticos de referencia.

## 13. Documentación exigida por el Proyecto 2

### Nota técnica de uso de IA

Debe registrar:

- Nombre de cada asistente utilizado.
- Modalidad gratuita o con suscripción.
- Uso realizado en el proyecto.
- Justificación si se utilizan asistentes diferentes.
- Desglose de tokens y costo en colones cuando corresponda,
  según lo solicitado por el enunciado.

No se deben inventar consumos ni costos. Cuando una herramienta
no proporcione el desglose solicitado, se debe registrar la
limitación y consultar al profesor qué evidencia acepta.

### Secuencia de prompts

Cada integrante debe conservar los prompts utilizados para
generar o corregir su parte.

El registro debe identificar:

- Integrante.
- Fecha.
- Asistente utilizado.
- Prompt suministrado.
- Componente relacionado.
- Resultado adoptado o corrección realizada.

### Función matemática de los programas

Debe describirse matemáticamente cómo se relacionan las
entradas con los resultados.

La documentación debe incluir:

- Estado y parámetros.
- Ecuaciones diferenciales.
- Transformación de un estado mediante RK4.
- Criterio de impacto.
- Simulación para un beta dado.
- Condición que debe satisfacer el beta buscado.

Esta descripción debe corresponder a lo implementado y no
limitarse a presentar las ecuaciones físicas originales.

## 14. Arquitectura y organización del proyecto

El proyecto separa el código fuente, la documentación y las pruebas.
Las implementaciones de Haskell y Scheme resuelven el mismo problema
y comparten el modelo matemático, los casos de prueba y los criterios
de aceptación.

### 14.1. Archivos principales

| Archivo | Propósito |
|---|---|
| `README.md` | Presentación del proyecto, organización general, instrucciones de ejecución y versionamiento. |
| `.gitignore` | Excluir archivos temporales y productos de compilación del control de versiones. |
| `USO-DE-LA-IA.md` | Nota técnica sobre los asistentes utilizados, modalidad de acceso y registro de consumo y costos cuando corresponda. |

### 14.2. Documentación: `docs/`

Contiene las explicaciones y acuerdos necesarios para comprender,
implementar y mantener el proyecto.

| Ruta | Contenido |
|---|---|
| `docs/CONTEXTO-Y-DISTRIBUCION.md` | Alcance, distribución del trabajo, arquitectura y coordinación del equipo. |
| `docs/modelo-matematico.md` | Supuestos físicos, ecuaciones, unidades y condiciones iniciales reutilizados del Proyecto 1. |
| `docs/diseno-funcional.md` | Representación de datos, contratos de funciones, configuración numérica y manejo de errores. |
| `docs/funcion-matematica.md` | Descripción matemática de las transformaciones que realizan los programas. |
| `docs/ejecucion-haskell.md` | Herramientas necesarias y comandos para compilar, ejecutar y probar Haskell. |
| `docs/ejecucion-scheme.md` | Implementación de Scheme utilizada y comandos para ejecutar y probar el programa. |
| `docs/prompts/` | Secuencia de prompts utilizados por los integrantes para generar o corregir el trabajo. |

Los registros de prompts pueden separarse por integrante:

- `docs/prompts/persona-1.md`
- `docs/prompts/persona-2.md`
- `docs/prompts/persona-3.md`
- `docs/prompts/persona-4.md`

Cada integrante mantiene actualizado su registro.

### 14.3. Código fuente: `src/`

Contiene exclusivamente las implementaciones del programa.

| Carpeta | Contenido | Responsables |
|---|---|---|
| `src/haskell/` | Código fuente de la implementación en Haskell. | Personas 1 y 2. |
| `src/scheme/` | Código fuente de la implementación en Scheme. | Personas 3 y 4. |

Dentro de cada lenguaje se separarán las siguientes responsabilidades:

| Componente | Responsabilidad |
|---|---|
| Tipos y configuración | Representar estados, parámetros, resultados y errores. |
| Modelo y RK4 | Calcular derivadas y avanzar un estado un paso temporal. |
| Refinamiento del impacto | Localizar el impacto dentro del último paso de integración. |
| Simulación | Repetir los pasos hasta alcanzar el suelo o detectar un fallo. |
| Búsqueda de beta | Evaluar simulaciones y ajustar el coeficiente de resistencia. |
| Entrada y salida | Leer datos y presentar resultados o errores. |
| Programa principal | Coordinar la validación, la búsqueda y la presentación. |

Los nombres concretos de archivos y módulos se definirán según
las convenciones y herramientas de cada lenguaje.

La separación de responsabilidades no obliga a crear un archivo
por función.

### 14.4. Pruebas: `pruebas/`

Contiene las definiciones de las pruebas, el código para ejecutarlas
y las evidencias obtenidas.

#### `pruebas/casos/` — Casos de prueba compartidos

Define qué se debe probar y qué resultado se espera.

El archivo inicial será:

`pruebas/casos/casos-de-prueba.md`

Cada caso debe indicar:

- Identificador.
- Objetivo de la prueba.
- Función o comportamiento que se evalúa.
- Datos de entrada.
- Configuración numérica, cuando corresponda.
- Resultado esperado.
- Tolerancia o criterio de aceptación.

Ejemplos de casos:

- Caso del enunciado: 80 kg de persona, 50 kg de equipo y 1500 m.
- Masa del equipo igual a cero.
- Masa de persona inválida.
- Altura no positiva.
- Entrada no numérica.
- Paso RK4 sin resistencia.
- Simulación con beta fijo.
- Refinamiento del impacto.
- Objetivo físicamente inalcanzable.

Estos casos serán comunes a Haskell y Scheme. Los resultados
esperados deben definirse mediante requisitos o referencias
matemáticas, no copiando sin comprobar la salida de un programa.

Si se necesitan archivos de datos compartidos, también se
guardarán en esta carpeta.

#### `pruebas/haskell/` — Pruebas ejecutables de Haskell

Contiene el código que comprueba la implementación de Haskell.

Incluye:

- Pruebas del núcleo numérico.
- Pruebas de simulación y búsqueda de beta.
- Pruebas de validación de datos.
- Pruebas de integración del programa completo.

Sus pruebas deben corresponder a los casos documentados
en `pruebas/casos/`.

Responsables: personas 1 y 2.

#### `pruebas/scheme/` — Pruebas ejecutables de Scheme

Contiene el código que comprueba la implementación de Scheme.

Debe cubrir los mismos comportamientos y criterios de aceptación
que las pruebas de Haskell.

Responsables: personas 3 y 4.

#### `pruebas/resultados/` — Evidencias de ejecución

Registra lo que realmente ocurrió al ejecutar las pruebas.

Archivos sugeridos:

- `resultados-haskell.md`
- `resultados-scheme.md`
- `comparacion-lenguajes.md`

Cada registro debe incluir:

- Identificador del caso ejecutado.
- Fecha y versión o commit evaluado.
- Herramientas y configuración utilizadas.
- Resultado obtenido.
- Diferencia respecto al resultado esperado, cuando corresponda.
- Indicación de aprobado o fallido.
- Observaciones sobre errores o discrepancias.

Un resultado fallido debe conservarse como evidencia y actualizarse
con una nueva ejecución cuando se corrija el problema.

No deben presentarse resultados esperados como si fueran
resultados realmente obtenidos.

### 14.5. Relación entre las carpetas de pruebas

| Carpeta | Pregunta que responde |
|---|---|
| `pruebas/casos/` | ¿Qué se prueba y qué debería ocurrir? |
| `pruebas/haskell/` | ¿Cómo se comprueba en Haskell? |
| `pruebas/scheme/` | ¿Cómo se comprueba en Scheme? |
| `pruebas/resultados/` | ¿Qué ocurrió al ejecutar las pruebas? |

La persona 3 consolida los casos compartidos con aportes del equipo.
Cada pareja ejecuta y registra las pruebas de su lenguaje.
La persona 4 consolida la comparación entre implementaciones.

### 14.6. Dependencias entre componentes

El programa principal coordina la entrada, la validación,
la búsqueda de beta y la salida.

La búsqueda de beta utiliza la simulación para evaluar candidatos.

La simulación utiliza RK4 para avanzar y el refinamiento
para localizar el impacto.

RK4 utiliza las derivadas del modelo físico.

El núcleo numérico no debe depender de la lectura de consola,
la impresión de mensajes ni los archivos de resultados.

El código de pruebas utiliza las funciones del programa.
El programa no debe depender del código de pruebas.

## 15. Coordinación y Git

La rama principal será `main`.

Ramas sugeridas:

- `haskell-nucleo`
- `haskell-integracion`
- `scheme-nucleo`
- `scheme-integracion`

Cada persona debe:

- Realizar commits que describan cambios concretos.
- Mantener actualizada la documentación de su componente.
- Registrar las pruebas realizadas.
- Evitar modificar interfaces compartidas sin avisar.
- Corregir los errores detectados en su implementación.

La integración debe hacerse de manera progresiva, primero
por pareja y después entre ambas implementaciones para
comparar resultados.

## 16. Orden de trabajo

1. Acordar herramientas, interfaces y configuración.
2. Preparar estructura del repositorio y documentación inicial.
3. Implementar y comprobar los núcleos numéricos.
4. Implementar lectura, validación y lógica de simulación.
5. Integrar el refinamiento del impacto y la búsqueda de beta.
6. Ejecutar el caso de referencia en ambos lenguajes.
7. Ejecutar pruebas de error y convergencia.
8. Comparar resultados entre Haskell y Scheme.
9. Completar la documentación matemática y de IA.
10. Revisar la entrega y cerrar la primera versión funcional.

Las tareas independientes pueden desarrollarse en paralelo.

## 17. Criterios para considerar terminado el proyecto

- [ ] Haskell ejecuta el problema completo.
- [ ] Scheme ejecuta el problema completo.
- [ ] Ambos aceptan las tres entradas requeridas.
- [ ] Ambos utilizan RK4.
- [ ] Ambos buscan beta automáticamente.
- [ ] El caso de referencia alcanza aproximadamente 8 km/h.
- [ ] Se gestionan entradas inválidas y fallos numéricos.
- [ ] Se realizaron pruebas contra referencias matemáticas.
- [ ] Se compararon los resultados de ambos lenguajes.
- [ ] Se documentaron las herramientas y comandos de ejecución.
- [ ] Se completó la función matemática de los programas.
- [ ] Se completó la nota técnica de uso de IA.
- [ ] Se registró la secuencia de prompts.
- [ ] Cada integrante comprende y puede explicar su código.

## 18. Versionamiento previsto

| Versión | Hito |
|---|---|
| v0.1 | Contexto, distribución y estructura inicial. |
| v0.2 | Interfaces y diseño funcional acordados. |
| v0.3 | Núcleos numéricos implementados y comprobados. |
| v0.4 | Simulaciones completas con beta fijo. |
| v0.5 | Búsqueda automática de beta en ambos lenguajes. |
| v0.6 | Entrada, validación y salida integradas. |
| v0.7 | Pruebas completas y comparación entre lenguajes. |
| v0.8 | Documentación matemática y de IA consolidada. |
| v0.9 | Revisión final y corrección de pendientes. |
| v1.0 | Primera versión funcional, validada y documentada. |

Los hitos representan entregables comprobados, no porcentajes
automáticos de avance.