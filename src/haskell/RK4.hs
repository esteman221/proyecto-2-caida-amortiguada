module RK4
    ( pasoRK4
    ) where

import Modelo (calcularDerivadas)
import Tipos
    ( Configuracion(..)
    , Derivadas(..)
    , ErrorCalculo(..)
    , Estado(..)
    )

-- Avanza un estado durante h segundos.
-- Devuelve Left si los parámetros o el resultado son inválidos.
pasoRK4
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Estado
    -> Either ErrorCalculo Estado
pasoRK4 configuracion masa beta h actual
    | not (all esFinito parametros) =
        fallo "PARAMETRO_NO_FINITO"
            "Los parametros de RK4 deben ser finitos."

    | masa <= 0 || beta < 0 || h <= 0 || gravedad configuracion <= 0 =
        fallo "PARAMETRO_INVALIDO"
            "Se requiere masa, gravedad y paso positivos; beta no negativo."

    | not (all esFinito pendientes) =
        fallo "DERIVADA_NO_FINITA"
            "Se produjo una pendiente no finita durante RK4."

    | not (all esFinito [distancia siguiente, velocidad siguiente]) =
        fallo "ESTADO_NO_FINITO"
            "El estado calculado por RK4 no es finito."

    | otherwise =
        Right siguiente

    where
        parametros =
            [ masa
            , beta
            , h
            , gravedad configuracion
            , distancia actual
            , velocidad actual
            ]

        -- Primera pendiente: inicio del intervalo.
        k1 = calcularDerivadas configuracion masa beta
            (velocidad actual)

        -- Segunda pendiente: primera estimación a mitad del intervalo.
        v2 = velocidad actual + (h / 2) * derivadaVelocidad k1
        k2 = calcularDerivadas configuracion masa beta v2

        -- Tercera pendiente: segunda estimación a mitad del intervalo.
        v3 = velocidad actual + (h / 2) * derivadaVelocidad k2
        k3 = calcularDerivadas configuracion masa beta v3

        -- Cuarta pendiente: estimación al final del intervalo.
        v4 = velocidad actual + h * derivadaVelocidad k3
        k4 = calcularDerivadas configuracion masa beta v4

        pendientes =
            [ derivadaPosicion k1, derivadaVelocidad k1
            , derivadaPosicion k2, derivadaVelocidad k2
            , derivadaPosicion k3, derivadaVelocidad k3
            , derivadaPosicion k4, derivadaVelocidad k4
            ]

        siguiente = Estado
            { distancia =
                distancia actual + (h / 6) *
                    ( derivadaPosicion k1
                    + 2 * derivadaPosicion k2
                    + 2 * derivadaPosicion k3
                    + derivadaPosicion k4
                    )

            , velocidad =
                velocidad actual + (h / 6) *
                    ( derivadaVelocidad k1
                    + 2 * derivadaVelocidad k2
                    + 2 * derivadaVelocidad k3
                    + derivadaVelocidad k4
                    )
            }

-- Funciones auxiliares privadas del módulo.
esFinito :: Double -> Bool
esFinito valor =
    not (isNaN valor || isInfinite valor)

fallo :: String -> String -> Either ErrorCalculo Estado
fallo codigo mensaje =
    Left (ErrorCalculo codigo mensaje)