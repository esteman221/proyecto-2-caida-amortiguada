# Ejecución de la implementación en Scheme — Persona 4

## 1. Implementación y versión de Scheme

- **Intérprete objetivo**: GNU Guile, familia `3.0` (el núcleo numérico de la persona 3 fue validado con GNU Guile `3.0.11`).
- **Bibliotecas utilizadas**: únicamente módulos incluidos en Guile (`(srfi srfi-9)`, `(ice-9 rdelim)`, `(ice-9 regex)`, `(ice-9 format)`).

## 2. Estructura de módulos en `src/scheme/`

- `src/scheme/caida/tipos.scm`: registros SRFI-9 inmutables, `exito`/`fallo`, `encadenar` y auxiliares numéricos (Persona 3).
- `src/scheme/caida/modelo.scm`: cálculo de derivadas (Persona 3).
- `src/scheme/caida/rk4.scm`: paso RK4 (Persona 3).
- `src/scheme/caida/impacto.scm`: refinamiento del impacto por bisección temporal (Persona 3).
- `src/scheme/caida/configuracion.scm`: `configuracion-predeterminada` según `docs/IMPLEMENTACION.md` §10 (Persona 4).
- `src/scheme/caida/validacion.scm`: `validar-datos` puro (Persona 4).
- `src/scheme/caida/simulacion.scm`: `simular-caida` y `validar-configuracion` (Persona 4).
- `src/scheme/caida/busqueda.scm`: `buscar-beta` con verificación de viabilidad, acotamiento y bisección (Persona 4).
- `src/scheme/caida/entrada-salida.scm`: lectura estricta por línea, formato de resultados y reporte de errores (Persona 4).
- `src/scheme/main.scm`: procedimiento `main` y coordinación del programa completo (Persona 4).

## 3. Ejecución del programa completo

Desde la raíz del repositorio:

```sh
guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
```

El programa solicita tres entradas, una por línea:

1. Masa del paracaidista (kg, mayor que 0).
2. Masa del equipo (kg, mayor o igual que 0).
3. Altura del salto (m, mayor que 0).

Ejemplo de ejecución no interactiva con el caso del enunciado:

```sh
printf "80\n50\n1500\n" | guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
```

- Código de salida `0`: cálculo exitoso; se imprimen `beta`, tiempo de caída, distancia descendida, velocidad de impacto en `m/s` y `km/h` (con 9 decimales) y cantidad de pasos.
- Código de salida `1` (distinto de cero): entrada inválida o fallo numérico; se imprime `Error [<CODIGO>]: <mensaje>` en la salida de error estándar.

## 4. Ejecución de pruebas

Para ejecutar todas las baterías (núcleo + validación + simulación + búsqueda) desde la raíz del repositorio:

```sh
sh pruebas/scheme/ejecutar-pruebas.sh
```

También se puede ejecutar cada batería de la persona 4 por separado:

```sh
guile --no-auto-compile -L src/scheme -L pruebas/scheme -s pruebas/scheme/prueba-validacion.scm
guile --no-auto-compile -L src/scheme -L pruebas/scheme -s pruebas/scheme/prueba-simulacion.scm
guile --no-auto-compile -L src/scheme -L pruebas/scheme -s pruebas/scheme/prueba-busqueda.scm
```

## 5. Estado de verificación

Validado el 6 de diciembre de 2026 en WSL2 (Ubuntu) con GNU Guile `3.0.11`:
- `sh pruebas/scheme/ejecutar-pruebas.sh`: 47 de 47 pruebas aprobadas (7 baterías).
- `src/scheme/main.scm` con el caso de referencia (`80`, `50`, `1500`): `beta = 573.885154724 kg/s`, `tiempo = 675.226708140 s`, `velocidad = 7.999997843 km/h`.
- Evidencias completas en `pruebas/resultados/resultados-scheme.md`.
