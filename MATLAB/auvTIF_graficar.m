% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function auvTIF_graficar(R)
% Exporta evidencia del ensayo registrado; no vuelve a ejecutar la planta ni la placa.
A=R.HIL;B=R.referenciaMATLAB;P=R.parametros;carpeta=R.carpeta;
f=figure('Name','TIF HIL - respuesta del REMUS','Color','w');
subplot(3,1,1);plot(A.t,[A.ref(:,1) A.x(:,11) A.est(:,2)]*180/pi);hold on;
plot(B.t,B.x(:,11)*180/pi,'k--');grid on;ylabel('Cabeceo (grados)');
legend('Referencia','HIL ESP32','Estimacion virtual','MATLAB local','Location','best');
subplot(3,1,2);plot(A.t,[A.calculos(:,7:8) A.act(:,2)]*180/pi);grid on;
ylabel('Planos (grados)');legend('Orden bruta','Orden limitada','Servo simulado');
subplot(3,1,3);plot(A.t,A.indicadores(:,[1 3]));grid on;
xlabel('Tiempo virtual (s)');ylabel('Grados');legend('Error verdadero','RMSE acumulado');
guardar(f,'Respuesta_REMUS',carpeta);
f=figure('Name','TIF HIL - calculo LQRi','Color','w');
subplot(3,1,1);plot(A.t,A.calculos(:,3:5)*180/pi);grid on;
ylabel('Aportes (grados)');legend('Velocidad q','Error','Integral');
subplot(3,1,2);plot(A.t,[A.calculos(:,2) A.xiSiguiente]);grid on;
ylabel('Integral (rad s)');legend('xi actual','xi siguiente');
subplot(3,1,3);stairs(A.t,A.calculos(:,9));grid on;ylim([-.1 1.1]);
xlabel('Tiempo virtual (s)');ylabel('Bloqueo integral');guardar(f,'Calculo_LQRi',carpeta);
f=figure('Name','TIF HIL - tiempos observados','Color','w');
subplot(3,1,1);plot(A.t,1000*[A.idaVuelta_s A.ciclo_s]);hold on;
plot(A.t,1000*P.h*ones(size(A.t)),'k--');grid on;ylabel('Duracion (ms)');
legend('USB ida y vuelta','Ciclo con planta y dibujo','Periodo objetivo');
subplot(3,1,2);plot(A.t,1000*[A.retrasoInicio_s A.retrasoFin_s]);grid on;
ylabel('Retraso (ms)');legend('Inicio respecto a k h','Fin respecto a k h + h');
subplot(3,1,3);stairs(A.t,double(A.vencimientoIncumplido));grid on;ylim([-.1 1.1]);
xlabel('Tiempo virtual (s)');ylabel('Plazo incumplido');guardar(f,'Tiempos_observados',carpeta);
f=figure('Name','TIF HIL - coincidencia numerica','Color','w');
subplot(2,1,1);semilogy(A.t,max(A.diferenciaAlgoritmo,eps));grid on;
ylabel('Diferencia maxima');title('Nueve canales y xi siguiente: ESP32 contra MATLAB');
subplot(2,1,2);plot(A.t,A.calculo_us);grid on;
ylabel('Calculo ESP32 (us)');xlabel('Tiempo virtual (s)');guardar(f,'Equivalencia',carpeta);
end
function guardar(f,nombre,carpeta)
savefig(f,fullfile(carpeta,[nombre '.fig'])); % Figura editable con datos originales.
exportgraphics(f,fullfile(carpeta,[nombre '.png']),'Resolution',150); % Evidencia para el TIF.
end
