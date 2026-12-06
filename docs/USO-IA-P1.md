# Uso de inteligencia artificial — Persona 1 del Proyecto 2

## 1. Alcance

Este documento registra el uso de inteligencia artificial como apoyo
para la parte de la persona 1 del Proyecto 2: desarrollo del núcleo
numérico de la simulación de caída amortiguada en Haskell.

La denominación P1 en el nombre de este archivo significa
“persona 1”, no “Proyecto 1”.

Comprende:

- Representación de datos compartidos.
- Cálculo de derivadas.
- Integración mediante Runge-Kutta de cuarto orden.
- Refinamiento del impacto mediante bisección temporal.
- Pruebas del núcleo numérico.
- Documentación y explicaciones relacionadas con estas tareas.

No incluye como trabajo de la persona 1 la implementación completa
de la simulación, la búsqueda de beta, la entrada/salida ni el programa
principal, asignados a la persona 2.

Tampoco documenta las implementaciones en Scheme de las personas 3 y 4.

## 2. Asistente utilizado

| Aspecto | Registro |
|---|---|
| Herramienta | ChatGPT |
| Proveedor | OpenAI |
| Modelo específico | GPT-6 Astra (Medium) |
| Modalidad de acceso | Web |
| Asistentes adicionales | Ninguno |

El nombre del producto no identifica necesariamente el modelo
que respondió cada solicitud.

Si se utilizan otros asistentes, se registrarán por separado,
indicando sus tareas y la justificación de su uso.

## 3. Actividades asistidas

La IA se utilizó para:

- Proponer y explicar la arquitectura modular.
- Definir interfaces y representaciones de datos.
- Generar propuestas de código en Haskell.
- Explicar la sintaxis y las decisiones del enfoque funcional.
- Preparar pruebas basadas en resultados matemáticos conocidos.
- Proponer validaciones y propagación explícita de errores.
- Diagnosticar un problema de instalación del compilador.
- Redactar documentación y descripciones para el versionamiento.

La asistencia incluyó generación de código; no se limitó
a corrección de estilo o redacción.

## 4. Componentes relacionados

| Componente | Asistencia recibida |
|---|---|
| `src/haskell/Tipos.hs` | Definición de estados, derivadas, configuración, resultados y errores. |
| `src/haskell/Modelo.hs` | Implementación de las derivadas del modelo físico. |
| `src/haskell/RK4.hs` | Implementación del paso RK4 y comprobación de parámetros y resultados finitos. |
| `src/haskell/Impacto.hs` | Refinamiento del impacto mediante bisección y propagación de errores. |
| `pruebas/haskell/PruebaRK4.hs` | Propuesta de siete pruebas numéricas y de manejo de errores. |
| `pruebas/haskell/PruebaImpacto.hs` | Propuesta de siete pruebas de localización del impacto y fallos previstos. |
| `pruebas/casos/haskell/rk4.md` | Definición de entradas, resultados esperados y tolerancias. |
| `pruebas/casos/haskell/impacto.md` | Definición de casos de impacto y referencias analíticas. |
| `pruebas/haskell/PruebaConvergencia.hs` | Pruebas de múltiples pasos y reducción del error al disminuir el paso temporal. |
| `pruebas/casos/haskell/convergencia.md` | Definición de referencias y criterios de convergencia. |
| `docs/NUCLEO-HASKELL-P1.md` | Descripción matemática del núcleo e instrucciones de integración. |
| `README.md` | Redacción de descripciones breves de avance por versión. |

Esta tabla identifica componentes propuestos durante la asistencia.
Su presencia en el repositorio y su validación deben comprobarse
mediante el código y las evidencias de ejecución.

## 5. Decisiones explicadas mediante la asistencia

### Separación del cálculo y la entrada/salida

El núcleo recibe datos y devuelve resultados sin leer la consola
ni imprimir mensajes.

Esto facilita las pruebas y permite que la persona 2 reutilice
las funciones desde el programa completo.

### Representación de resultados

Se utiliza `Either ErrorCalculo a`:

- `Left` representa un fallo.
- `Right` contiene un resultado válido.

Esto permite propagar errores sin confundirlos con valores numéricos.

### Datos inmutables

Los avances generan estados nuevos.

Los cambios de configuración utilizados en pruebas crean nuevos
valores y no modifican la configuración original.

### Campos estrictos

Los registros numéricos utilizan campos estrictos para reducir
la acumulación de operaciones pendientes.

La aplicación completa también deberá cuidar la evaluación
de sus acumuladores durante simulaciones largas.

### RK4

