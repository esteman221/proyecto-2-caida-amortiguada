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

| # | Fecha | Prompt suministrado | Componente | Resultado adoptado |
|---|---|---|---|---|
| 1 | 2026-12-05 | “explore el repo y termine la tarea de la persona 3 y commits y merge cuando pasa toda las pruebas” | Núcleo Scheme completo, casos compartidos, documentación | Módulos `tipos`, `modelo`, `rk4`, `impacto`; 24 pruebas; casos consolidados; documentación. |

Correcciones posteriores se agregarán como filas nuevas.

## 5. Consumo y costo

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
