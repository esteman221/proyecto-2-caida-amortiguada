;;; Simulación completa de una caída vertical con coeficiente beta fijo.
;;;
;;; Avanza desde el reposo (x = 0, v = 0, t = 0) mediante pasos RK4
;;; de tamaño constante y refina el instante de impacto cuando la
;;; distancia descendida alcanza o supera la altura inicial.

(define-module (caida simulacion)
  #:use-module (caida tipos)
  #:use-module (caida rk4)
  #:use-module (caida impacto)
  #:export (simular-caida
            validar-configuracion))

;; Comprueba que una configuración tenga todos sus campos reales finitos,
;; valores positivos donde corresponde y límites enteros positivos.
(define (validar-configuracion configuracion)
  (if (not (configuracion? configuracion))
      (fallo "PARAMETRO_INVALIDO"
             "Se esperaba un registro de configuracion valido.")
      (let ((g (configuracion-gravedad configuracion))
            (v-obj (configuracion-velocidad-objetivo configuracion))
            (h-max (configuracion-paso-maximo configuracion))
            (escala (configuracion-factor-escala-temporal configuracion))
            (tol-t (configuracion-tolerancia-temporal configuracion))
            (tol-v (configuracion-tolerancia-velocidad configuracion))
            (t-ref (configuracion-tiempo-referencia-beta configuracion))
            (max-pasos (configuracion-max-pasos-simulacion configuracion))
            (max-imp (configuracion-max-iteraciones-impacto configuracion))
            (max-dup (configuracion-max-duplicaciones-beta configuracion))
            (max-beta (configuracion-max-iteraciones-beta configuracion)))
        (cond
         ((not (todos-finitos? (list g v-obj h-max escala tol-t tol-v t-ref)))
          (fallo "PARAMETRO_NO_FINITO"
                 "Los parametros reales de configuracion deben ser finitos."))

         ((or (<= g 0) (<= h-max 0) (<= escala 0)
              (<= tol-t 0) (<= tol-v 0) (<= t-ref 0)
              (not (exact-integer? max-pasos)) (<= max-pasos 0)
              (not (exact-integer? max-imp)) (<= max-imp 0)
              (not (exact-integer? max-dup)) (<= max-dup 0)
              (not (exact-integer? max-beta)) (<= max-beta 0))
          (fallo "PARAMETRO_INVALIDO"
                 "La configuracion contiene valores no positivos o limites invalidos."))

         (else
          (exito configuracion))))))

;; Selecciona el paso temporal constante para la simulación:
;;   h = h_max                        si beta = 0
;;   h = min(h_max, c * m / beta)     si beta > 0
(define (seleccionar-paso configuracion masa beta)
  (let ((h-max (exact->inexact (configuracion-paso-maximo configuracion)))
        (escala (exact->inexact (configuracion-factor-escala-temporal configuracion))))
    (if (= beta 0.0)
        h-max
        (min h-max (* escala (/ masa beta))))))

;; Simula la caída completa desde el reposo para masa, altura y beta dados.
;; Devuelve (exito <simulacion>) o (fallo codigo mensaje).
(define (simular-caida configuracion masa altura beta)
  (encadenar
   (validar-configuracion configuracion)
   (lambda (cfg)
     (cond
      ((not (todos-finitos? (list masa altura beta)))
       (fallo "PARAMETRO_NO_FINITO"
              "Masa, altura y beta deben ser reales finitos."))

      ((or (<= masa 0) (<= altura 0) (< beta 0))
       (fallo "PARAMETRO_INVALIDO"
              "Se requiere masa y altura positivas, y beta no negativo."))

      (else
       (let* ((m (exact->inexact masa))
              (h-salto (exact->inexact altura))
              (b (exact->inexact beta))
              (h (seleccionar-paso cfg m b))
              (max-pasos (configuracion-max-pasos-simulacion cfg)))
         (if (or (not (real-finito? h)) (<= h 0.0))
             (fallo "PASO_INVALIDO"
                    "El paso temporal calculado no es finito ni positivo.")
             (avanzar cfg m b h-salto h max-pasos
                      0.0 (crear-estado 0.0 0.0) 0))))))))

;; Recursión de cola que avanza paso a paso hasta cruzar la altura inicial
;; o alcanzar el límite de pasos.
(define (avanzar cfg masa beta altura h max-pasos tiempo actual pasos)
  (if (>= pasos max-pasos)
      (fallo "LIMITE_SIMULACION"
             "Se alcanzo el maximo de pasos permitido en la simulacion.")
      (encadenar
       (paso-rk4 cfg masa beta h actual)
       (lambda (siguiente)
         (let ((pasos-nuevos (+ pasos 1)))
           (if (< (estado-x siguiente) altura)
               (let ((tiempo-nuevo (+ tiempo h)))
                 (if (and (real-finito? tiempo-nuevo) (> tiempo-nuevo tiempo))
                     (avanzar cfg masa beta altura h max-pasos
                              tiempo-nuevo siguiente pasos-nuevos)
                     (fallo "ESTANCAMIENTO_TEMPORAL"
                            "El paso temporal no produce avance representable.")))
               (encadenar
                (refinar-impacto cfg masa beta altura h actual)
                (lambda (impacto)
                  (let ((tiempo-final (+ tiempo (impacto-dt impacto))))
                    (if (and (real-finito? tiempo-final) (> tiempo-final tiempo))
                        (exito (crear-simulacion tiempo-final
                                                 (impacto-estado impacto)
                                                 pasos-nuevos))
                        (fallo "ESTANCAMIENTO_TEMPORAL"
                               "El refinamiento del impacto no produce avance temporal.")))))))))))