Las cuatro pendientes no incluyen el factor temporal `h`.
Este factor se incorpora en los estados intermedios y en
la combinación final.

### Refinamiento del impacto

Cada tiempo candidato se evalúa desde el mismo estado previo
al cruce del suelo.

La bisección reduce el intervalo temporal hasta cumplir
la tolerancia establecida.

### Pruebas independientes

Se utilizan soluciones analíticas como referencias para comprobar
los resultados de RK4 y del impacto.

La comparación con una referencia matemática complementa
la comprobación de sintaxis y tipos.

## 6. Secuencia de prompts vinculados al trabajo

Se transcriben las solicitudes relevantes disponibles en esta
conversación. No se asignan fechas individuales que no hayan
sido verificadas.

Los mensajes de planificación se incluyen porque definieron
el contexto de la implementación de la persona 1.

### 6.1. Planificación del Proyecto 2

1. “Me gustaria iniciar con el Proyecto 2, fragmentelo en 4 partes
   para 4 personas.”

2. “Como llamo al proyecto?”

3. “Haga un markdown llamado contexto y distribucion o algo asi,
   donde diga que se debe realizar, cual sera la distribucion de
   trabajo, que se reutilizara del proyecto 1, y demas aspectos utiles.”

4. “Antes de ello, me gustaria saber la arquitectura de archivos,
   estilo, una carpeta que se llame docs, otra pruebas, todo eso.
   Y que eso sea el primer commit.”

5. “Que se da en pruebas/casos?”

6. “Cambie el readme de contexto y distribucion para que poseea
   tambien cosas de la arquitectura del proyecto como tal, por
   ejemplo que pruebas/casos posea los casos de prueba.”

7. “Haga de un solo un md de implementacion con todo las decisiones
   de implementacion ya tomadas, y su justificacion.”

### 6.2. Inicio de la persona 1

8. “Bueno pues sigamos. Recuerde que para el P2, usted debera hacer
   un md sobre el uso de la IA. Claro, sera llamado USO-IA-P1 donde
   se dira el uso de la IA SOLO para el Proyecto 1 al igual que la
   lista de prompts realizado.
   Una vez con esto, empiece la seccion de la parte 1.”

9. “Hablaba del P2, pero bueno usare ese uso de la IA del P1 tambien.”

La solicitud 8 produjo una confusión entre Proyecto 1 y persona 1.
La solicitud 9 aclaró que el documento requerido corresponde
al Proyecto 2. El alcance correcto se establece en la sección 1.

### 6.3. Instalación y diagnóstico

10. “Como se instala ghc en cachyos”

11. Se proporcionó la salida de una ejecución de GHC que falló
    al no encontrar `Prelude` en el paquete `base-4.18.3.0`.

    Fragmento del diagnóstico recibido:

    > Could not find module ‘Prelude’
    > There are files missing in the ‘base-4.18.3.0’ package

12. Se proporcionó la salida posterior de la misma comprobación:

    > [1 of 2] Compiling Tipos ( src/haskell/Tipos.hs, nothing )
    > [2 of 2] Compiling Modelo ( src/haskell/Modelo.hs, nothing )

Los puntos 11 y 12 describen mensajes con comandos y salida
de terminal. Para conservar su contenido íntegro, debe mantenerse
también el historial original de la conversación.

### 6.4. RK4 y seguimiento

13. “Que tanto hemos avanzado en la Parte de la Persona 1 del
    Proyecto 2?”

14. “Sigamos:”

Esta continuación dio lugar a la propuesta de `RK4.hs`,
`PruebaRK4.hs` y los casos de prueba correspondientes.

15. “Recuerde que usted no me ha dado aun el USO-IA-P1.md de este
    proyecto verdad.”

16. “Al final de cada avance como este, deme un aproximado de lo
    que se lleva al proyecto.”

### 6.5. Impacto y organización de pruebas

17. “Continuemos.”

Esta solicitud dio lugar a la propuesta de `Impacto.hs`,
`PruebaImpacto.hs` y sus casos de prueba.

18. “Antes de ello, en Prueba/ casos se agrego una carpeta llamada
    haskell para tener todo lo desarrollado en haskell.”

Se ajustaron las rutas de los documentos de casos a:

- `pruebas/casos/haskell/rk4.md`
- `pruebas/casos/haskell/impacto.md`

Los archivos ejecutables de pruebas permanecen en
`pruebas/haskell/`.

### 6.6. Consolidación del registro

19. “Sigamos”

Esta solicitud continúa el trabajo y da lugar a la preparación
del presente documento.

### Documentación matemática e integración

20. “A continuar”

La IA preparó `docs/NUCLEO-HASKELL-P1.md`, incluyendo:

