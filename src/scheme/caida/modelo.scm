;;; Derivadas del modelo de caída con resistencia lineal.
;;;
;;;   dx/dt = v
;;;   dv/dt = g - (beta / m) v

(define-module (caida modelo)
  #:use-module (caida tipos)
  #:export (calcular-derivadas))

;; Precondiciones:
;;   masa > 0
;;   beta >= 0
;;   parámetros reales finitos y configuración válida
;;
;; La validación se realiza antes de iniciar el cálculo.
;; paso-rk4 comprueba que las pendientes obtenidas sean finitas.
(define (calcular-derivadas configuracion masa beta velocidad)
  (crear-derivadas
   velocidad
   (- (configuracion-gravedad configuracion)
      (* (/ beta masa) velocidad))))
