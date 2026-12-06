module Tipos
    ( Estado(..)
    , Derivadas(..)
    , DatosEntrada(..)
    , DatosValidados(..)
    , Impacto(..)
    , Simulacion(..)
    , SolucionBeta(..)
    , ErrorCalculo(..)
    , Configuracion(..)
    ) where

-- Distancia descendida y velocidad hacia abajo.
-- Los campos estrictos evitan acumular operaciones pendientes.
data Estado = Estado
    { distancia :: !Double
    , velocidad :: !Double
    } deriving (Show, Eq)

-- Tasas de cambio de distancia y velocidad.
data Derivadas = Derivadas
    { derivadaPosicion :: !Double
    , derivadaVelocidad :: !Double
    } deriving (Show, Eq)

-- Datos recibidos antes de validar sus restricciones.
data DatosEntrada = DatosEntrada
    { masaPersona :: !Double
    , masaEquipo :: !Double
    , alturaEntrada :: !Double
    } deriving (Show, Eq)

-- Datos preparados para el cálculo.
data DatosValidados = DatosValidados
    { masaTotal :: !Double
    , alturaSalto :: !Double
    } deriving (Show, Eq)

-- Tiempo adicional desde el estado anterior al impacto.
data Impacto = Impacto
    { incrementoTiempo :: !Double
    , estadoImpacto :: !Estado
    } deriving (Show, Eq)

-- Resultado de una caída completa.
data Simulacion = Simulacion
    { tiempoCaida :: !Double
    , estadoFinal :: !Estado
    , pasosRealizados :: !Int
    } deriving (Show, Eq)

-- Resultado de la búsqueda automática.
data SolucionBeta = SolucionBeta
    { betaEncontrado :: !Double
    , simulacionFinal :: !Simulacion
    } deriving (Show, Eq)

-- Fallo explícito del cálculo o de sus parámetros.
data ErrorCalculo = ErrorCalculo
    { codigoError :: String
    , mensajeError :: String
    } deriving (Show, Eq)

-- Configuración compartida por las operaciones numéricas.
data Configuracion = Configuracion
    { gravedad :: !Double
    , velocidadObjetivo :: !Double
    , pasoMaximo :: !Double
    , factorEscalaTemporal :: !Double
    , toleranciaTemporal :: !Double
    , toleranciaVelocidad :: !Double
    , maxPasosSimulacion :: !Int
    , maxIteracionesImpacto :: !Int
    , maxDuplicacionesBeta :: !Int
    , maxIteracionesBeta :: !Int
    , tiempoReferenciaBeta :: !Double
    } deriving (Show, Eq)