;;; Lectura de entradas y presentación de resultados en consola.
;;;
;;; La conversión de texto a número real se realiza de forma estricta
;;; sin evaluar la entrada como código Scheme.

(define-module (caida entrada-salida)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 regex)
  #:use-module (ice-9 format)
  #:use-module (caida tipos)
  #:export (analizar-numero
            leer-datos
            leer-datos-desde
            mostrar-resultados
            mostrar-error))

;; Expresión regular estricta para números decimales y notación científica:
;;   - opcional signo + o -
;;   - parte entera/decimal con al menos un dígito
;;   - opcional exponente e/E con signo opcional y dígitos
;; Rechaza fracciones (1/2), complejos (1+2i), inf/nan y texto adicional.
(define regex-numero
  (make-regexp "^[+-]?([0-9]+(\\.[0-9]*)?|\\.[0-9]+)([eE][+-]?[0-9]+)?$"))

;; Convierte una línea de texto en un real inexacto finito o devuelve fallo.
(define (analizar-numero texto nombre-campo)
  (if (not (string? texto))
      (fallo "ERROR_LECTURA"
             (string-append "No se recibio texto valido para " nombre-campo "."))
      (let ((limpio (string-trim-both texto)))
        (cond
         ((string-null? limpio)
          (fallo "ERROR_LECTURA"
                 (string-append "Entrada vacia para " nombre-campo ".")))

         ((not (regexp-exec regex-numero limpio))
          (fallo "ERROR_LECTURA"
                 (string-append "Formato numerico invalido para " nombre-campo
                                ": \"" limpio "\".")))

         (else
          (let ((numero (string->number limpio)))
            (if (not numero)
                (fallo "ERROR_LECTURA"
                       (string-append "No se pudo interpretar " nombre-campo "."))
                (let ((valor (exact->inexact numero)))
                  (if (real-finito? valor)
                      (exito valor)
                      (fallo "PARAMETRO_NO_FINITO"
                             (string-append "El valor de " nombre-campo
                                            " no es finito.")))))))))))

;; Lee una línea desde un puerto mostrando un mensaje indicador si corresponde.
(define (leer-linea-campo puerto mensaje nombre-campo)
  (when mensaje
    (display mensaje)
    (force-output))
  (let ((linea (read-line puerto)))
    (if (eof-object? linea)
        (fallo "ERROR_LECTURA"
               (string-append "Fin de entrada prematuro al leer " nombre-campo "."))
        (analizar-numero linea nombre-campo))))

;; Lee los tres datos de entrada desde un puerto específico (útil para pruebas).
(define (leer-datos-desde puerto mostrar-indicadores?)
  (encadenar
   (leer-linea-campo puerto
                     (and mostrar-indicadores? "Masa del paracaidista (kg): ")
                     "la masa del paracaidista")
   (lambda (masa-persona)
     (encadenar
      (leer-linea-campo puerto
                        (and mostrar-indicadores? "Masa del equipo (kg): ")
                        "la masa del equipo")
      (lambda (masa-equipo)
        (encadenar
         (leer-linea-campo puerto
                           (and mostrar-indicadores? "Altura del salto (m): ")
                           "la altura del salto")
         (lambda (altura)
           (exito (crear-datos-entrada masa-persona masa-equipo altura)))))))))

;; Lee los tres datos desde la entrada estándar.
(define (leer-datos)
  (leer-datos-desde (current-input-port) #t))

;; Presenta los resultados exitosos con al menos nueve cifras decimales.
(define (mostrar-resultados solucion)
  (let* ((beta (solucion-beta solucion))
         (sim (solucion-simulacion solucion))
         (tiempo (simulacion-tiempo sim))
         (estado (simulacion-estado sim))
         (distancia (estado-x estado))
         (vel-ms (estado-v estado))
         (vel-kmh (* 3.6 vel-ms))
         (pasos (simulacion-pasos sim)))
    (format #t "~%Resultados de la simulacion:~%")
    (format #t "  Coeficiente beta:      ~,9f kg/s~%" beta)
    (format #t "  Tiempo de caida:       ~,9f s~%" tiempo)
    (format #t "  Distancia descendida:  ~,9f m~%" distancia)
    (format #t "  Velocidad de impacto:  ~,9f m/s~%" vel-ms)
    (format #t "  Velocidad de impacto:  ~,9f km/h~%" vel-kmh)
    (format #t "  Pasos de integracion:  ~d~%" pasos)))

;; Presenta un fallo explícito en la salida de error estándar.
(define (mostrar-error err)
  (format (current-error-port)
          "Error [~a]: ~a~%"
          (fallo-codigo err)
          (fallo-mensaje err)))
