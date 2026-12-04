module Impacto
    ( refinarImpacto
    ) where

import RK4 (pasoRK4)
import Tipos
    ( Configuracion(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Impacto(..)
    )

-- Localiza el impacto dentro de un paso de duración h.
--
-- El estado previo debe estar antes del suelo.
-- Un paso completo debe alcanzar o superar la altura.
--
-- incrementoTiempo es relativo al estado previo,
-- no al comienzo de la caída completa.
refinarImpacto
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Double
    -> Estado
    -> Either ErrorCalculo Impacto
refinarImpacto configuracion masa beta altura h previo
    | not (all esFinito parametros) =
        fallo "PARAMETRO_NO_FINITO"
            "Los parametros del refinamiento deben ser finitos."

    | altura <= 0 || h <= 0 || tolerancia <= 0 || limite <= 0 =
        fallo "PARAMETRO_INVALIDO"
            "Altura, paso, tolerancia y limite deben ser positivos."

    | distancia previo >= altura =
        fallo "INTERVALO_IMPACTO_INVALIDO"
            "El estado previo debe estar antes del suelo."

    | otherwise = do
        extremo <- pasoRK4 configuracion masa beta h previo

        if distancia extremo < altura
            then fallo "INTERVALO_IMPACTO_INVALIDO"
                "El paso completo no alcanza el suelo."
            else bisecar 0 h 0

    where
        tolerancia = toleranciaTemporal configuracion
        limite = maxIteracionesImpacto configuracion

        parametros =
            [ masa
            , beta
            , altura
            , h
            , gravedad configuracion
            , tolerancia
            , distancia previo
            , velocidad previo
            ]

        bisecar :: Double -> Double -> Int -> Either ErrorCalculo Impacto
        bisecar inferior superior iteraciones
            | superior - inferior <= tolerancia = do
                final <- pasoRK4 configuracion masa beta medio previo

                Right (Impacto
                    { incrementoTiempo = medio
                    , estadoImpacto = final
                    })

            | iteraciones >= limite =
                fallo "LIMITE_IMPACTO"
                    "Se alcanzo el limite de iteraciones del impacto."

            | medio == inferior || medio == superior =
                fallo "ESTANCAMIENTO_IMPACTO"
                    "La precision numerica impide reducir el intervalo."

            | otherwise = do
                candidato <- pasoRK4 configuracion masa beta medio previo

                if distancia candidato < altura
                    then bisecar medio superior (iteraciones + 1)
                    else bisecar inferior medio (iteraciones + 1)

            where
                medio = inferior + (superior - inferior) / 2

esFinito :: Double -> Bool
esFinito valor =
    not (isNaN valor || isInfinite valor)

fallo :: String -> String -> Either ErrorCalculo Impacto
fallo codigo mensaje =
    Left (ErrorCalculo codigo mensaje)