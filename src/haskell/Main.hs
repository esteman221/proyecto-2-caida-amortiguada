module Main (main) where

import Busqueda (buscarBeta)
import Configuracion (configuracionPredeterminada)
import EntradaSalida (leerDatos, mostrarError, mostrarResultados)
import System.Exit (exitFailure, exitSuccess)
import Tipos (DatosValidados(..))
import Validacion (validarDatos)

-- Punto de entrada del programa completo en Haskell:
-- lee las entradas, las valida, ejecuta la búsqueda de beta
-- y presenta el resultado o el motivo del fallo.
main :: IO ()
main = do
    let cfg = configuracionPredeterminada
    lectura <- leerDatos

    let resultado = do
            entrada <- lectura
            validados <- validarDatos entrada
            buscarBeta cfg (masaTotal validados) (alturaSalto validados)

    case resultado of
        Right solucion -> do
            mostrarResultados solucion
            exitSuccess

        Left problema -> do
            mostrarError problema
            exitFailure
