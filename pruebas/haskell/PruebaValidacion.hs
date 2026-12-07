module Main (main) where

import EntradaSalida (analizarNumero)
import System.Exit (exitFailure)
import Tipos
    ( DatosEntrada(..)
    , DatosValidados(..)
    , ErrorCalculo(..)
    )
import Validacion (validarDatos)

cerca :: Double -> Double -> Double -> Bool
cerca tolerancia esperado obtenido =
    abs (obtenido - esperado) <= tolerancia

errorCorrecto :: String -> Either ErrorCalculo a -> Bool
errorCorrecto esperado resultado =
    case resultado of
        Left problema -> codigoError problema == esperado
        Right _ -> False

-- Simula el flujo lectura por líneas -> validación de tres datos.
procesarLineas :: [String] -> Either ErrorCalculo DatosValidados
procesarLineas lineas =
    case lineas of
        (lPersona : lEquipo : lAltura : _) -> do
            mPersona <- analizarNumero lPersona "la masa del paracaidista"
            mEquipo <- analizarNumero lEquipo "la masa del equipo"
            altura <- analizarNumero lAltura "la altura del salto"
            validarDatos (DatosEntrada mPersona mEquipo altura)
        _ ->
            Left (ErrorCalculo
                "ERROR_LECTURA"
                "Fin de entrada prematuro al leer los datos.")

pruebas :: [(String, Bool)]
pruebas =
    [ ( "VAL-01: rechazar texto no numerico"
      , errorCorrecto "ERROR_LECTURA"
            (procesarLineas ["abc", "50", "1500"])
      )

    , ( "VAL-02: rechazar masa de persona igual a cero"
      , errorCorrecto "MASA_PERSONA_INVALIDA"
            (procesarLineas ["0", "50", "1500"])
      )

    , ( "VAL-03: rechazar masa de persona negativa"
      , errorCorrecto "MASA_PERSONA_INVALIDA"
            (procesarLineas ["-80", "50", "1500"])
      )

    , ( "VAL-04: rechazar masa de equipo negativa"
      , errorCorrecto "MASA_EQUIPO_INVALIDA"
            (procesarLineas ["80", "-1", "1500"])
      )

    , ( "VAL-05: rechazar altura igual a cero"
      , errorCorrecto "ALTURA_INVALIDA"
            (procesarLineas ["80", "50", "0"])
      )

    , ( "VAL-06a: rechazar texto inf y nan en lectura"
      , errorCorrecto "ERROR_LECTURA"
            (procesarLineas ["80", "50", "inf"])
            && errorCorrecto "ERROR_LECTURA"
                (procesarLineas ["80", "50", "nan"])
      )

    , ( "VAL-06b: rechazar Inf y NaN en validacion pura"
      , errorCorrecto "PARAMETRO_NO_FINITO"
            (validarDatos (DatosEntrada 80 50 (1 / 0)))
            && errorCorrecto "PARAMETRO_NO_FINITO"
                (validarDatos (DatosEntrada 80 50 (0 / 0)))
      )

    , ( "VAL-07: rechazar fraccion 1/2"
      , errorCorrecto "ERROR_LECTURA"
            (procesarLineas ["1/2", "50", "1500"])
      )

    , ( "VAL-08: aceptar notacion cientifica con espacios"
      , case procesarLineas [" 1e2 ", " 5.0e1 ", " 1.5e3 "] of
            Right validados ->
                cerca 1e-12 150 (masaTotal validados)
                    && cerca 1e-12 1500 (alturaSalto validados)
            Left _ -> False
      )

    , ( "VAL-09: rechazar fin de entrada prematuro"
      , errorCorrecto "ERROR_LECTURA"
            (procesarLineas ["80", "50"])
      )

    , ( "VAL-extra: rechazar complejos, texto adicional y desbordamiento"
      , errorCorrecto "ERROR_LECTURA"
            (analizarNumero "1+2i" "prueba")
            && errorCorrecto "ERROR_LECTURA"
                (analizarNumero "80 kg" "prueba")
            && errorCorrecto "PARAMETRO_NO_FINITO"
                (analizarNumero "1e500" "prueba")
      )
    ]

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main = do
    mapM_ mostrarPrueba pruebas

    if all snd pruebas
        then putStrLn "Todas las pruebas de validacion pasaron."
        else exitFailure
