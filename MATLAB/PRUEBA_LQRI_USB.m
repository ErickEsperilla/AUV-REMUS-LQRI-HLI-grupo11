function resultado=PRUEBA_LQRI_USB(puerto)
% UNSA - Ingenieria Electronica - Sistema de Control Avanzado - Grupo 11.
% Proyecto: LQRi longitudinal de un vehiculo AUV experimental.
% Objetivo: comparar el algoritmo ejecutado en ESP32 con MATLAB, sin sensores.
% Uso: PRUEBA_LQRI_USB("COM3"); sin argumento permite elegir un puerto disponible.
% Cada fila es una muestra virtual. Las entradas son artificiales; no hay planta
% cerrada en este banco. No interpretar las curvas como navegacion del REMUS.

if nargin<1,puerto='';end % Solicita puerto si no se indico.
addpath(fileparts(mfilename('fullpath'))); % Localiza los auxiliares de esta carpeta.
auvSL_comprobarMSS; % Localiza las dependencias incluidas del modelo original.
P=auvSL_parametros; % Recalcula K y delta0 completos con el diseno original.
C=auv11_conectar(puerto,P); % Abre el puerto y transmite parametros sin redondear.
limpieza=onCleanup(@() auv11_cerrar(C)); %#ok<NASGU> % Cierra aun si hay error.

t=(0:599)'*P.h; % 600 muestras, desde 0 hasta 29.95 s de tiempo virtual.
td=.05*sin(.6*t); % Referencia sintetica, radianes.
te=td+.08*sin(1.1*t); % Estimacion sintetica con error variable.
q=.08*cos(1.1*t); % Entrada sintetica de velocidad angular, rad/s.
te(t>=5 & t<8)=td(t>=5 & t<8)+.8; % Fuerza error positivo para ejercitar saturacion.
te(t>=10 & t<13)=td(t>=10 & t<13)-.8; % Fuerza error negativo en otro tramo.
N=numel(t);esperado=zeros(N,9);obtenido=esperado; % Nueve canales por muestra.
xi=0;calculo=zeros(N,1);viaje=calculo; % Inicializa memoria del oraculo MATLAB.
reloj=tic; % Mide la duracion real de toda la prueba.

for k=1:N % Envia la siguiente muestra despues de recibir la anterior.
    [esperado(k,:),xi]=auv11_paso(td(k),te(k),q(k),xi,P); % Referencia MATLAB.
    D=auv11_enviarPaso(C,k-1,td(k),te(k),q(k)); % Calculo hecho por ESP32.
    obtenido(k,:)=D.vector; % Registra error, integral, aportes, mandos y bloqueo.
    calculo(k)=D.calculo_us; % Tiempo aproximado del nucleo en la placa.
    viaje(k)=D.idaVuelta_s; % Tiempo MATLAB: envio, espera y respuesta.
end
tiempoReal=toc(reloj); % El ensayo no impone que una muestra dure 50 ms reales.
dif=max(abs(esperado-obtenido),[],2); % Mayor diferencia entre los nueve canales.
coincide=max(dif)<1e-8; % Tolerancia absoluta del banco, con unidades mixtas.
resumen=table(N,max(dif),coincide,sum(obtenido(:,9)),max(calculo), ...
    max(viaje),tiempoReal,'VariableNames',{'Muestras','Diferencia_maxima', ...
    'Coincide','Muestras_integral_bloqueada','Calculo_max_us', ...
    'Intercambio_max_s','Duracion_real_s'}); % Resume solo mediciones de esta prueba.
carpeta=fullfile(fileparts(mfilename('fullpath')), ...
    ['Resultados_USB_' datestr(now,'yyyymmdd_HHMMSS_FFF')]); % Salida nueva.
mkdir(carpeta); % Conserva evidencias sin sobrescribir ensayos anteriores.
writetable(resumen,fullfile(carpeta,'Resumen.csv')); % Tabla para el informe.
datos=table(t,td,te,q,esperado,obtenido,dif,calculo,viaje, ...
    'VariableNames',{'Tiempo_virtual_s','Referencia_rad','Estimado_rad', ...
    'Q_rad_s','Diagnostico_MATLAB','Diagnostico_ESP32', ...
    'Diferencia_maxima','Calculo_us','Intercambio_s'}); % Todas las muestras.
writetable(datos,fullfile(carpeta,'Muestras.csv')); % Datos auditables.
resultado=struct('P',P,'resumen',resumen,'datos',datos); % Devuelve resultados.
save(fullfile(carpeta,'Prueba_USB.mat'),'resultado'); % Guarda precision completa.

fig=figure('Name','LQRi: ESP32 frente a MATLAB','Color','w'); % Ventana de evidencia.
subplot(3,2,1);plot(t,[td te]*180/pi);grid on; % Entradas angulares.
ylabel('Angulo (grados)');legend('Referencia','Estimado');
subplot(3,2,2);plot(t,[esperado(:,8) obtenido(:,8)]*180/pi);grid on; % Mandos.
ylabel('Orden limitada (grados)');legend('MATLAB','ESP32');
subplot(3,2,3);plot(t,[esperado(:,2) obtenido(:,2)]);grid on; % Memoria actual.
ylabel('Integral (rad s)');legend('MATLAB','ESP32');
subplot(3,2,4);stairs(t,obtenido(:,9));grid on;ylim([-.1 1.1]); % Antiwindup.
ylabel('Bloqueo integral (0 o 1)');
subplot(3,2,5);semilogy(t,max(dif,eps));grid on; % eps solo evita logaritmo de cero.
ylabel('Diferencia numerica');xlabel('Tiempo virtual (s)');
subplot(3,2,6);plot(t,viaje*1000);grid on; % Tiempo real de comunicacion.
ylabel('Ida y vuelta (ms)');xlabel('Tiempo virtual (s)');
savefig(fig,fullfile(carpeta,'Comparacion.fig')); % Figura MATLAB editable.
exportgraphics(fig,fullfile(carpeta,'Comparacion.png'),'Resolution',150); % Imagen.
disp(resumen); % Esperamos Coincide=true si la placa reproduce el algoritmo.
fprintf('Evidencias: %s\n',carpeta); % Indica donde encontrarlas.
assert(coincide,'AUV11:Comparacion','Diferencia fuera de tolerancia. Revisar CSV.');
end
