% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_cerrar.m
% Objetivo: Intenta cerrar el ensayo remoto y libera el puerto serial incluso despues de un fallo de comunicacion.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auv11_cerrar(C)
% Cierra la sesion incluso si la prueba se interrumpe por una excepcion.
% Inicia una operacion que puede fallar para poder conservar datos o liberar recursos.
try
    % Envia una solicitud ASCII completa y su terminador LF al controlador.
    writeline(C.puerto,sprintf('STOP,%u',C.sesion));
% Recupera el error de la operacion anterior y aplica el tratamiento indicado.
catch
    % Puede haberse desconectado el cable; aun asi se libera el objeto local.
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Libera el puerto u objeto grafico indicado.
delete(C.puerto);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
