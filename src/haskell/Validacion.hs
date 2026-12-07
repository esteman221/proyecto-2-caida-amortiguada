module Validacion
    ( validarDatos
    , validarConfiguracion
    , esFinito
    ) where

import Tipos
    ( Configuracion(..)
    , DatosEntrada(..)
    , DatosValidados(..)
    , ErrorCalculo(..)
    )

-- Comprueba si un número real en punto flotante es finito (ni NaN ni infinito).
esFinito :: Double -> Bool
esFinito valor =
    not (isNaN valor || isInfinite valor)

-- Validación pura de los datos de entrada del usuario.
validarDatos :: DatosEntrada -> Either ErrorCalculo DatosValidados
validarDatos entrada
    | not (all esFinito [mPersona, mEquipo, altura]) =
        Left (ErrorCalculo
            "PARAMETRO_NO_FINITO"
            "Las masas y la altura deben ser numeros reales finitos.")

    | mPersona <= 0 =
        Left (ErrorCalculo
            "MASA_PERSONA_INVALIDA"
            "La masa de la persona debe ser mayor que cero.")

    | mEquipo < 0 =
        Left (ErrorCalculo
            "MASA_EQUIPO_INVALIDA"
            "La masa del equipo no puede ser negativa.")

    | altura <= 0 =
        Left (ErrorCalculo
            "ALTURA_INVALIDA"
            "La altura del salto debe ser mayor que cero.")

    | not (esFinito total) =
        Left (ErrorCalculo
            "PARAMETRO_NO_FINITO"
            "La masa total excede el rango finito representable.")

    | otherwise =
        Right (DatosValidados
            { masaTotal = total
            , alturaSalto = altura
            })

    where
        mPersona = masaPersona entrada
        mEquipo = masaEquipo entrada
        altura = alturaEntrada entrada
        total = mPersona + mEquipo

-- Comprueba que la configuración tenga reales finitos, valores positivos
-- donde corresponde y límites enteros positivos.
validarConfiguracion :: Configuracion -> Either ErrorCalculo Configuracion
validarConfiguracion cfg
    | not (all esFinito reales) =
        Left (ErrorCalculo
            "PARAMETRO_NO_FINITO"
            "Los parametros reales de configuracion deben ser finitos.")

    | gravedad cfg <= 0
        || pasoMaximo cfg <= 0
        || factorEscalaTemporal cfg <= 0
        || toleranciaTemporal cfg <= 0
        || toleranciaVelocidad cfg <= 0
        || tiempoReferenciaBeta cfg <= 0
        || maxPasosSimulacion cfg <= 0
        || maxIteracionesImpacto cfg <= 0
        || maxDuplicacionesBeta cfg <= 0
        || maxIteracionesBeta cfg <= 0 =
        Left (ErrorCalculo
            "PARAMETRO_INVALIDO"
            "La configuracion contiene valores no positivos o limites invalidos.")

    | otherwise =
        Right cfg

    where
        reales =
            [ gravedad cfg
            , velocidadObjetivo cfg
            , pasoMaximo cfg
            , factorEscalaTemporal cfg
            , toleranciaTemporal cfg
            , toleranciaVelocidad cfg
            , tiempoReferenciaBeta cfg
            ]
