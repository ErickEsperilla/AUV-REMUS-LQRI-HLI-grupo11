% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA - INGENIERIA ELECTRONICA
% Sistema de Control Avanzado. Grupo 11, 2026-B.
% Archivo de INICIO: abrir en el Editor y pulsar RUN, sin escribir comandos.
% Colocar junto a EJECUTAR_TIF_HIL.m, en la carpeta MATLAB de la revision 1.1.
% Es un SCRIPT: las funciones locales se definen despues de las instrucciones.
% Solo organiza llamadas a los algoritmos del proyecto; no cambia K, h ni planta.

carpetaInicioTIF = fileparts(mfilename('fullpath')); % Ubica este archivo.
addpath(carpetaInicioTIF,'-begin'); % Prioriza la entrega donde esta el lanzador.
iniciarConRunTIF(carpetaInicioTIF); % Abre el menu y realiza la opcion seleccionada.

function iniciarConRunTIF(base)
% Aisla variables auxiliares para no borrar las pruebas anteriores del Workspace.
opciones = { ...
    'HIL con ESP32 y luego reproduccion 3D (recomendado)', ...
    'Validacion completa: prueba USB, HIL y reproduccion 3D', ...
    'Solo prueba USB: ESP32 frente a MATLAB', ...
    'HIL con animacion 3D simultanea (mayor costo temporal)', ...
    'Abrir bloques de Simulink del avance (control en PC)', ...
    'Reproducir un registro HIL guardado (sin placa)'};
[op,aceptado] = listdlg('Name','TIF AUV - Inicio con Run', ...
    'PromptString',{'Selecciona la actividad y pulsa Aceptar.', ...
    'Para HIL: firmware 1.1 cargado, ESP32 conectada y monitor serie cerrado.'}, ...
    'ListString',opciones,'SelectionMode','single','InitialValue',1, ...
    'ListSize',[600 160]);
if ~aceptado,return;end % Cancelar no abre el puerto ni ejecuta un ensayo.

try
    if op<=4
        prepararDependenciasTIF(base); % Planta externa necesaria para calcular K.
        puerto = elegirPuertoTIF; % Seleccion por ventana, sin escribir COM8.
        if isempty(puerto),return;end
    elseif op==5
        prepararDependenciasTIF(base); % Simulink tambien utiliza la planta MSS.
    end

    switch op
        case {1,2}
            if op==2
                fprintf('\nPRUEBA USB: entradas artificiales, no trayectoria del AUV.\n');
                rUSB = PRUEBA_LQRI_USB(puerto); % Esta funcion exige Coincide=true.
                assignin('base','rUSB_Run',rUSB); % Conserva resultados para consulta.
            end
            fprintf('\nHIL: ESP32 calcula cabeceo; MATLAB simula REMUS y actuadores.\n');
            rHIL = EJECUTAR_TIF_HIL(puerto,'Animacion',false); % Mismo h de 50 ms.
            assignin('base','rHIL_Run',rHIL); % No borra rHIL11_A/B/C ni sus carpetas.
            mostrarResumenTIF(rHIL); % Presenta equivalencia y tiempos por separado.
            if rHIL.HIL.completo && ~isempty(rHIL.HIL.t)
                fprintf('\nREPRODUCCION POSTERIOR: no se vuelve a ejecutar la placa.\n');
                fprintf('Usa Pausa, velocidad y barra. Cierra la vista al terminar.\n');
                REPRODUCIR_HIL_3D(rHIL); % La funcion HIL ya libero el puerto.
            end
        case 3
            fprintf('\nPRUEBA USB: se verifica aritmetica y anti-windup.\n');
            rUSB = PRUEBA_LQRI_USB(puerto);
            assignin('base','rUSB_Run',rUSB);disp(table2struct(rUSB.resumen));
        case 4
            fprintf('\nHIL con dibujo simultaneo: revisar costo y plazos al finalizar.\n');
            rHIL = EJECUTAR_TIF_HIL(puerto,'Animacion',true,'FPS3D',2);
            assignin('base','rHIL_Run',rHIL);mostrarResumenTIF(rHIL);
        case 5
            assert(~isempty(ver('simulink')) && license('test','Simulink'), ...
                'AUV11:Simulink','Esta actividad necesita Simulink instalado y habilitado.');
            P = auvSL_parametros; % Parametros usados por los modelos del avance.
            modelo = CREAR_CONTROL_LQRI_DETALLADO(P); % Genera el control separado.
            open_system(modelo); % Deja visible el controlador para su explicacion.
            rModelo = INICIAR_SIMULINK_AUV('abrir'); % Genera/abre el tanque completo.
            assignin('base','modeloSimulink_Run',rModelo);
            fprintf('\nBloques abiertos. Pulsa Run en el modelo para simular en PC.\n');
            fprintf('Esta opcion no ejecuta el controlador en la ESP32.\n');
        case 6
            fprintf('\nSelecciona REMUS_HIL_FINAL.mat de un ensayo anterior.\n');
            REPRODUCIR_HIL_3D; % Abre el selector de registro; no necesita ESP32.
    end
