% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: CREAR_CONTROL_LQRI_DETALLADO.m
% Objetivo: Genera un SLX independiente del controlador, con tres entradas de prueba y dos registros de salida. Uso: CREAR_CONTROL_LQRI_DETALLADO.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function modelo=CREAR_CONTROL_LQRI_DETALLADO(P)
% Crea una maqueta independiente SOLO de control, con entradas de prueba.
% Esta maqueta permite ver ganancias, memoria y anti-windup sin REMUS ni sensores.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin<1
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    auvSL_comprobarMSS;
    % Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
    P=auvSL_parametros;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna carpeta que contiene este archivo del proyecto; conserva el orden de operaciones escrito en la expresion.
base=fileparts(mfilename('fullpath'));
% Calcula o asigna nombre del modelo Simulink que se construye o ejecuta; conserva el orden de operaciones escrito en la expresion.
modelo='Grupo11_LQRi_Solo_Control';
% Calcula o asigna archivo de salida del modelo; conserva el orden de operaciones escrito en la expresion.
destino=fullfile(base,[modelo '.slx']);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if bdIsLoaded(modelo)
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(strcmp(get_param(modelo,'SimulationStatus'),'stopped') && strcmp(get_param(modelo,'Dirty'),'off'), ...
        'AUV11:Modelo','Guarda o cierra los cambios del modelo antes de regenerarlo.');
    % Cierra el modelo cargado despues de comprobar su estado.
    close_system(modelo,0);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Carga la biblioteca o el modelo necesario para construir bloques.
load_system('simulink');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if exist(destino,'file')==2
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    copyfile(destino,fullfile(base,[modelo '_anterior.slx']));
    % Carga la biblioteca o el modelo necesario para construir bloques.
    load_system(destino);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    Simulink.BlockDiagram.deleteContents(modelo);
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Crea un modelo nuevo de Simulink.
    new_system(modelo);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(modelo,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep',num2str(P.h,17),'StopTime',num2str(599*P.h,17),'ReturnWorkspaceOutputs','on', ...
    'SaveOutput','off','SignalLogging','off','AlgebraicLoopMsg','error');
% Calcula o asigna vector o instante de tiempo simulado, en segundos; conserva el orden de operaciones escrito en la expresion.
t=(0:599)'*P.h;
% Define referencia para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
referencia=.05*sin(.6*t);
% Define estimado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
estimado=referencia+.08*sin(1.1*t);
% Define q para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
q=.08*cos(1.1*t);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
estimado(t>=5 & t<8)=referencia(t>=5 & t<8)+.8;
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
estimado(t>=10 & t<13)=referencia(t>=10 & t<13)-.8;
% Se incluyen ambas saturaciones y recuperacion, no solo movimientos pequenos.
% Calcula o asigna area de trabajo propia del modelo Simulink; conserva el orden de operaciones escrito en la expresion.
ws=get_param(modelo,'ModelWorkspace');ws.DataSource='Model File';
% Guarda el parametro o entrada de prueba en el area de trabajo del modelo.
ws.assignin('P',P);ws.assignin('EntradaDeseado',[t referencia]);
% Guarda el parametro o entrada de prueba en el area de trabajo del modelo.
ws.assignin('EntradaEstimado',[t estimado]);ws.assignin('EntradaQ',[t q]);
% Define variables para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
variables={'EntradaDeseado','EntradaEstimado','EntradaQ'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:3
    % Carga cada muestra sin interpolar y mantiene el ultimo valor al terminar los datos.
    % Se evita la extrapolacion predeterminada, incompatible con Interpolate='off'.
    add_block('simulink/Sources/From Workspace',[modelo '/' variables{j}], ...
        'VariableName',variables{j},'Interpolate','off', ...
        'OutputAfterFinalValue','Holding final value','SampleTime',num2str(P.h,17), ...
        'Position',[45 100*j 200 100*j+45]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Construye el LQRi/PID con ganancias, integral y anti-windup completamente visibles.
auv11_controlNativo([modelo '/Controlador_LQRi_Cabeceo'],[320 100 620 340],'LQRi');
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:3
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',modelo,[variables{j} '/1'],sprintf('Controlador_LQRi_Cabeceo/%d',j));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Define nombres para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    nombres={'Orden','Diagnostico'};
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Sinks/To Workspace',[modelo '/Guardar_' nombres{j}], ...
        'VariableName',nombres{j},'SaveFormat','Timeseries','MaxDataPoints','inf', ...
        'Position',[760 150*j 920 150*j+40]);
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',modelo,sprintf('Controlador_LQRi_Cabeceo/%d',j),['Guardar_' nombres{j} '/1']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('nota',modelo,[45 25],sprintf(['UNSA - Sistema de Control Avanzado - Grupo 11. CONTROLADOR LQRi SEPARADO.\n' ...
    'Entradas: referencia [rad], orientacion estimada [rad], velocidad angular [rad/s].\n' ...
    'Prueba de equivalencia de algoritmo; estas senales no son una trayectoria del AUV.']));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
% Identifica la entrega del grupo en el propio diagrama, ademas de las cabeceras del codigo.
auv11_bloques('nota',modelo,[45 450],sprintf(['Proyecto AUV REMUS - Control LQRi de cabeceo\n' ...
    'Sistema de Control Avanzado - Grupo 11\n' ...
    'Planta virtual y controlador ESP32; simulacion de laboratorio']));
set_param(modelo,'ZoomFactor','FitSystem');save_system(modelo,destino);
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(modelo,'SimulationCommand','update');save_system(modelo,destino);
% Abre el modelo, subsistema o Scope indicado para inspeccion.
open_system([modelo '/Controlador_LQRi_Cabeceo']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
