% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_crearModelo.m
% Objetivo: Construye el ensayo completo de tanque y conecta controladores separados, sensores, actuadores, REMUS y animacion. Entrada P; salida nombre del modelo.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function modelo=auvSL_crearModelo(P)
% Genera un SLX real mediante la API de Simulink instalada en MATLAB.
% No sustituye la planta por un video ni por datos precalculados.
% Calcula o asigna carpeta que contiene este archivo del proyecto; conserva el orden de operaciones escrito en la expresion.
base=fileparts(mfilename('fullpath'));
% Calcula o asigna nombre del modelo Simulink que se construye o ejecuta; conserva el orden de operaciones escrito en la expresion.
modelo='AUV_REMUS_Tanque_LQRi';
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if bdIsLoaded(modelo)
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(strcmp(get_param(modelo,'SimulationStatus'),'stopped'), ...
        'AUV:Activo','Deten primero la simulacion abierta.');
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(strcmp(get_param(modelo,'Dirty'),'off'), ...
        'AUV:Edicion','Guarda o cierra el modelo editado antes de regenerarlo.');
    % Cierra el modelo cargado despues de comprobar su estado.
    close_system(modelo,0);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna archivo de salida del modelo; conserva el orden de operaciones escrito en la expresion.
destino=fullfile(base,[modelo '.slx']);
% Conservar una copia si se solicita regenerar un modelo ya existente.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if exist(destino,'file')==2
    % Define copias para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    copias=fullfile(base,'Copias_modelo');
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if ~exist(copias,'dir'),mkdir(copias);end
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    copyfile(destino,fullfile(copias,[modelo '_' datestr(now,'yyyymmdd_HHMMSS_FFF') '.slx']));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Carga la biblioteca o el modelo necesario para construir bloques.
load_system('simulink');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if exist(destino,'file')==2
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
    'FixedStep',num2str(P.h,17),'StartTime','0','StopTime',num2str(P.T,17), ...
    'SimulationMode','normal','ReturnWorkspaceOutputs','on', ...
    'SaveTime','on','TimeSaveName','tout','SaveOutput','off', ...
    'SignalLogging','off','InitFcn','auvSL_comprobarMSS;', ...
    'AlgebraicLoopMsg','error','EnablePacing','on','PacingRate','1');
% Calcula o asigna area de trabajo propia del modelo Simulink; conserva el orden de operaciones escrito en la expresion.
ws=get_param(modelo,'ModelWorkspace');ws.DataSource='Model File';ws.assignin('P',P);

