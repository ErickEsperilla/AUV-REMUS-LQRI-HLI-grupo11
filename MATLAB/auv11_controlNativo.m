% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_controlNativo.m
% Objetivo: Construye un controlador de cabeceo con error, ganancias, memoria integral y anti-windup en bloques nativos. Lo llama el generador de modelos.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auv11_controlNativo(b,pos,tipo)
% Construye el controlador con operaciones NATIVAS, sin S-function ni codigo oculto.
% Entradas: theta_d [rad], theta_est [rad], q_medido [rad/s].
% Salidas: delta_s limitada [rad] y nueve calculos para verificar cada termino.
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('sub',b,{'Theta_d_rad','Theta_est_rad','Q_medido_rad_s'}, ...
    {'Delta_s_rad','Diagnostico'},pos);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if strcmp(tipo,'LQRi')
    % Define gq para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    gq='-P.LQRi.K(1)';ge='-P.LQRi.K(2)';gi='-P.LQRi.K(3)';nominal='P.LQRi.delta0';
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Define gq para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    gq='P.Kd';ge='P.Kp';gi='P.Ki';nominal='0';
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% NIVEL 2: error angular, tres aportes, suma y saturacion.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
errorAngular([b '/01_Error_de_cabeceo'],[130 55 320 145]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Theta_d_rad/1','01_Error_de_cabeceo/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Theta_est_rad/1','01_Error_de_cabeceo/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('gain',b,'02_Aporte_velocidad',gq,[380 200 525 245]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('gain',b,'03_Aporte_error',ge,[380 75 525 120]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Q_medido_rad_s/1','02_Aporte_velocidad/1','q_medido_rad_s');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'01_Error_de_cabeceo/1','03_Aporte_error/1','error_estimado_rad');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
integralVisible([b '/04_Integral_y_antiwindup'],[130 330 330 435],gi);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'01_Error_de_cabeceo/1','04_Integral_y_antiwindup/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('gain',b,'05_Aporte_integral',gi,[380 340 525 385]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'04_Integral_y_antiwindup/1','05_Aporte_integral/1','xi_rad_s');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'06_Actuacion_nominal',nominal,[380 470 525 505]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Math Operations/Sum',[b '/07_Sumar_aportes'], ...
    'Inputs','++++','Position',[610 145 645 285]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'02_Aporte_velocidad/1','07_Sumar_aportes/1','aporte_q_rad');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'03_Aporte_error/1','07_Sumar_aportes/2','aporte_error_rad');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'05_Aporte_integral/1','07_Sumar_aportes/3','aporte_integral_rad');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'06_Actuacion_nominal/1','07_Sumar_aportes/4');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'07_Sumar_aportes/1','04_Integral_y_antiwindup/2','orden_sin_limitar_rad');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Discontinuities/Saturation',[b '/08_Limitar_planos'], ...
    'UpperLimit','P.limiteTimones','LowerLimit','-P.limiteTimones','Position',[715 180 860 225]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'07_Sumar_aportes/1','08_Limitar_planos/1');
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Delta_s_rad'],'Position',[1000 190 1030 210]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'08_Limitar_planos/1','Delta_s_rad/1','orden_limitada_rad');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Routing/Mux',[b '/09_Reunir_diagnostico'],'Inputs','9','Position',[910 340 915 630]);
% Define origenes para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
origenes={'01_Error_de_cabeceo/1','04_Integral_y_antiwindup/1','02_Aporte_velocidad/1', ...
    '03_Aporte_error/1','05_Aporte_integral/1','06_Actuacion_nominal/1', ...
    '07_Sumar_aportes/1','08_Limitar_planos/1','04_Integral_y_antiwindup/2'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(origenes)
    % Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
    auv11_bloques('c',b,origenes{j},sprintf('09_Reunir_diagnostico/%d',j));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Diagnostico'],'Position',[1000 470 1030 490]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'09_Reunir_diagnostico/1','Diagnostico/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('nota',b,[90 695],sprintf(['%s de cabeceo. Todos los angulos internos estan en radianes.\n' ...
    'LQRi: delta = delta0 - Kq*q - Ktheta*e - Ki*xi; PID: delta = Kd*q + Kp*e + Ki*xi.\n' ...
    'La integral ANTERIOR produce la orden actual. El bloque 04 calcula la integral siguiente.\n' ...
    'Diagnostico: [e, xi, aporte_q, aporte_e, aporte_I, delta0, orden_bruta, orden_limitada, bloqueo].'],tipo));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(b,'ZoomFactor','FitSystem');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function errorAngular(b,pos)
% NIVEL 3: conserva el signo usado en el aumento integral y envuelve el angulo.
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('sub',b,{'Deseado_rad','Estimado_rad'},{'Error_rad'},pos);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Math Operations/Sum',[b '/Estimado_menos_deseado'],'Inputs','+-','Position',[200 95 240 155]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Estimado_rad/1','Estimado_menos_deseado/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Deseado_rad/1','Estimado_menos_deseado/2');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/User-Defined Functions/Fcn',[b '/Envolver_entre_menos_pi_y_pi'], ...
    'Expr','atan2(sin(u),cos(u))','Position',[320 105 540 145]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Estimado_menos_deseado/1','Envolver_entre_menos_pi_y_pi/1');
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Error_rad'],'Position',[620 115 650 135]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Envolver_entre_menos_pi_y_pi/1','Error_rad/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('nota',b,[90 240],'e = atan2(sin(theta_est - theta_d), cos(theta_est - theta_d)). No confundir error con referencia.');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function integralVisible(b,pos,gi)
% NIVEL 3: cada desigualdad del anti-windup se ve como bloque independiente.
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('sub',b,{'Error_rad','Orden_bruta_rad'},{'Xi_actual_rad_s','Bloqueo'},pos);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'Limite_superior','P.limiteTimones',[130 240 240 275]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'Limite_inferior','-P.limiteTimones',[130 390 240 425]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('const',b,'Cero','0',[130 540 210 575]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('gain',b,'Direccion_del_aporte_integral',gi,[130 85 330 125]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Error_rad/1','Direccion_del_aporte_integral/1');
% Define nombres para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
nombres={'Orden_supera_maximo','Integral_aumenta_orden','Orden_inferior_minimo','Integral_reduce_orden'};
% Define operadores para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
operadores={'>','>','<','<'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:4
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Logic and Bit Operations/Relational Operator',[b '/' nombres{j}], ...
        'Operator',operadores{j},'Position',[390 80+110*j 445 125+110*j]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Orden_bruta_rad/1','Orden_supera_maximo/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Limite_superior/1','Orden_supera_maximo/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Direccion_del_aporte_integral/1','Integral_aumenta_orden/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Cero/1','Integral_aumenta_orden/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Orden_bruta_rad/1','Orden_inferior_minimo/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Limite_inferior/1','Orden_inferior_minimo/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Direccion_del_aporte_integral/1','Integral_reduce_orden/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Cero/1','Integral_reduce_orden/2');
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
    add_block('simulink/Logic and Bit Operations/Logical Operator',[b '/Bloquear_rama_' num2str(j)], ...
        'Operator','AND','Inputs','2','Position',[530 220+200*(j-1) 590 275+200*(j-1)]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Orden_supera_maximo/1','Bloquear_rama_1/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Integral_aumenta_orden/1','Bloquear_rama_1/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Orden_inferior_minimo/1','Bloquear_rama_2/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Integral_reduce_orden/1','Bloquear_rama_2/2');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Logic and Bit Operations/Logical Operator',[b '/Bloquear_integral'], ...
    'Operator','OR','Inputs','2','Position',[665 320 725 375]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Bloquear_rama_1/1','Bloquear_integral/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Bloquear_rama_2/1','Bloquear_integral/2');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Routing/Switch',[b '/Error_permitido'], ...
    'Criteria','u2 >= Threshold','Threshold','1','Position',[800 200 870 270]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Cero/1','Error_permitido/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Bloquear_integral/1','Error_permitido/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Error_rad/1','Error_permitido/3');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('gain',b,'Multiplicar_por_h','P.h',[910 205 1010 245]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Error_permitido/1','Multiplicar_por_h/1');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Math Operations/Sum',[b '/Xi_siguiente'],'Inputs','++','Position',[1090 215 1120 270]);
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Discrete/Unit Delay',[b '/Memoria_xi'], ...
    'SampleTime','P.h','InitialCondition','0','Position',[1190 220 1260 265]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Multiplicar_por_h/1','Xi_siguiente/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Memoria_xi/1','Xi_siguiente/2');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Xi_siguiente/1','Memoria_xi/1');
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Xi_actual_rad_s'],'Position',[1350 230 1380 250]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Memoria_xi/1','Xi_actual_rad_s/1','xi_k_rad_s');
% Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
add_block('simulink/Signal Attributes/Data Type Conversion',[b '/Bandera_a_double'], ...
    'OutDataTypeStr','double','Position',[800 410 900 445]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Bloquear_integral/1','Bandera_a_double/1');
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param([b '/Bloqueo'],'Position',[1350 420 1380 440]);
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('c',b,'Bandera_a_double/1','Bloqueo/1');
% Construye o conecta la operacion indicada usando el ayudante de bloques; sus argumentos nombran la funcion fisica de la senal.
auv11_bloques('nota',b,[90 660],sprintf(['direccion = -Ki*e en LQRi. Bloqueo = (orden>L y direccion>0) O (orden<-L y direccion<0).\n' ...
    'Si bloqueo=1, el Switch selecciona 0. Si bloqueo=0, selecciona e.\n' ...
    'xi[k+1] = xi[k] + h*error_permitido. Unit Delay entrega xi[k] y rompe la realimentacion algebraica.']));
% Configura la propiedad indicada del bloque o modelo, sin cambiar la ley de control.
set_param(b,'ZoomFactor','FitSystem');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
