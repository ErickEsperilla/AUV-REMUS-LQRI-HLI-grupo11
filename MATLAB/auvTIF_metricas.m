% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function T=auvTIF_metricas(A,B,P,O)
% La equivalencia numerica y el cumplimiento temporal son comprobaciones distintas.
N=numel(A.t);difX=NaN;difAlg=NaN;rmse=NaN;rmseB=NaN;minHolgura=NaN;
maxCPU=NaN;maxRTT=NaN;maxCiclo=NaN;maxRetraso=NaN;reintentos=0;
mismoTiempo=N>0 && N<=numel(B.t);
if mismoTiempo,mismoTiempo=all(abs(A.t-B.t(1:N))<1e-12);end
if N>0
    difAlg=max(A.diferenciaAlgoritmo); % Incluye xi siguiente ademas de nueve canales.
    e=atan2(sin(A.x(:,11)-A.ref(:,1)),cos(A.x(:,11)-A.ref(:,1)))*180/pi;
    rmse=sqrt(mean(e.^2));minHolgura=min(A.holgura);
    maxCPU=max(A.calculo_us);maxRTT=max(A.idaVuelta_s);
    maxCiclo=max(A.ciclo_s);maxRetraso=max(A.retrasoFin_s);
    reintentos=sum(A.intentos-1);
    if mismoTiempo
        diferencias=abs(A.x-B.x(1:N,:));difX=max(diferencias(:));
        eb=atan2(sin(B.x(1:N,11)-B.ref(1:N,1)),cos(B.x(1:N,11)-B.ref(1:N,1)))*180/pi;
        rmseB=sqrt(mean(eb.^2));
    end
end
nFuera=sum(A.vencimientoIncumplido); % Compara contra k*h+h, no contra el ciclo anterior.
equivalente=A.completo && B.completo && N==numel(B.t) && mismoTiempo && ...
    difAlg<1e-8 && difX<1e-6; % Un ensayo parcial nunca se declara aprobado.
plazos=O.TiempoReal && A.completo && nFuera==0;
% Dif_estado combina unidades: es una comprobacion de implementacion, no una metrica fisica.
T=table(P.h,N,A.completo,A.duracionFisica_s,rmse,rmseB,minHolgura,difAlg,difX, ...
    equivalente,O.TiempoReal,nFuera,plazos,maxCPU,maxRTT,maxCiclo,maxRetraso,reintentos, ...
    'VariableNames',{'Periodo_objetivo_s','Muestras_validas','Ensayo_completo', ...
    'Duracion_fisica_s','RMSE_HIL_cabeceo_deg','RMSE_MATLAB_cabeceo_deg', ...
    'Holgura_min_m','Dif_algoritmo_max','Dif_estado_unidades_mixtas', ...
    'Equivalencia_aprobada','Ritmo_fisico_solicitado','Plazos_incumplidos', ...
    'Plazos_cumplidos','Calculo_ESP32_max_us','Ida_vuelta_max_s','Ciclo_max_s', ...
    'Retraso_fin_max_s','Reintentos_totales'});
T.Ciclos_mayores_que_h=sum(A.ciclo_s>P.h); % No confundir con plazos absolutos.
T.Muestras_con_plazo_incumplido_pct=100*nFuera/max(1,N);

end
