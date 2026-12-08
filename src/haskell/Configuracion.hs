module Configuracion
    ( configuracionPredeterminada
    ) where

import Tipos (Configuracion(..))

-- Configuración numérica predeterminada acordada en docs/IMPLEMENTACION.md §10.
configuracionPredeterminada :: Configuracion
configuracionPredeterminada = Configuracion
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
