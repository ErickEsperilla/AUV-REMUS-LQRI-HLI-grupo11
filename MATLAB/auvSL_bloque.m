% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_bloque.m
% Objetivo: Adaptador de ecuaciones a Simulink Level-2; Outputs calcula salidas y Update propaga memorias discretas. No es el LQRi nativo separado.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auvSL_bloque(block)
% Adaptador Level-2 MATLAB S-function. Ejecucion NORMAL, sin compilador C.
% Cada instancia tiene su memoria Dwork; Outputs nunca cambia estados/rng.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
setup(block);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function setup(b)
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumDialogPrms=2;P=b.DialogPrm(1).Data;tipo=b.DialogPrm(2).Data;
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.DialogPrmsTunable={'Nontunable','Nontunable'};
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch tipo
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta',ins=3;outs=12;direct=false;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo',ins=3;outs=3;direct=false;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'referencia',ins=[];outs=6;direct=false;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sensores',ins=[12 3];outs=[6 9];direct=true;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'rumbo',ins=[6 6];outs=1;direct=true;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'antiwindup',ins=[1 1];outs=[1 1];direct=true;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'indicadores',ins=[12 6 6];outs=4;direct=true;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'holgura',ins=12;outs=1;direct=true;
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise,error('AUV:Bloque','Tipo no reconocido: %s',tipo);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumInputPorts=numel(ins);b.NumOutputPorts=numel(outs);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~isempty(ins),b.SetPreCompInpPortInfoToDynamic;end
% Prepara las propiedades de los puertos; las lineas siguientes fijan dimensiones, tipo y modo de muestreo.
b.SetPreCompOutPortInfoToDynamic;
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(ins)
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).Dimensions=ins(j);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).DatatypeID=0;b.InputPort(j).Complexity='Real';
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).SamplingMode='Sample';
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).DirectFeedthrough=direct;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(outs)
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.OutputPort(j).Dimensions=outs(j);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.OutputPort(j).DatatypeID=0;b.OutputPort(j).Complexity='Real';
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.OutputPort(j).SamplingMode='Sample';
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumContStates=0;b.SampleTimes=[P.h 0];
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.SimStateCompliance='DefaultSimState';
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('PostPropagationSetup',@memoria);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('InitializeConditions',@iniciar);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Outputs',@salidas);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Update',@actualizar);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function memoria(b)
% Define tipo para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
tipo=b.DialogPrm(2).Data;
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch tipo
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta',n=12;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo',n=3;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case {'referencia','sensores'},n=6;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'rumbo',n=1;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'indicadores',n=3;
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise,n=0;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if n>0
    % Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
    b.NumDworks=1;b.Dwork(1).Name='estado';b.Dwork(1).Dimensions=n;
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.Dwork(1).DatatypeID=0;b.Dwork(1).Complexity='Real';
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.Dwork(1).UsedAsDiscState=true;
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
    b.NumDworks=0;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function iniciar(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;tipo=b.DialogPrm(2).Data;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if b.NumDworks==0,return;end
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch tipo
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta',b.Dwork(1).Data=P.x0;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo',b.Dwork(1).Data=[0;0;P.RPMInicial];
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise,b.Dwork(1).Data=zeros(b.Dwork(1).Dimensions,1);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function salidas(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;tipo=b.DialogPrm(2).Data;t=P.h*round(b.CurrentTime/P.h);
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch tipo
    % Identifica la rama de la operacion que se realizara a continuacion.
    case {'planta','servo'}
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=b.Dwork(1).Data;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'referencia'
        % Define y para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        y=auvSL_calculos('referencia',b.Dwork(1).Data,t,P);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=y;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sensores'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [y,raw]=auvSL_calculos('sensores',b.InputPort(1).Data,b.InputPort(2).Data,b.Dwork(1).Data,t,P);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=y;b.OutputPort(2).Data=raw;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'rumbo'
        % Define y para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        y=auvSL_calculos('rumbo',b.InputPort(1).Data,b.InputPort(2).Data,b.Dwork(1).Data);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=y;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'antiwindup'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [y,flag]=auvSL_calculos('antiwindup',b.InputPort(1).Data,b.InputPort(2).Data,P);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=y;b.OutputPort(2).Data=flag;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'indicadores'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [e,em]=errores(b);s=b.Dwork(1).Data;
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=[e(1);em;sqrt((s(1:2)+e.^2)/(s(3)+1))]*180/pi;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'holgura'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.OutputPort(1).Data=auvSL_calculos('holgura',b.InputPort(1).Data,P);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function actualizar(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;tipo=b.DialogPrm(2).Data;t=P.h*round(b.CurrentTime/P.h);
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch tipo
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=b.Dwork(1).Data;
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(all(isfinite(x)) && abs(x(11))<80*pi/180, ...
            'AUV:Estado','Estado fuera de rango en t=%.3f s.',t);
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if auvSL_calculos('holgura',x,P)<0,return;end
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=rk4(@dinamica,P.h,x,b.InputPort(1).Data,P,t);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=auvSL_calculos('servo',b.Dwork(1).Data,b.InputPort(1).Data,P);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'referencia'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [~,nuevo]=auvSL_calculos('referencia',b.Dwork(1).Data,t,P);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=nuevo;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sensores'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=auvSL_calculos('sensores',b.InputPort(1).Data,b.InputPort(2).Data,b.Dwork(1).Data,t,P);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'rumbo'
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [~,e]=auvSL_calculos('rumbo',b.InputPort(1).Data,b.InputPort(2).Data,b.Dwork(1).Data);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=b.Dwork(1).Data+P.h*e;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'indicadores'
        % Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
        e=errores(b);s=b.Dwork(1).Data;
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        b.Dwork(1).Data=[s(1:2)+e.^2;s(3)+1];
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function dx=dinamica(x,act,P,t)
% Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
dx=auvSL_calculos('planta',x,act,P,t);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function [e,em]=errores(b)
% Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
x=b.InputPort(1).Data;s=b.InputPort(2).Data;r=b.InputPort(3).Data;
% Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
e=atan2(sin(x(11:12)-r(1:2)),cos(x(11:12)-r(1:2)));
% Define em para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
em=atan2(sin(s(2)-r(1)),cos(s(2)-r(1)));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
