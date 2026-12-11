% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function R=PROBAR_ENLACE_TIF(puerto)
% Diagnostico del USB y la aritmetica, sin planta ni animacion; no es ensayo HIL.
% Ejecutar despues de cargar el firmware de revision 1.1.
if nargin<1,puerto='';end
base=fileparts(mfilename('fullpath'));addpath(base);auvSL_comprobarMSS;
P=auvSL_parametros;C=auv11_conectar(puerto,P);
limpieza=onCleanup(@() auv11_cerrar(C)); %#ok<NASGU>
N=300;V=zeros(N,6);xi=0;
for k=1:N
    t=(k-1)*P.h;td=.05*sin(.6*t);te=td+.08*sin(1.1*t);q=.08*cos(1.1*t);
    [local,xiNext]=auv11_paso(td,te,q,xi,P);
    D=auv11_enviarPaso(C,k-1,td,te,q);
    dif=max([abs(local-D.vector) abs(xiNext-D.xiSiguiente)]);
    V(k,:)=[D.idaVuelta_s D.envio_s D.lectura_s D.calculo_us D.intentos dif];xi=xiNext;
end
clear limpieza % Libera el puerto antes de guardar o volver a ejecutar HIL.
carpeta=fullfile(base,['Resultados_ENLACE_' datestr(now,'yyyymmdd_HHMMSS_FFF')]);mkdir(carpeta);
datos=array2table(V,'VariableNames',{'Ida_vuelta_s','Envio_API_s','Lectura_API_s', ...
    'Calculo_ESP32_us','Intentos','Diferencia_max'});
R=struct('version','TIF-HIL-1.1','baud',C.baud,'datos',datos, ...
    'USB_P50_ms',1000*auvTIF_percentil(V(:,1),50), ...
    'USB_P95_ms',1000*auvTIF_percentil(V(:,1),95), ...
    'USB_P99_ms',1000*auvTIF_percentil(V(:,1),99), ...
    'USB_max_ms',1000*max(V(:,1)),'Transacciones_mayores_50ms',sum(V(:,1)>P.h), ...
    'Diferencia_max',max(V(:,6)),'Coincide',max(V(:,6))<1e-8, ...
    'Reintentos',sum(V(:,5)-1),'carpeta',carpeta);
save(fullfile(carpeta,'Diagnostico_enlace.mat'),'R');
writetable(datos,fullfile(carpeta,'Transacciones.csv'));
fprintf('USB: P50 %.2f, P95 %.2f, P99 %.2f, max %.2f ms; >50 ms: %d de %d.\n', ...
    R.USB_P50_ms,R.USB_P95_ms,R.USB_P99_ms,R.USB_max_ms,R.Transacciones_mayores_50ms,N);
fprintf('Coincide=%d; diferencia=%g; reintentos=%d.\n',R.Coincide,R.Diferencia_max,R.Reintentos);
fprintf('Datos guardados en %s\n',carpeta);
assert(R.Coincide,'AUV11:Equivalencia','No coincide la aritmetica en el diagnostico.');
end
