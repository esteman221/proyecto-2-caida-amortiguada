#!/bin/sh
# Ejecuta todas las pruebas de Scheme desde la raíz del repositorio.
# Uso: sh pruebas/scheme/ejecutar-pruebas.sh
# Termina con código distinto de cero si alguna batería falla.

GUILE="${GUILE:-guile}"
fallidas=0

for prueba in prueba-modelo prueba-rk4 prueba-impacto prueba-convergencia \
              prueba-validacion prueba-simulacion prueba-busqueda; do
    echo "=== $prueba"
    if ! "$GUILE" --no-auto-compile -L src/scheme -L pruebas/scheme \
            -s "pruebas/scheme/$prueba.scm"; then
        fallidas=$((fallidas + 1))
    fi
    echo
done

if [ "$fallidas" -eq 0 ]; then
    echo "Todas las baterias de Scheme pasaron."
else
    echo "$fallidas bateria(s) fallida(s)."
    exit 1
fi
