# Uso de inteligencia artificial — Persona 4 del Proyecto 2

## 1. Alcance

Registra el uso de IA en la parte de la persona 4: integración y simulación completa en Scheme (configuración predeterminada, validación pura, simulación con beta fijo, búsqueda automática de beta, entrada/salida y programa principal), pruebas de integración y documentación de ejecución.

## 2. Asistente utilizado

| Aspecto | Registro |
|---|---|
| Herramienta | Antigravity |
| Proveedor | Google DeepMind |
| Modelo | Gemini 4 Hydrogen (Medium) |
| Modalidad de acceso | Suscripción — Plan Pro para estudiantes (₡2600) |
| Asistentes adicionales | Ninguno |

No se registran conteos de tokens ni un desglose de costo por consulta porque la interfaz de Antigravity utilizada no expone un medidor automático de tokens; conforme a `docs/CONTEXTO-Y-DISTRIBUCION.md` §13, no se estiman ni inventan consumos y se deja documentada esta limitación.

## 3. Actividades asistidas

- Revisión completa del repositorio, contratos de `docs/IMPLEMENTACION.md`, `docs/NUCLEO-SCHEME-P3.md` y casos compartidos de `pruebas/casos/casos-de-prueba.md`.
- Implementación de `configuracion.scm`, `validacion.scm`, `simulacion.scm`, `busqueda.scm`, `entrada-salida.scm` y `main.scm` en `src/scheme/`.
- Implementación de las pruebas `prueba-validacion.scm`, `prueba-simulacion.scm`, `prueba-busqueda.scm` y actualización de `pruebas/scheme/ejecutar-pruebas.sh`.
- Redacción de `docs/ejecucion-scheme.md` y este registro.

## 4. Secuencia de prompts

| # | Fecha | Prompt resumido | Componente | Resultado adoptado |
|---|---|---|---|---|
| 1 | 2026-12-06 | Revisar el repositorio y comprender la composición de cada parte antes de realizar la parte de la Persona 4. | Análisis del proyecto | Inventario de módulos, contratos y pruebas existentes. |
| 2 | 2026-12-06 | Implementar todo el trabajo correspondiente a la Persona 4 en Scheme siguiendo los contratos acordados. | Módulos de integración, pruebas y documentación en Scheme | Módulos `configuracion`, `validacion`, `simulacion`, `busqueda`, `entrada-salida`, `main.scm`, baterías de prueba y documentación de ejecución. |
| 3 | 2026-12-06 | Guía para abrir terminal WSL, instalar Ubuntu y GNU Guile 3.0.11 y ejecutar pruebas. | Entorno de pruebas y validación | Instalación de Ubuntu/Guile 3.0.11 en WSL2 y ejecución de `ejecutar-pruebas.sh` y `main.scm`. |
| 4 | 2026-12-06 | Revisar fallos de tolerancia temporal en `PROG-01`, `PROG-02` y `BUS-04` y registrar evidencias. | Pruebas de búsqueda y resultados | Ajuste de tolerancia temporal a `5e-4 s` en `prueba-busqueda.scm` y `casos-de-prueba.md`; 47/47 pruebas aprobadas y registro en `resultados-scheme.md`. |
