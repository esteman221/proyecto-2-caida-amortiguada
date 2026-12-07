# Resultados de pruebas — Programa completo en Scheme

## Resumen

| Batería | Ejecutadas | Aprobadas | Fallidas |
|---|---:|---:|---:|
| Derivadas (`prueba-modelo.scm`) | 3 | 3 | 0 |
| RK4 (`prueba-rk4.scm`) | 9 | 9 | 0 |
| Impacto (`prueba-impacto.scm`) | 8 | 8 | 0 |
| Múltiples pasos y convergencia (`prueba-convergencia.scm`) | 4 | 4 | 0 |
| Validación y lectura (`prueba-validacion.scm`) | 11 | 11 | 0 |
| Simulación (`prueba-simulacion.scm`) | 4 | 4 | 0 |
| Búsqueda de beta (`prueba-busqueda.scm`) | 8 | 8 | 0 |
| **Total** | **47** | **47** | **0** |

Comando ejecutado: `sh pruebas/scheme/ejecutar-pruebas.sh` (código de salida `0`).

## Entorno y trazabilidad

- **Fecha**: 6 de diciembre de 2026.
- **Sistema**: Windows con WSL2 (Ubuntu).
- **Intérprete**: GNU Guile `3.0.11` (`Packaged by Debian (3.0.11-2)`).
- **Configuración**: la de `docs/IMPLEMENTACION.md` §10, salvo los cambios explícitos indicados en `pruebas/casos/casos-de-prueba.md`.

## Ejecución del programa completo (`src/scheme/main.scm`)

Comando:

```sh
printf "80\n50\n1500\n" | guile --no-auto-compile -L src/scheme -s src/scheme/main.scm
```

Salida obtenida:

```text
Resultados de la simulacion:
  Coeficiente beta:      573.885154724 kg/s
  Tiempo de caida:       675.226708140 s
  Distancia descendida:  1499.999999991 m
  Velocidad de impacto:  2.222221623 m/s
  Velocidad de impacto:  7.999997843 km/h
  Pasos de integracion:  33762
```

- Diferencia de distancia respecto a `1500 m`: `9e-9 m` (`<= 1e-6 m`).
- Diferencia de velocidad respecto a `8/3.6 m/s`: `5.99e-7 m/s` (`<= 1e-6 m/s`).

## Nota sobre ajuste de tolerancia temporal en `PROG-01`, `PROG-02` y `BUS-04`

En la primera corrida de `prueba-busqueda.scm`, los casos de `1500 m` (`PROG-01`, `PROG-02` y `BUS-04`) fallaron la aserción de tiempo cuando el límite era `1e-4 s`, pese a cumplir con holgura las tolerancias de velocidad (`<= 1e-6 m/s`), distancia (`<= 1e-6 m`) y beta (`<= 1e-5` relativo). Esto se debe a que en una caída de ~`675 s`, una variación permitida de velocidad de hasta `1e-6 m/s` implica una variación acumulada en el tiempo de caída de hasta `~3.04e-4 s`. Se actualizó la tolerancia temporal de referencia a `5e-4 s` en `pruebas/casos/casos-de-prueba.md` y `pruebas/scheme/prueba-busqueda.scm`, tras lo cual las 47 pruebas aprobaron.
