% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_controladores.m
% Objetivo: Separa LQRi, PID de comparacion y rumbo auxiliar; selecciona el metodo antes del ensayo. Entradas: sensores y referencias; salida: timon, planos y rpm.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auv11_controladores(b,pos)
% Mantiene separados cabeceo LQRi, cabeceo PID de comparacion y rumbo auxiliar.
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('sub',b,{'Sensores_estimados','Referencias_filtradas'},{'Orden_actuadores','Calculos_cabeceo'},pos);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('select',b,'Extraer_theta_d',6,'1',[130 60 250 100]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('select',b,'Extraer_theta_est',6,'2',[130 160 250 200]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('select',b,'Extraer_q',6,'5',[130 260 250 300]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Referencias_filtradas/1','Extraer_theta_d/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Sensores_estimados/1','Extraer_theta_est/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Sensores_estimados/1','Extraer_q/1');
% Construye el LQRi/PID con ganancias, integral y anti-windup completamente visibles.
auv11_controlNativo([b '/Controlador_LQRi_Cabeceo'],[340 70 570 200],'LQRi');
% Construye el LQRi/PID con ganancias, integral y anti-windup completamente visibles.
auv11_controlNativo([b '/PID_solo_para_comparacion'],[340 320 570 450],'PID');
% Define entradas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
entradas={'Extraer_theta_d/1','Extraer_theta_est/1','Extraer_q/1'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:3
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,entradas{j},sprintf('Controlador_LQRi_Cabeceo/%d',j));
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,entradas{j},sprintf('PID_solo_para_comparacion/%d',j));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'Metodo_1_PID_2_LQRi','P.modo',[650 310 790 345]);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Define nombre para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    nombre=['Seleccion_' num2str(j)];
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Signal Routing/Switch',[b '/' nombre], ...
        'Criteria','u2 >= Threshold','Threshold','1.5','Position',[850 100+200*(j-1) 920 165+200*(j-1)]);
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,sprintf('Controlador_LQRi_Cabeceo/%d',j),[nombre '/1']);
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,'Metodo_1_PID_2_LQRi/1',[nombre '/2']);
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,sprintf('PID_solo_para_comparacion/%d',j),[nombre '/3']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/User-Defined Functions/Level-2 MATLAB S-Function',[b '/Rumbo_auxiliar'], ...
    'FunctionName','auvSL_bloque','Parameters','P,''rumbo''','Position',[130 550 320 620]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Sensores_estimados/1','Rumbo_auxiliar/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Referencias_filtradas/1','Rumbo_auxiliar/2');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Discontinuities/Saturation',[b '/Limitar_timon'], ...
    'UpperLimit','P.limiteTimones','LowerLimit','-P.limiteTimones','Position',[400 565 540 605]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Rumbo_auxiliar/1','Limitar_timon/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'Helice_constante_rpm','P.RPMFinal',[650 560 790 600]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Routing/Mux',[b '/Orden'],'Inputs','3','Position',[1010 160 1015 295]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Limitar_timon/1','Orden/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Seleccion_1/1','Orden/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Helice_constante_rpm/1','Orden/3');
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Orden_actuadores'],'Position',[1100 215 1130 235]);
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Calculos_cabeceo'],'Position',[1100 325 1130 345]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Orden/1','Orden_actuadores/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Seleccion_2/1','Calculos_cabeceo/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('nota',b,[90 725],sprintf(['GRUPO 11 - UNSA. LQRi controla CABECEO; rumbo se conserva como lazo auxiliar.\n' ...
    'Abrir Controlador_LQRi_Cabeceo para explicar cada operacion del algoritmo embebido.\n' ...
    'PID es solo la referencia de comparacion. No se ejecuta en el ESP32 de esta entrega.']));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(b,'ZoomFactor','FitSystem');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
