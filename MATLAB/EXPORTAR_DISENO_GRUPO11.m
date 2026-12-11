% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: EXPORTAR_DISENO_GRUPO11.m
% Objetivo: Exporta matrices, ganancias y verificaciones numericas completas a Diseno_calculado. Uso: EXPORTAR_DISENO_GRUPO11.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function carpeta=EXPORTAR_DISENO_GRUPO11(P)
% Guarda los valores calculados para estudiar y defender el diseno con sus numeros reales.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin<1,auvSL_comprobarMSS;P=auvSL_parametros;end
% Calcula o asigna ruta donde se conservan los resultados de esta etapa; conserva el orden de operaciones escrito en la expresion.
carpeta=fullfile(fileparts(mfilename('fullpath')),'Diseno_calculado');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~exist(carpeta,'dir'),mkdir(carpeta);end
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L=P.LQRi;
% Calcula o asigna campos separados del protocolo de comunicacion; conserva el orden de operaciones escrito en la expresion.
campos={'Ac','Bc','Ad','Bd','Aa','Ba','Q','R','K','S','polos','xNominal','residuoModeloCompleto'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(campos)
    % Exporta los valores completos de la matriz sin copiar cifras redondeadas del informe.
    writematrix(L.(campos{j}),fullfile(carpeta,[campos{j} '.csv']));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Conserva parametros y registros numericos de esta ejecucion en un MAT.
save(fullfile(carpeta,'Diseno_LQRi.mat'),'P','L');
% Define fid para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fid=fopen(fullfile(carpeta,'Leer_diseno.txt'),'w');
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(fid~=-1,'AUV11:Archivo','No se pudo guardar el resumen del diseno.');
% Define limpieza para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
limpieza=onCleanup(@() fclose(fid)); %#ok<NASGU>
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'UNSA - Sistema de Control Avanzado - Grupo 11 - LQRi de cabeceo\n');
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'Modelo REMUS: %s\n',P.modeloREMUS);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'h=%.17g s; u0=%.17g m/s; w0=%.17g m/s; theta0=%.17g rad\n',P.h,L.uNominal,L.wNominal,L.thetaNominal);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'delta0=%.17g rad; rango controlabilidad=%d\n',L.delta0,L.rangoControlabilidad);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'K=[%.17g %.17g %.17g]\n',L.K);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'Maximo modulo de polos=%.17g; residuo Riccati=%.17g\n',max(abs(L.polos)),L.solverRiccati.residuoRelativo);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'Los CSV contienen matrices SIN REDONDEAR para justificar cada etapa del diseno.\n');
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf(fid,'Se anula qdot en un subsistema congelado; no es un trim completo de seis grados de libertad.\n');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
