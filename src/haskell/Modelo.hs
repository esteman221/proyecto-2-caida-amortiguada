module Modelo
    ( calcularDerivadas
    ) where

import Tipos
    ( Configuracion(..)
    , Derivadas(..)
    )

-- Precondiciones:
--   masa > 0
--   beta >= 0
--   parámetros reales finitos y configuración válida
--
-- La validación se realiza antes de iniciar el cálculo.
-- RK4 comprobará que las pendientes obtenidas sean finitas.
calcularDerivadas
    :: Configuracion
    -> Double
    -> Double
    -> Double
    -> Derivadas
calcularDerivadas configuracion masa beta velocidadActual =
    Derivadas
        { derivadaPosicion = velocidadActual
        , derivadaVelocidad =
            gravedad configuracion
                - (beta / masa) * velocidadActual
        }