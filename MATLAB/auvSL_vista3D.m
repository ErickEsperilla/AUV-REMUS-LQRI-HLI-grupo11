% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_vista3D.m
% Objetivo: Gestiona figura, casco ilustrativo, trayectoria, graficas y calculos sincronizados con datos reales del ensayo. No integra ecuaciones de movimiento.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function salida=auvSL_vista3D(accion,varargin)
% Vista sincronizada: solo recibe estados y calculos producidos por Simulink.
% Graficos MATLAB base, sin Simscape ni Simulink 3D Animation.
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
persistent V
% Define salida para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
salida=[];
% Selecciona la operacion solicitada; cada caso tiene entradas y salidas definidas en la descripcion.
switch accion
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'crear'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if ~isempty(V) && isgraphics(V.fig),delete(V.fig);end
        % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
        V=crear(varargin{1});salida=V.fig;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'paso'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if isempty(V) || ~isgraphics(V.fig),return;end
        % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
        V=paso(V,varargin{1},varargin{2});salida=V.fig;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'terminar'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if ~isempty(V) && isgraphics(V.fig)
            % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
            set(V.estado,'String',sprintf('Ejecucion finalizada en t = %.2f s. Datos reales de la simulacion.',V.ultimoT));
            % Refresca las graficas y atiende las acciones de la ventana.
            drawnow;
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'historial'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if isempty(V) || ~isgraphics(V.fig),return;end
        % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
        A=varargin{1};k=varargin{2};
        % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
        V.hist=[A.t(1:k) A.ref(1:k,1)*180/pi A.x(1:k,11)*180/pi A.est(1:k,2)*180/pi ...
            A.indicadores(1:k,1) A.indicadores(1:k,3) A.x(1:k,7:9) A.calculos(1:k,3:5)*180/pi A.holgura(1:k)];
        % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
        V.ultimoDibujo=-inf;
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'guardar'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if ~isempty(V) && isgraphics(V.fig)
            % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
            exportgraphics(V.fig,fullfile(varargin{1},'Vista_3D_final.png'),'Resolution',150);
        % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
        end
    % Identifica la rama de la operacion que se realizara a continuacion.
    case 'figura'
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if ~isempty(V) && isgraphics(V.fig),salida=V.fig;end
    % Rechaza una operacion que no corresponde a ninguno de los casos admitidos.
    otherwise
        % Interrumpe con una explicacion del problema detectado.
        error('AUV:Vista','Accion 3D desconocida.');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function V=crear(P)
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.fig=figure('Name','REMUS — tanque 3D, LQRi y errores','NumberTitle','off', ...
    'Color','w','Position',[35 45 1450 870],'Tag','AUV_REMUS_3D');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.hist=zeros(0,13);V.ultimoT=0;V.ultimoDibujo=-inf;
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.estado=uicontrol(V.fig,'Style','text','Units','normalized', ...
    'Position',[.035 .95 .93 .035],'BackgroundColor','w','ForegroundColor','k', ...
    'FontName','Times New Roman','FontSize',13,'HorizontalAlignment','left', ...
    'String','AUV en el tanque — seguimiento de cabeceo con LQRi');

% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.axGeneral=axes('Parent',V.fig,'Position',[.04 .575 .51 .33]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
tanque(V.axGeneral,P);title(V.axGeneral,'Tanque completo y trayectoria (escala real)');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.cuerpoGeneral=cuerpo(V.axGeneral,P);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.trayectoria=plot3(V.axGeneral,nan,nan,nan,'Color',[.85 .25 .1],'LineWidth',1.8);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.trayectoriaPID=plot3(V.axGeneral,nan,nan,nan,'--','Color',[.35 .4 .48],'LineWidth',1.2);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.puntoPID=plot3(V.axGeneral,nan,nan,nan,'o','Color',[.35 .4 .48],'MarkerSize',5);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.puntoAUV=plot3(V.axGeneral,nan,nan,nan,'.','Color',[.85 .25 .1],'MarkerSize',15);
% Identifica que caso o variable corresponde a cada curva.
legend(V.axGeneral,[V.trayectoria V.trayectoriaPID],{'LQRi','PID previo'},'Location','northeast','FontSize',8);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.axCerca=axes('Parent',V.fig,'Position',[.04 .13 .51 .32]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
hold(V.axCerca,'on');grid(V.axCerca,'on');axis(V.axCerca,'equal');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.axCerca,'ZDir','reverse','Projection','perspective');view(V.axCerca,35,20);
% Identifica la variable y unidad del eje horizontal.
xlabel(V.axCerca,'Norte (m)');ylabel(V.axCerca,'Este (m)');zlabel(V.axCerca,'Profundidad (m)');
% Describe el contenido de la grafica.
title(V.axCerca,'Acercamiento: cuerpo y actuadores; angulos sin amplificar');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.cuerpoCerca=cuerpo(V.axCerca,P);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.ejeDeseado=plot3(V.axCerca,nan,nan,nan,'k--','LineWidth',1.3);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.textoPosicion=uicontrol(V.fig,'Style','text','Units','normalized', ...
    'Position',[.04 .47 .51 .065],'BackgroundColor','w','ForegroundColor','k', ...
    'FontName','Times New Roman','FontSize',11,'HorizontalAlignment','left','String','');

% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.axTheta=axes('Parent',V.fig,'Position',[.64 .745 .325 .16]);hold(V.axTheta,'on');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.thDeseado=plot(V.axTheta,nan,nan,'k--','LineWidth',1.2);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.thReal=plot(V.axTheta,nan,nan,'Color',[.85 .25 .1],'LineWidth',1.3);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.thEstimado=plot(V.axTheta,nan,nan,':','Color',[.1 .5 .45],'LineWidth',1.2);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.thPID=plot(V.axTheta,nan,nan,'Color',[.35 .4 .48],'LineWidth',1);
% Activa la reticula para facilitar la lectura de resultados.
grid(V.axTheta,'on');xlim(V.axTheta,[0 P.T]);ylabel(V.axTheta,'Cabeceo (grados)');
% Identifica que caso o variable corresponde a cada curva.
legend(V.axTheta,{'Deseado','LQRi real','Estimado','PID previo'},'Location','southwest','FontSize',8);

% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.axError=axes('Parent',V.fig,'Position',[.64 .51 .325 .15]);hold(V.axError,'on');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.error=plot(V.axError,nan,nan,'Color',[.85 .25 .1],'LineWidth',1.2);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.rmse=plot(V.axError,nan,nan,'Color',[.1 .3 .8],'LineWidth',1.2);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.rmsePID=plot(V.axError,nan,nan,'--','Color',[.35 .4 .48],'LineWidth',1);
% Activa la reticula para facilitar la lectura de resultados.
grid(V.axError,'on');xlim(V.axError,[0 P.T]);ylabel(V.axError,'Grados');xlabel(V.axError,'Tiempo (s)');
% Identifica que caso o variable corresponde a cada curva.
legend(V.axError,{'Error real','RMSE LQRi acumulado','RMSE PID acumulado'},'Location','best','FontSize',8);

% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.axAportes=axes('Parent',V.fig,'Position',[.64 .305 .325 .105]);
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.barras=bar(V.axAportes,[0 0 0],'FaceColor',[.15 .4 .7]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.axAportes,'XTick',1:3,'XTickLabel',{'Velocidad q','Error','Integral'});grid(V.axAportes,'on');
% Identifica la variable y unidad del eje vertical.
ylabel(V.axAportes,'Aporte (grados)');title(V.axAportes,'Terminos de la orden LQRi');
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.textoCalculos=uicontrol(V.fig,'Style','text','Units','normalized', ...
    'Position',[.60 .045 .385 .205],'BackgroundColor','w','ForegroundColor','k', ...
    'FontName','Times New Roman','FontSize',11,'HorizontalAlignment','left','String','');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
uicontrol(V.fig,'Style','text','Units','normalized','Position',[.04 .07 .51 .035], ...
    'BackgroundColor','w','ForegroundColor','k','FontSize',9,'HorizontalAlignment','left', ...
    'String','Volumen hipotetico. Sin hidrodinamica de paredes. Linea negra: orientacion deseada.');
% Refresca las graficas y atiende las acciones de la ventana.
drawnow;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function V=paso(V,S,P)
% Calcula o asigna vector de estados del vehiculo; conserva el orden de operaciones escrito en la expresion.
x=S.x(:);r=S.ref(:);s=S.est(:);a=S.act(:);c=S.calculos(:);m=S.indicadores(:);
% Define fila para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fila=[S.t r(1)*180/pi x(11)*180/pi s(2)*180/pi m(1) m(3) x(7:9)' c(3:5)'*180/pi S.holgura];
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~isempty(V.hist) && S.t<V.hist(end,1)-P.h/2
    % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
    V.hist=zeros(0,13);V.ultimoDibujo=-inf;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~isempty(V.hist) && abs(S.t-V.hist(end,1))<P.h/2
    % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
    V.hist(end,:)=fila;
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
    V.hist(end+1,:)=fila;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.ultimoT=S.t;
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if S.t-V.ultimoDibujo<1/P.fpsVisual && S.t<P.T-P.h/2 && S.holgura>=0,return;end
% Calcula o asigna objetos y datos de la vista 3D; conserva el orden de operaciones escrito en la expresion.
V.ultimoDibujo=S.t;H=auvSL_geometria3D('pose',x);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
ponerCuerpo(V.cuerpoGeneral,H,a,S.t);ponerCuerpo(V.cuerpoCerca,H,a,S.t);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.trayectoria,'XData',V.hist(:,7),'YData',V.hist(:,8),'ZData',V.hist(:,9));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.puntoAUV,'XData',x(7),'YData',x(8),'ZData',x(9));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.thDeseado,'XData',V.hist(:,1),'YData',V.hist(:,2));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.thReal,'XData',V.hist(:,1),'YData',V.hist(:,3));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.thEstimado,'XData',V.hist(:,1),'YData',V.hist(:,4));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.error,'XData',V.hist(:,1),'YData',V.hist(:,5));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.rmse,'XData',V.hist(:,1),'YData',V.hist(:,6));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.barras,'YData',c(3:5)'*180/pi);
% Define p para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
p=x(7:9);xlim(V.axCerca,p(1)+[-1.5 1.5]);ylim(V.axCerca,p(2)+[-.9 .9]);zlim(V.axCerca,p(3)+[-.75 .75]);
% Define xd para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
xd=x;xd(10)=0;xd(11)=r(1);xd(12)=r(2);Hd=auvSL_geometria3D('pose',xd);
% Define extremos para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
extremos=[p-.7*Hd(1:3,1),p+1.1*Hd(1:3,1)];
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.ejeDeseado,'XData',extremos(1,:),'YData',extremos(2,:),'ZData',extremos(3,:));
% Define pidTexto para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
pidTexto='PID: disponible al ejecutar la comparacion completa.';
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if ~isempty(P.comparacionPID)
    % Calcula o asigna referencia de comparacion o matriz de entrada local; conserva el orden de operaciones escrito en la expresion.
    B=P.comparacionPID;k=find(B.t<=S.t+P.h/10,1,'last');
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if isempty(k),k=1;end
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    set(V.trayectoriaPID,'XData',B.x(1:k,7),'YData',B.x(1:k,8),'ZData',B.x(1:k,9));
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    set(V.puntoPID,'XData',B.x(k,7),'YData',B.x(k,8),'ZData',B.x(k,9));
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    set(V.thPID,'XData',B.t(1:k),'YData',B.x(1:k,11)*180/pi);
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    set(V.rmsePID,'XData',B.t(1:k),'YData',B.indicadores(1:k,3));
    % Define pidTexto para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    pidTexto=sprintf('RMSE acumulado: LQRi %.4f grados | PID %.4f grados',m(3),B.indicadores(k,3));
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.textoPosicion,'String',sprintf(['N = %.2f m | E = %.2f m | profundidad = %.2f m | holgura = %.3f m\n' ...
    'Cabeceo real = %+.3f grados | deseado = %+.3f grados | error real = %+.3f grados\n%s'], ...
    p(1),p(2),p(3),S.holgura,x(11)*180/pi,r(1)*180/pi,m(1),pidTexto));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.textoCalculos,'String',sprintf(['LQRi: delta_s* = delta0 - Kq*q - Ktheta*e - Ki*xi\n' ...
    'K = [%.4f, %.4f, %.4f]\n' ...
    'q = %+.4f rad/s | e estimado = %+.4f grados | xi = %+.5f rad*s\n' ...
    'delta_s* = %.4f %+.4f %+.4f %+.4f = %+.4f grados\n' ...
    'Orden limitada = %+.4f grados | planos reales = %+.4f grados\n' ...
    'Timon real = %+.3f grados | helice = %.0f rpm | bloqueo integral = %d\n' ...
    'RMSE de rumbo = %.4f grados; error de control medido con estado verdadero.'], ...
    P.LQRi.K(1),P.LQRi.K(2),P.LQRi.K(3),s(5),c(1)*180/pi,c(2), ...
    c(6)*180/pi,c(3)*180/pi,c(4)*180/pi,c(5)*180/pi,c(7)*180/pi, ...
    c(8)*180/pi,a(2)*180/pi,a(1)*180/pi,a(3),round(c(9)),m(4)));
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if S.holgura<0
    % Calcula o asigna linea del protocolo ASCII que se enviara; conserva el orden de operaciones escrito en la expresion.
    mensaje=sprintf('t = %.2f s — LIMITE DEL TANQUE INVADIDO; parada del ensayo.',S.t);
