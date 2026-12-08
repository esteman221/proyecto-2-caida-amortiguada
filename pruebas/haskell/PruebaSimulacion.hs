module Main (main) where

import Configuracion (configuracionPredeterminada)
import Simulacion (simularCaida)
import System.Exit (exitFailure)
import Tipos
    ( Configuracion(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Simulacion(..)
    )

cfg :: Configuracion
cfg = configuracionPredeterminada

cerca :: Double -> Double -> Double -> Bool
cerca tolerancia esperado obtenido =
    abs (obtenido - esperado) <= tolerancia

errorCorrecto :: String -> Either ErrorCalculo a -> Bool
errorCorrecto esperado resultado =
    case resultado of
        Left problema -> codigoError problema == esperado
        Right _ -> False

-- Solución analítica con m = beta = 130, g = 9.81, desde el reposo.
vAnalitica :: Double -> Double
vAnalitica t = 9.81 * (1 - exp (-t))

xAnalitica :: Double -> Double
xAnalitica t = 9.81 * (t - (1 - exp (-t)))

pruebas :: [(String, Bool)]
pruebas =
    [ ( "SIM-01: caida libre desde 100 m frente a solucion analitica"
      , let altura = 100
            tEsperado = sqrt (2 * altura / 9.81)
            vEsperada = sqrt (2 * 9.81 * altura)
        in case simularCaida cfg 130 altura 0 of
            Right sim ->
                cerca 1e-8 tEsperado (tiempoCaida sim)
                    && cerca 1e-6 altura (distancia (estadoFinal sim))
                    && cerca 1e-7 vEsperada (velocidad (estadoFinal sim))
            Left _ -> False
      )

    , ( "SIM-02: caida con resistencia m=beta=130 desde 50 m"
      , let altura = 50
        in case simularCaida cfg 130 altura 130 of
            Right sim ->
                let t = tiempoCaida sim
                    est = estadoFinal sim
                in cerca 1e-6 altura (distancia est)
                    && cerca 1e-7 (xAnalitica t) (distancia est)
                    && cerca 1e-7 (vAnalitica t) (velocidad est)
            Left _ -> False
      )

    , ( "BUS-03: fallo al alcanzar maximo de pasos de simulacion"
      , let cfgLimitada = cfg { maxPasosSimulacion = 10 }
        in errorCorrecto "LIMITE_SIMULACION"
            (simularCaida cfgLimitada 130 1500 0)
      )

    , ( "SIM-03: rechazar parametros invalidos, no finitos o configuracion invalida"
      , errorCorrecto "PARAMETRO_INVALIDO"
            (simularCaida cfg 0 100 10)
            && errorCorrecto "PARAMETRO_INVALIDO"
                (simularCaida cfg 100 0 10)
            && errorCorrecto "PARAMETRO_INVALIDO"
                (simularCaida cfg 100 100 (-1))
            && errorCorrecto "PARAMETRO_NO_FINITO"
                (simularCaida cfg 100 100 (0 / 0))
            && errorCorrecto "PARAMETRO_INVALIDO"
                (simularCaida (cfg { pasoMaximo = 0 }) 100 100 10)
      )
    ]

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main = do
    mapM_ mostrarPrueba pruebas

    if all snd pruebas
        then putStrLn "Todas las pruebas de simulacion pasaron."
        else exitFailure
