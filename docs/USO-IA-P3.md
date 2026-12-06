# Uso de inteligencia artificial — Persona 3 del Proyecto 2

## 1. Alcance

Registra el uso de IA en la parte de la persona 3: núcleo numérico
en Scheme (tipos, derivadas, RK4, refinamiento del impacto),
sus pruebas y la consolidación de los casos de prueba compartidos.

P3 significa “persona 3”, no “Proyecto 3”.

## 2. Asistente utilizado

| Aspecto | Registro |
|---|---|
| Herramienta | Claude Code (CLI) |
| Proveedor | Anthropic |
| Modelo | Claude Opus 5.5 (`claude-opus-5-5`) |
| Modalidad de acceso | Suscripción |
| Asistentes adicionales | Ninguno |

## 3. Actividades asistidas

- Lectura de `docs/CONTEXTO-Y-DISTRIBUCION.md`, `docs/IMPLEMENTACION.md`
  y del núcleo Haskell de la persona 1 (rama `haskell-nucleo`)
  para mantener los mismos contratos y códigos de error.
- Generación del código Scheme de `src/scheme/caida/`.
- Generación de las pruebas de `pruebas/scheme/`.
- Cálculo independiente de referencias analíticas (script Python
  con bisección sobre la solución cerrada) para los casos PROG-01
  a PROG-04.
- Redacción de `pruebas/casos/casos-de-prueba.md`,
  `docs/NUCLEO-SCHEME-P3.md` y este documento.
- Preparación de los commits y la integración en `main`.

La asistencia incluyó generación de código; no se limitó a
corrección de estilo o redacción.

## 4. Secuencia de prompts

| # | Fecha | Prompt | Componente | Resultado adoptado |
|---|---|---|---|---|
| 1 | 2026-12-05 | Prompt 1 (ver abajo) | Núcleo Scheme completo, casos compartidos, documentación | Módulos `tipos`, `modelo`, `rk4`, `impacto`; 24 pruebas; casos consolidados; documentación. |

Correcciones posteriores se agregarán como filas nuevas.

### 4.1. Prompt 1

```text
Rol: Actúa como desarrollador de Scheme (GNU Guile 3.0) con
experiencia en métodos numéricos y programación funcional.

Contexto: Este repositorio es el Proyecto 2 de IC4700 Lenguajes
de Programación: simulación de la caída amortiguada de un
paracaidista con RK4 y búsqueda automática de beta, implementada
en Haskell y en Scheme. Las responsabilidades están en
docs/CONTEXTO-Y-DISTRIBUCION.md y los acuerdos técnicos en
docs/IMPLEMENTACION.md. El núcleo Haskell equivalente (persona 1)
está en la rama haskell-nucleo.

Tarea: Completa el trabajo de la persona 3 (núcleo numérico en
Scheme):
1. Lee la documentación y el núcleo Haskell para respetar los
   mismos contratos, orden de parámetros y códigos de error.
2. Implementa en src/scheme/caida/: tipos.scm, modelo.scm
   (calcular-derivadas), rk4.scm (paso-rk4) e impacto.scm
   (refinar-impacto).
3. Escribe pruebas ejecutables en pruebas/scheme/ contra
   soluciones analíticas: derivadas, RK4 sin resistencia y con
   beta fijo, refinamiento del impacto, casos de error y
   convergencia.
4. Consolida los casos compartidos en
   pruebas/casos/casos-de-prueba.md con referencias analíticas
   calculadas de forma independiente.
5. Documenta contratos y ejemplos para la persona 4, y registra
   el uso de IA.

Restricciones:
- Registros SRFI-9 sin modificadores; sin set! ni estado global.
- Fallos explícitos (éxito/fallo), sin excepciones ni valores
  especiales como -1 o NaN.
- El núcleo no lee ni imprime.
- No inventes resultados, tokens ni costos.

Criterios de aceptación y entrega:
- Trabaja en la rama scheme-nucleo con commits descriptivos.
- Ejecuta todas las pruebas con Guile 3.0 y registra la salida
  real en pruebas/resultados/scheme-nucleo.md.
- Fusiona en main solo si todas las pruebas pasan; si algo
  falla o falta una herramienta, detente y explica por qué.
- Al terminar, resume lo hecho, los resultados y lo pendiente.
```

## 5. Consumo y costo

### 5.1. Costo de la suscripción

| Concepto | Valor |
|---|---:|
| Precio de lista de Claude Pro (pago mensual) | US$ 20.00 |
| Tipo de cambio de referencia BCCR, venta (4–5 dic 2026) | ₡445.26 |
| Costo mensual del plan | ₡8 905.20 |
| Parte proporcional a los 7 días de uso (7/30) | ₡2 077.88 |

Cálculos:

- Costo mensual: US$ 20.00 × ₡445.26 = ₡8 905.20.
- Parte proporcional: ₡8 905.20 × 7 / 30 = ₡2 077.88.

### 5.2. Tokens

Claude Code no mostró en esta sesión un desglose de tokens ni un
costo por solicitud. No se inventan cifras: se registra la limitación
y se consultará al profesor qué evidencia acepta (por ejemplo, el
comando `/cost` o el panel de uso de la cuenta).

## 6. Verificación humana

El integrante debe:

- Leer y poder explicar cada módulo de `src/scheme/caida/`.
- Ejecutar `sh pruebas/scheme/ejecutar-pruebas.sh` con Guile 3.0
  y contrastar con `pruebas/resultados/scheme-nucleo.md`.
- Revisar las referencias analíticas de `casos-de-prueba.md`.