% Vista principal: planta y actuacion arriba, realimentacion debajo.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'Referencias','referencia',0,1,[50 125 200 200]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
controlador([modelo '/Controladores'],[270 105 455 220]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'Actuadores','servo',1,1,[530 125 675 200]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'REMUS_6_GDL','planta',1,1,[750 125 910 200]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'IMU_brujula_y_filtro','sensores',2,2,[750 335 930 425]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'Errores_y_RMSE','indicadores',3,1,[270 360 455 450]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
simple(modelo,'Volumen_del_tanque','holgura',1,1,[1000 145 1150 205]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
panel([modelo '/Panel_de_resultados'],[1010 335 1195 485]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/User-Defined Functions/Level-2 MATLAB S-Function', ...
    [modelo '/Animacion_3D'],'FunctionName','auvSL_animacionBloque','Parameters','P', ...
    'Position',[1010 510 1195 660]);

% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Referencias/1','Controladores/2','Referencia_filtrada_rad');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Controladores/1','Actuadores/1','Orden_rad_y_rpm');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Actuadores/1','REMUS_6_GDL/1','Actuacion_real');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'REMUS_6_GDL/1','IMU_brujula_y_filtro/1','Estado_verdadero');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Actuadores/1','IMU_brujula_y_filtro/2');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'IMU_brujula_y_filtro/1','Controladores/1','Orientacion_y_giroscopio');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'REMUS_6_GDL/1','Errores_y_RMSE/1');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'IMU_brujula_y_filtro/1','Errores_y_RMSE/2');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Referencias/1','Errores_y_RMSE/3');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'REMUS_6_GDL/1','Volumen_del_tanque/1');
% Define entradas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
entradas={'Referencias/1','REMUS_6_GDL/1','IMU_brujula_y_filtro/1', ...
    'Actuadores/1','Controladores/1','Controladores/2','Errores_y_RMSE/1','Volumen_del_tanque/1'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(entradas)
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(modelo,entradas{j},sprintf('Panel_de_resultados/%d',j));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Define visuales para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
visuales={'REMUS_6_GDL/1','Referencias/1','IMU_brujula_y_filtro/1', ...
    'Actuadores/1','Controladores/2','Errores_y_RMSE/1','Volumen_del_tanque/1'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(visuales)
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(modelo,visuales{j},sprintf('Animacion_3D/%d',j));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Parada geometrica sin recortar la posicion del vehiculo.
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Logic and Bit Operations/Compare To Constant', ...
    [modelo '/Fuera_del_volumen'],'relop','<','const','0','Position',[1020 240 1120 275]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Sinks/Stop Simulation',[modelo '/Detener_ensayo'], ...
    'Position',[1170 240 1210 275]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Volumen_del_tanque/1','Fuera_del_volumen/1');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Fuera_del_volumen/1','Detener_ensayo/1');
% Valores visibles sin abrir subsistemas.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
select(modelo,'Extraer_RMSE',4,'3',[825 730 910 755]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
select(modelo,'Extraer_error',4,'2',[1000 730 1085 755]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Errores_y_RMSE/1','Extraer_RMSE/1');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Errores_y_RMSE/1','Extraer_error/1');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Sinks/Display',[modelo '/RMSE_cabeceo_deg'], ...
    'Format','short','Position',[825 790 955 825]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Sinks/Display',[modelo '/Error_estimado_deg'], ...
    'Format','short','Position',[1000 790 1130 825]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Extraer_RMSE/1','RMSE_cabeceo_deg/1');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(modelo,'Extraer_error/1','Error_estimado_deg/1');

% Registros sincronizados para validar, calcular metricas y animar despues.
% Define fuentes para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fuentes=[entradas {'IMU_brujula_y_filtro/2'}];
% Define variables para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
variables={'ref','x','est','act','cmd','calculos','indicadores','holgura','imu'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(variables)
    % Define nombre para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    nombre=['Registro_' variables{j}];
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Sinks/To Workspace',[modelo '/' nombre], ...
        'VariableName',variables{j},'SaveFormat','Timeseries', ...
        'MaxDataPoints','inf','Decimation','1', ...
        'Position',[40+145*mod(j-1,5) 610+65*floor((j-1)/5) 160+145*mod(j-1,5) 640+65*floor((j-1)/5)]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(modelo,fuentes{j},[nombre '/1']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
nota(modelo,[50 35],sprintf(['REMUS: control de cabeceo LQRi (modo 2) / PID (modo 1)\n' ...
    'Abrir Controladores para ver ganancias, integral y anti-windup. Abrir Panel_de_resultados para ver graficas.']));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
nota(modelo,[800 915],sprintf(['Tanque hipotetico 100 x 12 x 5 m; ensayo de 30 s.\n' ...
    'Sin control de profundidad ni hidrodinamica de paredes.\n' ...
    'Paso 0.05 s; RK4 interno igual al programa MATLAB.\n' ...
    'Animacion_3D lee los estados y calculos sin modificar el control.']));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
% Identifica la entrega del grupo en el propio diagrama, ademas de las cabeceras del codigo.
auv11_bloques('nota',modelo,[50 1100],sprintf(['Proyecto AUV REMUS - Control LQRi de cabeceo\n' ...
    'Sistema de Control Avanzado - Grupo 11\n' ...
    'Planta virtual y controlador ESP32; simulacion de laboratorio']));
set_param(modelo,'ZoomFactor','FitSystem');
% Guarda la estructura y parametros actuales del modelo.
save_system(modelo,destino);
% Forzar compilacion/propagacion antes de considerar generado el modelo.
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(modelo,'SimulationCommand','update');
% Guarda la estructura y parametros actuales del modelo.
save_system(modelo,destino);
% Abre el modelo, subsistema o Scope indicado para inspeccion.
open_system(modelo);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function simple(m,n,t,ni,no,pos)
% Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
b=[m '/' n];sub(b,ni,no,pos);sf(b,'Operacion',t,[180 80 360 170]);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:ni,con(b,sprintf('Entrada%d/1',j),sprintf('Operacion/%d',j));end
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:no,con(b,sprintf('Operacion/%d',j),sprintf('Salida%d/1',j));end
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch t
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta',txt='remus100 original + RK4; estado de 12 componentes.';
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo',txt='Primer orden, limite de velocidad y saturacion. Salida retenida durante el paso.';
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'referencia',txt='Escalones de cabeceo/rumbo y refModel de MSS; conserva el orden de actualizacion original.';
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sensores',txt='IMU y magnetometro con ruido; filtro complementario. Salidas: estimacion+gyro y sensores crudos.';
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'indicadores',txt='Errores verdadero/estimado y RMSE acumulado de cabeceo/rumbo. Grados.';
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise,txt='Holgura de envolvente cilindrica orientada respecto del tanque. Metros.';
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
nota(b,[70 250],txt);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function controlador(b,pos)
% Delega la construccion a los subsistemas detallados del grupo 11.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
auv11_controladores(b,pos);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function panel(b,pos)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
sub(b,8,0,pos);
% Entradas: referencias, x, est, act, cmd, calculos, indicadores, holgura.
% Las graficas reciben vectores; cada curva conserva su propia leyenda.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
curva(b,'Cabeceo_deg',{'Entrada1/1','Entrada2/1','Entrada3/1'}, ...
    [6 12 6],{'1','11','2'},[80 60],true);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
curva(b,'Rumbo_deg',{'Entrada1/1','Entrada2/1','Entrada3/1'}, ...
    [6 12 6],{'2','12','3'},[80 270],true);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
curva(b,'Planos_orden_y_real_deg',{'Entrada5/1','Entrada4/1'}, ...
    [3 3],{'2','2'},[80 480],true);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
curva(b,'Aportes_q_error_integral_deg',{'Entrada6/1','Entrada6/1','Entrada6/1'}, ...
    [9 9 9],{'3','4','5'},[690 60],true);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
curva(b,'Error_verdadero_y_estimado_deg',{'Entrada7/1','Entrada7/1'}, ...
    [4 4],{'1','2'},[690 270],false);
% Indicadores numericos conectados por senales, sin configuracion manual.
% Define etiquetas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
etiquetas={'RMSE_cabeceo_deg','RMSE_rumbo_deg','Error_estimado_deg','Integral_rad_s','Holgura_m','Anti_windup_0_o_1'};
% Define src para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
src={'Entrada7/1','Entrada7/1','Entrada7/1','Entrada6/1','Entrada8/1','Entrada6/1'};
% Define width para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
width=[4 4 4 9 1 9];indices={'3','4','2','2','1','9'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(etiquetas)
    % Define y para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    y=520+95*floor((j-1)/3);x=690+235*mod(j-1,3);
    % Define selector para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    selector=['Valor_' etiquetas{j}];
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    select(b,selector,width(j),indices{j},[x y x+80 y+25]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(b,src{j},[selector '/1']);
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Sinks/Display',[b '/' etiquetas{j}], ...
        'Format','short','Position',[x y+35 x+130 y+65]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(b,[selector '/1'],[etiquetas{j} '/1']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
nota(b,[80 755],sprintf(['Cabeceo/rumbo: referencia filtrada, estado verdadero y estimacion (en ese orden).\n' ...
    'Planos: orden limitada y angulo real. Aportes: q, error e integral.\n' ...
    'RMSE de control: estado VERDADERO menos referencia, incluye desde t=0.']));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(b,'ZoomFactor','FitSystem');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function curva(b,n,src,w,ind,xy,grados)
% Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
x=xy(1);y=xy(2);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(src)
    % Define sel para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    sel=[n '_senal' num2str(j)];
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    select(b,sel,w(j),ind{j},[x y+40*(j-1) x+75 y+25+40*(j-1)]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(b,src{j},[sel '/1']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
mux(b,[n '_unir'],numel(src),[x+125 y x+130 y+40*numel(src)]);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(src),con(b,[n '_senal' num2str(j) '/1'],[n '_unir/' num2str(j)]);end
% Define salida para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
salida=[n '_unir/1'];
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if grados
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    gain(b,[n '_rad_a_deg'],'180/pi',[x+175 y+20 x+260 y+50]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    con(b,salida,[n '_rad_a_deg/1']);salida=[n '_rad_a_deg/1'];
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Sinks/Scope',[b '/' n],'Position',[x+320 y+10 x+380 y+70]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
con(b,salida,[n '/1']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function sub(b,ni,no,pos)
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('built-in/Subsystem',b,'Position',pos);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
Simulink.SubSystem.deleteContents(b);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:ni
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Ports & Subsystems/In1',[b '/Entrada' num2str(j)], ...
        'Port',num2str(j),'Position',[25 70*j 55 20+70*j]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:no
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Ports & Subsystems/Out1',[b '/Salida' num2str(j)], ...
        'Port',num2str(j),'Position',[450 70*j 480 20+70*j]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function sf(b,n,t,pos)
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/User-Defined Functions/Level-2 MATLAB S-Function',[b '/' n], ...
    'FunctionName','auvSL_bloque','Parameters',['P,''' t ''''],'Position',pos);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function select(b,n,w,idx,pos)
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Routing/Selector',[b '/' n], ...
    'NumberOfDimensions','1','IndexMode','One-based', ...
    'IndexOptionArray',{'Index vector (dialog)'},'IndexParamArray',{idx}, ...
    'InputPortWidth',num2str(w),'Position',pos);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function gain(b,n,g,pos)
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Math Operations/Gain',[b '/' n],'Gain',g,'Position',pos);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function mux(b,n,k,pos)
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Routing/Mux',[b '/' n],'Inputs',num2str(k),'Position',pos);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function con(b,a,c,n)
% Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
h=add_line(b,a,c,'autorouting','on');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin>3,set_param(h,'Name',n);end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function nota(b,pos,txt)
% Define a para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
a=Simulink.Annotation(b,txt);a.Position=pos;a.FontSize=12;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
