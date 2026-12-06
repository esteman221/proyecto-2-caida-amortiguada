;;; Pruebas de múltiples pasos y convergencia de RK4.
;;; Casos definidos en pruebas/casos/casos-de-prueba.md (CONV-01 a CONV-04).
;;;
;;; avanzar-pasos aplica una cantidad fija de pasos para probar el
;;; integrador. No es la simulación hasta el suelo (persona 4).

(use-modules (caida tipos)
             (caida rk4)
             (comun))

(define configuracion (configuracion-prueba))
(define masa 130.0)
(define beta 130.0)

(define (v-analitica t) (* 9.81 (- 1 (exp (- t)))))
(define (x-analitica t) (* 9.81 (- t (- 1 (exp (- t))))))

;; Aplica n pasos de duración h desde estado; propaga cualquier fallo.
(define (avanzar-pasos h n estado)
  (if (= n 0)
      (exito estado)
      (encadenar (paso-rk4 configuracion masa beta h estado)
                 (lambda (siguiente)
                   (avanzar-pasos h (- n 1) siguiente)))))

;; Devuelve (error-x . error-v) respecto a la solución analítica en t,
;; o #f si la integración falla.
(define (errores h n t)
  (let ((resultado (avanzar-pasos h n (crear-estado 0.0 0.0))))
    (and (exito? resultado)
         (let ((final (exito-valor resultado)))
           (cons (abs (- (estado-x final) (x-analitica t)))
                 (abs (- (estado-v final) (v-analitica t))))))))

(define (mostrar-errores etiqueta par)
  (display "    ")
  (display etiqueta)
  (display ": error x = ")
  (display (car par))
  (display " m, error v = ")
  (display (cdr par))
  (display " m/s")
  (newline))

;; Evolución hasta t = 2 s con 100 pasos de 0.02 s.
(define errores-evolucion (errores 0.02 100 2.0))

;; Convergencia hasta t = 1 s.
(define errores-gruesos (errores 0.1 10 1.0))
(define errores-medios (errores 0.05 20 1.0))
(define errores-finos (errores 0.025 40 1.0))

(define (cociente-valido? grueso fino)
  (and (< fino grueso)
       (let ((cociente (/ grueso fino)))
         (and (>= cociente 12) (<= cociente 20)))))

(define (convergencia? selector)
  (and errores-gruesos errores-medios errores-finos
       (cociente-valido? (selector errores-gruesos) (selector errores-medios))
       (cociente-valido? (selector errores-medios) (selector errores-finos))))

(display "Errores observados:")
(newline)
(when errores-evolucion (mostrar-errores "t=2, h=0.02 " errores-evolucion))
(when errores-gruesos (mostrar-errores "t=1, h=0.1  " errores-gruesos))
(when errores-medios (mostrar-errores "t=1, h=0.05 " errores-medios))
(when errores-finos (mostrar-errores "t=1, h=0.025" errores-finos))
(when (and errores-gruesos errores-medios errores-finos)
  (display "    cocientes x: ")
  (display (/ (car errores-gruesos) (car errores-medios)))
  (display ", ")
  (display (/ (car errores-medios) (car errores-finos)))
  (newline)
  (display "    cocientes v: ")
  (display (/ (cdr errores-gruesos) (cdr errores-medios)))
  (display ", ")
  (display (/ (cdr errores-medios) (cdr errores-finos)))
  (newline))

(define pruebas
  (list
   (cons "CONV-01: posicion despues de 100 pasos"
         (and errores-evolucion (<= (car errores-evolucion) 1e-7)))
   (cons "CONV-02: velocidad despues de 100 pasos"
         (and errores-evolucion (<= (cdr errores-evolucion) 1e-7)))
   (cons "CONV-03: convergencia de posicion"
         (convergencia? car))
   (cons "CONV-04: convergencia de velocidad"
         (convergencia? cdr))))

(informar-pruebas pruebas "Todas las pruebas de convergencia pasaron.")
