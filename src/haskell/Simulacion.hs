module Simulacion
    ( simularCaida
    ) where

import Impacto (refinarImpacto)
import RK4 (pasoRK4)
import Tipos
    ( Configuracion(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Impacto(..)
    , Simulacion(..)
    )
import Validacion (esFinito, validarConfiguracion)

-- Selecciona el paso temporal constante para la simulación:
--   h = h_max                    si beta = 0
--   h = min(h_max, c * m / beta) si beta > 0
seleccionarPaso :: Configuracion -> Double -> Double -> Double
seleccionarPaso cfg masa beta
    | beta == 0 = pasoMaximo cfg
    | otherwise = min (pasoMaximo cfg) (factorEscalaTemporal cfg * (masa / beta))

-- Simula la caída completa desde el reposo (x = 0, v = 0, t = 0)
-- para masa total, altura y coeficiente beta dados.
simularCaida
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Either ErrorCalculo Simulacion
simularCaida configuracion masa altura beta = do
    cfg <- validarConfiguracion configuracion

    if not (all esFinito [masa, altura, beta])
        then Left (ErrorCalculo
            "PARAMETRO_NO_FINITO"
            "Masa, altura y beta deben ser reales finitos.")
        else if masa <= 0 || altura <= 0 || beta < 0
            then Left (ErrorCalculo
                "PARAMETRO_INVALIDO"
                "Se requiere masa y altura positivas, y beta no negativo.")
            else
                let h = seleccionarPaso cfg masa beta
                    maxPasos = maxPasosSimulacion cfg
                in if not (esFinito h) || h <= 0
                    then Left (ErrorCalculo
                        "PASO_INVALIDO"
                        "El paso temporal calculado no es finito ni positivo.")
                    else avanzar cfg h maxPasos 0 (Estado 0 0) 0

    where
        avanzar
            :: Configuracion
            -> Double
            -> Int
            -> Double
            -> Estado
            -> Int
            -> Either ErrorCalculo Simulacion
        avanzar cfg h maxPasos tiempo actual pasos
            | pasos >= maxPasos =
                Left (ErrorCalculo
                    "LIMITE_SIMULACION"
                    "Se alcanzo el maximo de pasos permitido en la simulacion.")

            | otherwise = do
                siguiente <- pasoRK4 cfg masa beta h actual
                let pasosNuevos = pasos + 1

                if distancia siguiente < altura
                    then
                        let tiempoNuevo = tiempo + h
                        in if esFinito tiempoNuevo && tiempoNuevo > tiempo
                            then tiempoNuevo `seq` pasosNuevos `seq`
                                avanzar cfg h maxPasos tiempoNuevo siguiente pasosNuevos
                            else Left (ErrorCalculo
                                "ESTANCAMIENTO_TEMPORAL"
                                "El paso temporal no produce avance representable.")
                    else do
                        impacto <- refinarImpacto cfg masa beta altura h actual
                        let tiempoFinal = tiempo + incrementoTiempo impacto
                        if esFinito tiempoFinal && tiempoFinal > tiempo
                            then Right (Simulacion
                                { tiempoCaida = tiempoFinal
                                , estadoFinal = estadoImpacto impacto
                                , pasosRealizados = pasosNuevos
                                })
                            else Left (ErrorCalculo
                                "ESTANCAMIENTO_TEMPORAL"
                                "El refinamiento del impacto no produce avance temporal.")
