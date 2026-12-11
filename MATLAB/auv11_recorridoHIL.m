% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function A=auv11_recorridoHIL(P,C,O)
% Un paso del controlador ocurre EN LA PLACA, antes de avanzar la planta.
% Conserva ruido, orden de actualizacion y RK4 del proyecto revisado.
clear integralSMCheading % Reinicia el integrador auxiliar de rumbo del MSS.
r0=rng;restaurar=onCleanup(@() rng(r0)); %#ok<NASGU>
rng(P.semilla,'twister');h=P.h;t=(0:h:P.T)';N=numel(t); % Reloj virtual fijo.
x=P.x0;act=[0;0;P.RPMInicial];xi=0; % Estado inicial y referencia integral local.
thd=0;qd=0;athd=0;psid=0;rd=0;apsid=0;est=[];gprev=[];
A.t=t;A.x=zeros(N,12);A.act=zeros(N,3);A.cmd=zeros(N,3);
A.ref=zeros(N,6);A.est=zeros(N,6);A.holgura=zeros(N,1);
A.calculos=zeros(N,9);A.indicadores=zeros(N,4);A.xiSiguiente=zeros(N,1);
A.diferenciaAlgoritmo=zeros(N,1);A.calculo_us=zeros(N,1);
A.idaVuelta_s=zeros(N,1);A.intentos=zeros(N,1);
A.preparacion_s=zeros(N,1);A.poscomunicacion_s=zeros(N,1);
A.dibujo_s=zeros(N,1);A.envio_s=zeros(N,1);A.lectura_s=zeros(N,1);
A.relojInicio_s=zeros(N,1);A.relojOrden_s=zeros(N,1);A.relojFin_s=zeros(N,1);
A.retrasoInicio_s=zeros(N,1);A.ciclo_s=zeros(N,1);A.retrasoFin_s=zeros(N,1);
A.vencimientoIncumplido=false(N,1); % Incluye comunicacion, planta y dibujo.
A.completo=false;A.fallo='';A.tiempoRealSolicitado=O.TiempoReal;
A.cerradoPorUsuario=false;A.fechaInicio=datestr(now,30);
sumaError=zeros(1,2);fig=[];
if O.Animacion
    fig=auvSL_vista3D('crear',P); % Construye graficos ANTES de iniciar el reloj.
    set(fig,'Name','HIL en curso - cabeceo ESP32, REMUS simulado');
    set(fig,'CloseRequestFcn',@pedirParada); % Cerrar la ventana solicita una parada.
    setappdata(fig,'pararHIL',false);
