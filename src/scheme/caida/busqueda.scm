;;; Búsqueda automática del coeficiente de resistencia beta.
;;;
;;; 1. Comprueba la viabilidad física comparando la velocidad objetivo
;;;    con la velocidad de caída libre v_libre = sqrt(2 * g * H).
;;; 2. Construye el intervalo [0, beta_sup] duplicando beta_sup desde
;;;    m / tiempo_referencia_beta hasta obtener v_impacto < v_objetivo.
;;; 3. Aplica bisección ejecutando una simulación completa desde el reposo
;;;    para cada candidato, hasta cumplir |v_impacto - v_objetivo| <= tol_v.

(define-module (caida busqueda)
  #:use-module (caida tipos)
  #:use-module (caida simulacion)
  #:export (buscar-beta))

;; Busca el coeficiente beta que produce la velocidad de aterrizaje objetivo
;; indicada en configuracion, para masa total y altura dadas.
;; Devuelve (exito <solucion-beta>) o (fallo codigo mensaje).
(define (buscar-beta configuracion masa altura)
  (encadenar
   (validar-configuracion configuracion)
   (lambda (cfg)
     (let ((v-obj (exact->inexact (configuracion-velocidad-objetivo cfg))))
       (cond
        ((<= v-obj 0.0)
         (fallo "PARAMETRO_INVALIDO"
                "La velocidad objetivo debe ser positiva."))

        ((not (todos-finitos? (list masa altura)))
         (fallo "PARAMETRO_NO_FINITO"
                "La masa total y la altura deben ser reales finitos."))

        ((or (<= masa 0) (<= altura 0))
         (fallo "PARAMETRO_INVALIDO"
                "La masa total y la altura deben ser positivas."))

        (else
         (let* ((m (exact->inexact masa))
                (h-salto (exact->inexact altura))
                (g (exact->inexact (configuracion-gravedad cfg)))
                (tol-v (exact->inexact (configuracion-tolerancia-velocidad cfg)))
                (v-libre (sqrt (* 2.0 g h-salto))))
           (cond
            ((not (real-finito? v-libre))
             (fallo "PARAMETRO_NO_FINITO"
                    "La velocidad de caida libre excede el rango finito."))

            ((> v-obj (+ v-libre tol-v))
             (fallo "OBJETIVO_INALCANZABLE"
                    "La velocidad objetivo supera la velocidad de caida libre para esa altura."))

            ((<= (abs (- v-obj v-libre)) tol-v)
             (evaluar-beta-cero cfg m h-salto v-obj tol-v))

            (else
             (iniciar-intervalo cfg m h-salto v-obj tol-v))))))))))

;; Caso límite en el que el objetivo coincide con la caída libre.
(define (evaluar-beta-cero cfg masa altura v-obj tol-v)
  (encadenar
   (simular-caida cfg masa altura 0.0)
   (lambda (sim)
     (let ((v-imp (estado-v (simulacion-estado sim))))
       (if (<= (abs (- v-imp v-obj)) tol-v)
           (exito (crear-solucion-beta 0.0 sim))
           (fallo "OBJETIVO_INALCANZABLE"
                  "Ni siquiera sin resistencia del aire se alcanza la velocidad objetivo."))))))

;; Inicia el acotamiento de beta con beta_inf = 0 y beta_sup = m / t_ref.
(define (iniciar-intervalo cfg masa altura v-obj tol-v)
  (let* ((t-ref (exact->inexact (configuracion-tiempo-referencia-beta cfg)))
         (beta-sup (/ masa t-ref))
         (max-dup (configuracion-max-duplicaciones-beta cfg))
         (max-iter (configuracion-max-iteraciones-beta cfg)))
    (if (or (not (real-finito? beta-sup)) (<= beta-sup 0.0))
        (fallo "INTERVALO_BETA_NO_ENCONTRADO"
               "No se pudo construir un limite superior inicial valido para beta.")
        (acotar-beta cfg masa altura v-obj tol-v max-dup max-iter beta-sup 0))))

;; Duplica el límite superior hasta lograr una velocidad de impacto inferior
;; al objetivo (o alcanzarlo directamente dentro de la tolerancia).
(define (acotar-beta cfg masa altura v-obj tol-v max-dup max-iter beta-sup duplicaciones)
  (encadenar
   (simular-caida cfg masa altura beta-sup)
   (lambda (sim)
     (let ((v-imp (estado-v (simulacion-estado sim))))
       (cond
        ((<= (abs (- v-imp v-obj)) tol-v)
         (exito (crear-solucion-beta beta-sup sim)))

        ((< v-imp v-obj)
         (bisecar-beta cfg masa altura v-obj tol-v max-iter 0.0 beta-sup 0))

        ((>= duplicaciones max-dup)
         (fallo "INTERVALO_BETA_NO_ENCONTRADO"
                "Se alcanzo el maximo de duplicaciones sin acotar beta."))

        (else
         (let ((siguiente-sup (* 2.0 beta-sup)))
           (if (not (real-finito? siguiente-sup))
               (fallo "INTERVALO_BETA_NO_ENCONTRADO"
                      "El limite superior de beta excede el rango finito.")
               (acotar-beta cfg masa altura v-obj tol-v max-dup max-iter
                            siguiente-sup (+ duplicaciones 1))))))))))

;; Bisección recursiva de cola sobre [inf, sup].
(define (bisecar-beta cfg masa altura v-obj tol-v max-iter inf sup iteraciones)
  (if (>= iteraciones max-iter)
      (fallo "LIMITE_BETA"
             "Se alcanzo el limite de iteraciones en la busqueda de beta.")
      (let ((medio (+ inf (/ (- sup inf) 2.0))))
        (if (or (= medio inf) (= medio sup))
            (fallo "ESTANCAMIENTO_BETA"
                   "La precision numerica impide reducir el intervalo de beta.")
            (encadenar
             (simular-caida cfg masa altura medio)
             (lambda (sim)
               (let ((v-imp (estado-v (simulacion-estado sim))))
                 (cond
                  ((<= (abs (- v-imp v-obj)) tol-v)
                   (exito (crear-solucion-beta medio sim)))

                  ((> v-imp v-obj)
                   (bisecar-beta cfg masa altura v-obj tol-v max-iter
                                 medio sup (+ iteraciones 1)))

                  (else
                   (bisecar-beta cfg masa altura v-obj tol-v max-iter
                                 inf medio (+ iteraciones 1)))))))))))
