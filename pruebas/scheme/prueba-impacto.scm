;;; Pruebas de refinar-impacto.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md (IMP-01 a IMP-08).

(use-modules (caida tipos)
             (caida impacto)
             (comun))

(define configuracion (configuracion-prueba))

(define (impacto-correcto? tiempo-esperado altura velocidad-esperada resultado)
  (and (exito? resultado)
       (let* ((impacto (exito-valor resultado))
              (final (impacto-estado impacto)))
         (and (cerca? 1e-8 tiempo-esperado (impacto-dt impacto))
              (cerca? 1e-8 altura (estado-x final))
              (cerca? 1e-7 velocidad-esperada (estado-v final))))))

(define reposo (crear-estado 0.0 0.0))

(define pruebas
  (list
   (cons "IMP-01: impacto en caida libre"
         (let* ((altura 0.001)
                (tiempo-exacto (sqrt (/ (* 2 altura) 9.81)))
                (velocidad-exacta (* 9.81 tiempo-exacto)))
           (impacto-correcto? tiempo-exacto altura velocidad-exacta
                              (refinar-impacto configuracion
                                               130.0 0.0 altura 0.02 reposo))))

   (cons "IMP-02: impacto con resistencia"
         (let* ((tiempo-exacto 0.015)
                (velocidad-exacta (* 9.81 (- 1 (exp (- tiempo-exacto)))))
                (altura (* 9.81 (- tiempo-exacto
                                   (- 1 (exp (- tiempo-exacto)))))))
           (impacto-correcto? tiempo-exacto altura velocidad-exacta
                              (refinar-impacto configuracion
                                               130.0 130.0 altura 0.02 reposo))))

   (cons "IMP-03: rechazar un paso que no alcanza el suelo"
         (fallo-con-codigo? "INTERVALO_IMPACTO_INVALIDO"
                            (refinar-impacto configuracion
                                             130.0 0.0 100.0 0.02 reposo)))

   (cons "IMP-04: rechazar estado previo en el suelo"
         (fallo-con-codigo? "INTERVALO_IMPACTO_INVALIDO"
                            (refinar-impacto configuracion
                                             130.0 0.0 100.0 0.02
                                             (crear-estado 100.0 5.0))))

   (cons "IMP-05: detectar limite de iteraciones"
         (fallo-con-codigo? "LIMITE_IMPACTO"
                            (refinar-impacto
                             (configuracion-prueba #:max-iteraciones-impacto 1)
                             130.0 0.0 0.001 0.02 reposo)))

   (cons "IMP-06: rechazar tolerancia temporal cero"
         (fallo-con-codigo? "PARAMETRO_INVALIDO"
                            (refinar-impacto
                             (configuracion-prueba #:tolerancia-temporal 0.0)
                             130.0 0.0 0.001 0.02 reposo)))

   (cons "IMP-07: propagar error de masa desde RK4"
         (fallo-con-codigo? "PARAMETRO_INVALIDO"
                            (refinar-impacto configuracion
                                             0.0 0.0 0.001 0.02 reposo)))

   (cons "IMP-08: detectar estancamiento numerico"
         ;; Tolerancia menor que la separación entre dobles cercanos a h:
         ;; el punto medio termina coincidiendo con un extremo.
         (fallo-con-codigo? "ESTANCAMIENTO_IMPACTO"
                            (refinar-impacto
                             (configuracion-prueba #:tolerancia-temporal 1e-30
                                                   #:max-iteraciones-impacto 2000)
                             130.0 0.0 0.001 0.02 reposo)))))

(informar-pruebas pruebas "Todas las pruebas de impacto pasaron.")
