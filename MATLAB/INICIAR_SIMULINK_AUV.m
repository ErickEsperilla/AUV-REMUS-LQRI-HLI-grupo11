% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: INICIAR_SIMULINK_AUV.m
% Objetivo: Genera ensayo completo, ejecuta PID/LQRi y compara ambos con referencia MATLAB. Uso: INICIAR_SIMULINK_AUV; opcion abrir para inspeccion.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function resultado=INICIAR_SIMULINK_AUV(accion)
% INICIAR_SIMULINK_AUV Genera el diagrama y ejecuta PID y LQRi en Simulink.
% Una orden: INICIAR_SIMULINK_AUV
% Solo crear/abrir y usar Run: INICIAR_SIMULINK_AUV('abrir')
% Necesita MATLAB + Simulink. MSS y modelo geometrico incluidos en el ZIP.
% No necesita Control System Toolbox, Simscape, compilador C ni MAT previos.
% Incluye animacion 3D durante el LQRi y reproduccion posterior interactiva.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin<1,accion='ejecutar';end
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(any(strcmpi(accion,{'abrir','ejecutar'})), ...
    'AUV:Accion','Usa INICIAR_SIMULINK_AUV o INICIAR_SIMULINK_AUV(''abrir'').');
% Calcula o asigna carpeta que contiene este archivo del proyecto; conserva el orden de operaciones escrito en la expresion.
base=fileparts(mfilename('fullpath'));addpath(base);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(~isempty(ver('simulink')) && license('test','Simulink'), ...
    'AUV:Simulink','Se necesita Simulink instalado y con licencia disponible.');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
