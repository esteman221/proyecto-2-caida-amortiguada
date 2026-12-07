;;; Pruebas de buscar-beta.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md
;;; (PROG-01 a PROG-04, BUS-01, BUS-02, BUS-04).

(use-modules (caida tipos)
             (caida configuracion)
             (caida busqueda)
             (comun))

(define cfg configuracion-predeterminada)
(define v-obj-predeterminada (/ 8.0 3.6))

(define (solucion-valida? masa altura beta-esperado tiempo-esperado res)
  (and (exito? res)
       (let* ((sol (exito-valor res))
              (beta (solucion-beta sol))
              (sim (solucion-simulacion sol))
              (t (simulacion-tiempo sim))
              (est (simulacion-estado sim))
              (x (estado-x est))
              (v (estado-v est)))
         (and (cerca? 1e-6 v-obj-predeterminada v)
              (cerca? 1e-6 altura x)
              (<= (/ (abs (- beta beta-esperado)) beta-esperado) 1e-5)
              (cerca? 5e-4 tiempo-esperado t)))))

(define pruebas
  (list
   (cons "PROG-01: caso del enunciado (80 + 50 kg, 1500 m)"
         (solucion-valida? 130.0 1500.0 573.885 675.226526
                           (buscar-beta cfg 130.0 1500.0)))

   (cons "PROG-02: masa del equipo igual a cero (80 kg, 1500 m)"
         (solucion-valida? 80.0 1500.0 353.16 675.226526
                           (buscar-beta cfg 80.0 1500.0)))

   (cons "PROG-03: 70 + 20 kg, 500 m"
         (solucion-valida? 90.0 500.0 397.305 225.226526
                           (buscar-beta cfg 90.0 500.0)))

   (cons "PROG-04: 100 + 30 kg, 50 m"
         (solucion-valida? 130.0 50.0 573.885 22.726526
                           (buscar-beta cfg 130.0 50.0)))

   (cons "BUS-01: objetivo fisicamente inalcanzable (altura 0.2 m)"
         (fallo-con-codigo? "OBJETIVO_INALCANZABLE"
                            (buscar-beta cfg 130.0 0.2)))

   (cons "BUS-02: fallo por limite de iteraciones de beta igual a 1"
         (let ((cfg-limitada (configuracion-prueba #:max-iteraciones-beta 1)))
           (fallo-con-codigo? "LIMITE_BETA"
                              (buscar-beta cfg-limitada 130.0 1500.0))))

   (cons "BUS-04: PROG-01 con paso maximo y factor de escala a la mitad"
         (let ((cfg-refinada (configuracion-prueba #:paso-maximo 0.01
                                                   #:factor-escala-temporal 0.1)))
           (solucion-valida? 130.0 1500.0 573.885 675.226526
                             (buscar-beta cfg-refinada 130.0 1500.0))))

   (cons "BUS-extra: caso admisible con beta cero (v_obj = v_libre)"
         (let* ((altura 10.0)
                (v-libre (sqrt (* 2.0 9.81 altura)))
                (cfg-libre (configuracion-prueba #:velocidad-objetivo v-libre))
                (res (buscar-beta cfg-libre 130.0 altura)))
           (and (exito? res)
                (cerca? 1e-12 0.0 (solucion-beta (exito-valor res)))
                (cerca? 1e-6 v-libre
                        (estado-v (simulacion-estado
                                   (solucion-simulacion (exito-valor res))))))))))

(informar-pruebas pruebas "Todas las pruebas de busqueda de beta pasaron.")