- Descripción matemática de derivadas, RK4 e impacto.
- Correspondencia entre fórmulas y funciones Haskell.
- Contratos y códigos de error.
- Instrucciones de integración para la persona 2.
- Distinción entre tolerancia temporal y error numérico total.
- Lista de verificaciones pendientes.

No se ejecutaron pruebas como parte de esta respuesta.

21. El usuario compartió las salidas completas de PruebaImpacto
    y PruebaRK4. Ambas finalizaron con siete casos aprobados.

La IA interpretó las salidas y propuso registrar las evidencias.
Las pruebas fueron ejecutadas por el usuario en su entorno.

Codigo dado:
>       ghc -Wall -isrc/haskell \
>               -outputdir build/pruebas-rk4 \
>               pruebas/haskell/PruebaRK4.hs \
>               -o build/pruebas-rk4/prueba-rk4
>
>       ./build/pruebas-rk4/prueba-rk4
>[OK] RK4-01: caida libre desde reposo
>[OK] RK4-02: caida libre con estado inicial no nulo
>[OK] RK4-03: resistencia comparada con solucion analitica
>[OK] RK4-04: rechazar masa cero
>[OK] RK4-05: rechazar paso cero
>[OK] RK4-06: rechazar beta negativo
>[OK] RK4-07: rechazar estado con NaN
>Todas las pruebas de RK4 pasaron.

>        ghc -Wall -isrc/haskell \
>               -outputdir build/pruebas-impacto \
>               pruebas/haskell/PruebaImpacto.hs \
>               -o build/pruebas-impacto/prueba-impacto
>
>       ./build/pruebas-impacto/prueba-impacto
>[OK] IMP-01: impacto en caida libre
>[OK] IMP-02: impacto con resistencia
>[OK] IMP-03: rechazar un paso que no alcanza el suelo
>[OK] IMP-04: rechazar estado previo en el suelo
>[OK] IMP-05: detectar limite de iteraciones
>[OK] IMP-06: rechazar tolerancia temporal cero
>[OK] IMP-07: propagar error de masa desde RK4
>Todas las pruebas de impacto pasaron.

22. “A continuar”

La IA propuso PruebaConvergencia.hs y la documentación de sus casos.

Las pruebas comparan la evolución con resistencia frente a la
solución analítica y comprueban la reducción del error al disminuir
el paso temporal.

La ejecución y sus resultados están pendientes de registrar.

23. El usuario compartió la compilación y la salida completa
    de PruebaConvergencia.hs.

Las cuatro comprobaciones finalizaron correctamente.
Se observaron factores de reducción del error cercanos a 16
al dividir el paso temporal entre dos.

Las pruebas fueron ejecutadas por el usuario.
La IA interpretó los resultados y propuso documentarlos.

Codigo dado:

>ghc -Wall -isrc/haskell \
>               -outputdir build/pruebas-convergencia \
>               pruebas/haskell/PruebaConvergencia.hs \
>               -o build/pruebas-convergencia/prueba-convergencia
>
>       ./build/pruebas-convergencia/prueba-convergencia
>[1 of 5] Compiling Tipos            ( src/haskell/Tipos.hs, build/pruebas-convergencia/Tipos.o )
>[2 of 5] Compiling Modelo           ( src/haskell/Modelo.hs, build/pruebas-convergencia/Modelo.o )
>[3 of 5] Compiling RK4              ( src/haskell/RK4.hs, build/pruebas-convergencia/RK4.o )
>[4 of 5] Compiling Main             ( pruebas/haskell/PruebaConvergencia.hs, build/pruebas-convergencia/Main.o )
>[5 of 5] Linking build/pruebas-convergencia/prueba-convergencia
>Errores tras 100 pasos, hasta t=2 s:
>h=0.020 | error x=3.599886611028e-9 m | error v=3.599886611028e-9 m/s
>
>Convergencia hasta t=1 s:
>h=0.100 | error x=3.269094760228e-6 m | error v=3.269094759339e-6 m/s
>h=0.050 | error x=1.959655140382e-7 m | error v=1.959655149264e-7 m/s
>h=0.025 | error x=1.199509824801e-8 m | error v=1.199509735983e-8 m/s
>
.Resultados:
>[OK] CONV-01: posicion despues de 100 pasos
>[OK] CONV-02: velocidad despues de 100 pasos
>[OK] CONV-03: convergencia de posicion
>[OK] CONV-04: convergencia de velocidad
>Todas las pruebas de convergencia pasaron.

