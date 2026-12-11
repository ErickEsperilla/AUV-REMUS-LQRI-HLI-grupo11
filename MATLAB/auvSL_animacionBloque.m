% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_animacionBloque.m
% Objetivo: Sumidero de siete senales Simulink para visualizar; no devuelve ordenes ni modifica la planta. Solo anima el caso LQRi.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auvSL_animacionBloque(b)
% Sumidero 3D: lee senales; NO modifica la planta, el control ni el ruido.
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumDialogPrms=1;b.DialogPrmsTunable={'Nontunable'};P=b.DialogPrm(1).Data;
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumInputPorts=7;b.NumOutputPorts=0;
% Prepara las propiedades de los puertos; las lineas siguientes fijan dimensiones, tipo y modo de muestreo.
b.SetPreCompInpPortInfoToDynamic;
% Define w para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
w=[12 6 6 3 9 4 1];
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:7
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).Dimensions=w(j);b.InputPort(j).DatatypeID=0;
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).Complexity='Real';b.InputPort(j).DirectFeedthrough=true;
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    b.InputPort(j).SamplingMode='Sample';
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumContStates=0;b.SampleTimes=[P.h 0];b.SimStateCompliance='DefaultSimState';
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('PostPropagationSetup',@memoria);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('InitializeConditions',@condiciones);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Start',@iniciar);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Outputs',@salidas);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Update',@paso);
% Registra la funcion que Simulink llamara en la fase indicada del ciclo de simulacion.
b.RegBlockMethod('Terminate',@terminar);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function memoria(b)
% Configura el comportamiento de la S-function durante la propagacion, inicializacion o actualizacion.
b.NumDworks=1;b.Dwork(1).Name='contadorVisual';b.Dwork(1).Dimensions=1;
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
b.Dwork(1).DatatypeID=0;b.Dwork(1).Complexity='Real';b.Dwork(1).UsedAsDiscState=true;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function condiciones(b)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
b.Dwork(1).Data=0;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function iniciar(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if P.animacion && P.modo==2,auvSL_vista3D('crear',P);end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function salidas(~)
% Sin salidas: se dibuja una vez por muestra en Update.
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function paso(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
b.Dwork(1).Data=b.Dwork(1).Data+1;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~P.animacion || P.modo~=2,return;end
% Calcula o asigna matriz de costo obtenida mediante Riccati; conserva el orden de operaciones escrito en la expresion.
S=struct('t',P.h*round(b.CurrentTime/P.h),'x',b.InputPort(1).Data, ...
    'ref',b.InputPort(2).Data,'est',b.InputPort(3).Data,'act',b.InputPort(4).Data, ...
    'calculos',b.InputPort(5).Data,'indicadores',b.InputPort(6).Data,'holgura',b.InputPort(7).Data);
% Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
auvSL_vista3D('paso',S,P);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function terminar(b)
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=b.DialogPrm(1).Data;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if P.animacion && P.modo==2,auvSL_vista3D('terminar');end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
