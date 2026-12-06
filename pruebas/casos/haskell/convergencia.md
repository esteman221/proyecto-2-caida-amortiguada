# Casos de prueba — Múltiples pasos y convergencia RK4

## Parámetros comunes

- Masa: 130 kg.
- Beta: 130 kg/s.
- Gravedad: 9.81 m/s².
- Distancia inicial: 0 m.
- Velocidad inicial: 0 m/s.

## Referencia analítica

$$
v(t)=9.81(1-e^{-t})
$$

$$
x(t)=9.81[t-(1-e^{-t})]
$$

## Pruebas de múltiples pasos

Se aplican 100 pasos de 0.02 segundos, hasta t=2 segundos.

| Caso | Magnitud | Criterio |
|---|---|---|
| CONV-01 | Distancia | Error absoluto menor o igual a 1e-7 m. |
| CONV-02 | Velocidad | Error absoluto menor o igual a 1e-7 m/s. |

## Pruebas de convergencia

Se calcula el estado en t=1 segundo mediante:

| Paso | Cantidad de pasos |
|---|---:|
| 0.1 s | 10 |
| 0.05 s | 20 |
| 0.025 s | 40 |

Se compara cada estado con la solución analítica.

| Caso | Magnitud | Criterio |
|---|---|---|
| CONV-03 | Distancia | El error disminuye en ambas reducciones y cada cociente entre error grueso y fino está entre 12 y 20. |
| CONV-04 | Velocidad | El error disminuye en ambas reducciones y cada cociente entre error grueso y fino está entre 12 y 20. |

El factor esperado es aproximadamente 16, correspondiente al
orden global cuatro de RK4.

La banda de 12 a 20 es un criterio de este experimento concreto.
No debe generalizarse a cualquier paso o situación, especialmente
cuando el redondeo domina el error.

## Alcance

La función auxiliar aplica una cantidad fija de pasos para probar
el integrador. No implementa la simulación hasta el suelo ni
la búsqueda automática de beta.

Los resultados reales se incorporarán en
`pruebas/resultados/haskell-nucleo.md`.