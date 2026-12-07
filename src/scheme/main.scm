;;; Programa principal de la implementación en Scheme (GNU Guile 3.0).
;;;
;;; Coordina la configuración predeterminada, la lectura de entradas,
;;; la validación pura, la búsqueda automática de beta y la presentación
;;; de resultados o errores.

(define-module (main)
  #:use-module (caida tipos)
  #:use-module (caida configuracion)
  #:use-module (caida validacion)
  #:use-module (caida busqueda)
  #:use-module (caida entrada-salida)
  #:export (main))

(define (ejecutar-programa)
  (let ((cfg configuracion-predeterminada))
    (encadenar
     (leer-datos)
     (lambda (entrada)
       (encadenar
        (validar-datos entrada)
        (lambda (validados)
          (buscar-beta cfg
                       (datos-validados-masa-total validados)
                       (datos-validados-altura validados))))))))

(define (main . args)
  (let ((resultado (ejecutar-programa)))
    (if (exito? resultado)
        (begin
          (mostrar-resultados (exito-valor resultado))
          (exit 0))
        (begin
          (mostrar-error resultado)
          (exit 1)))))

(main)