catch causa
    % Las funciones de ensayo liberan su puerto con onCleanup incluso ante error.
    % Conserva el error real en consola: el menu no lo oculta ni fabrica resultados.
    errordlg(sprintf('%s\n\n%s',causa.identifier,causa.message), ...
        'No se completo la actividad del TIF');
    rethrow(causa);
end
end

function puerto = elegirPuertoTIF
% Obtiene puertos disponibles; una ventana permite seleccionar el de la placa.
puerto='';puertos=serialportlist('available');
if isempty(puertos)
    errordlg(['No hay puertos disponibles. Conecta la ESP32 con un cable de datos ' ...
        'y cierra el monitor serie de Arduino. Luego vuelve a pulsar Run.'], ...
        'Puerto de la ESP32');return
end
predeterminado=find(strcmpi(puertos,'COM8'),1); % Recuerda el puerto del ensayo.
if isempty(predeterminado),predeterminado=1;end % No supone que COM8 siempre existe.
[j,ok]=listdlg('Name','Puerto de la ESP32', ...
    'PromptString',{'Selecciona el puerto de la ESP32.', ...
    'Usar el firmware 1.1 a 460800 baud. Cerrar el monitor serie de Arduino.'}, ...
    'SelectionMode','single','ListString',cellstr(puertos), ...
    'InitialValue',predeterminado,'ListSize',[460 130]);
if ok,puerto=char(puertos(j));end % La prueba recibe el puerto elegido, sin hardcode.
end

function prepararDependenciasTIF(base)
% Reutiliza MSS local o ya configurado; no copia codigo externo al repositorio.
necesarias={'remus100','rk4','refModel','integralSMCheading'};
local=fullfile(base,'MSS_incluido');
if isfolder(local)
    addpath(genpath(local),'-begin'); % Es la carpeta de la entrega ya probada.
elseif any(cellfun(@(n) isempty(which(n)),necesarias))
    elegida=uigetdir(base, ...
        'Selecciona MSS_incluido de la revision 1.1 ya probada, o tu carpeta MSS');
    if isequal(elegida,0)
        error('AUV11:Dependencia','Se necesita el MSS del avance para ejecutar esta actividad.');
    end
    addpath(genpath(elegida),'-begin'); % Solo agrega la dependencia al path local.
end
addpath(base,'-begin'); % Mantiene prioridad de los scripts propios del proyecto.
for j=1:numel(necesarias)
    assert(~isempty(which(necesarias{j})),'AUV11:Dependencia', ...
        'La carpeta seleccionada no proporciona %s.',necesarias{j});
end
auvSL_comprobarMSS; % Conserva las comprobaciones del inicializador del proyecto.
end

function mostrarResumenTIF(R)
% No confunde una animacion correcta con aprobacion de la temporizacion.
disp(table2struct(R.metricas)); % Una tabla no se transpone con apostrofo.
if isfield(R,'perfil'),disp(R.perfil);end
fprintf('\nArchivos del ensayo: %s\n',R.carpeta);
if R.metricas.Equivalencia_aprobada
    fprintf('Equivalencia numerica: APROBADA para este ensayo.\n');
else
    fprintf('Equivalencia numerica: NO APROBADA; revisar registros.\n');
end
if R.metricas.Plazos_cumplidos
    fprintf('Plazos: cumplidos en esta ejecucion; no demuestra tiempo real duro.\n');
else
    fprintf('Plazos de 50 ms: NO cumplidos en todas las muestras; conservar el registro.\n');
end
end
