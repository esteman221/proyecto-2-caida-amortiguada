# Integración y guía de trabajo — Persona 2

## 1. Propósito

Este documento explica cómo utilizar el núcleo numérico desarrollado
por la persona 1 para completar la implementación en Haskell
del Proyecto 2.

En el nombre de este archivo, P2 significa persona 2.

La persona 1 entrega las operaciones matemáticas fundamentales.
La persona 2 debe utilizarlas para construir la simulación completa,
buscar beta y permitir la ejecución desde consola.

## 2. Situación de la entrega

La persona 1 desarrolló:

- Tipos compartidos.
- Cálculo de derivadas.
- Paso Runge-Kutta de cuarto orden.
- Refinamiento del impacto.
- Pruebas del núcleo.
- Documentación matemática y contratos de integración.

Se confirmaron 18 pruebas aprobadas:

| Batería | Pruebas aprobadas |
|---|---:|
| RK4 | 7 |
| Impacto | 7 |
| Múltiples pasos y convergencia | 4 |
| Total | 18 |

El compilador confirmado es GHC 9.6.7.

Estas pruebas validan los casos documentados del núcleo.
No demuestran todavía el funcionamiento de la simulación completa,
la búsqueda de beta ni la aplicación de consola.

## 3. Documentos que debe leer la persona 2

Orden recomendado:

| Orden | Documento | Qué debe revisar |
|---|---|---|
| 1 | `README.md` | Organización general y versionamiento. |
| 2 | `docs/CONTEXTO-Y-DISTRIBUCION.md` | Alcance del proyecto y responsabilidades. |
| 3 | `docs/IMPLEMENTACION.md` | Decisiones compartidas, configuración e interfaces. |
| 4 | `docs/NUCLEO-HASKELL-P1.md` | Fórmulas, contratos, errores y uso del núcleo. |
| 5 | `src/haskell/Tipos.hs` | Nombres exactos de tipos, constructores y campos. |
| 6 | Archivos del núcleo | Implementación disponible y comportamiento real. |
| 7 | `pruebas/casos/haskell/` | Casos y criterios de aceptación del núcleo. |
| 8 | `pruebas/resultados/haskell-nucleo.md` | Evidencias de las 18 pruebas. |
| 9 | `USO-IA-P1.md` | Registro de asistencia de IA de la persona 1. |

Si encuentra una diferencia entre código y documentación, debe
resolverla con la persona 1 antes de modificar interfaces.

No deben mantenerse dos definiciones distintas del mismo tipo.

## 4. Organización del código

### 4.1. Archivos entregados por la persona 1

| Archivo | Contenido |
|---|---|
| `src/haskell/Tipos.hs` | Datos compartidos y errores. |
| `src/haskell/Modelo.hs` | Función `calcularDerivadas`. |
| `src/haskell/RK4.hs` | Función `pasoRK4`. |
| `src/haskell/Impacto.hs` | Función `refinarImpacto`. |

### 4.2. Archivos que debe desarrollar la persona 2

| Archivo | Responsabilidad |
|---|---|
| `src/haskell/Configuracion.hs` | Configuración predeterminada. |
| `src/haskell/Validacion.hs` | Validaciones puras de entradas. |
| `src/haskell/Simulacion.hs` | Caída completa con beta fijo. |
| `src/haskell/Busqueda.hs` | Búsqueda automática de beta. |
| `src/haskell/EntradaSalida.hs` | Lectura y presentación de resultados. |
| `src/haskell/Main.hs` | Función `main` y coordinación del programa. |

### 4.3. Pruebas y documentación de la persona 2

| Ubicación | Contenido |
|---|---|
| `pruebas/haskell/` | Pruebas ejecutables de validación, simulación y búsqueda. |
| `pruebas/casos/haskell/` | Definición de los nuevos casos y sus referencias. |
| `pruebas/resultados/` | Resultados reales de ejecución. |
| `docs/ejecucion-haskell.md` | Compilación, ejecución, entradas y errores. |
| `docs/funcion-matematica.md` | Descripción matemática del programa completo, incorporando el núcleo documentado por la persona 1. |
| `USO-IA-P2.md` | Uso de IA y prompts correspondientes a la persona 2. |

Los archivos de prueba deben tener nombres que no sobrescriban
las pruebas existentes.

## 5. Obtener el trabajo de la persona 1

Ramas acordadas:

- Persona 1: `haskell-nucleo`.
- Persona 2: `haskell-integracion`.
- Principal: `main`.

Primero se debe comprobar que no haya cambios locales pendientes:

```bash
git status --short
git fetch origin
```

### Si la rama de la persona 2 todavía no existe

Puede crearla directamente desde la entrega remota del núcleo:

```bash
git switch -c haskell-integracion origin/haskell-nucleo
```

### Si la persona 2 ya trabaja en su rama local

