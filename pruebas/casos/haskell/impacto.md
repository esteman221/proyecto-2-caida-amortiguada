# Casos de prueba — Refinamiento del impacto

Configuración ordinaria:

- Gravedad: 9.81 m/s².
- Paso completo: 0.02 s.
- Tolerancia temporal: 1e-8 s.
- Máximo de iteraciones: 80.

## Casos

| Identificador | Situación | Resultado esperado |
|---|---|---|
| IMP-01 | Caída libre desde reposo hasta 0.001 m | Impacto próximo a la solución analítica. |
| IMP-02 | Masa y beta iguales a 130; altura analítica correspondiente a t=0.015 s | Tiempo y estado próximos a la solución analítica. |
| IMP-03 | El paso no alcanza el suelo | INTERVALO_IMPACTO_INVALIDO. |
| IMP-04 | El estado previo ya está en el suelo | INTERVALO_IMPACTO_INVALIDO. |
| IMP-05 | Solo se permite una iteración | LIMITE_IMPACTO. |
| IMP-06 | Tolerancia temporal igual a cero | PARAMETRO_INVALIDO. |
| IMP-07 | Masa igual a cero | Propagación de PARAMETRO_INVALIDO desde RK4. |

## Referencias

Para caída libre desde el reposo:

$$
T=\sqrt{\frac{2H}{g}}, \qquad v(T)=gT
$$

Para el caso con masa y beta iguales a 130:

$$
v(t)=9.81(1-e^{-t})
$$

$$
x(t)=9.81[t-(1-e^{-t})]
$$

## Criterios de los casos IMP-01 e IMP-02

- Error absoluto de tiempo: como máximo 1e-8 s.
- Error absoluto de distancia: como máximo 1e-8 m.
- Error absoluto de velocidad: como máximo 1e-7 m/s.

Estos criterios corresponden a los casos concretos definidos.
La tolerancia temporal del algoritmo no garantiza por sí sola
un error fijo de posición para cualquier velocidad.

Las evidencias reales de ejecución se registrarán en
`pruebas/resultados/`.