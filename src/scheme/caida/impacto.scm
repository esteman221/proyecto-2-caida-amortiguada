;;; Refinamiento del impacto mediante bisección temporal.
;;;
;;; Todas las evaluaciones parten del mismo estado previo:
;;; no se encadenan los estados de los intentos de bisección.

(define-module (caida impacto)
  #:use-module (caida tipos)
  #:use-module (caida rk4)
  #:export (refinar-impacto))

;; Localiza el impacto dentro de un paso de duración h.
;;
;; Precondiciones verificadas:
;;   - el estado previo está antes del suelo: x < altura;
;;   - un paso completo alcanza o supera la altura;
;;   - altura, h, tolerancia temporal y límite son positivos.
;;
;; Devuelve (exito impacto) donde impacto-dt es relativo al estado
;; previo, o (fallo codigo mensaje).
(define (refinar-impacto configuracion masa beta altura h previo)
  (let ((tolerancia (configuracion-tolerancia-temporal configuracion))
        (limite (configuracion-max-iteraciones-impacto configuracion)))
    (cond
     ((not (todos-finitos? (list masa beta altura h
                                 (configuracion-gravedad configuracion)
                                 tolerancia
                                 (estado-x previo)
                                 (estado-v previo))))
      (fallo "PARAMETRO_NO_FINITO"
             "Los parametros del refinamiento deben ser finitos."))

     ((or (<= altura 0) (<= h 0) (<= tolerancia 0)
          (not (exact-integer? limite)) (<= limite 0))
      (fallo "PARAMETRO_INVALIDO"
             "Altura, paso, tolerancia y limite deben ser positivos."))

     ((>= (estado-x previo) altura)
      (fallo "INTERVALO_IMPACTO_INVALIDO"
             "El estado previo debe estar antes del suelo."))

     (else
      (encadenar
       (paso-rk4 configuracion masa beta h previo)
       (lambda (extremo)
         (if (< (estado-x extremo) altura)
             (fallo "INTERVALO_IMPACTO_INVALIDO"
                    "El paso completo no alcanza el suelo.")
             (bisecar configuracion masa beta altura previo
                      tolerancia limite 0.0 h 0))))))))

;; Bisección recursiva sobre el intervalo temporal [inferior, superior].
;; El intervalo contiene el instante del impacto: en inferior aún no
;; se alcanza el suelo y en superior sí.
(define (bisecar configuracion masa beta altura previo
                 tolerancia limite inferior superior iteraciones)
  (let ((medio (+ inferior (/ (- superior inferior) 2))))
    (cond
     ((<= (- superior inferior) tolerancia)
      (encadenar
       (paso-rk4 configuracion masa beta medio previo)
       (lambda (final)
         (exito (crear-impacto medio final)))))

     ((>= iteraciones limite)
      (fallo "LIMITE_IMPACTO"
             "Se alcanzo el limite de iteraciones del impacto."))

     ((or (= medio inferior) (= medio superior))
      (fallo "ESTANCAMIENTO_IMPACTO"
             "La precision numerica impide reducir el intervalo."))

     (else
      (encadenar
       (paso-rk4 configuracion masa beta medio previo)
       (lambda (candidato)
         (if (< (estado-x candidato) altura)
             (bisecar configuracion masa beta altura previo
                      tolerancia limite medio superior (+ iteraciones 1))
             (bisecar configuracion masa beta altura previo
                      tolerancia limite inferior medio (+ iteraciones 1)))))))))