end
validas=0;reloj=tic; % Cero del tiempo fisico, despues de configurar y abrir la vista.
for k=1:N
    try
        if O.Animacion && (~isgraphics(fig) || getappdata(fig,'pararHIL'))
            A.cerradoPorUsuario=true;break % No vuelve a calcular con la placa.
        end
        if O.TiempoReal
            auvTIF_esperar(reloj,t(k)); % Espera hasta el instante absoluto k*h.
        end
        A.relojInicio_s(k)=toc(reloj); % Inicio observado, no supuesto.
        assert(all(isfinite(x)) && abs(x(11))<80*pi/180, ...
            'AUV11:Estado','Estado fuera de rango en t=%.2f.',t(k));
        dx=plantaTanque(x,act,P,t(k));R=Rned(x(10:12)');
        % Sensores VIRTUALES; misma semilla y mismo orden de ruido que la referencia.
        f=dx(1:3)+cross(x(4:6),x(1:3))-R'*[0;0;P.g];
        acc=f+P.biasAcc+P.sigmaAcc*randn(3,1);
        gyro=x(4:6)+P.biasGyro+P.sigmaGyro*randn(3,1);
        mag=R'*P.B+P.sigmaMag*randn(3,1);am=orientacionAM(acc',mag');
        if k==1
            est=am; % Inicializa la actitud con acelerometro y magnetometro virtuales.
        else
            pred=est+h*tasaEuler(est,gprev); % Prediccion con el gyro ANTERIOR.
            est(1:2)=pred(1:2)+(1-exp(-h/P.tauTilt))*wrap(am(1:2)-pred(1:2));
            ym=rumbo(mag',est(1),est(2));
            est(3)=wrap(pred(3)+(1-exp(-h/P.tauYaw))*wrap(ym-pred(3)));
            est(1)=wrap(est(1));
        end
        gprev=gyro; % Se usara en la prediccion siguiente.
        if t(k)<5,thref=0;elseif t(k)<15,thref=-3*pi/180; ...
        elseif t(k)<25,thref=3*pi/180;else,thref=0;end
        if t(k)>=10 && t(k)<20,psiref=5*pi/180;else,psiref=0;end
        [thd,qd,athd]=refModel(thd,qd,athd,thref,3*pi/180,1,.8,h,1);
        [psid,rd,apsid]=refModel(psid,rd,apsid,psiref,5*pi/180,1,.3,h,1);
        e=wrap(est(2)-thd); % Convencion: estimado menos deseado.
        A.preparacion_s(k)=toc(reloj)-A.relojInicio_s(k);
        remoto=auv11_enviarPaso(C,k-1,thd,est(2),gyro(2)); % USB: ejecuta LQRi REAL.
        A.relojOrden_s(k)=toc(reloj); % Instante en que la orden llego a MATLAB.
        [local,xiNuevo]=auv11_paso(thd,est(2),gyro(2),xi,P); % Solo comprobacion.
        A.diferenciaAlgoritmo(k)=max([abs(local-remoto.vector) ...
            abs(xiNuevo-remoto.xiSiguiente)]); % Incluye memoria de la ultima muestra.
        dr=integralSMCheading(est(3),gyro(3),psid,rd,apsid,.5,0,.1,.1,5/20,1,h);
        cmd=[lim(dr,P.limiteTimones);remoto.delta;P.RPMFinal]; % Usa salida ESP32.
        holgura=separacion(x,P); % Distancia geometrica minima al volumen del tanque.
        A.x(k,:)=x';A.act(k,:)=act';A.cmd(k,:)=cmd';
        A.ref(k,:)=[thd psid rd apsid thref psiref];A.est(k,:)=[est gyro'];
        A.holgura(k)=holgura;A.calculos(k,:)=remoto.vector;
        A.xiSiguiente(k)=remoto.xiSiguiente;
        A.calculo_us(k)=remoto.calculo_us;A.idaVuelta_s(k)=remoto.idaVuelta_s;
        A.intentos(k)=remoto.intentos;
        A.envio_s(k)=remoto.envio_s;A.lectura_s(k)=remoto.lectura_s;
        errores=wrap(x(11:12)'-[thd psid])*180/pi; % Error verdadero, en grados.
        sumaError=sumaError+errores.^2;
        A.indicadores(k,:)=[errores(1) e*180/pi sqrt(sumaError/k)];
        xi=xiNuevo; % Referencia local independiente; NUNCA manda a la planta.
        validas=k; % Esta fila tiene respuesta autentica de la placa.
        if k<N && holgura>=0
            x=rk4(@plantaTanque,h,x,act,P,t(k)); % Integra con actuacion actual retenida.
            cambio=(1-exp(-h/P.tauServo))*(cmd(1:2)-act(1:2)); % Servo de primer orden.
            cambio=max(-P.velocidadServo*h,min(P.velocidadServo*h,cambio));
            act(1:2)=max(-P.limiteTimones,min(P.limiteTimones,act(1:2)+cambio));
            act(3)=min(P.limiteRPM,max(0,cmd(3))); % Conserva orden de actualizacion.
        end
        antesDibujo=toc(reloj);
        A.poscomunicacion_s(k)=antesDibujo-A.relojOrden_s(k);
        if O.Animacion
            auvSL_vista3D('paso',auvSL_muestra3D(A,k),P); % Vista limitada por FPS3D.
        end
        A.relojFin_s(k)=toc(reloj); % Incluye costo de planta y de visualizacion.
        A.dibujo_s(k)=A.relojFin_s(k)-antesDibujo;
        if holgura<0
            A.fallo='Se invadio el limite geometrico del tanque.';break
        end
    catch causa
        A.fallo=sprintf('%s: %s',causa.identifier,causa.message);
        if validas==k,A.relojFin_s(k)=toc(reloj);end
        break % Conserva filas anteriores; no reemplaza la placa por MATLAB.
    end
end
A.duracionFisica_s=toc(reloj); % Excluye configuracion inicial y referencias previas.
campos={'t','x','act','cmd','ref','est','holgura','calculos','indicadores', ...
    'preparacion_s','poscomunicacion_s','dibujo_s','envio_s','lectura_s', ...
    'xiSiguiente','diferenciaAlgoritmo','calculo_us','idaVuelta_s','intentos', ...
    'relojInicio_s','relojOrden_s','relojFin_s','retrasoInicio_s','ciclo_s', ...
    'retrasoFin_s','vencimientoIncumplido'};
for j=1:numel(campos),A.(campos{j})=A.(campos{j})(1:validas,:);end
A.retrasoInicio_s=max(0,A.relojInicio_s-A.t); % Retraso respecto al inicio programado.
A.ciclo_s=A.relojFin_s-A.relojInicio_s; % Trabajo por muestra, sin espera inicial.
A.retrasoFin_s=max(0,A.relojFin_s-(A.t+h)); % Retraso respecto al plazo absoluto.
A.vencimientoIncumplido=A.relojFin_s>(A.t+h); % Ningun margen oculto de aceptacion.
A.completo=(validas==N && isempty(A.fallo) && ~A.cerradoPorUsuario);
if O.Animacion && isgraphics(fig)
    auvSL_vista3D('terminar');
    set(fig,'CloseRequestFcn','closereq');
    set(fig,'Name','HIL finalizado - datos registrados de ESP32 y planta simulada');
end
end
function pedirParada(fig,~)
setappdata(fig,'pararHIL',true); % No elimina objetos mientras se dibuja una muestra.
end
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

