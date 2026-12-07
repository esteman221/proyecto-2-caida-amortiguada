;;; Validación pura de los datos de entrada.
;;;
;;; Comprueba que los tres valores sean reales finitos, que la masa de
;;; la persona y la altura sean positivas, que la masa del equipo sea
;;; no negativa y que la masa total resultante sea finita.

(define-module (caida validacion)
  #:use-module (caida tipos)
  #:export (validar-datos))

;; Valida un registro <datos-entrada> y devuelve:
;;   (exito <datos-validados>) con masa-total y altura en doble precisión,
;;   o (fallo codigo mensaje).
(define (validar-datos entrada)
  (if (not (datos-entrada? entrada))
      (fallo "PARAMETRO_INVALIDO"
             "Se esperaba un registro de datos de entrada valido.")
      (let ((masa-persona (datos-entrada-masa-persona entrada))
            (masa-equipo (datos-entrada-masa-equipo entrada))
            (altura (datos-entrada-altura entrada)))
        (cond
         ((not (todos-finitos? (list masa-persona masa-equipo altura)))
          (fallo "PARAMETRO_NO_FINITO"
                 "Las masas y la altura deben ser numeros reales finitos."))

         ((<= masa-persona 0)
          (fallo "MASA_PERSONA_INVALIDA"
                 "La masa de la persona debe ser mayor que cero."))

         ((< masa-equipo 0)
          (fallo "MASA_EQUIPO_INVALIDA"
                 "La masa del equipo no puede ser negativa."))

         ((<= altura 0)
          (fallo "ALTURA_INVALIDA"
                 "La altura del salto debe ser mayor que cero."))

         (else
          (let* ((m-persona (exact->inexact masa-persona))
                 (m-equipo (exact->inexact masa-equipo))
                 (h-salto (exact->inexact altura))
                 (masa-total (+ m-persona m-equipo)))
            (if (not (real-finito? masa-total))
                (fallo "PARAMETRO_NO_FINITO"
                       "La masa total excede el rango finito representable.")
                (exito (crear-datos-validados masa-total h-salto)))))))))