% Atiende el caso alternativo cuando la condicion anterior es falsa.
else
    % Calcula o asigna linea del protocolo ASCII que se enviara; conserva el orden de operaciones escrito en la expresion.
    mensaje=sprintf('t = %.2f / %.0f s — AUV y actuadores con estados calculados por la simulacion',S.t,P.T);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(V.estado,'String',mensaje);drawnow limitrate;
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function tanque(ax,P)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
hold(ax,'on');grid(ax,'on');axis(ax,'equal');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(ax,'ZDir','reverse','Projection','perspective');view(ax,35,20);
% Define lim para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
lim=P.tanque;verts=[0 0 0;lim(1) 0 0;lim(1) lim(2) 0;0 lim(2) 0; ...
    0 0 lim(3);lim(1) 0 lim(3);lim(1) lim(2) lim(3);0 lim(2) lim(3)];
% Dibuja una cara del tanque o del cuerpo ilustrativo.
patch('Parent',ax,'Vertices',verts,'Faces',[5 6 7 8], ...
    'FaceColor',[.5 .78 .88],'FaceAlpha',.2,'EdgeColor','none');
% Define aristas para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
aristas=[1 2;2 3;3 4;4 1;5 6;6 7;7 8;8 5;1 5;2 6;3 7;4 8];
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:12
    % Define q para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    q=verts(aristas(j,:),:);plot3(ax,q(:,1),q(:,2),q(:,3),'Color',[.4 .55 .65]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
xlim(ax,[0 lim(1)]);ylim(ax,[0 lim(2)]);zlim(ax,[0 lim(3)]);
% Identifica la variable y unidad del eje horizontal.
xlabel(ax,'Norte (m)');ylabel(ax,'Este (m)');zlabel(ax,'Profundidad (m)');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function C=cuerpo(ax,P)
% Calcula o asigna conexion serial y sesion del controlador embebido; conserva el orden de operaciones escrito en la expresion.
C.grupo=hgtransform('Parent',ax);G=auvSL_geometria3D('casco',[P.longitudCuerpo P.radioCuerpo]);
% Crea la superficie del casco bajo su transformacion rigida.
surface('Parent',C.grupo,'XData',G.X,'YData',G.Y,'ZData',G.Z, ...
    'FaceColor',[.95 .67 .12],'EdgeColor','none','FaceLighting','gouraud');
% Crea la superficie del casco bajo su transformacion rigida.
surface('Parent',C.grupo,'XData',G.X(:,23:26),'YData',G.Y(:,23:26),'ZData',G.Z(:,23:26), ...
    'FaceColor',[.12 .14 .18],'EdgeColor','none');
% Dibuja un eje o elemento geometrico de referencia.
line('Parent',C.grupo,'XData',[0 1.05],'YData',[0 0],'ZData',[0 0],'Color',[.85 .15 .1],'LineWidth',1.5);
% Calcula o asigna conexion serial y sesion del controlador embebido; conserva el orden de operaciones escrito en la expresion.
C.planos=hgtransform('Parent',C.grupo);C.timon=hgtransform('Parent',C.grupo);
% Dibuja una cara del tanque o del cuerpo ilustrativo.
patch('Parent',C.planos,'XData',[-.13 .09 .09 -.13],'YData',[-.23 -.23 .23 .23], ...
    'ZData',[0 0 0 0],'FaceColor',[.15 .25 .4]);
% Dibuja una cara del tanque o del cuerpo ilustrativo.
patch('Parent',C.timon,'XData',[-.13 .09 .09 -.13],'YData',[0 0 0 0], ...
    'ZData',[-.23 -.23 .23 .23],'FaceColor',[.15 .25 .4]);
% Calcula o asigna conexion serial y sesion del controlador embebido; conserva el orden de operaciones escrito en la expresion.
C.helice=hgtransform('Parent',C.grupo);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=0:2
    % Define a para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    a=j*2*pi/3;v=[cos(a) -sin(a);sin(a) cos(a)]*[.015 .09 .09 .015;-.012 -.025 .025 .012];
    % Dibuja una cara del tanque o del cuerpo ilustrativo.
    patch('Parent',C.helice,'XData',zeros(1,4),'YData',v(1,:),'ZData',v(2,:), ...
        'FaceColor',[.3 .3 .32]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function ponerCuerpo(C,H,a,t)
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(C.grupo,'Matrix',H);
% Define ds para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
ds=a(2);dr=a(1);fase=mod(2*pi*a(3)*t/60,2*pi);
% Define Ry para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Ry=[cos(ds) 0 sin(ds);0 1 0;-sin(ds) 0 cos(ds)];
% Define Rz para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Rz=[cos(dr) -sin(dr) 0;sin(dr) cos(dr) 0;0 0 1];
% Define Rx para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
Rx=[1 0 0;0 cos(fase) -sin(fase);0 sin(fase) cos(fase)];
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(C.planos,'Matrix',[Ry [-.62;0;0];0 0 0 1]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(C.timon,'Matrix',[Rz [-.62;0;0];0 0 0 1]);
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
set(C.helice,'Matrix',[Rx [-.83;0;0];0 0 0 1]);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
