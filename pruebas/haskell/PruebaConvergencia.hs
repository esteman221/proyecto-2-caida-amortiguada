module Main (main) where

import RK4 (pasoRK4)
import System.Exit (exitFailure)
import Text.Printf (printf)
import Tipos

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

-- Auxiliar de prueba: aplica una cantidad fija de pasos.
-- No detecta el suelo ni busca beta.
avanzarPasos
    :: Int
    -> Double
    -> Estado
    -> Either ErrorCalculo Estado
avanzarPasos cantidad h inicial
    | cantidad < 0 =
        Left (ErrorCalculo
            "CANTIDAD_INVALIDA"
            "La cantidad de pasos no puede ser negativa.")
    | otherwise =
        repetir cantidad inicial

    where
        repetir :: Int -> Estado -> Either ErrorCalculo Estado
        repetir 0 actual = Right actual
        repetir restantes actual = do
            siguiente <- pasoRK4 configuracionPrueba 130 130 h actual
            repetir (restantes - 1) siguiente

-- Referencia analítica para masa = beta = 130,
-- gravedad 9.81 y estado inicial (0, 0).
estadoExacto :: Double -> Estado
estadoExacto tiempo =
    Estado
        { distancia = 9.81 * (tiempo - (1 - exp (-tiempo)))
        , velocidad = 9.81 * (1 - exp (-tiempo))
        }

-- Primer componente: error de posición, en metros.
-- Segundo componente: error de velocidad, en m/s.
errores :: Estado -> Estado -> (Double, Double)
errores esperado obtenido =
    ( abs (distancia obtenido - distancia esperado)
    , abs (velocidad obtenido - velocidad esperado)
    )

-- La banda es específica de este experimento de convergencia.
-- Se exige reducción y un cociente próximo a 16.
convergenciaCorrecta :: Double -> Double -> Bool
convergenciaCorrecta errorGrueso errorFino =
    errorFino > 0
        && errorFino < errorGrueso
        && cociente >= 12
        && cociente <= 20
    where
        cociente = errorGrueso / errorFino

mostrarErrores :: Double -> (Double, Double) -> IO ()
mostrarErrores h (errorX, errorV) =
    printf "h=%.3f | error x=%.12e m | error v=%.12e m/s\n"
        h errorX errorV

mostrarPrueba :: (String, Bool) -> IO ()
mostrarPrueba (nombre, aprobada) =
    putStrLn ((if aprobada then "[OK] " else "[FALLO] ") ++ nombre)

main :: IO ()
main =
    case resultados of
        Left problema -> do
            putStrLn ("[FALLO] " ++ codigoError problema)
            putStrLn (mensajeError problema)
            exitFailure

        Right (estado2s, grueso, medio, fino) -> do
            let (errorX2s, errorV2s) =
                    errores (estadoExacto 2) estado2s

                erroresGruesos@(xGrueso, vGrueso) =
                    errores (estadoExacto 1) grueso

                erroresMedios@(xMedio, vMedio) =
                    errores (estadoExacto 1) medio

                erroresFinos@(xFino, vFino) =
                    errores (estadoExacto 1) fino

                pruebas =
                    [ ( "CONV-01: posicion despues de 100 pasos"
                      , errorX2s <= 1e-7
                      )
                    , ( "CONV-02: velocidad despues de 100 pasos"
                      , errorV2s <= 1e-7
                      )
                    , ( "CONV-03: convergencia de posicion"
                      , convergenciaCorrecta xGrueso xMedio
                            && convergenciaCorrecta xMedio xFino
                      )
                    , ( "CONV-04: convergencia de velocidad"
                      , convergenciaCorrecta vGrueso vMedio
                            && convergenciaCorrecta vMedio vFino
                      )
                    ]

            putStrLn "Errores tras 100 pasos, hasta t=2 s:"
            mostrarErrores 0.02 (errorX2s, errorV2s)

            putStrLn "\nConvergencia hasta t=1 s:"
            mostrarErrores 0.1 erroresGruesos
            mostrarErrores 0.05 erroresMedios
            mostrarErrores 0.025 erroresFinos

            putStrLn "\nResultados:"
            mapM_ mostrarPrueba pruebas

            if all snd pruebas
                then putStrLn "Todas las pruebas de convergencia pasaron."
                else exitFailure

    where
        resultados = do
            estado2s <- avanzarPasos 100 0.02 (Estado 0 0)
            grueso <- avanzarPasos 10 0.1 (Estado 0 0)
            medio <- avanzarPasos 20 0.05 (Estado 0 0)
            fino <- avanzarPasos 40 0.025 (Estado 0 0)
            Right (estado2s, grueso, medio, fino)