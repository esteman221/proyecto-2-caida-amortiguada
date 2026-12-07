# Uso de inteligencia artificial — Persona 2 del Proyecto 2

## 1. Alcance

Registra el uso de inteligencia artificial en la parte de la Persona 2:
simulación completa e integración en Haskell (`Configuracion.hs`,
`Validacion.hs`, `Simulacion.hs`, `Busqueda.hs`, `EntradaSalida.hs` y
`Main.hs`), baterías de pruebas de integración, verificación de regresión,
descripción matemática del programa completo y documentación de ejecución.

## 2. Asistente utilizado

| Aspecto | Registro |
|---|---|
| Herramienta | Antigravity |
| Proveedor | Google DeepMind |
| Modelo | Gemini 4 Neon (Medium) |
| Modalidad de acceso | Suscripción Google AI PRO |
| Asistentes adicionales | Ninguno |

No se registran conteos de tokens ni un desglose de costo por consulta porque la
interfaz utilizada no expone un medidor automático de tokens; conforme a
`docs/CONTEXTO-Y-DISTRIBUCION.md` §13, no se estiman ni inventan consumos y se
deja documentada esta limitación.

## 3. Actividades asistidas

- Análisis completo de los documentos contextuales del repositorio (`README.md`, `docs/CONTEXTO-Y-DISTRIBUCION.md`, `docs/IMPLEMENTACION.md`, `docs/INTEGRACION-P2.md`, `docs/NUCELO-HASKELL-P1.md`, `pruebas/casos/casos-de-prueba.md`), el núcleo Haskell de la Persona 1 y la implementación de referencia en Scheme de la Persona 4 para asegurar paridad de códigos de error.
- Elaboración de un plan por etapas para ejecutar las responsabilidades de la Persona 2.
- Instalación de GHC `9.6.7` vía GHCup y verificación de regresión de las 18 pruebas del núcleo Haskell.
- Implementación de `Configuracion.hs`, `Validacion.hs`, `Simulacion.hs`, `Busqueda.hs`, `EntradaSalida.hs` y `Main.hs` en `src/haskell/` utilizando únicamente `base`.
- Implementación y ejecución de las baterías `PruebaValidacion.hs`, `PruebaSimulacion.hs` y `PruebaBusqueda.hs` en `pruebas/haskell/`, así como pruebas end-to-end de consola.
- Redacción de `pruebas/casos/haskell/integracion.md`, `pruebas/resultados/resultados-haskell.md`, `docs/ejecucion-haskell.md`, `docs/funcion-matematica.md`, actualización de `README.md` y este registro.

## 4. Secuencia de prompts

| # | Fecha | Prompt resumido | Componente | Resultado adoptado |
|---|---|---|---|---|
| 1 | 2026-12-07 | Analizar todos los documentos contextuales del proyecto y crear un plan por etapas para completar las tareas de la Persona 2. | Análisis y planificación | Inventario de interfaces, paridad de códigos de error con Scheme y plan de trabajo dividido en etapas (Etapa 0 a Etapa 6). |
| 2 | 2026-12-07 | Proceder con el plan por etapas creando las ramas necesarias sin realizar commit ni push para permitir revisión previa del integrante. | Implementación, pruebas y documentación en Haskell | Rama `haskell-integracion`, instalación de GHC `9.6.7`, 6 módulos en `src/haskell/`, 3 baterías de prueba (41/41 aprobadas incluyendo 18 de regresión), pruebas de consola y documentación completa. |
