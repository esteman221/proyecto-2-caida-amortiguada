module Main (main) where

import RK4 (pasoRK4)
import System.Exit (exitFailure)
import Tipos

-- Configuración local de pruebas.
-- No sustituye Configuracion.hs, responsabilidad de la persona 2.
configuracionPrueba :: Configuracion
configuracionPrueba = Configuracion
    { gravedad = 9.81
    , velocidadObjetivo = 8 / 3.6
    , pasoMaximo = 0.02
    , factorEscalaTemporal = 0.2
    , toleranciaTemporal = 1e-8
    , toleranciaVelocidad = 1e-6
    , maxPasosSimulacion = 10000000
    , maxIteracionesImpacto = 80
    , maxDuplicacionesBeta = 60
    , maxIteracionesBeta = 80
    , tiempoReferenciaBeta = 1
    }

cerca :: Double -> Double -> Double -> Bool
cerca tolerancia esperado obtenido =
    abs (obtenido - esperado) <= tolerancia

estadoCorrecto
    :: Double
    -> Estado
    -> Either ErrorCalculo Estado
    -> Bool
estadoCorrecto tolerancia esperado resultado =
    case resultado of
        Left _ -> False
        Right obtenido ->
            cerca tolerancia (distancia esperado) (distancia obtenido)
                && cerca tolerancia
                    (velocidad esperado) (velocidad obtenido)

errorCorrecto :: String -> Either ErrorCalculo Estado -> Bool
errorCorrecto esperado resultado =
    case resultado of
        Left problema -> codigoError problema == esperado
        Right _ -> False

pruebas :: [(String, Bool)]
pruebas =
    [ ( "RK4-01: caida libre desde reposo"
      , estadoCorrecto 1e-12 (Estado 0.001962 0.1962)
            (pasoRK4 configuracionPrueba 130 0 0.02 (Estado 0 0))
      )

    , ( "RK4-02: caida libre con estado inicial no nulo"
      , estadoCorrecto 1e-12 (Estado 10.101962 5.1962)
            (pasoRK4 configuracionPrueba 130 0 0.02 (Estado 10 5))
      )

    , ( "RK4-03: resistencia comparada con solucion analitica"
      , let t = 0.02
            -- masa = beta = 130: beta / masa = 1 por segundo.
            vExacta = 9.81 * (1 - exp (-t))
            xExacta = 9.81 * (t - (1 - exp (-t)))
        in estadoCorrecto 1e-8 (Estado xExacta vExacta)
            (pasoRK4 configuracionPrueba 130 130 t (Estado 0 0))
      )

    , ( "RK4-04: rechazar masa cero"
      , errorCorrecto "PARAMETRO_INVALIDO"
            (pasoRK4 configuracionPrueba 0 0 0.02 (Estado 0 0))
      )

    , ( "RK4-05: rechazar paso cero"
      , errorCorrecto "PARAMETRO_INVALIDO"
            (pasoRK4 configuracionPrueba 130 0 0 (Estado 0 0))
      )

    , ( "RK4-06: rechazar beta negativo"
      , errorCorrecto "PARAMETRO_INVALIDO"
            (pasoRK4 configuracionPrueba 130 (-1) 0.02 (Estado 0 0))
      )

    , ( "RK4-07: rechazar estado con NaN"
      , errorCorrecto "PARAMETRO_NO_FINITO"
            (pasoRK4 configuracionPrueba 130 0 0.02 (Estado (0 / 0) 0))
      )
    ]

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main = do
    mapM_ mostrarPrueba pruebas

    if all snd pruebas
        then putStrLn "Todas las pruebas de RK4 pasaron."
        else exitFailure