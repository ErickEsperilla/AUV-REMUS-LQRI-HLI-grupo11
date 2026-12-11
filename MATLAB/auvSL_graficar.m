% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_graficar.m
% Objetivo: Grafica seguimiento, error, RMSE y actuacion de los dos ensayos efectivamente calculados; guarda PNG y FIG.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function auvSL_graficar(R)
% Graficas 2D reales de los datos recien calculados. No incluye animacion 3D.
% Define col para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
col=[.1 .35 .8;.85 .25 .1];nombres={'PID con filtro','LQRi con filtro'};
% Define f1 para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
f1=figure('Name','Simulink - Seguimiento angular','Color','w');
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    subplot(2,1,j);hold on
    % Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
    for c=1:2
        % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
        A=R.casos{c};plot(A.t,A.x(:,10+j)*180/pi,'Color',col(c,:),'LineWidth',1.2);
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Dibuja los datos de la simulacion para comparar su respuesta.
    plot(A.t,A.ref(:,j)*180/pi,'k--','LineWidth',1.2);grid on
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if j==1,ylabel('Cabeceo (grados)');else,ylabel('Rumbo (grados)');end
    % Identifica que caso o variable corresponde a cada curva.
    legend([nombres {'Referencia filtrada'}],'Location','best');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Identifica la variable y unidad del eje horizontal.
xlabel('Tiempo (s)');
% Define f2 para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
f2=figure('Name','Simulink - Error y RMSE acumulado','Color','w');
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    subplot(2,1,j);hold on
    % Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
    for c=1:2
        % Calcula o asigna registro de una ejecucion o matriz local indicada por la funcion; conserva el orden de operaciones escrito en la expresion.
        A=R.casos{c};
        % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
        if j==1,y=A.indicadores(:,1);else,y=A.indicadores(:,3);end
        % Dibuja los datos de la simulacion para comparar su respuesta.
        plot(A.t,y,'Color',col(c,:),'LineWidth',1.2);
    % Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
    end
    % Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
    grid on;legend(nombres,'Location','best');
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if j==1,ylabel('Error verdadero (grados)');else,ylabel('RMSE acumulado (grados)');end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Identifica la variable y unidad del eje horizontal.
xlabel('Tiempo (s)');
% Define f3 para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
f3=figure('Name','Simulink - Calculo y actuacion LQRi','Color','w');A=R.casos{2};
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
subplot(3,1,1);plot(A.t,A.calculos(:,3:5)*180/pi);grid on
% Identifica la variable y unidad del eje vertical.
ylabel('Aportes (grados)');legend('Velocidad q','Error','Integral','Location','best');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
subplot(3,1,2);plot(A.t,[A.calculos(:,7) A.cmd(:,2) A.act(:,2)]*180/pi);grid on
% Identifica la variable y unidad del eje vertical.
ylabel('Planos (grados)');legend('Sin limitar','Orden limitada','Actuacion real','Location','best');
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
subplot(3,1,3);plot(A.t,A.holgura);grid on;ylabel('Holgura (m)');xlabel('Tiempo (s)');
% Define figuras para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
figuras=[f1 f2 f3];archivos={'Seguimiento','Error_RMSE','Calculos_actuacion'};
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:3
    % Conserva la figura editable producida con datos del ensayo.
    savefig(figuras(j),fullfile(R.carpeta,[archivos{j} '.fig']));
    % Exporta una figura del ensayo a una imagen.
    print(figuras(j),fullfile(R.carpeta,[archivos{j} '.png']),'-dpng','-r160');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
