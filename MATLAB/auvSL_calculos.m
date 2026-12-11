% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_calculos.m
% Objetivo: Operaciones matematicas sin memoria oculta: derivadas de planta, referencia, sensores, rumbo, servo y holgura. Seleccionar operacion y argumentos.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function varargout=auvSL_calculos(operacion,varargin)
% Operaciones sin memoria oculta: los estados pertenecen a los bloques.
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch operacion
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'planta'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=varargin{1};act=varargin{2};P=varargin{3};t=varargin{4};
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [dx,~,M]=remus100(x,act,P.Vc,P.betaVc,P.wc);
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if t>=P.pulsoInicio && t<P.pulsoFin
            % Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
            dx(1:6)=dx(1:6)+M\P.momentoPerturbador;
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={dx};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'referencia'
        % Define anterior para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        anterior=varargin{1};t=varargin{2};P=varargin{3};
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if t<5,th=0;elseif t<15,th=-3*pi/180;elseif t<25,th=3*pi/180;else,th=0;end
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if t>=10 && t<20,ps=5*pi/180;else,ps=0;end
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [a,b,c]=refModel(anterior(1),anterior(2),anterior(3),th,3*pi/180,1,.8,P.h,1);
        % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
        [d,e,f]=refModel(anterior(4),anterior(5),anterior(6),ps,5*pi/180,1,.3,P.h,1);
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={[a;d;e;f;th;ps],[a;b;c;d;e;f]};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'sensores'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=varargin{1};act=varargin{2};anterior=varargin{3};t=varargin{4};P=varargin{5};
        % Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
        dx=auvSL_calculos('planta',x,act,P,t);R=rotacion(x(10:12));
        % Calcula o asigna indice de muestra; conserva el orden de operaciones escrito en la expresion.
        k=round(t/P.h)+1;
        % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
        assert(k>=1 && k<=size(P.ruido,2),'AUV:Tiempo','Tiempo fuera de la tabla de ruido.');
        % Define n para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        n=P.ruido(:,k);
        % Calcula o asigna fuerza especifica medida por el acelerometro virtual, en m/s^2; conserva el orden de operaciones escrito en la expresion.
        acc=dx(1:3)+cross(x(4:6),x(1:3))-R'*[0;0;P.g]+P.biasAcc+P.sigmaAcc*n(1:3);
        % Calcula o asigna velocidades angulares medidas por el giroscopio virtual, en rad/s; conserva el orden de operaciones escrito en la expresion.
        gyro=x(4:6)+P.biasGyro+P.sigmaGyro*n(4:6);
        % Calcula o asigna campo magnetico medido en ejes del cuerpo, en microteslas; conserva el orden de operaciones escrito en la expresion.
        mag=R'*P.B+P.sigmaMag*n(7:9);
        % Define phi para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        phi=atan2(-acc(2),-acc(3));theta=atan2(acc(1),hypot(acc(2),acc(3)));
        % Define am para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        am=[phi;theta;rumbo(mag,phi,theta)];
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if k==1
            % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
            est=am;
        % Atiende el caso alternativo cuando la condicion anterior es falsa.
        else
            % Define phi para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
            phi=anterior(1);theta=anterior(2);ct=cos(theta);
            % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
            assert(abs(ct)>.01,'AUV:Euler','Estimador cerca de singularidad de Euler.');
            % Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
            T=[1 sin(phi)*sin(theta)/ct cos(phi)*sin(theta)/ct; ...
                0 cos(phi) -sin(phi);0 sin(phi)/ct cos(phi)/ct];
            % Define pred para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
            pred=anterior(1:3)+P.h*T*anterior(4:6);
            % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
            est=pred;
            % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
            est(1:2)=pred(1:2)+(1-exp(-P.h/P.tauTilt))*envolver(am(1:2)-pred(1:2));
            % Define ym para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
            ym=rumbo(mag,est(1),est(2));
            % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
            est(3)=envolver(pred(3)+(1-exp(-P.h/P.tauYaw))*envolver(ym-pred(3)));
            % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
            est(1)=envolver(est(1));
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={[est;gyro],[acc;gyro;mag]};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'rumbo'
        % Define s para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        s=varargin{1};r=varargin{2};integral=varargin{3};
        % Equivalente a integralSMCheading con K_sigma=0, lambda=.1,
        % K_d=.5, K_nomoto=.25, T_nomoto=1 (configuracion anterior).
        % Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
        e=envolver(s(3)-r(2));er=s(6)-r(3);
        % Define rrDot para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        rrDot=r(4)-2*.1*er-.1^2*e;
        % Define rr para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        rr=r(3)-2*.1*e-.1^2*integral;
        % Define delta para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        delta=(rrDot+rr-.5*(s(6)-rr))/.25;
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={delta,e};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'antiwindup'
        % Define raw para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        raw=varargin{1};e=varargin{2};P=varargin{3};
        % Define du para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        du=P.gi*e;
        % Define bloqueado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        bloqueado=(raw>P.limiteTimones && du>0)||(raw<-P.limiteTimones && du<0);
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={e*double(~bloqueado),double(bloqueado)};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'servo'
        % Calcula o asigna angulos realmente alcanzados por los actuadores y rpm; conserva el orden de operaciones escrito en la expresion.
        act=varargin{1};cmd=varargin{2};P=varargin{3};
        % Calcula o asigna variacion relativa entre aproximaciones consecutivas; conserva el orden de operaciones escrito en la expresion.
        cambio=(1-exp(-P.h/P.tauServo))*(cmd(1:2)-act(1:2));
        % Calcula o asigna variacion relativa entre aproximaciones consecutivas; conserva el orden de operaciones escrito en la expresion.
        cambio=max(-P.velocidadServo*P.h,min(P.velocidadServo*P.h,cambio));
        % Define nuevo para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        nuevo=[max(-P.limiteTimones,min(P.limiteTimones,act(1:2)+cambio)); ...
            min(P.limiteRPM,max(0,cmd(3)))];
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={nuevo};
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'holgura'
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=varargin{1};P=varargin{2};R=rotacion(x(10:12));a=R(:,1);
        % Define extension para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        extension=abs(a)*(P.longitudCuerpo/2)+P.radioCuerpo*sqrt(max(0,1-a.^2))+P.margen;
        % Define varargout para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        varargout={min([x(7:9)-extension;P.tanque(:)-x(7:9)-extension])};
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise
        % Interrumpe con una explicacion del problema detectado.
        error('AUV:Operacion','Operacion desconocida: %s',operacion);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function R=rotacion(a)
% Define p para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
p=a(1);t=a(2);y=a(3);
% Define Rx para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Rx=[1 0 0;0 cos(p) -sin(p);0 sin(p) cos(p)];
% Define Ry para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Ry=[cos(t) 0 sin(t);0 1 0;-sin(t) 0 cos(t)];
% Define Rz para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Rz=[cos(y) -sin(y) 0;sin(y) cos(y) 0;0 0 1];R=Rz*Ry*Rx;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function y=rumbo(m,p,t)
% Define xx para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
xx=m(1)*cos(t)+m(2)*sin(p)*sin(t)+m(3)*cos(p)*sin(t);
% Define yy para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
yy=m(2)*cos(p)-m(3)*sin(p);y=atan2(-yy,xx);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function y=envolver(x)
% Define y para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
y=atan2(sin(x),cos(x));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
