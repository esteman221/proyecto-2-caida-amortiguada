;;; Paso de Runge-Kutta de cuarto orden.
;;;
;;; Las pendientes no incluyen el factor h:
;;;   k1 = f(y)
;;;   k2 = f(y + h/2 k1)
;;;   k3 = f(y + h/2 k2)
;;;   k4 = f(y + h k3)
;;;   y' = y + h/6 (k1 + 2 k2 + 2 k3 + k4)
;;;
;;; Como f solo depende de la velocidad, basta con calcular
;;; las velocidades intermedias para evaluar cada pendiente.

(define-module (caida rk4)
  #:use-module (caida tipos)
  #:use-module (caida modelo)
  #:export (paso-rk4))

;; Avanza un estado durante h segundos.
;; Devuelve (exito estado-nuevo) o (fallo codigo mensaje).
(define (paso-rk4 configuracion masa beta h actual)
  (let ((g (configuracion-gravedad configuracion)))
    (cond
     ((not (todos-finitos? (list masa beta h g
                                 (estado-x actual)
                                 (estado-v actual))))
      (fallo "PARAMETRO_NO_FINITO"
             "Los parametros de RK4 deben ser finitos."))

     ((or (<= masa 0) (< beta 0) (<= h 0) (<= g 0))
      (fallo "PARAMETRO_INVALIDO"
             "Se requiere masa, gravedad y paso positivos; beta no negativo."))

     (else
      (calcular-paso configuracion masa beta h actual)))))

;; Cálculo del paso con parámetros ya validados.
(define (calcular-paso configuracion masa beta h actual)
  (let* ((x (estado-x actual))
         (v (estado-v actual))
         (derivar (lambda (velocidad)
                    (calcular-derivadas configuracion masa beta velocidad)))

         ;; Primera pendiente: inicio del intervalo.
         (k1 (derivar v))
         ;; Segunda pendiente: primera estimación a mitad del intervalo.
         (k2 (derivar (+ v (* (/ h 2) (derivadas-dv k1)))))
         ;; Tercera pendiente: segunda estimación a mitad del intervalo.
         (k3 (derivar (+ v (* (/ h 2) (derivadas-dv k2)))))
         ;; Cuarta pendiente: estimación al final del intervalo.
         (k4 (derivar (+ v (* h (derivadas-dv k3)))))

         (pendientes (list (derivadas-dx k1) (derivadas-dv k1)
                           (derivadas-dx k2) (derivadas-dv k2)
                           (derivadas-dx k3) (derivadas-dv k3)
                           (derivadas-dx k4) (derivadas-dv k4))))

    (if (not (todos-finitos? pendientes))
        (fallo "DERIVADA_NO_FINITA"
               "Se produjo una pendiente no finita durante RK4.")
        (let ((siguiente
               (crear-estado
                (+ x (* (/ h 6)
                        (+ (derivadas-dx k1)
                           (* 2 (derivadas-dx k2))
                           (* 2 (derivadas-dx k3))
                           (derivadas-dx k4))))
                (+ v (* (/ h 6)
                        (+ (derivadas-dv k1)
                           (* 2 (derivadas-dv k2))
                           (* 2 (derivadas-dv k3))
                           (derivadas-dv k4)))))))
          (if (todos-finitos? (list (estado-x siguiente)
                                    (estado-v siguiente)))
              (exito siguiente)
              (fallo "ESTADO_NO_FINITO"
                     "El estado calculado por RK4 no es finito."))))))
