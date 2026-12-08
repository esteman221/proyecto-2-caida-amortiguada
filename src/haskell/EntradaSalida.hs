module EntradaSalida
    ( analizarNumero
    , leerDatos
    , leerDatosDesde
    , mostrarResultados
    , mostrarError
    ) where

import Data.Char (isDigit, isSpace)
import Numeric (showFFloat)
import System.IO (Handle, hFlush, hGetLine, hIsEOF, hPutStrLn, stderr, stdin, stdout)
import Text.Read (readMaybe)
import Tipos
    ( DatosEntrada(..)
    , ErrorCalculo(..)
    , Estado(..)
    , Simulacion(..)
    , SolucionBeta(..)
    )
import Validacion (esFinito)

-- Elimina espacios en blanco al inicio y al final de una cadena.
recortarEspacios :: String -> String
recortarEspacios =
    reverse . dropWhile isSpace . reverse . dropWhile isSpace

-- Normaliza una cadena numérica estrictamente válida al formato aceptado por Read Double:
--   ^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][+-]?[0-9]+)?$
-- Devuelve Nothing si la cadena no cumple la gramática estricta.
normalizarNumero :: String -> Maybe String
normalizarNumero texto = do
    let (signo, sinSigno) = case texto of
            ('+':resto) -> ("", resto)
            ('-':resto) -> ("-", resto)
            _           -> ("", texto)

    (mantisaNorm, restoTrasMantisa) <- analizarMantisa sinSigno
    expNorm <- analizarExponente restoTrasMantisa
    Just (signo ++ mantisaNorm ++ expNorm)

    where
        analizarMantisa :: String -> Maybe (String, String)
        analizarMantisa s =
            let (enteros, resto1) = span isDigit s
            in case resto1 of
                ('.':resto2) ->
                    let (fraccion, resto3) = span isDigit resto2
                    in if null enteros && null fraccion
                        then Nothing
                        else
                            let entNorm = if null enteros then "0" else enteros
                                fracNorm = if null fraccion then "0" else fraccion
                            in Just (entNorm ++ "." ++ fracNorm, resto3)
                _ ->
                    if null enteros
                        then Nothing
                        else Just (enteros, resto1)

        analizarExponente :: String -> Maybe String
        analizarExponente "" = Just ""
        analizarExponente (c:resto)
            | c == 'e' || c == 'E' =
                let (signoExp, restoSigno) = case resto of
                        ('+':r) -> ("", r)
                        ('-':r) -> ("-", r)
                        _       -> ("", resto)
                    (digitosExp, sobrante) = span isDigit restoSigno
                in if null digitosExp || not (null sobrante)
                    then Nothing
                    else Just ("e" ++ signoExp ++ digitosExp)
            | otherwise = Nothing

-- Convierte una línea de texto en un Double finito o devuelve ErrorCalculo.
-- Rechaza entradas vacías, fracciones (1/2), complejos, inf/nan y texto adicional.
analizarNumero :: String -> String -> Either ErrorCalculo Double
analizarNumero texto nombreCampo
    | null limpio =
        Left (ErrorCalculo
            "ERROR_LECTURA"
            ("Entrada vacia para " ++ nombreCampo ++ "."))

    | otherwise =
        case normalizarNumero limpio of
            Nothing ->
                Left (ErrorCalculo
                    "ERROR_LECTURA"
                    ("Formato numerico invalido para " ++ nombreCampo
                        ++ ": \"" ++ limpio ++ "\"."))

            Just normalizado ->
                case readMaybe normalizado :: Maybe Double of
                    Nothing ->
                        Left (ErrorCalculo
                            "ERROR_LECTURA"
                            ("No se pudo interpretar " ++ nombreCampo ++ "."))

                    Just valor ->
                        if esFinito valor
                            then Right valor
                            else Left (ErrorCalculo
                                "PARAMETRO_NO_FINITO"
                                ("El valor de " ++ nombreCampo ++ " no es finito."))

    where
        limpio = recortarEspacios texto

-- Lee una línea desde un Handle mostrando un indicador opcional.
leerLineaCampo
    :: Handle
    -> Maybe String
    -> String
    -> IO (Either ErrorCalculo Double)
leerLineaCampo handle mensaje nombreCampo = do
    case mensaje of
        Just texto -> do
            putStr texto
            hFlush stdout
        Nothing ->
            return ()

    fin <- hIsEOF handle
    if fin
        then return (Left (ErrorCalculo
            "ERROR_LECTURA"
            ("Fin de entrada prematuro al leer " ++ nombreCampo ++ ".")))
        else do
            linea <- hGetLine handle
            return (analizarNumero linea nombreCampo)

-- Lee los tres datos de entrada desde un Handle específico.
leerDatosDesde :: Handle -> Bool -> IO (Either ErrorCalculo DatosEntrada)
leerDatosDesde handle mostrarIndicadores = do
    resPersona <- leerLineaCampo handle
        (if mostrarIndicadores then Just "Masa del paracaidista (kg): " else Nothing)
        "la masa del paracaidista"
    case resPersona of
        Left err -> return (Left err)
        Right mPersona -> do
            resEquipo <- leerLineaCampo handle
                (if mostrarIndicadores then Just "Masa del equipo (kg): " else Nothing)
                "la masa del equipo"
            case resEquipo of
                Left err -> return (Left err)
                Right mEquipo -> do
                    resAltura <- leerLineaCampo handle
                        (if mostrarIndicadores then Just "Altura del salto (m): " else Nothing)
                        "la altura del salto"
                    case resAltura of
                        Left err -> return (Left err)
                        Right altura ->
                            return (Right (DatosEntrada
                                { masaPersona = mPersona
                                , masaEquipo = mEquipo
                                , alturaEntrada = altura
                                }))

-- Lee los tres datos desde la entrada estándar mostrando indicadores.
leerDatos :: IO (Either ErrorCalculo DatosEntrada)
leerDatos = leerDatosDesde stdin True

formatear9 :: Double -> String
formatear9 valor = showFFloat (Just 9) valor ""

-- Presenta los resultados exitosos con nueve cifras después del punto decimal.
mostrarResultados :: SolucionBeta -> IO ()
mostrarResultados solucion = do
    let beta = betaEncontrado solucion
        sim = simulacionFinal solucion
        tiempo = tiempoCaida sim
        est = estadoFinal sim
        dist = distancia est
        velMs = velocidad est
        velKmh = 3.6 * velMs
        pasos = pasosRealizados sim

    putStrLn ""
    putStrLn "Resultados de la simulacion:"
    putStrLn ("  Coeficiente beta:      " ++ formatear9 beta ++ " kg/s")
    putStrLn ("  Tiempo de caida:       " ++ formatear9 tiempo ++ " s")
    putStrLn ("  Distancia descendida:  " ++ formatear9 dist ++ " m")
    putStrLn ("  Velocidad de impacto:  " ++ formatear9 velMs ++ " m/s")
    putStrLn ("  Velocidad de impacto:  " ++ formatear9 velKmh ++ " km/h")
    putStrLn ("  Pasos de integracion:  " ++ show pasos)

-- Presenta un fallo explícito en la salida de error estándar.
mostrarError :: ErrorCalculo -> IO ()
mostrarError err =
    hPutStrLn stderr
        ("Error [" ++ codigoError err ++ "]: " ++ mensajeError err)
