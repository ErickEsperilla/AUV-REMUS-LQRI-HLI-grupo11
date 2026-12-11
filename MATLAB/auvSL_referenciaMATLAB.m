% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_referenciaMATLAB.m
% Objetivo: Ensayo de referencia independiente conservado del proyecto anterior para verificar equivalencia numerica. Entradas metodo y P; salida registro A.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function A=auvSL_referenciaMATLAB(modo,P)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
clear integralSMCheading
% Define r0 para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
r0=rng;restaurar=onCleanup(@() rng(r0)); %#ok<NASGU>
% Fija o restaura el generador para reproducir el mismo ruido sensorial.
rng(P.semilla,'twister');h=P.h;t=(0:h:P.T)';N=numel(t);
% Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
x=[2.1;zeros(5,1);P.inicio(:);0;0;0];
% Calcula o asigna angulos realmente alcanzados por los actuadores y rpm; conserva el orden de operaciones escrito en la expresion.
act=[0;0;P.RPMInicial];xi=0;intPID=0;
% Calcula o asigna referencia filtrada de cabeceo, en rad; conserva el orden de operaciones escrito en la expresion.
thd=0;qd=0;athd=0;psid=0;rd=0;apsid=0;
% Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
est=[];gprev=[];
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
[~,~,M]=remus100();Kp=M(5,5)*.8^2;Kd=M(5,5)*2*.8*.8;Ki=Kp*.8/10;
% Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
A.t=t;A.x=zeros(N,12);A.act=zeros(N,3);A.cmd=zeros(N,3);
% Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
A.ref=zeros(N,2);A.est=zeros(N,3);A.holgura=zeros(N,1);A.completo=true;
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for k=1:N
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(all(isfinite(x)) && abs(x(11))<80*pi/180,'Estado fuera de rango en t=%.2f.',t(k));
    % Calcula o asigna derivadas calculadas del movimiento del vehiculo; conserva el orden de operaciones escrito en la expresion.
    dx=plantaTanque(x,act,P,t(k));R=Rned(x(10:12)');
    % Calcula o asigna funcion o fuerza especifica utilizada en este calculo local; conserva el orden de operaciones escrito en la expresion.
    f=dx(1:3)+cross(x(4:6),x(1:3))-R'*[0;0;P.g];
    % Calcula o asigna fuerza especifica medida por el acelerometro virtual, en m/s^2; conserva el orden de operaciones escrito en la expresion.
    acc=f+P.biasAcc+P.sigmaAcc*randn(3,1);
    % Calcula o asigna velocidades angulares medidas por el giroscopio virtual, en rad/s; conserva el orden de operaciones escrito en la expresion.
    gyro=x(4:6)+P.biasGyro+P.sigmaGyro*randn(3,1);
    % Calcula o asigna campo magnetico medido en ejes del cuerpo, en microteslas; conserva el orden de operaciones escrito en la expresion.
    mag=R'*P.B+P.sigmaMag*randn(3,1);
    % Define am para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    am=orientacionAM(acc',mag');
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if k==1,est=am;else
        % Define pred para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        pred=est+h*tasaEuler(est,gprev);
        % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
        est(1:2)=pred(1:2)+(1-exp(-h/P.tauTilt))*wrap(am(1:2)-pred(1:2));
        % Define ym para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        ym=rumbo(mag',est(1),est(2));
        % Calcula o asigna orientacion estimada mediante el filtro complementario; conserva el orden de operaciones escrito en la expresion.
        est(3)=wrap(pred(3)+(1-exp(-h/P.tauYaw))*wrap(ym-pred(3)));est(1)=wrap(est(1));
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Define gprev para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    gprev=gyro;
    % Referencias de orientacion iguales para PID y LQRi.
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if t(k)<5,thref=0;elseif t(k)<15,thref=-3*pi/180;elseif t(k)<25,thref=3*pi/180;else,thref=0;end
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if t(k)>=10 && t(k)<20,psiref=5*pi/180;else,psiref=0;end
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    [thd,qd,athd]=refModel(thd,qd,athd,thref,3*pi/180,1,.8,h,1);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    [psid,rd,apsid]=refModel(psid,rd,apsid,psiref,5*pi/180,1,.3,h,1);
    % Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
    e=wrap(est(2)-thd);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==1
        % Define dsFisico para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        dsFisico=Kp*e+Kd*gyro(2)+Ki*intPID;
    % Atiende el caso alternativo cuando la condicion anterior es falsa.
    else
        % Define dsFisico para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
        dsFisico=P.LQRi.delta0-P.LQRi.K*[gyro(2);e;xi];
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Define dr para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    dr=integralSMCheading(est(3),gyro(3),psid,rd,apsid,.5,0,.1,.1,5/20,1,h);
    % Calcula o asigna orden limitada de timon, planos y helice; conserva el orden de operaciones escrito en la expresion.
    cmd=[lim(dr,P.limiteTimones);lim(dsFisico,P.limiteTimones);P.RPMFinal];
    % Calcula o asigna menor separacion de la envolvente con el tanque, en m; conserva el orden de operaciones escrito en la expresion.
    holgura=separacion(x,P);
    % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
    A.x(k,:)=x';A.act(k,:)=act';A.cmd(k,:)=cmd';A.ref(k,:)=[thd psid];
    % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
    A.est(k,:)=est;A.holgura(k)=holgura;
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if holgura<0
        % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
        A.completo=false;fprintf('Ensayo %d detenido por limite geometrico a %.2f s.\n',modo,t(k));break;
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Misma limitacion de integrador en ambos metodos cuando empuja al limite.
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if modo==1,du=Ki*e;else,du=-P.LQRi.K(3)*e;end
    % Define bloqueado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    bloqueado=(dsFisico>P.limiteTimones && du>0)||(dsFisico<-P.limiteTimones && du<0);
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if ~bloqueado
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if modo==1,intPID=intPID+h*e;else,xi=xi+h*e;end
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if k<N
        % Actuacion retenida durante el paso. Los sensores usan act actual.
        % Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
        x=rk4(@plantaTanque,h,x,act,P,t(k));
        % Calcula o asigna variacion relativa entre aproximaciones consecutivas; conserva el orden de operaciones escrito en la expresion.
        cambio=(1-exp(-h/P.tauServo))*(cmd(1:2)-act(1:2));
        % Calcula o asigna variacion relativa entre aproximaciones consecutivas; conserva el orden de operaciones escrito en la expresion.
        cambio=max(-P.velocidadServo*h,min(P.velocidadServo*h,cambio));
        % Calcula o asigna angulos realmente alcanzados por los actuadores y rpm; conserva el orden de operaciones escrito en la expresion.
        act(1:2)=max(-P.limiteTimones,min(P.limiteTimones,act(1:2)+cambio));
        % Calcula o asigna angulos realmente alcanzados por los actuadores y rpm; conserva el orden de operaciones escrito en la expresion.
        act(3)=min(P.limiteRPM,max(0,cmd(3)));
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna campos separados del protocolo de comunicacion; conserva el orden de operaciones escrito en la expresion.
campos={'t','x','act','cmd','ref','est','holgura'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:numel(campos),A.(campos{j})=A.(campos{j})(1:k,:);end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function dx=plantaTanque(x,ui,P,t)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
[dx,~,M]=remus100(x,ui,P.Vc,P.betaVc,P.wc);
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if t>=P.pulsoInicio && t<P.pulsoFin,dx(1:6)=dx(1:6)+M\P.momentoPerturbador;end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function d=separacion(x,P)
% Calcula o asigna ponderacion de la correccion de actuacion; conserva el orden de operaciones escrito en la expresion.
R=Rned(x(10:12)');a=R(:,1);
% Calcula o asigna error angular envuelto entre -pi y pi, en rad; conserva el orden de operaciones escrito en la expresion.
e=abs(a)*(P.longitudCuerpo/2)+P.radioCuerpo*sqrt(max(0,1-a.^2))+P.margen;
% Define p para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
p=x(7:9);d=min([p-e;P.tanque(:)-p-e]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function R=Rned(a)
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
function a=orientacionAM(f,m)
% Define p para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
p=atan2(-f(2),-f(3));t=atan2(f(1),hypot(f(2),f(3)));
% Define a para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
a=[p t rumbo(m,p,t)];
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
function da=tasaEuler(a,w)
% Define p para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
p=a(1);t=a(2);c=cos(t);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(abs(c)>0.01,'Estimador cerca de singularidad de Euler.');
% Calcula o asigna tabla de comprobacion o transformacion local segun la funcion; conserva el orden de operaciones escrito en la expresion.
T=[1 sin(p)*sin(t)/c cos(p)*sin(t)/c;0 cos(p) -sin(p);0 sin(p)/c cos(p)/c];
% Define da para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
da=(T*w(:))';
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function y=wrap(x),y=atan2(sin(x),cos(x));end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function y=lim(x,L),y=max(-L,min(L,x));end

