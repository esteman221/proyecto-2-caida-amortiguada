module Main (main) where

import Busqueda (buscarBeta)
import Configuracion (configuracionPredeterminada)
import System.Exit (exitFailure)
import Tipos
    ( Configuracion(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Simulacion(..)
    , SolucionBeta(..)
    )

cfg :: Configuracion
cfg = configuracionPredeterminada

vObjPredeterminada :: Double
vObjPredeterminada = 8 / 3.6

cerca :: Double -> Double -> Double -> Bool
cerca tolerancia esperado obtenido =
    abs (obtenido - esperado) <= tolerancia

errorCorrecto :: String -> Either ErrorCalculo a -> Bool
errorCorrecto esperado resultado =
    case resultado of
        Left problema -> codigoError problema == esperado
        Right _ -> False

solucionValida
    :: Double
    -> Double
    -> Double
    -> Either ErrorCalculo SolucionBeta
    -> Bool
solucionValida altura betaEsperado tiempoEsperado resultado =
    case resultado of
        Left _ -> False
        Right sol ->
            let beta = betaEncontrado sol
                sim = simulacionFinal sol
                t = tiempoCaida sim
                est = estadoFinal sim
                x = distancia est
                v = velocidad est
            in cerca 1e-6 vObjPredeterminada v
                && cerca 1e-6 altura x
                && abs (beta - betaEsperado) / betaEsperado <= 1e-5
                && cerca 5e-4 tiempoEsperado t

pruebas :: [(String, Bool)]
pruebas =
    [ ( "PROG-01: caso del enunciado (80 + 50 kg, 1500 m)"
      , solucionValida 1500 573.885 675.226526
            (buscarBeta cfg 130 1500)
      )

    , ( "PROG-02: masa del equipo igual a cero (80 kg, 1500 m)"
      , solucionValida 1500 353.16 675.226526
            (buscarBeta cfg 80 1500)
      )

    , ( "PROG-03: 70 + 20 kg, 500 m"
      , solucionValida 500 397.305 225.226526
            (buscarBeta cfg 90 500)
      )

    , ( "PROG-04: 100 + 30 kg, 50 m"
      , solucionValida 50 573.885 22.726526
            (buscarBeta cfg 130 50)
      )

    , ( "BUS-01: objetivo fisicamente inalcanzable (altura 0.2 m)"
      , errorCorrecto "OBJETIVO_INALCANZABLE"
            (buscarBeta cfg 130 0.2)
      )

    , ( "BUS-02: fallo por limite de iteraciones de beta igual a 1"
      , let cfgLimitada = cfg { maxIteracionesBeta = 1 }
        in errorCorrecto "LIMITE_BETA"
            (buscarBeta cfgLimitada 130 1500)
      )

    , ( "BUS-04: PROG-01 con paso maximo y factor de escala a la mitad"
      , let cfgRefinada = cfg
                { pasoMaximo = 0.01
                , factorEscalaTemporal = 0.1
                }
        in solucionValida 1500 573.885 675.226526
            (buscarBeta cfgRefinada 130 1500)
      )

    , ( "BUS-extra: caso admisible con beta cero (v_obj = v_libre)"
      , let altura = 10
            vLibre = sqrt (2 * 9.81 * altura)
            cfgLibre = cfg { velocidadObjetivo = vLibre }
        in case buscarBeta cfgLibre 130 altura of
            Right sol ->
                cerca 1e-12 0 (betaEncontrado sol)
                    && cerca 1e-6 vLibre
                        (velocidad (estadoFinal (simulacionFinal sol)))
            Left _ -> False
      )
    ]

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main = do
    mapM_ mostrarPrueba pruebas

    if all snd pruebas
        then putStrLn "Todas las pruebas de busqueda de beta pasaron."
        else exitFailure
