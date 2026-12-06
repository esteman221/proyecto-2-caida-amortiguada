;;; Pruebas de calcular-derivadas.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md (DER-01 a DER-03).

(use-modules (caida tipos)
             (caida modelo)
             (comun))

(define configuracion (configuracion-prueba))

(define (derivadas-correctas? dx-esperado dv-esperado derivadas)
  (and (derivadas? derivadas)
       (cerca? 1e-12 dx-esperado (derivadas-dx derivadas))
       (cerca? 1e-12 dv-esperado (derivadas-dv derivadas))))

(define pruebas
  (list
   (cons "DER-01: derivadas desde el reposo"
         (derivadas-correctas? 0.0 9.81
                               (calcular-derivadas configuracion 130.0 13.0 0.0)))

   (cons "DER-02: derivadas con resistencia"
         ;; dv = 9.81 - (13 / 130) * 10 = 8.81
         (derivadas-correctas? 10.0 8.81
                               (calcular-derivadas configuracion 130.0 13.0 10.0)))

   (cons "DER-03: aceleracion nula en velocidad terminal"
         ;; v terminal = m g / beta = 130 * 9.81 / 13 = 98.1
         (derivadas-correctas? 98.1 0.0
                               (calcular-derivadas configuracion 130.0 13.0 98.1)))))

(informar-pruebas pruebas "Todas las pruebas de derivadas pasaron.")
