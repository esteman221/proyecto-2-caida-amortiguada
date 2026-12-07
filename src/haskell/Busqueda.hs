module Busqueda
    ( buscarBeta
    ) where

import Simulacion (simularCaida)
import Tipos
    ( Configuracion(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Simulacion(..)
    , SolucionBeta(..)
    )
import Validacion (esFinito, validarConfiguracion)

-- Busca automáticamente el coeficiente de resistencia beta que produce
-- la velocidad de aterrizaje objetivo definida en la configuración.
buscarBeta
    :: Configuracion
    -> Double
    -> Double
    -> Either ErrorCalculo SolucionBeta
buscarBeta configuracion masa altura = do
    cfg <- validarConfiguracion configuracion
    let vObj = velocidadObjetivo cfg
        g = gravedad cfg
        tolV = toleranciaVelocidad cfg

    if vObj <= 0
        then Left (ErrorCalculo
            "PARAMETRO_INVALIDO"
            "La velocidad objetivo debe ser positiva.")
        else if not (all esFinito [masa, altura])
            then Left (ErrorCalculo
                "PARAMETRO_NO_FINITO"
                "La masa total y la altura deben ser reales finitos.")
            else if masa <= 0 || altura <= 0
                then Left (ErrorCalculo
                    "PARAMETRO_INVALIDO"
                    "La masa total y la altura deben ser positivas.")
                else
                    let vLibre = sqrt (2 * g * altura)
                    in if not (esFinito vLibre)
                        then Left (ErrorCalculo
                            "PARAMETRO_NO_FINITO"
                            "La velocidad de caida libre excede el rango finito.")
                        else if vObj > vLibre + tolV
                            then Left (ErrorCalculo
                                "OBJETIVO_INALCANZABLE"
                                "La velocidad objetivo supera la velocidad de caida libre para esa altura.")
                            else if abs (vObj - vLibre) <= tolV
                                then evaluarBetaCero cfg vObj tolV
                                else iniciarIntervalo cfg vObj tolV

    where
        -- Caso límite en el que el objetivo coincide con la caída libre.
        evaluarBetaCero
            :: Configuracion
            -> Double
            -> Double
            -> Either ErrorCalculo SolucionBeta
        evaluarBetaCero cfg vObj tolV = do
            sim <- simularCaida cfg masa altura 0
            let vImp = velocidad (estadoFinal sim)
            if abs (vImp - vObj) <= tolV
                then Right (SolucionBeta
                    { betaEncontrado = 0
                    , simulacionFinal = sim
                    })
                else Left (ErrorCalculo
                    "OBJETIVO_INALCANZABLE"
                    "Ni siquiera sin resistencia del aire se alcanza la velocidad objetivo.")

        -- Inicia el acotamiento con beta_inf = 0 y beta_sup = m / t_ref.
        iniciarIntervalo
            :: Configuracion
            -> Double
            -> Double
            -> Either ErrorCalculo SolucionBeta
        iniciarIntervalo cfg vObj tolV =
            let betaSupInicial = masa / tiempoReferenciaBeta cfg
                maxDup = maxDuplicacionesBeta cfg
                maxIter = maxIteracionesBeta cfg
            in if not (esFinito betaSupInicial) || betaSupInicial <= 0
                then Left (ErrorCalculo
                    "INTERVALO_BETA_NO_ENCONTRADO"
                    "No se pudo construir un limite superior inicial valido para beta.")
                else acotarBeta cfg vObj tolV maxDup maxIter betaSupInicial 0

        -- Duplica beta_sup hasta obtener v_impacto < v_objetivo o cumplir tolerancia.
        acotarBeta
            :: Configuracion
            -> Double
            -> Double
            -> Int
            -> Int
            -> Double
            -> Int
            -> Either ErrorCalculo SolucionBeta
        acotarBeta cfg vObj tolV maxDup maxIter betaSup duplicaciones = do
            sim <- simularCaida cfg masa altura betaSup
            let vImp = velocidad (estadoFinal sim)

            if abs (vImp - vObj) <= tolV
                then Right (SolucionBeta
                    { betaEncontrado = betaSup
                    , simulacionFinal = sim
                    })
                else if vImp < vObj
                    then bisecarBeta cfg vObj tolV maxIter 0 betaSup 0
                    else if duplicaciones >= maxDup
                        then Left (ErrorCalculo
                            "INTERVALO_BETA_NO_ENCONTRADO"
                            "Se alcanzo el maximo de duplicaciones sin acotar beta.")
                        else
                            let siguienteSup = 2 * betaSup
                                siguienteDup = duplicaciones + 1
                            in if not (esFinito siguienteSup)
                                then Left (ErrorCalculo
                                    "INTERVALO_BETA_NO_ENCONTRADO"
                                    "El limite superior de beta excede el rango finito.")
                                else siguienteDup `seq`
                                    acotarBeta cfg vObj tolV maxDup maxIter siguienteSup siguienteDup

        -- Bisección sobre [inf, sup] ejecutando una simulación desde el reposo por candidato.
        bisecarBeta
            :: Configuracion
            -> Double
            -> Double
            -> Int
            -> Double
            -> Double
            -> Int
            -> Either ErrorCalculo SolucionBeta
        bisecarBeta cfg vObj tolV maxIter inf sup iteraciones
            | iteraciones >= maxIter =
                Left (ErrorCalculo
                    "LIMITE_BETA"
                    "Se alcanzo el limite de iteraciones en la busqueda de beta.")

            | medio == inf || medio == sup =
                Left (ErrorCalculo
                    "ESTANCAMIENTO_BETA"
                    "La precision numerica impide reducir el intervalo de beta.")

            | otherwise = do
                sim <- simularCaida cfg masa altura medio
                let vImp = velocidad (estadoFinal sim)
                    siguienteIter = iteraciones + 1

                if abs (vImp - vObj) <= tolV
                    then Right (SolucionBeta
                        { betaEncontrado = medio
                        , simulacionFinal = sim
                        })
                    else if vImp > vObj
                        then siguienteIter `seq`
                            bisecarBeta cfg vObj tolV maxIter medio sup siguienteIter
                        else siguienteIter `seq`
                            bisecarBeta cfg vObj tolV maxIter inf medio siguienteIter

            where
                medio = inf + (sup - inf) / 2
