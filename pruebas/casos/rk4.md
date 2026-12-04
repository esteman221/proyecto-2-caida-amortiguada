# Casos de prueba — Paso RK4

Las tolerancias se aplican por separado a distancia, en metros,
y velocidad, en m/s.

| Caso | Entrada | Resultado esperado | Tolerancia absoluta |
|---|---|---|---|
| RK4-01 | m=130, beta=0, h=0.02, x=0, v=0 | x=0.001962; v=0.1962 | 1e-12 |
| RK4-02 | m=130, beta=0, h=0.02, x=10, v=5 | x=10.101962; v=5.1962 | 1e-12 |
| RK4-03 | m=130, beta=130, h=0.02, x=0, v=0 | Solución analítica con resistencia lineal | 1e-8 |
| RK4-04 | Masa igual a cero | Error PARAMETRO_INVALIDO | No aplica |
| RK4-05 | Paso igual a cero | Error PARAMETRO_INVALIDO | No aplica |
| RK4-06 | Beta negativo | Error PARAMETRO_INVALIDO | No aplica |
| RK4-07 | Distancia inicial NaN | Error PARAMETRO_NO_FINITO | No aplica |

Para RK4-03 se utilizan:

$$
v(t)=9.81(1-e^{-t})
$$

$$
x(t)=9.81[t-(1-e^{-t})]
$$

evaluadas en t=0.02 segundos.

Estos casos definen resultados esperados. Las evidencias reales
de ejecución se registran en `pruebas/resultados/`.