module Main (main) where

import Impacto (refinarImpacto)
import System.Exit (exitFailure)
import Tipos

-- Configuración exclusiva de estas pruebas.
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

impactoCorrecto
    :: Double
    -> Double
    -> Double
    -> Either ErrorCalculo Impacto
    -> Bool
impactoCorrecto tiempoEsperado altura velocidadEsperada resultado =
    case resultado of
        Left _ -> False

        Right impacto ->
            cerca 1e-8 tiempoEsperado (incrementoTiempo impacto)
                && cerca 1e-8 altura
                    (distancia (estadoImpacto impacto))
                && cerca 1e-7 velocidadEsperada
                    (velocidad (estadoImpacto impacto))

errorCorrecto :: String -> Either ErrorCalculo Impacto -> Bool
errorCorrecto esperado resultado =
    case resultado of
        Left problema -> codigoError problema == esperado
        Right _ -> False

pruebas :: [(String, Bool)]
pruebas =
    [ ( "IMP-01: impacto en caida libre"
      , let altura = 0.001
            tiempoExacto = sqrt (2 * altura / 9.81)
            velocidadExacta = 9.81 * tiempoExacto
        in impactoCorrecto tiempoExacto altura velocidadExacta
            (refinarImpacto configuracionPrueba
                130 0 altura 0.02 (Estado 0 0))
      )

    , ( "IMP-02: impacto con resistencia"
      , let tiempoExacto = 0.015
            velocidadExacta = 9.81 * (1 - exp (-tiempoExacto))
            altura = 9.81 *
                (tiempoExacto - (1 - exp (-tiempoExacto)))
        in impactoCorrecto tiempoExacto altura velocidadExacta
            (refinarImpacto configuracionPrueba
                130 130 altura 0.02 (Estado 0 0))
      )

    , ( "IMP-03: rechazar un paso que no alcanza el suelo"
      , errorCorrecto "INTERVALO_IMPACTO_INVALIDO"
            (refinarImpacto configuracionPrueba
                130 0 100 0.02 (Estado 0 0))
      )

    , ( "IMP-04: rechazar estado previo en el suelo"
      , errorCorrecto "INTERVALO_IMPACTO_INVALIDO"
            (refinarImpacto configuracionPrueba
                130 0 100 0.02 (Estado 100 5))
      )

    , ( "IMP-05: detectar limite de iteraciones"
      , let configuracionLimitada =
                configuracionPrueba { maxIteracionesImpacto = 1 }
        in errorCorrecto "LIMITE_IMPACTO"
            (refinarImpacto configuracionLimitada
                130 0 0.001 0.02 (Estado 0 0))
      )

    , ( "IMP-06: rechazar tolerancia temporal cero"
      , let configuracionInvalida =
                configuracionPrueba { toleranciaTemporal = 0 }
        in errorCorrecto "PARAMETRO_INVALIDO"
            (refinarImpacto configuracionInvalida
                130 0 0.001 0.02 (Estado 0 0))
      )

    , ( "IMP-07: propagar error de masa desde RK4"
      , errorCorrecto "PARAMETRO_INVALIDO"
            (refinarImpacto configuracionPrueba
                0 0 0.001 0.02 (Estado 0 0))
      )
    ]

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main = do
    mapM_ mostrarPrueba pruebas

    if all snd pruebas
        then putStrLn "Todas las pruebas de impacto pasaron."
        else exitFailure