Debe integrar el núcleo conservando su trabajo:

```bash
git switch haskell-integracion
git merge origin/haskell-nucleo
```

Si el núcleo ya se integró en `main`, se utilizará esa rama
actualizada como origen de integración.

Ante conflictos, se revisarán especialmente:

- `Tipos.hs`.
- Configuración.
- README.
- Documentos compartidos.

No se deben descartar archivos del compañero para resolver
automáticamente un conflicto.

## 6. Comprobar la entrega antes de ampliarla

Desde la raíz del repositorio:

### RK4

```bash
mkdir -p build/pruebas-rk4

ghc -Wall -isrc/haskell \
    -outputdir build/pruebas-rk4 \
    pruebas/haskell/PruebaRK4.hs \
    -o build/pruebas-rk4/prueba-rk4

./build/pruebas-rk4/prueba-rk4
```

### Impacto

```bash
mkdir -p build/pruebas-impacto

ghc -Wall -isrc/haskell \
    -outputdir build/pruebas-impacto \
    pruebas/haskell/PruebaImpacto.hs \
    -o build/pruebas-impacto/prueba-impacto

./build/pruebas-impacto/prueba-impacto
```

### Convergencia

```bash
mkdir -p build/pruebas-convergencia

ghc -Wall -isrc/haskell \
    -outputdir build/pruebas-convergencia \
    pruebas/haskell/PruebaConvergencia.hs \
    -o build/pruebas-convergencia/prueba-convergencia

./build/pruebas-convergencia/prueba-convergencia
```

Cada ejecutable tiene un módulo `Main` propio.
Por eso utilizan directorios de compilación separados.

Estas pruebas deben seguir aprobándose después de integrar
o modificar componentes compartidos.

## 7. Tipos compartidos

Los nombres siguientes corresponden al código entregado.

| Tipo | Campos |
|---|---|
| `Estado` | `distancia`, `velocidad`. |
| `Derivadas` | `derivadaPosicion`, `derivadaVelocidad`. |
| `DatosEntrada` | `masaPersona`, `masaEquipo`, `alturaEntrada`. |
| `DatosValidados` | `masaTotal`, `alturaSalto`. |
| `Impacto` | `incrementoTiempo`, `estadoImpacto`. |
| `Simulacion` | `tiempoCaida`, `estadoFinal`, `pasosRealizados`. |
| `SolucionBeta` | `betaEncontrado`, `simulacionFinal`. |
| `ErrorCalculo` | `codigoError`, `mensajeError`. |

Los resultados que pueden fallar utilizan:

```haskell
Either ErrorCalculo a
```

- `Left problema`: fallo.
- `Right resultado`: éxito.

El código de simulación y búsqueda debe propagar estos errores.
No debe reemplazarlos por ceros ni continuar como si el cálculo
hubiera tenido éxito.

## 8. Interfaces disponibles del núcleo

### 8.1. Derivadas

```haskell
calcularDerivadas
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Derivadas
```

Orden:

1. Configuración.
2. Masa.
3. Beta.
4. Velocidad.

Normalmente la persona 2 utilizará RK4 y no necesitará llamar
directamente a esta función.

### 8.2. Paso RK4

```haskell
pasoRK4
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Estado
    -> Either ErrorCalculo Estado
```

Orden:

1. Configuración.
2. Masa.
3. Beta.
4. Duración del paso.
5. Estado actual.

Ejemplo conceptual:

```haskell
pasoRK4 configuracion masa beta h actual
```

El resultado es un estado nuevo.

RK4 no acumula el tiempo, no detecta el suelo y no selecciona
el paso temporal.

### 8.3. Refinamiento del impacto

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

Orden:

1. Configuración.
2. Masa.
3. Beta.
4. Altura.
5. Duración del paso que cruza el suelo.
6. Estado anterior al cruce.

Ejemplo conceptual:

```haskell
refinarImpacto configuracion masa beta altura h actual
```

El campo `incrementoTiempo` es relativo a `actual`.
No representa el tiempo desde el inicio del salto.

## 9. Primer paso de desarrollo: Configuracion.hs

Debe exportar:

```haskell
configuracionPredeterminada :: Configuracion
```

Valores acordados:

| Campo | Valor |
|---|---:|
| `gravedad` | 9.81 |
| `velocidadObjetivo` | 8 / 3.6 |
| `pasoMaximo` | 0.02 |
| `factorEscalaTemporal` | 0.2 |
| `toleranciaTemporal` | 1e-8 |
| `toleranciaVelocidad` | 1e-6 |
| `maxPasosSimulacion` | 10000000 |
| `maxIteracionesImpacto` | 80 |
| `maxDuplicacionesBeta` | 60 |
| `maxIteracionesBeta` | 80 |
| `tiempoReferenciaBeta` | 1 |