auvSL_comprobarMSS;
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
auvSL_geometria3D('autoprueba',[]);
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=auvSL_parametros;
% Calcula o asigna nombre del modelo Simulink que se construye o ejecuta; conserva el orden de operaciones escrito en la expresion.
modelo=auvSL_crearModelo(P);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('\nModelo generado: %s\n',fullfile(base,[modelo '.slx']));
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Planta REMUS usada: %s\n',which('remus100'));
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if strcmpi(accion,'abrir')
    % Abre el modelo, subsistema o Scope indicado para inspeccion.
    open_system([modelo '/Panel_de_resultados']);
    % Abre el modelo, subsistema o Scope indicado para inspeccion.
    open_system([modelo '/Panel_de_resultados/Cabeceo_deg']);
    % Escribe informacion numerica o instrucciones en la consola o archivo indicado.
    fprintf('Pulsa Run en Simulink. El modelo abre en modo LQRi.\n');
    % Escribe informacion numerica o instrucciones en la consola o archivo indicado.
    fprintf('Para comparar y verificar ambos controladores, ejecuta INICIAR_SIMULINK_AUV.\n');
    % Define resultado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    resultado=struct('modelo',modelo,'parametros',P);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if nargout==0,clear resultado;end
    % Finaliza esta funcion porque el caso indicado ya fue atendido.
    return
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna ruta donde se conservan los resultados de esta etapa; conserva el orden de operaciones escrito en la expresion.
carpeta=fullfile(base,['Resultados_SIMULINK_' datestr(now,'yyyymmdd_HHMMSS_FFF')]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
mkdir(carpeta);
% Define nombres para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
nombres={'PID_filtro';'LQRi_filtro'};
% Define casos para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
casos=cell(2,1);comparaciones=cell(2,1);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for modo=1:2
    % Define Pc para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    Pc=P;Pc.modo=modo;
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==1
        % Define Pc.gq para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        Pc.gq=P.Kd;Pc.ge=P.Kp;Pc.gi=P.Ki;Pc.biasPlano=0;
    % Atiende el caso alternativo cuando la condicion anterior es falsa.
    else
        % Define Pc.comparacionPID para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        Pc.comparacionPID=casos{1};
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Calcula o asigna area de trabajo propia del modelo Simulink; conserva el orden de operaciones escrito en la expresion.
    ws=get_param(modelo,'ModelWorkspace');ws.assignin('P',Pc);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==1,set_param(modelo,'EnablePacing','off');else,set_param(modelo,'EnablePacing','on','PacingRate','1');end
    % Escribe informacion numerica o instrucciones en la consola o archivo indicado.
    fprintf('\n%s: ejecutando referencia MATLAB independiente...\n',nombres{modo});
    % Define referencia para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    referencia=auvSL_referenciaMATLAB(modo,Pc);
    % Escribe informacion numerica o instrucciones en la consola o archivo indicado.
    fprintf('%s: ejecutando el diagrama Simulink...\n',nombres{modo});
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==2
        % Abre el modelo, subsistema o Scope indicado para inspeccion.
        open_system(modelo);
        % Abre el modelo, subsistema o Scope indicado para inspeccion.
        open_system([modelo '/Panel_de_resultados/Cabeceo_deg']);
        % Abre el modelo, subsistema o Scope indicado para inspeccion.
        open_system([modelo '/Panel_de_resultados/Error_verdadero_y_estimado_deg']);
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Define salida para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    salida=sim(modelo,'ReturnWorkspaceOutputs','on');
    % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
    A=leer(salida);A.nombre=nombres{modo};
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==2
        % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
        auvSL_vista3D('paso',auvSL_muestra3D(A,numel(A.t)),Pc);
        % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
        auvSL_vista3D('terminar');
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
    A.completo=abs(A.t(end)-P.T)<P.h/10 && all(A.holgura>=0);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    casos{modo}=A;
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    comparaciones{modo}=verificar(A,referencia,nombres{modo});
    % Conserva parametros y registros numericos de esta ejecucion en un MAT.
    save(fullfile(carpeta,[nombres{modo} '_datos.mat']),'A','Pc','referencia');
    % Exporta una tabla calculada a CSV para revisarla y compartirla.
    writetable(tablaSenales(A),fullfile(carpeta,[nombres{modo} '_senales.csv']));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Define metricas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
metricas=medir(casos,P,nombres);
% Define verificacion para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
verificacion=vertcat(comparaciones{:});
% Define resultado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
resultado=struct('modelo',modelo,'parametros',P,'casos',{casos}, ...
    'metricas',metricas,'verificacion',verificacion,'carpeta',carpeta, ...
    'versionMATLAB',version,'modeloREMUS',which('remus100'));
% Exporta una tabla calculada a CSV para revisarla y compartirla.
writetable(metricas,fullfile(carpeta,'Metricas_SIMULINK.csv'));
% Exporta una tabla calculada a CSV para revisarla y compartirla.
writetable(verificacion,fullfile(carpeta,'Verificacion_MATLAB_vs_SIMULINK.csv'));
% Conserva parametros y registros numericos de esta ejecucion en un MAT.
save(fullfile(carpeta,'REMUS_SIMULINK_completo.mat'),'resultado');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
auvSL_graficar(resultado);
% Inicia una operacion que puede fallar para poder conservar datos o liberar recursos.
try
    % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
    auvSL_vista3D('guardar',carpeta);
% Recupera el error de la operacion anterior y aplica el tratamiento indicado.
catch causa
    % Informa una limitacion o comprobacion fallida sin ocultarla.
    warning('AUV:Imagen','No se pudo guardar la imagen 3D: %s',causa.message);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Guarda la estructura y parametros actuales del modelo.
save_system(modelo,fullfile(base,[modelo '.slx']));
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('\nRESULTADOS OBTENIDOS EN ESTA EJECUCION\n');disp(metricas);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('COMPROBACION CONTRA EL PROGRAMA MATLAB\n');disp(verificacion);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if all(verificacion.Coincide)
    % Escribe informacion numerica o instrucciones en la consola o archivo indicado.
    fprintf('VERIFICACION APROBADA: ambos casos coinciden dentro de las tolerancias.\n');
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Informa una limitacion o comprobacion fallida sin ocultarla.
    warning('AUV:Diferencia', ...
        ['La verificacion NO aprobo. Los resultados se guardaron, pero no deben ', ...
        'presentarse como equivalentes al programa anterior. Revisa el CSV de verificacion.']);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Datos y figuras: %s\n',carpeta);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Abrir Controladores: operaciones de cabeceo. Panel_de_resultados: indicadores y Scopes.\n');
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Para repetir la animacion con pausa, velocidad y barra de tiempo: REPRODUCIR_AUV_3D\n');
% Deja la estructura calculada disponible en el Workspace o en el modelo indicado.
assignin('base','resultadoSimulinkAUV',resultado);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargout==0,clear resultado;end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function A=leer(salida)
% Define names para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
names={'ref','x','est','act','cmd','calculos','indicadores','holgura','imu'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(names)
    % Define ts para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    ts=salida.get(names{j});
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(isa(ts,'timeseries'),'AUV:Registro','Falta el registro timeseries %s.',names{j});
    % Define data para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    data=ts.Data;n=numel(ts.Time);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if size(data,1)~=n,data=reshape(data,[],n)';end
    % Define data para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    data=reshape(data,n,[]);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    A.(names{j})=data;
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if j==1
        % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
        A.t=ts.Time(:);
    % Atiende el caso alternativo cuando la condicion anterior es falsa.
    else
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(isequal(A.t,ts.Time(:)),'AUV:Tiempo','Registros no sincronizados.');
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function T=verificar(A,B,nombre)
% No usa las cifras antiguas como objetivo: compara dos ejecuciones actuales.
% Define mismoTiempo para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
mismoTiempo=numel(A.t)==numel(B.t);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if mismoTiempo,mismoTiempo=max(abs(A.t-B.t))<1e-9;end
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if mismoTiempo
    % Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
    dx=max(abs(A.x(:)-B.x(:)));
    % Define ds para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    ds=max(abs(A.est(:,1:3)-B.est),[],'all');
    % Define dr para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    dr=max(abs(A.ref(:,1:2)-B.ref),[],'all');
    % Define da para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    da=max(abs(A.act(:)-B.act(:)));
    % Define dc para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    dc=max(abs(A.cmd(:)-B.cmd(:)));
    % Define dh para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    dh=max(abs(A.holgura-B.holgura));
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
    dx=inf;ds=inf;dr=inf;da=inf;dc=inf;dh=inf;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Estados: unidades mixtas, usadas solo para equivalencia numerica.
% Angulos rad; actuacion incluye rad y rpm. Se reporta cada grupo por separado.
% Define ok para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
ok=mismoTiempo && dx<1e-7 && ds<1e-8 && dr<1e-10 && da<1e-7 && dc<1e-7 && dh<1e-7;
% Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
T=table({nombre},mismoTiempo,dx,ds,dr,da,dc,dh,ok, ...
    'VariableNames',{'Metodo','Mismo_tiempo','Dif_estado_unidades_mixtas', ...
    'Dif_estimacion_rad','Dif_referencia_rad','Dif_act_rad_rpm', ...
    'Dif_orden_rad_rpm','Dif_holgura_m','Coincide'});
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function T=medir(casos,P,nombres)
% Define n para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
n=2;dur=zeros(n,1);completo=false(n,1);rp=dur;ry=dur;rs=dur;rt=dur;rec=dur;hol=dur;sat=dur;
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:n
    % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
    A=casos{j};e=envolver(A.x(:,11:12)-A.ref(:,1:2))*180/pi;
    % Define dur(j) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    dur(j)=A.t(end);completo(j)=A.completo;
    % Define rp(j) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    rp(j)=sqrt(mean(e(:,1).^2));ry(j)=sqrt(mean(e(:,2).^2));
    % Define rs(j) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    rs(j)=sqrt(mean((A.act(:,2)*180/pi).^2));rt(j)=sqrt(mean((A.act(:,1)*180/pi).^2));
    % Define rec(j) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    rec(j)=sum(sqrt(sum(diff(A.x(:,7:9)).^2,2)));hol(j)=min(A.holgura);
    % Define sat(j) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    sat(j)=100*mean(abs(A.cmd(:,2))>=P.limiteTimones-1e-9);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
T=table(nombres,dur,completo,rp,ry,rs,rt,rec,hol,sat,'VariableNames', ...
    {'Metodo','Duracion_s','Ensayo_completo','RMSE_cabeceo_deg','RMSE_rumbo_deg', ...
    'RMS_planos_reales_deg','RMS_timon_real_deg','Recorrido_m','Holgura_min_m','Saturacion_orden_planos_pct'});
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function T=tablaSenales(A)
% Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
T=table(A.t,A.ref(:,1)*180/pi,A.x(:,11)*180/pi,A.est(:,2)*180/pi, ...
    A.calculos(:,1)*180/pi,A.indicadores(:,1),A.indicadores(:,3), ...
    A.calculos(:,2),A.calculos(:,3:5)*180/pi,A.cmd(:,2)*180/pi,A.act(:,2)*180/pi, ...
    A.holgura,A.calculos(:,9),A.x(:,7:9), ...
    'VariableNames',{'Tiempo_s','Cabeceo_deseado_deg','Cabeceo_real_deg','Cabeceo_estimado_deg', ...
    'Error_estimado_deg','Error_verdadero_deg','RMSE_acumulado_deg','Integral_rad_s', ...
    'Aportes_q_error_integral_deg','Orden_planos_deg','Planos_reales_deg','Holgura_m','Anti_windup','Posicion_NED_m'});
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function y=envolver(x)
% Define y para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
y=atan2(sin(x),cos(x));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
