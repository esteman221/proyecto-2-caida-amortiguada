;;; Pruebas de simular-caida.
;;; Verifica caída libre, caída con resistencia frente a soluciones
;;; analíticas y manejo de límites y parámetros inválidos.

(use-modules (caida tipos)
             (caida configuracion)
             (caida simulacion)
             (comun))

(define cfg configuracion-predeterminada)

;; Solución analítica con m = beta = 130, g = 9.81, desde el reposo.
(define (v-analitica t) (* 9.81 (- 1.0 (exp (- t)))))
(define (x-analitica t) (* 9.81 (- t (- 1.0 (exp (- t))))))

(define pruebas
  (list
   (cons "SIM-01: caida libre desde 100 m frente a solucion analitica"
         (let* ((altura 100.0)
                (t-esperado (sqrt (/ (* 2.0 altura) 9.81)))
                (v-esperada (sqrt (* 2.0 9.81 altura)))
                (res (simular-caida cfg 130.0 altura 0.0)))
           (and (exito? res)
                (let ((sim (exito-valor res)))
                  (and (cerca? 1e-8 t-esperado (simulacion-tiempo sim))
                       (cerca? 1e-6 altura (estado-x (simulacion-estado sim)))
                       (cerca? 1e-7 v-esperada (estado-v (simulacion-estado sim))))))))

   (cons "SIM-02: caida con resistencia m=beta=130 desde 50 m"
         (let* ((altura 50.0)
                (res (simular-caida cfg 130.0 altura 130.0)))
           (and (exito? res)
                (let* ((sim (exito-valor res))
                       (t (simulacion-tiempo sim))
                       (est (simulacion-estado sim)))
                  (and (cerca? 1e-6 altura (estado-x est))
                       (cerca? 1e-7 (x-analitica t) (estado-x est))
                       (cerca? 1e-7 (v-analitica t) (estado-v est)))))))

   (cons "BUS-03: fallo al alcanzar maximo de pasos de simulacion"
         (let ((cfg-limitada (configuracion-prueba #:max-pasos-simulacion 10)))
           (fallo-con-codigo? "LIMITE_SIMULACION"
                              (simular-caida cfg-limitada 130.0 1500.0 0.0))))

   (cons "SIM-03: rechazar parametros invalidos o no finitos"
         (and (fallo-con-codigo? "PARAMETRO_INVALIDO"
                                 (simular-caida cfg 0.0 100.0 10.0))
              (fallo-con-codigo? "PARAMETRO_INVALIDO"
                                 (simular-caida cfg 100.0 0.0 10.0))
              (fallo-con-codigo? "PARAMETRO_INVALIDO"
                                 (simular-caida cfg 100.0 100.0 -1.0))
              (fallo-con-codigo? "PARAMETRO_NO_FINITO"
                                 (simular-caida cfg 100.0 100.0 +nan.0))))))

(informar-pruebas pruebas "Todas las pruebas de simulacion pasaron.")
