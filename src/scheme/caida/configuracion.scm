;;; Configuración predeterminada del programa en Scheme (GNU Guile 3.0).
;;;
;;; Valores acordados en docs/IMPLEMENTACION.md, sección 10.
;;; Los valores reales se representan como números inexactos de doble
;;; precisión y los límites como enteros exactos.

(define-module (caida configuracion)
  #:use-module (caida tipos)
  #:export (configuracion-predeterminada))

(define configuracion-predeterminada
  (crear-configuracion
   9.81          ; gravedad (m/s^2)
   (/ 8.0 3.6)   ; velocidad-objetivo (m/s, equivalente a 8 km/h)
   0.02          ; paso-maximo (s)
   0.2           ; factor-escala-temporal
   1e-8          ; tolerancia-temporal (s)
   1e-6          ; tolerancia-velocidad (m/s)
   10000000      ; max-pasos-simulacion
   80            ; max-iteraciones-impacto
   60            ; max-duplicaciones-beta
   80            ; max-iteraciones-beta
   1.0))         ; tiempo-referencia-beta (s)