Las configuraciones locales de los archivos de prueba no son
el módulo de configuración del programa.

La persona 2 debe definir la configuración de producción
en su módulo y pasarla explícitamente al cálculo.

## 10. Segundo paso: validación de datos

Interfaz acordada:

```haskell
validarDatos
    :: DatosEntrada
    -> Either ErrorCalculo DatosValidados
```

Debe comprobar:

- Entradas finitas.
- Masa de persona mayor que cero.
- Masa del equipo mayor o igual que cero.
- Altura mayor que cero.
- Suma de masas finita.

Si son válidas, devolverá masa total y altura.

La conversión desde texto se realiza en la capa de entrada.
La validación de restricciones numéricas es una función pura.

Las funciones públicas de simulación y búsqueda también deben
validar los parámetros directos y la configuración que utilizan,
porque pueden invocarse desde pruebas sin pasar por la consola.

## 11. Tercer paso: simulación con beta fijo

Interfaz acordada:

```haskell
simularCaida
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Either ErrorCalculo Simulacion
```

Orden:

1. Configuración.
2. Masa total.
3. Altura.
4. Beta.

### Inicialización

Cada llamada comienza con:

- Tiempo: 0.
- Distancia: 0.
- Velocidad: 0.
- Pasos realizados: 0.

### Selección del paso

Si beta es cero:

$$
h=h_{\max}
$$

Si beta es positivo:

$$
h=
\min\left(
h_{\max},
c\frac{m}{\beta}
\right)
$$

Donde $c$ es `factorEscalaTemporal`.

El paso debe ser finito y positivo.

### Recursión de simulación

En cada iteración:

1. Comprobar el límite de pasos.
2. Calcular un paso RK4.
3. Propagar cualquier fallo.
4. Incrementar el contador de pasos.
5. Comprobar si se alcanzó la altura.
6. Si no se alcanzó, continuar desde el nuevo estado.
7. Si se alcanzó, refinar desde el estado anterior.

Antes de aceptar un paso ordinario, comprobar que el tiempo
actualizado sea finito y mayor que el tiempo anterior.

### Integración del impacto

Si el paso completo cruza el suelo:

- No aceptar directamente su posición y velocidad finales.
- Llamar al refinamiento desde el estado previo.
- Sumar el incremento refinado al tiempo previo.
- Devolver el estado de impacto obtenido.

El tiempo final es:

$$
t_{\text{final}}=t_{\text{previo}}+\Delta t_{\text{impacto}}
$$

No debe calcularse como:

$$
t_{\text{previo}}+h+\Delta t_{\text{impacto}}
$$

También debe comprobarse la finitud y el avance del tiempo final.

### Contador

`pasosRealizados` cuenta los pasos exteriores de la simulación,
incluido el que detectó el cruce.

No cuenta las evaluaciones internas de la bisección temporal.

### Memoria

No se guardará toda la trayectoria.

Se utilizarán acumuladores evaluados adecuadamente para evitar
que una simulación larga acumule operaciones pendientes.

## 12. Cuarto paso: búsqueda automática de beta

Interfaz acordada:

```haskell
buscarBeta
    :: Configuracion
    -> Double
    -> Double
    -> Either ErrorCalculo SolucionBeta
```

Orden:

1. Configuración.
2. Masa total.
3. Altura.

La velocidad objetivo se obtiene de la configuración.

### Viabilidad

Calcular:

$$
v_{\text{libre}}=\sqrt{2gH}
$$

Si el objetivo supera esa velocidad por más de la tolerancia,
devolver un fallo de objetivo inalcanzable.

Si coincide dentro de la tolerancia, simular con beta cero
y comprobar la velocidad obtenida antes de aceptar la solución.

### Construcción del intervalo

Inicialmente:

$$
\beta_{\text{inferior}}=0
$$

$$
\beta_{\text{superior}}=
\frac{m}{t_{\text{referencia}}}
$$

Evaluar el límite superior mediante una simulación.

- Si cumple la tolerancia, aceptar.
- Si la velocidad es menor que el objetivo, el intervalo está formado.
- Si es mayor, duplicar el límite superior y repetir.

Comprobar el límite de duplicaciones y que beta siga siendo finito.

### Bisección

Evaluar el punto medio:

$$
\beta_{\text{medio}}
=
\beta_{\text{inferior}}
+
\frac{\beta_{\text{superior}}-\beta_{\text{inferior}}}{2}
$$

Cada candidato inicia una simulación nueva desde el reposo.

Primero comprobar la tolerancia:

$$
|v_{\text{impacto}}-v_{\text{objetivo}}|
\leq\varepsilon_v
$$

Después, si todavía no converge:

- Velocidad alta: aumentar el límite inferior de beta.
- Velocidad baja: reducir el límite superior de beta.

No aceptar una solución solo porque el intervalo de beta
sea pequeño.

