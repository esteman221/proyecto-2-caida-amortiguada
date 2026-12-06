;;; Tipos compartidos del núcleo numérico en Scheme (GNU Guile 3.0).
;;;
;;; Todos los registros se definen con SRFI-9 y sin modificadores:
;;; cada avance del cálculo produce un registro nuevo.
;;;
;;; Los resultados que pueden fallar se representan con dos variantes:
;;;   (exito valor)            -> cálculo correcto.
;;;   (fallo codigo mensaje)   -> fallo explícito; codigo es una cadena
;;;                               con los mismos nombres usados en Haskell.

(define-module (caida tipos)
  #:use-module (srfi srfi-9)
  #:export (;; Estado: distancia descendida x (m) y velocidad v (m/s).
            crear-estado estado? estado-x estado-v

            ;; Derivadas: dx/dt y dv/dt.
            crear-derivadas derivadas? derivadas-dx derivadas-dv

            ;; Datos sin validar y datos preparados para el cálculo.
            crear-datos-entrada datos-entrada?
            datos-entrada-masa-persona datos-entrada-masa-equipo
            datos-entrada-altura
            crear-datos-validados datos-validados?
            datos-validados-masa-total datos-validados-altura

            ;; Impacto: tiempo adicional desde el estado previo
            ;; y estado en el instante del impacto.
            crear-impacto impacto? impacto-dt impacto-estado

            ;; Resultado de una caída completa.
            crear-simulacion simulacion?
            simulacion-tiempo simulacion-estado simulacion-pasos

            ;; Resultado de la búsqueda automática.
            crear-solucion-beta solucion-beta?
            solucion-beta solucion-simulacion

            ;; Configuración numérica.
            crear-configuracion configuracion?
            configuracion-gravedad
            configuracion-velocidad-objetivo
            configuracion-paso-maximo
            configuracion-factor-escala-temporal
            configuracion-tolerancia-temporal
            configuracion-tolerancia-velocidad
            configuracion-max-pasos-simulacion
            configuracion-max-iteraciones-impacto
            configuracion-max-duplicaciones-beta
            configuracion-max-iteraciones-beta
            configuracion-tiempo-referencia-beta

            ;; Éxito y fallo.
            exito exito? exito-valor
            fallo fallo? fallo-codigo fallo-mensaje
            encadenar

            ;; Auxiliares numéricos.
            real-finito? todos-finitos?))

;;; ------------------------------------------------------------------
;;; Registros del modelo

(define-record-type <estado>
  (crear-estado x v)
  estado?
  (x estado-x)
  (v estado-v))

(define-record-type <derivadas>
  (crear-derivadas dx dv)
  derivadas?
  (dx derivadas-dx)
  (dv derivadas-dv))

(define-record-type <datos-entrada>
  (crear-datos-entrada masa-persona masa-equipo altura)
  datos-entrada?
  (masa-persona datos-entrada-masa-persona)
  (masa-equipo datos-entrada-masa-equipo)
  (altura datos-entrada-altura))

(define-record-type <datos-validados>
  (crear-datos-validados masa-total altura)
  datos-validados?
  (masa-total datos-validados-masa-total)
  (altura datos-validados-altura))

;; dt es relativo al estado previo, no al inicio de la caída.
(define-record-type <impacto>
  (crear-impacto dt estado)
  impacto?
  (dt impacto-dt)
  (estado impacto-estado))

(define-record-type <simulacion>
  (crear-simulacion tiempo estado pasos)
  simulacion?
  (tiempo simulacion-tiempo)
  (estado simulacion-estado)
  (pasos simulacion-pasos))

(define-record-type <solucion-beta>
  (crear-solucion-beta beta simulacion)
  solucion-beta?
  (beta solucion-beta)
  (simulacion solucion-simulacion))

(define-record-type <configuracion>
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
                       tiempo-referencia-beta)
  configuracion?
  (gravedad configuracion-gravedad)
  (velocidad-objetivo configuracion-velocidad-objetivo)
  (paso-maximo configuracion-paso-maximo)
  (factor-escala-temporal configuracion-factor-escala-temporal)
  (tolerancia-temporal configuracion-tolerancia-temporal)
  (tolerancia-velocidad configuracion-tolerancia-velocidad)
  (max-pasos-simulacion configuracion-max-pasos-simulacion)
  (max-iteraciones-impacto configuracion-max-iteraciones-impacto)
  (max-duplicaciones-beta configuracion-max-duplicaciones-beta)
  (max-iteraciones-beta configuracion-max-iteraciones-beta)
  (tiempo-referencia-beta configuracion-tiempo-referencia-beta))

;;; ------------------------------------------------------------------
;;; Éxito y fallo

(define-record-type <exito>
  (exito valor)
  exito?
  (valor exito-valor))

(define-record-type <fallo>
  (fallo codigo mensaje)
  fallo?
  (codigo fallo-codigo)
  (mensaje fallo-mensaje))

;; Aplica procedimiento al valor de un éxito; un fallo se propaga
;; sin cambios. Equivale a (>>=) de Either en Haskell.
(define (encadenar resultado procedimiento)
  (if (exito? resultado)
      (procedimiento (exito-valor resultado))
      resultado))

;;; ------------------------------------------------------------------
;;; Auxiliares numéricos

;; Verdadero solo para números reales que no son NaN ni infinitos.
(define (real-finito? valor)
  (and (real? valor)
       (not (nan? valor))
       (not (inf? valor))))

(define (todos-finitos? valores)
  (or (null? valores)
      (and (real-finito? (car valores))
           (todos-finitos? (cdr valores)))))
