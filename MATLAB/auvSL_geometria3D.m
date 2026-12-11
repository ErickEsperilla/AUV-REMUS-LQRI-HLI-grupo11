% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_geometria3D.m
% Objetivo: Genera casco ilustrativo y transformacion rigida FRD->NED; incluye comprobaciones de signos de cabeceo y rumbo. No es un CAD oficial.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function G=auvSL_geometria3D(operacion,valor)
% Geometria ilustrativa en FRD; pose rigida FRD -> NED sin amplificar angulos.
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch operacion
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'pose'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=valor(:);p=x(10);t=x(11);y=x(12);
        % Define Rx para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        Rx=[1 0 0;0 cos(p) -sin(p);0 sin(p) cos(p)];
        % Define Ry para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        Ry=[cos(t) 0 sin(t);0 1 0;-sin(t) 0 cos(t)];
        % Define Rz para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        Rz=[cos(y) -sin(y) 0;sin(y) cos(y) 0;0 0 1];
        % Define G para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        G=[Rz*Ry*Rx x(7:9);0 0 0 1];
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'casco'
        % Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
        L=valor(1);radio=valor(2);
        % Define xx para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        xx=linspace(-L/2,L/2,49);r=radio*ones(size(xx));
        % Define nariz para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        nariz=xx>.36*L;cola=xx<-.36*L;
        % Define r(nariz) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        r(nariz)=radio*sqrt(max(0,1-((xx(nariz)-.36*L)/(.14*L)).^2));
        % Define r(cola) para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        r(cola)=radio*(.25+.75*(xx(cola)+L/2)/(.14*L));
        % Define a para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        a=linspace(0,2*pi,33)';
        % Define G para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        G=struct('X',repmat(xx,numel(a),1),'Y',cos(a)*r,'Z',sin(a)*r);
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'autoprueba'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=zeros(12,1);x(7:9)=[10;6;2.5];H=auvSL_geometria3D('pose',x);
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(norm(H*[0;0;0;1]-[10;6;2.5;1])<1e-12,'AUV:Pose','Traslacion incorrecta.');
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x(11)=pi/2;H=auvSL_geometria3D('pose',x);v=H(1:3,1:3)*[1;0;0];
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(norm(v-[0;0;-1])<1e-12,'AUV:Pose','Cabeceo positivo debe elevar la proa en NED.');
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x(11)=0;x(12)=pi/2;H=auvSL_geometria3D('pose',x);v=H(1:3,1:3)*[1;0;0];
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(norm(v-[0;1;0])<1e-12,'AUV:Pose','Rumbo de 90 grados debe apuntar al este.');
        % Calcula o asigna ponderacion de la correccion de actuacion; conserva el orden de operaciones escrito en la expresion.
        R=H(1:3,1:3);
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(norm(R'*R-eye(3),'fro')<1e-12 && abs(det(R)-1)<1e-12, ...
            'AUV:Pose','La transformacion debe ser una rotacion rigida.');
        % Define G para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        G=true;
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise
        % Interrumpe con una explicacion del problema detectado.
        error('AUV:Geometria','Operacion geometrica no reconocida.');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