24. El usuario solicitó un documento Integracion-P2 que explicara
    cómo iniciar la parte de la persona 2, utilizar el trabajo
    de la persona 1 y consultar la organización y documentación.

La IA preparó la guía de integración, los contratos de los módulos,
el orden de implementación y los criterios de verificación.

Esta entrada resume la solicitud; el texto íntegro es:

>Antes de enviar esto, realice un documento de Integracion-P2 que diga como se podria empezar o hacer la parte de la persona 2, junto a todo lo que a esta persona le podria interesar de lo que hizo la persona 1, 
>al igual que la organizacion, documentos a leer y demas. 
>Ya con eso, creo que podria estar al 100% la parte de la Persona 1 no?

## 7. Problema detectado y corrección propuesta

### Error al encontrar Prelude

Al comprobar los módulos en CachyOS, GHC informó que no encontraba
`Prelude` y que faltaban archivos de la biblioteca `base`.

La primera instrucción de instalación proporcionada por la IA
incluía únicamente `ghc`.

Como corrección se indicó instalar `ghc-static` y repetir
la comprobación.

Después de esa indicación, el usuario compartió una salida
en la que `Tipos.hs` y `Modelo.hs` se procesaron sin errores
ni advertencias visibles.

El problema no requirió modificar el código de esos módulos.

## 8. Verificación registrada

| Componente o comprobación | Evidencia disponible |
|---|---|
| Sintaxis y tipos de `Tipos.hs` | Salida de GHC compartida por el usuario, sin errores ni advertencias visibles. |
| Sintaxis y tipos de `Modelo.hs` | Salida de GHC compartida por el usuario, sin errores ni advertencias visibles. |
| Pruebas de RK4 | Siete pruebas aprobadas; salida de ejecución compartida por el usuario. |
| Pruebas de impacto | Siete pruebas aprobadas; salida de ejecución compartida por el usuario. |
| Integración con la persona 2 | Pendiente de registrar. |
| Múltiples pasos y convergencia | Cuatro comprobaciones aprobadas; salida compartida por el usuario. |
| Compilador | GHC 9.6.7, confirmado mediante salida de terminal. |

La comprobación con `-fno-code` verifica sintaxis y tipos.
No demuestra por sí sola que los resultados físicos o numéricos
sean correctos.

Este registro debe actualizarse cuando se obtengan nuevas evidencias.

## 9. Tokens y costos

El historial disponible no proporciona un desglose verificable
de tokens ni un costo atribuible exclusivamente a esta parte.

| Dato | Registro |
|---|---|
| Tokens de entrada | No aplica. |
| Tokens de salida | No aplica. |
| Costo atribuible a la persona 1 del Proyecto 2 | No aplica. |
| Costo en colones | No aplica. |

No se registrará cero para representar un dato desconocido.

Si se utilizó una suscripción, su costo total no se atribuirá
automáticamente a esta parte del proyecto.

Cuando el servicio no facilite el desglose solicitado por el
enunciado, se documentará la limitación y se consultará al profesor
qué evidencia acepta.

No obstante, la informacion que se puede verificar es que, la suscripcion 20 USD al mes. Y que la distribucion del Proyecto 1 represento aproximadamente 30% del uso de 5 Horas diario. 

En tokens de entrada, ChatGPT no funciona de dicha forma. El plan premium da un uso semanal maximo y un uso de 5 horas seguidas (que al quemarse obliga al usuario a un receso de alrededor de 3 horas).
Esto mismo sucede con los Tokens de Salida, como se dijo anteriormente, se represento un 30% del uso de 5 horas.

El costo de colones de ChatGPT Premium son 20USD o 10 000 colones aproximadamente.
EL estudiante que hizo esta parte, solamente paga 3300 colones, pues comparte cuenta con otras 3 personas. 

## 10. Responsabilidad y revisión humana

La persona 1 debe:

- Comprender las funciones incorporadas.
- Revisar sus parámetros y resultados.
- Ejecutar y analizar las pruebas.
- Corregir los errores encontrados.
- Mantener coherencia entre código y documentación matemática.
- Comunicar las interfaces a la persona 2.
- Registrar los cambios posteriores y sus prompts.

El contenido generado por IA es una propuesta de trabajo.
Su incorporación no sustituye la revisión ni la validación.

## 11. Mantenimiento del registro

En los siguientes avances se agregarán:

- Nuevos prompts relacionados con la persona 1.
- Archivos generados o modificados.
- Errores encontrados y correcciones.
- Resultados reales de pruebas.
- Evidencias de integración.
- Información verificable de modalidad, tokens y costos.

No se eliminarán los fallos relevantes del registro al corregirlos.
Se documentará su resolución.