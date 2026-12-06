;;; Utilidades compartidas por las pruebas del núcleo Scheme.
;;; Este módulo solo es usado por las pruebas; el programa no depende de él.

(define-module (comun)
  #:use-module (caida tipos)
  #:export (configuracion-prueba
            cerca?
            fallo-con-codigo?
            informar-pruebas))

;; Configuración acordada en docs/IMPLEMENTACION.md, sección 10.
;; Cada campo puede reemplazarse con una palabra clave para los casos
;; que necesitan límites o tolerancias distintas.
(define* (configuracion-prueba
          #:key
          (gravedad 9.81)
          (velocidad-objetivo (/ 8.0 3.6))
          (paso-maximo 0.02)
          (factor-escala-temporal 0.2)
          (tolerancia-temporal 1e-8)
          (tolerancia-velocidad 1e-6)
          (max-pasos-simulacion 10000000)
          (max-iteraciones-impacto 80)
          (max-duplicaciones-beta 60)
          (max-iteraciones-beta 80)
          (tiempo-referencia-beta 1.0))
  (crear-configuracion gravedad
                       velocidad-objetivo
                       paso-maximo
                       factor-escala-temporal
                       tolerancia-temporal
                       tolerancia-velocidad
                       max-pasos-simulacion
                       max-iteraciones-impacto
                       max-duplicaciones-beta
                       max-iteraciones-beta
                       tiempo-referencia-beta))

(define (cerca? tolerancia esperado obtenido)
  (<= (abs (- obtenido esperado)) tolerancia))

(define (fallo-con-codigo? codigo resultado)
  (and (fallo? resultado)
       (string=? (fallo-codigo resultado) codigo)))

;; pruebas: lista de pares (nombre . aprobada?).
;; Muestra cada resultado y termina con código distinto de cero
;; si alguna prueba falla.
(define (informar-pruebas pruebas mensaje-exito)
  (for-each
   (lambda (prueba)
     (display (if (cdr prueba) "[OK] " "[FALLO] "))
     (display (car prueba))
     (newline))
   pruebas)
  (let ((fallidas (length (filter (lambda (prueba) (not (cdr prueba)))
                                  pruebas))))
    (if (= fallidas 0)
        (begin
          (display mensaje-exito)
          (newline))
        (begin
          (display fallidas)
          (display " prueba(s) fallida(s).")
          (newline)
          (exit 1)))))
