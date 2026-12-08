# Ejecución de la implementación en Haskell — Persona 2

## 1. Compilador y dependencias

- **Compilador verificado**: GHC `9.6.7` (`The Glorious Glasgow Haskell Compilation System, version 9.6.7`).
- **Dependencias**: únicamente la biblioteca estándar `base` (sin paquetes externos).

## 2. Estructura de módulos en `src/haskell/`

- `src/haskell/Tipos.hs`: tipos compartidos y representación de errores (Persona 1).
- `src/haskell/Modelo.hs`: cálculo de derivadas `calcularDerivadas` (Persona 1).
- `src/haskell/RK4.hs`: paso de integración `pasoRK4` (Persona 1).
- `src/haskell/Impacto.hs`: refinamiento temporal `refinarImpacto` (Persona 1).
- `src/haskell/Configuracion.hs`: `configuracionPredeterminada` según `docs/IMPLEMENTACION.md` §10 (Persona 2).
- `src/haskell/Validacion.hs`: `validarDatos`, `validarConfiguracion` y `esFinito` (Persona 2).
- `src/haskell/Simulacion.hs`: `simularCaida` con paso constante y recursión estricta (Persona 2).
- `src/haskell/Busqueda.hs`: `buscarBeta` con verificación de viabilidad, acotamiento y bisección (Persona 2).
- `src/haskell/EntradaSalida.hs`: analizador numérico estricto, lectura por línea, formato de resultados y reporte de errores (Persona 2).
- `src/haskell/Main.hs`: función `main` y coordinación del programa completo (Persona 2).

## 3. Compilación y ejecución del programa completo

Todos los comandos se ejecutan desde la raíz del repositorio. Los productos de
compilación se guardan en `build/` (excluida en `.gitignore`).

### En Linux / macOS / Git Bash

```bash
mkdir -p build/haskell

ghc -O2 -Wall -isrc/haskell \
    -outputdir build/haskell \
    src/haskell/Main.hs \
    -o build/haskell/paracaidista

./build/haskell/paracaidista
```

Ejemplo no interactivo con el caso del enunciado:

```bash
printf "80\n50\n1500\n" | ./build/haskell/paracaidista
```

### En Windows (PowerShell)

```powershell
New-Item -ItemType Directory -Force -Path build/haskell | Out-Null

ghc -O2 -Wall -isrc/haskell `
    -outputdir build/haskell `
    src/haskell/Main.hs `
    -o build/haskell/paracaidista.exe

.\build\haskell\paracaidista.exe
```

Ejemplo no interactivo en PowerShell:

```powershell
"80`n50`n1500" | .\build\haskell\paracaidista.exe
```

### Entradas, salidas y códigos de retorno

El programa solicita tres entradas, una por línea (acepta enteros, decimales y
notación científica con punto decimal; rechaza fracciones, expresiones, texto
adicional y valores no finitos):

1. Masa del paracaidista (kg, mayor que `0`).
2. Masa del equipo (kg, mayor o igual que `0`).
3. Altura del salto (m, mayor que `0`).

- **Código de salida `0`**: cálculo exitoso; muestra `beta` (kg/s), tiempo de caída (s), distancia descendida (m), velocidad de impacto en `m/s` y `km/h` (con 9 cifras decimales) y pasos de integración.
- **Código de salida `1` (distinto de cero)**: entrada inválida o fallo numérico; muestra `Error [<CODIGO>]: <mensaje>` en `stderr` sin presentar resultados parciales.

## 4. Compilación y ejecución de pruebas

Cada archivo de prueba define su propio módulo `Main`, por lo que se compila en
un subdirectorio propio dentro de `build/`.

### Baterías del núcleo (Persona 1 — regresión)

```bash
mkdir -p build/pruebas-rk4 build/pruebas-impacto build/pruebas-convergencia

ghc -Wall -isrc/haskell -outputdir build/pruebas-rk4 pruebas/haskell/PruebaRK4.hs -o build/pruebas-rk4/prueba-rk4
./build/pruebas-rk4/prueba-rk4

ghc -Wall -isrc/haskell -outputdir build/pruebas-impacto pruebas/haskell/PruebaImpacto.hs -o build/pruebas-impacto/prueba-impacto
./build/pruebas-impacto/prueba-impacto

ghc -Wall -isrc/haskell -outputdir build/pruebas-convergencia pruebas/haskell/PruebaConvergencia.hs -o build/pruebas-convergencia/prueba-convergencia
./build/pruebas-convergencia/prueba-convergencia
```

### Baterías de integración (Persona 2)

```bash
mkdir -p build/pruebas-validacion build/pruebas-simulacion build/pruebas-busqueda

ghc -O2 -Wall -isrc/haskell -outputdir build/pruebas-validacion pruebas/haskell/PruebaValidacion.hs -o build/pruebas-validacion/prueba-validacion
./build/pruebas-validacion/prueba-validacion

ghc -O2 -Wall -isrc/haskell -outputdir build/pruebas-simulacion pruebas/haskell/PruebaSimulacion.hs -o build/pruebas-simulacion/prueba-simulacion
./build/pruebas-simulacion/prueba-simulacion

ghc -O2 -Wall -isrc/haskell -outputdir build/pruebas-busqueda pruebas/haskell/PruebaBusqueda.hs -o build/pruebas-busqueda/prueba-busqueda
./build/pruebas-busqueda/prueba-busqueda
```

(En Windows PowerShell, agregar la extensión `.exe` al nombre de cada ejecutable
de salida y ejecutarlo con `.\build\...\prueba-*.exe`).

## 5. Estado de verificación

Validado el 7 de diciembre de 2026 en Windows con GHC `9.6.7`:
- 41 de 41 pruebas aprobadas en las 6 baterías (`PruebaRK4`, `PruebaImpacto`, `PruebaConvergencia`, `PruebaValidacion`, `PruebaSimulacion`, `PruebaBusqueda`).
- Caso del enunciado (`80`, `50`, `1500`): `beta = 573.885154724 kg/s`, `tiempo = 675.226708140 s`, `velocidad = 7.999997843 km/h`, `33762` pasos.
- Evidencias completas registradas en `pruebas/resultados/resultados-haskell.md`.
