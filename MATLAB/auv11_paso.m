% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_paso.m
% Objetivo: Referencia aritmetica de una muestra LQRi. Entradas: referencia y estimacion [rad], q [rad/s], xi [rad*s], parametros. Salidas: diagnostico y xi siguiente.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function [D,xiSiguiente]=auv11_paso(thetaDeseado,thetaEstimado,q,xi,P)
% Referencia aritmetica de una muestra. Igual orden de memoria que el firmware.
% D: [error, xi_actual, aporte_q, aporte_e, aporte_I, delta0, bruto, limitado, bloqueo].
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(all(isfinite([thetaDeseado thetaEstimado q xi])),'AUV11:Entrada','Entrada no finita.');
% Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
e=atan2(sin(thetaEstimado-thetaDeseado),cos(thetaEstimado-thetaDeseado));
% Calcula o asigna aporte de la velocidad angular a la orden, en rad; conserva el orden de operaciones escrito en la expresion.
aq=-P.LQRi.K(1)*q;
% Calcula o asigna aporte del error a la orden, en rad; conserva el orden de operaciones escrito en la expresion.
ae=-P.LQRi.K(2)*e;
% Calcula o asigna aporte de la integral a la orden, en rad; conserva el orden de operaciones escrito en la expresion.
ai=-P.LQRi.K(3)*xi;
% Calcula o asigna orden de planos antes de limitar, en rad; conserva el orden de operaciones escrito en la expresion.
bruto=P.LQRi.delta0+aq+ae+ai;
% Calcula o asigna orden fisica limitada de planos, en rad; conserva el orden de operaciones escrito en la expresion.
limitado=max(-P.limiteTimones,min(P.limiteTimones,bruto));
% Calcula o asigna sentido en que la acumulacion integral cambiaria la orden; conserva el orden de operaciones escrito en la expresion.
direccion=-P.LQRi.K(3)*e;
% Calcula o asigna condicion logica que impide acumular mas hacia la saturacion; conserva el orden de operaciones escrito en la expresion.
bloqueo=(bruto>P.limiteTimones && direccion>0)||(bruto<-P.limiteTimones && direccion<0);
% Calcula o asigna integral que se usara en la muestra siguiente, en rad*s; conserva el orden de operaciones escrito en la expresion.
xiSiguiente=xi;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~bloqueo
    % Calcula o asigna integral que se usara en la muestra siguiente, en rad*s; conserva el orden de operaciones escrito en la expresion.
    xiSiguiente=xi+P.h*e;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D=[e xi aq ae ai P.LQRi.delta0 bruto limitado double(bloqueo)];
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