Comprobar estancamiento del punto medio y límite de iteraciones.

Si una simulación falla, propagar el fallo.

## 13. Quinto paso: entrada, salida y main

El programa solicitará:

1. Masa de la persona, en kg.
2. Masa del equipo, en kg.
3. Altura del salto, en m.

Se leerá una línea por dato.

Se aceptarán números decimales y notación científica con punto
decimal, sin texto adicional.

Se rechazarán valores no finitos, expresiones y entradas incompletas.

El flujo principal será:

1. Obtener configuración.
2. Leer entradas.
3. Validar datos.
4. Buscar beta.
5. Mostrar la solución o el motivo del fallo.

La salida exitosa incluirá:

- Beta, en kg/s.
- Tiempo de impacto, en s.
- Distancia descendida, en m.
- Velocidad de impacto, en m/s y km/h.

La conversión de velocidad es:

$$
v_{\text{km/h}}=3.6v_{\text{m/s}}
$$

El redondeo solo se utiliza para presentar resultados.

El programa devolverá código de salida cero en caso de éxito
y distinto de cero en caso de fallo.

## 14. Compilación del programa completo

Cuando existan todos los módulos:

```bash
mkdir -p build/haskell

ghc -O2 -Wall -isrc/haskell \
    -outputdir build/haskell \
    src/haskell/Main.hs \
    -o build/haskell/paracaidista
```

Ejecución:

```bash
./build/haskell/paracaidista
```

Estos comandos corresponden al programa que debe completar
la persona 2. Su ejecución exitosa aún no está registrada.

## 15. Pruebas que debe agregar la persona 2

| Área | Comprobaciones |
|---|---|
| Validación | Valores válidos, masas inválidas, altura inválida y valores no finitos. |
| Simulación sin resistencia | Tiempo y velocidad de impacto frente a caída libre. |
| Simulación con resistencia | Resultado frente a referencias analíticas. |
| Límites | Máximo de pasos y configuración inválida. |
| Búsqueda | Caso del enunciado y otras combinaciones válidas. |
| Viabilidad | Objetivo inalcanzable y caso admisible con beta cero. |
| Consola | Entradas correctas, texto inválido y fin de entrada. |
| Regresión | Las 18 pruebas del núcleo siguen aprobándose. |

### Caso del enunciado

- Masa de persona: 80 kg.
- Masa del equipo: 50 kg.
- Altura: 1500 m.
- Objetivo: aproximadamente 8 km/h.

Beta debe obtenerse mediante la búsqueda.

No debe fijarse en el código un valor calculado previamente.

## 16. Errores de integración que deben evitarse

- Confundir masa en kg con peso como fuerza.
- Introducir km/h en las ecuaciones internas.
- Interpretar `distancia` como altura restante.
- Intercambiar altura, beta y paso en las llamadas.
- Reiniciar el estado en cada paso de una misma simulación.
- Reutilizar el estado final de un beta para evaluar otro beta.
- Refinar desde el estado que ya cruzó el suelo.
- Sumar dos veces el tiempo del último paso.
- Ignorar los resultados `Left`.
- Usar las soluciones analíticas en lugar de RK4 para producir
  el resultado del programa.
- Presentar resultados parciales como soluciones exitosas.
- Confundir velocidad terminal con velocidad de impacto.
- Declarar una prueba aprobada sin ejecutarla.

## 17. Documentación y coordinación

La persona 2 debe:

- Mantener sus casos y evidencias de pruebas.
- Documentar los comandos de ejecución.
- Completar la formulación matemática de simulación y búsqueda.
- Registrar sus prompts y uso de IA.
- Actualizar el README con los hitos realmente completados.
- Comunicar cualquier cambio necesario en los tipos o interfaces.

La persona 1 conserva la responsabilidad de revisar y corregir
fallos encontrados en su núcleo durante la integración.

La persona 2 debe proporcionar un caso reproducible cuando
detecte un problema: entradas, configuración, resultado obtenido
y resultado esperado.

## 18. Criterios de cierre

### Entrega individual de la persona 1

- Núcleo implementado.
- Dieciocho pruebas aprobadas.
- Casos y resultados documentados.
- Interfaces y fórmulas explicadas.
- Guía de integración disponible.
- Registro de uso de IA actualizado, con limitaciones o datos
  administrativos pendientes identificados.

### Integración a cargo de ambas personas

- [ ] El programa completo compila.
- [ ] Las 18 pruebas del núcleo siguen aprobándose.
- [ ] La simulación con beta fijo funciona.
- [ ] La búsqueda obtiene beta automáticamente.
- [ ] El caso del enunciado cumple el objetivo.
- [ ] Las entradas inválidas producen errores claros.
- [ ] Los resultados y el entorno quedan registrados.

La entrega individual del núcleo puede cerrarse antes de
completar estos puntos de integración.