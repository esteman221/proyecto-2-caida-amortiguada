;;; Pruebas de paso-rk4.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md (RK4-01 a RK4-09).

(use-modules (caida tipos)
             (caida rk4)
             (comun))

(define configuracion (configuracion-prueba))

(define (estado-correcto? tolerancia x-esperada v-esperada resultado)
  (and (exito? resultado)
       (cerca? tolerancia x-esperada (estado-x (exito-valor resultado)))
       (cerca? tolerancia v-esperada (estado-v (exito-valor resultado)))))

;; Solución analítica con m = beta = 130, g = 9.81, desde el reposo.
(define (v-analitica t) (* 9.81 (- 1 (exp (- t)))))
(define (x-analitica t) (* 9.81 (- t (- 1 (exp (- t))))))

(define pruebas
  (list
   (cons "RK4-01: caida libre desde reposo"
         (estado-correcto? 1e-12 0.001962 0.1962
                           (paso-rk4 configuracion 130.0 0.0 0.02
                                     (crear-estado 0.0 0.0))))

   (cons "RK4-02: caida libre con estado inicial no nulo"
         (estado-correcto? 1e-12 10.101962 5.1962
                           (paso-rk4 configuracion 130.0 0.0 0.02
                                     (crear-estado 10.0 5.0))))

   (cons "RK4-03: resistencia comparada con solucion analitica"
         (estado-correcto? 1e-8 (x-analitica 0.02) (v-analitica 0.02)
                           (paso-rk4 configuracion 130.0 130.0 0.02
                                     (crear-estado 0.0 0.0))))

   (cons "RK4-04: rechazar masa cero"
         (fallo-con-codigo? "PARAMETRO_INVALIDO"
                            (paso-rk4 configuracion 0.0 0.0 0.02
                                      (crear-estado 0.0 0.0))))

   (cons "RK4-05: rechazar paso cero"
         (fallo-con-codigo? "PARAMETRO_INVALIDO"
                            (paso-rk4 configuracion 130.0 0.0 0.0
                                      (crear-estado 0.0 0.0))))

   (cons "RK4-06: rechazar beta negativo"
         (fallo-con-codigo? "PARAMETRO_INVALIDO"
                            (paso-rk4 configuracion 130.0 -1.0 0.02
                                      (crear-estado 0.0 0.0))))

   (cons "RK4-07: rechazar estado con NaN"
         (fallo-con-codigo? "PARAMETRO_NO_FINITO"
                            (paso-rk4 configuracion 130.0 0.0 0.02
                                      (crear-estado +nan.0 0.0))))

   (cons "RK4-08: detectar estado no finito por desbordamiento"
         ;; Velocidad finita pero tan grande que el resultado desborda.
         (let ((resultado (paso-rk4 configuracion 130.0 0.0 1e308
                                    (crear-estado 0.0 1e308))))
           (or (fallo-con-codigo? "ESTADO_NO_FINITO" resultado)
               (fallo-con-codigo? "DERIVADA_NO_FINITA" resultado))))

   (cons "RK4-09: el estado original no se modifica"
         (let* ((original (crear-estado 3.0 4.0))
                (resultado (paso-rk4 configuracion 130.0 13.0 0.02 original)))
           (and (exito? resultado)
                (= (estado-x original) 3.0)
                (= (estado-v original) 4.0))))))

(informar-pruebas pruebas "Todas las pruebas de RK4 pasaron.")
