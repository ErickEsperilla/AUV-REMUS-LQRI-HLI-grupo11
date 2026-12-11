% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_enviarPaso.m
% Objetivo: Envia referencia, estimacion y q de UNA muestra; comprueba y descompone la respuesta del ESP32. Salida D con orden, aportes y tiempos.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function D=auv11_enviarPaso(C,secuencia,thetaDeseado,thetaEstimado,q)
% Devuelve orden y calculos producidos por el microcontrolador, no por MATLAB.
% Calcula o asigna linea del protocolo ASCII que se enviara; conserva el orden de operaciones escrito en la expresion.
mensaje=sprintf('STEP,%u,%u,%.17g,%.17g,%.17g', ...
    C.sesion,uint32(secuencia),thetaDeseado,thetaEstimado,q);
% Define reloj para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
reloj=tic;
% Calcula o asigna linea de respuesta recibida del controlador; conserva el orden de operaciones escrito en la expresion.
[respuesta,intentos,detalle]=auv11_intercambio(C,mensaje,sprintf('OUT,%u,%u,',C.sesion,uint32(secuencia)));
% Define idaVuelta para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
idaVuelta=toc(reloj);
% Calcula o asigna campos separados del protocolo de comunicacion; conserva el orden de operaciones escrito en la expresion.
campos=strsplit(respuesta,',');
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(numel(campos)==14,'AUV11:Protocolo','La respuesta debe contener 14 campos.');
% Define v para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
v=str2double(campos(4:end));
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(all(isfinite(v)) && ismember(v(6),[0 1]),'AUV11:Protocolo','Respuesta numerica invalida.');
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D.delta=v(1);D.bruto=v(2);D.error=v(3);D.xi=v(4);D.xiSiguiente=v(5);D.bloqueo=v(6);
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D.aporteQ=v(7);D.aporteE=v(8);D.aporteI=v(9);D.delta0=v(10);
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D.calculo_us=v(11);D.idaVuelta_s=idaVuelta;
D.envio_s=detalle.envio_s;D.lectura_s=detalle.lectura_s;
D.intentos=intentos; % Cuenta reintentos recuperados.
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D.vector=[D.error D.xi D.aporteQ D.aporteE D.aporteI D.delta0 D.bruto D.delta D.bloqueo];
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
