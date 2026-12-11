% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: REPRODUCIR_AUV_3D.m
% Objetivo: Reproduce datos calculados con pausa, velocidad y seleccion de muestra. No vuelve a simular ni modifica resultados.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function REPRODUCIR_AUV_3D(resultado)
% Reproduce datos calculados: pausa, velocidad y seleccion de instante.
% Uso posterior: REPRODUCIR_AUV_3D o REPRODUCIR_AUV_3D(resultadoSimulinkAUV)
% Esta opcion no vuelve a simular ni modifica los resultados guardados.
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargin<1
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if evalin('base','exist(''resultadoSimulinkAUV'',''var'')')
        % Define resultado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        resultado=evalin('base','resultadoSimulinkAUV');
    % Atiende el caso alternativo cuando la condicion anterior es falsa.
    else
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [f,p]=uigetfile('REMUS_SIMULINK_completo.mat','Selecciona los resultados de la simulacion');
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if isequal(f,0),return;end
        % Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
        D=load(fullfile(p,f),'resultado');
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(isfield(D,'resultado'),'AUV:Datos','El archivo no contiene resultado.');
        % Define resultado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        resultado=D.resultado;
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(isfield(resultado,'casos') && numel(resultado.casos)>=2,'AUV:Datos','Faltan los dos casos calculados.');
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=resultado.parametros;P.modo=2;P.comparacionPID=resultado.casos{1};A=resultado.casos{2};
% Define fig para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fig=auvSL_vista3D('crear',P);N=numel(A.t);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
setappdata(fig,'pausa',false);setappdata(fig,'solicitud',0);setappdata(fig,'velocidad',1);
% Define boton para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
boton=uicontrol(fig,'Style','togglebutton','String','Pausa','Units','normalized', ...
    'Position',[.04 .018 .07 .03],'Callback',@(h,~) cambiarPausa(fig,h));
% Define control para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
control=uicontrol(fig,'Style','slider','Units','normalized','Position',[.12 .018 .29 .03], ...
    'Min',1,'Max',max(2,N),'Value',1,'SliderStep',[1/max(1,N-1) min(1,10/max(1,N-1))], ...
    'Callback',@(h,~) setappdata(fig,'solicitud',round(get(h,'Value'))));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
uicontrol(fig,'Style','popupmenu','Units','normalized','Position',[.42 .018 .07 .03], ...
    'String',{'0.5x','1x','2x','4x'},'Value',2,'Callback',@(h,~) cambiarVelocidad(fig,h));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
uicontrol(fig,'Style','pushbutton','Units','normalized','Position',[.50 .018 .055 .03], ...
    'String','Cerrar','Callback',@(~,~) delete(fig));
% Calcula o asigna indice de muestra; conserva el orden de operaciones escrito en la expresion.
k=1;
% Repite el procedimiento mientras se mantenga la condicion, por ejemplo hasta recibir respuesta o cerrar la ventana.
while isgraphics(fig)
    % Refresca las graficas y atiende las acciones de la ventana.
    drawnow;
    % Define pedido para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    pedido=getappdata(fig,'solicitud');
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if pedido>0
        % Calcula o asigna indice de muestra; conserva el orden de operaciones escrito en la expresion.
        k=max(1,min(N,pedido));setappdata(fig,'solicitud',0);
        % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
        auvSL_vista3D('historial',A,k);
        % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
        auvSL_vista3D('paso',auvSL_muestra3D(A,k),P);
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if ~isgraphics(fig),break;end
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        set(control,'Value',k);
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if getappdata(fig,'pausa')
        % Permite ver la reproduccion sin avanzar el calculo fisico de un nuevo ensayo.
        pause(.03);continue
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Define reloj para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    reloj=tic;
    % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
    auvSL_vista3D('historial',A,k);
    % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
    auvSL_vista3D('paso',auvSL_muestra3D(A,k),P);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if ~isgraphics(fig),break;end
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    set(control,'Value',k);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if k==N
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        setappdata(fig,'pausa',true);set(boton,'Value',1,'String','Continuar');
        % Actualiza o gestiona la vista con los datos calculados; la visualizacion no modifica la planta.
        auvSL_vista3D('terminar');continue
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Define salto para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    salto=max(1,round(1/(P.h*P.fpsVisual)));
    % Define siguiente para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    siguiente=min(N,k+salto);
    % Define espera para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    espera=(A.t(siguiente)-A.t(k))/getappdata(fig,'velocidad')-toc(reloj);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if espera>0,pause(espera);end
    % Calcula o asigna indice de muestra; conserva el orden de operaciones escrito en la expresion.
    k=siguiente;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function cambiarPausa(fig,h)
% Define pausado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
pausado=logical(get(h,'Value'));setappdata(fig,'pausa',pausado);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if pausado,set(h,'String','Continuar');else,set(h,'String','Pausa');end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function cambiarVelocidad(fig,h)
% Define valores para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
valores=[.5 1 2 4];setappdata(fig,'velocidad',valores(get(h,'Value')));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
