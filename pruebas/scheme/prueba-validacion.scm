;;; Pruebas de lectura y validación de entradas.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md (VAL-01 a VAL-09).

(use-modules (caida tipos)
             (caida validacion)
             (caida entrada-salida)
             (comun))

;; Simula el flujo lectura -> validacion sobre tres líneas de texto.
(define (procesar-texto texto)
  (call-with-input-string
   texto
   (lambda (puerto)
     (encadenar
      (leer-datos-desde puerto #f)
      validar-datos))))

(define pruebas
  (list
   (cons "VAL-01: rechazar texto no numerico"
         (fallo-con-codigo? "ERROR_LECTURA"
                            (procesar-texto "abc\n50\n1500\n")))

   (cons "VAL-02: rechazar masa de persona igual a cero"
         (fallo-con-codigo? "MASA_PERSONA_INVALIDA"
                            (procesar-texto "0\n50\n1500\n")))

   (cons "VAL-03: rechazar masa de persona negativa"
         (fallo-con-codigo? "MASA_PERSONA_INVALIDA"
                            (procesar-texto "-80\n50\n1500\n")))

   (cons "VAL-04: rechazar masa de equipo negativa"
         (fallo-con-codigo? "MASA_EQUIPO_INVALIDA"
                            (procesar-texto "80\n-1\n1500\n")))

   (cons "VAL-05: rechazar altura igual a cero"
         (fallo-con-codigo? "ALTURA_INVALIDA"
                            (procesar-texto "80\n50\n0\n")))

   (cons "VAL-06a: rechazar texto inf y nan en lectura"
         (and (fallo-con-codigo? "ERROR_LECTURA"
                                 (procesar-texto "80\n50\ninf\n"))
              (fallo-con-codigo? "ERROR_LECTURA"
                                 (procesar-texto "80\n50\nnan\n"))))

   (cons "VAL-06b: rechazar +inf.0 y +nan.0 en validacion pura"
         (and (fallo-con-codigo? "PARAMETRO_NO_FINITO"
                                 (validar-datos (crear-datos-entrada 80.0 50.0 +inf.0)))
              (fallo-con-codigo? "PARAMETRO_NO_FINITO"
                                 (validar-datos (crear-datos-entrada 80.0 50.0 +nan.0)))))

   (cons "VAL-07: rechazar fraccion 1/2"
         (fallo-con-codigo? "ERROR_LECTURA"
                            (procesar-texto "1/2\n50\n1500\n")))

   (cons "VAL-08: aceptar notacion cientifica con espacios"
         (let ((res (procesar-texto " 1e2 \n 5.0e1 \n 1.5e3 \n")))
           (and (exito? res)
                (cerca? 1e-12 150.0 (datos-validados-masa-total (exito-valor res)))
                (cerca? 1e-12 1500.0 (datos-validados-altura (exito-valor res))))))

   (cons "VAL-09: rechazar fin de entrada prematuro"
         (fallo-con-codigo? "ERROR_LECTURA"
                            (procesar-texto "80\n50\n")))

   (cons "VAL-extra: rechazar complejos y texto adicional"
         (and (fallo-con-codigo? "ERROR_LECTURA"
                                 (analizar-numero "1+2i" "prueba"))
              (fallo-con-codigo? "ERROR_LECTURA"
                                 (analizar-numero "80 kg" "prueba"))))))

(informar-pruebas pruebas "Todas las pruebas de validacion pasaron.")
