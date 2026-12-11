% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auv11_bloques.m
% Objetivo: Utilidades de construccion: subsistemas, puertos, conexiones, ganancias, constantes y anotaciones. No calcula el movimiento del vehiculo.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function h=auv11_bloques(operacion,varargin)
% Utilidades para construir bloques; no realizan dinamica del AUV.
% Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
h=[];
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch operacion
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sub'
        % Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        b=varargin{1};entradas=varargin{2};salidas=varargin{3};pos=varargin{4};
        % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
        add_block('built-in/Subsystem',b,'Position',pos);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        Simulink.SubSystem.deleteContents(b);
        % Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
        for j=1:numel(entradas)
            % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
            add_block('simulink/Ports & Subsystems/In1',[b '/' entradas{j}], ...
                'Port',num2str(j),'Position',[25 80*j 55 80*j+20]);
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
        % Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
        for j=1:numel(salidas)
            % Agrega el bloque indicado y configura sus parametros y posicion para que la operacion sea visible.
            add_block('simulink/Ports & Subsystems/Out1',[b '/' salidas{j}], ...
                'Port',num2str(j),'Position',[1080 80*j 1110 80*j+20]);
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'c'
        % Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        b=varargin{1};origen=varargin{2};destino=varargin{3};
        % Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        h=add_line(b,origen,destino,'autorouting','on');
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if numel(varargin)>3,set_param(h,'Name',varargin{4});end
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'gain'
        % Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        b=varargin{1};nombre=varargin{2};ganancia=varargin{3};pos=varargin{4};
        % Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        h=add_block('simulink/Math Operations/Gain',[b '/' nombre],'Gain',ganancia,'Position',pos);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'const'
        % Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        b=varargin{1};nombre=varargin{2};valor=varargin{3};pos=varargin{4};
        % Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        h=add_block('simulink/Sources/Constant',[b '/' nombre],'Value',valor,'Position',pos);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'select'
        % Define b para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        b=varargin{1};nombre=varargin{2};ancho=varargin{3};indice=varargin{4};pos=varargin{5};
        % Define h para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        h=add_block('simulink/Signal Routing/Selector',[b '/' nombre], ...
            'NumberOfDimensions','1','IndexMode','One-based', ...
            'IndexOptionArray',{'Index vector (dialog)'},'IndexParamArray',{indice}, ...
            'InputPortWidth',num2str(ancho),'Position',pos);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'nota'
        % Define a para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        a=Simulink.Annotation(varargin{1},varargin{3});
        % Define a.Position para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        a.Position=varargin{2};a.FontSize=12;
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise
        % Interrumpe con una explicacion del problema detectado.
        error('AUV11:Bloques','Operacion de construccion desconocida.');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
