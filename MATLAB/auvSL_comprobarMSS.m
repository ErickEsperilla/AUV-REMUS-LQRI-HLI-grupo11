% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_comprobarMSS.m
% Objetivo: Agrega el subconjunto MSS incluido al path y comprueba funciones necesarias. Conserva el modelo REMUS original del equipo.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auvSL_comprobarMSS
% Localiza la copia MSS del equipo sin descargar ni cambiar su modelo.
% Calcula o asigna carpeta que contiene este archivo del proyecto; conserva el orden de operaciones escrito en la expresion.
base=fileparts(mfilename('fullpath'));
% Permite que MATLAB encuentre los archivos del proyecto o auxiliares MSS.
addpath(base);
% Define necesarias para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
necesarias={'remus100','rk4','refModel','integralSMCheading'};
% Define incluido para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
incluido=fullfile(base,'MSS_incluido');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if exist(fullfile(incluido,'CRAFT','AUV','models','remus100.m'),'file')==2
    % Version autocontenida: precedencia sobre otras copias MSS en el path.
    % Permite que MATLAB encuentre los archivos del proyecto o auxiliares MSS.
    addpath(genpath(incluido),'-begin');
    % Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
    for j=1:numel(necesarias)
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(~isempty(which(necesarias{j})),'AUV:MSS','Falta %s en el paquete.',necesarias{j});
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Finaliza esta funcion porque el caso indicado ya fue atendido.
    return
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Define candidatas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
candidatas={base,fullfile(base,'MSS'),fileparts(base)};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(candidatas)
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if exist(fullfile(candidatas{j},'mssPath.m'),'file')==2
        % Permite que MATLAB encuentre los archivos del proyecto o auxiliares MSS.
        addpath(genpath(candidatas{j}));
        % Finaliza el bucle al cumplirse su condicion de terminacion.
        break
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if any(cellfun(@(f) isempty(which(f)),necesarias))
    % Calcula o asigna ruta donde se conservan los resultados de esta etapa; conserva el orden de operaciones escrito en la expresion.
    carpeta=uigetdir(base,'Selecciona la carpeta MSS completa usada en el proyecto');
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(~isequal(carpeta,0),'AUV:MSS','Selecciona MSS para ejecutar el modelo.');
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(exist(fullfile(carpeta,'mssPath.m'),'file')==2, ...
        'AUV:MSS','La carpeta debe contener mssPath.m.');
    % Permite que MATLAB encuentre los archivos del proyecto o auxiliares MSS.
    addpath(genpath(carpeta));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(necesarias)
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(~isempty(which(necesarias{j})),'AUV:MSS','No se encuentra %s.',necesarias{j});
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
