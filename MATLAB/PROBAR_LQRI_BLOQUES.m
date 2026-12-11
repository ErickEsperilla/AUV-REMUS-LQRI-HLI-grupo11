% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: PROBAR_LQRI_BLOQUES.m
% Objetivo: Contrasta 600 muestras de los bloques nativos con la referencia MATLAB, incluidas saturaciones y recuperacion. Uso: PROBAR_LQRI_BLOQUES.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function T=PROBAR_LQRI_BLOQUES(P)
% Compara las operaciones nativas de Simulink con la referencia MATLAB muestra a muestra.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin<1,auvSL_comprobarMSS;P=auvSL_parametros;end
% Calcula o asigna nombre del modelo Simulink que se construye o ejecuta; conserva el orden de operaciones escrito en la expresion.
modelo=CREAR_CONTROL_LQRI_DETALLADO(P);
% Calcula o asigna area de trabajo propia del modelo Simulink; conserva el orden de operaciones escrito en la expresion.
ws=get_param(modelo,'ModelWorkspace');
% Define td para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
td=ws.evalin('EntradaDeseado');te=ws.evalin('EntradaEstimado');qq=ws.evalin('EntradaQ');
% Calcula o asigna numero total de muestras; conserva el orden de operaciones escrito en la expresion.
N=size(td,1);esperado=zeros(N,9);xi=0;
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for k=1:N
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    [esperado(k,:),xi]=auv11_paso(td(k,2),te(k,2),qq(k,2),xi,P);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna ponderacion de la correccion de actuacion; conserva el orden de operaciones escrito en la expresion.
R=sim(modelo,'ReturnWorkspaceOutputs','on');
% Define ts para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
ts=R.get('Diagnostico');obtenido=reshape(ts.Data,N,[]);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(numel(ts.Time)==N && max(abs(ts.Time(:)-td(:,1)))<1e-9,'AUV11:Tiempo','Muestreo no comparable.');
% Define errorMax para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
errorMax=max(abs(obtenido-esperado),[],'all');
% Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
T=table(N,errorMax,errorMax<1e-9,'VariableNames',{'Muestras','Diferencia_maxima','Coincide'});
% Muestra el resultado calculado para que pueda comprobarse.
disp(T);
% Calcula o asigna ruta donde se conservan los resultados de esta etapa; conserva el orden de operaciones escrito en la expresion.
carpeta=fullfile(fileparts(mfilename('fullpath')),'Resultados_verificacion');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~exist(carpeta,'dir'),mkdir(carpeta);end
% Exporta una tabla calculada a CSV para revisarla y compartirla.
writetable(T,fullfile(carpeta,'Bloques_vs_MATLAB.csv'));
% Conserva parametros y registros numericos de esta ejecucion en un MAT.
save(fullfile(carpeta,'Bloques_vs_MATLAB.mat'),'T','esperado','obtenido','P');
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(T.Coincide,'AUV11:Equivalencia','El controlador en bloques difiere de la referencia.');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
