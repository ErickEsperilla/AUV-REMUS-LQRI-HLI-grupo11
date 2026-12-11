% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function resultado=EJECUTAR_TIF_HIL(puerto,varargin)
% Uso principal: resultado=EJECUTAR_TIF_HIL("COM3");
% Opciones: 'Animacion',false, 'TiempoReal',true, 'FPS3D',2, 'Duracion',30.
% La placa controla SOLO cabeceo. Rumbo, helice y planta permanecen en MATLAB.
if nargin<1,puerto='';end % Permite elegir el puerto desde una lista.
base=fileparts(mfilename('fullpath'));addpath(base); % Usa los auxiliares de esta entrega.
q=inputParser; % Valida opciones antes de conectar hardware.
addParameter(q,'Animacion',false,@(x)islogical(x)&&isscalar(x));
addParameter(q,'TiempoReal',true,@(x)islogical(x)&&isscalar(x));
addParameter(q,'FPS3D',2,@(x)isnumeric(x)&&isscalar(x)&&isfinite(x)&&x>=1&&x<=20);
addParameter(q,'Duracion',30,@(x)isnumeric(x)&&isscalar(x)&&isfinite(x)&&x>=1&&x<=120);
parse(q,varargin{:});O=q.Results;
auvSL_comprobarMSS;P=auvSL_parametros; % Recalcula K y delta0 con precision completa.
P.T=O.Duracion;P.fpsVisual=O.FPS3D;P.animacion=O.Animacion;
assert(abs(P.T/P.h-round(P.T/P.h))<1e-8, ...
    'AUV11:Duracion','Duracion debe ser multiplo de %.3f s.',P.h);
fprintf('Preparando referencias LQRi y PID en MATLAB, antes del reloj HIL...\n');
B=auvSL_referenciaMATLAB(2,P); % Referencia de la misma planta con control local.
PID=auvSL_referenciaMATLAB(1,P); % Comparacion previa, no otro control en la placa.
errPID=atan2(sin(PID.x(:,11:12)-PID.ref),cos(PID.x(:,11:12)-PID.ref))*180/pi;
rmsPID=sqrt(cumsum(errPID.^2,1)./(1:numel(PID.t))');
PID.indicadores=[errPID(:,1) errPID(:,1) rmsPID]; % Canales de la vista 3D.
P.comparacionPID=PID;
carpeta=fullfile(base,['Resultados_TIF_HIL_' datestr(now,'yyyymmdd_HHMMSS_FFF')]);
mkdir(carpeta); % No sobreescribe una ejecucion anterior.
resultado=struct('version','TIF-HIL-1.1','fecha',datestr(now,30), ...
    'parametros',P,'opciones',O,'referenciaMATLAB',B,'referenciaPID',PID, ...
    'carpeta',carpeta,'estado','PREPARADO');
save(fullfile(carpeta,'Preparacion.mat'),'resultado'); % Conserva configuracion antes de abrir USB.
C=auv11_conectar(puerto,P); % HELLO + CFG; xi de la placa empieza en cero.
limpieza=onCleanup(@() auv11_cerrar(C)); %#ok<NASGU> % Cierra ante Ctrl+C o error.
resultado.puerto=char(C.puerto.Port);resultado.sesion=C.sesion;resultado.baud=C.baud;
fprintf('Lazo HIL: h=%.3f s; %.1f s virtuales; animacion=%d; ritmo fisico=%d.\n', ...
    P.h,P.T,O.Animacion,O.TiempoReal);
A=auv11_recorridoHIL(P,C,O); % La planta avanza solo despues de recibir la orden ESP32.
clear limpieza % Envia STOP y libera el puerto antes de exportar las figuras.
resultado.HIL=A;N=numel(A.t); % Puede contener un ensayo parcial si hubo fallo.
resultado.estado='FINALIZADO';
if ~A.completo,resultado.estado='INTERRUMPIDO';end
resultado.metricas=auvTIF_metricas(A,B,P,O); % Separa equivalencia y tiempos.
save(fullfile(carpeta,'REMUS_HIL_FINAL.mat'),'resultado','-v7'); % Primero guarda datos crudos.
writetable(resultado.metricas,fullfile(carpeta,'Metricas_HIL.csv'));
fid=fopen(fullfile(carpeta,'Estado.txt'),'w','n','UTF-8');
if fid>=0
    fprintf(fid,'Estado: %s\nFallo: %s\nMuestras validas: %d\n', ...
        resultado.estado,A.fallo,N);fclose(fid);
end
if N>0
    D=array2table([A.t A.ref(:,1) A.est(:,2) A.est(:,5) A.calculos ...
        A.xiSiguiente A.diferenciaAlgoritmo A.calculo_us A.idaVuelta_s A.intentos], ...
        'VariableNames',{'t_virtual_s','theta_d_rad','theta_est_rad','q_rad_s', ...
        'error_rad','xi_actual_rad_s','aporte_q_rad','aporte_error_rad','aporte_integral_rad', ...
        'delta0_rad','orden_bruta_rad','orden_limitada_rad','bloqueo_0_1', ...
        'xi_siguiente_rad_s','diferencia_algoritmo_max','calculo_esp32_us','ida_vuelta_s','intentos'});
    writetable(D,fullfile(carpeta,'Control_ESP32.csv'));
    R=array2table([A.t A.relojInicio_s A.relojOrden_s A.relojFin_s ...
        A.retrasoInicio_s A.ciclo_s A.retrasoFin_s double(A.vencimientoIncumplido)], ...
        'VariableNames',{'t_virtual_s','inicio_fisico_s','recepcion_orden_s','fin_fisico_s', ...
        'retraso_inicio_s','trabajo_ciclo_s','retraso_fin_s','plazo_incumplido_0_1'});
    R.Preparacion_s=A.preparacion_s;R.Poscomunicacion_s=A.poscomunicacion_s;
    R.Dibujo_s=A.dibujo_s;R.Envio_API_s=A.envio_s;R.Lectura_API_s=A.lectura_s;
    writetable(R,fullfile(carpeta,'Tiempos_HIL.csv'));
    resultado.perfil=auvTIF_perfil(A,P);
    writetable(resultado.perfil,fullfile(carpeta,'Perfil_temporal.csv'));
    save(fullfile(carpeta,'REMUS_HIL_FINAL.mat'),'resultado','-v7');
    X=array2table([A.t A.x A.act A.cmd A.holgura A.indicadores], ...
        'VariableNames',{'t_s','u_m_s','v_m_s','w_m_s','p_rad_s','q_rad_s','r_rad_s', ...
        'N_m','E_m','D_m','phi_rad','theta_rad','psi_rad','timon_actual_rad', ...
        'planos_actuales_rad','helice_actual_rpm','timon_orden_rad','planos_orden_rad', ...
        'helice_orden_rpm','holgura_m','error_verdadero_cabeceo_deg', ...
        'error_estimado_cabeceo_deg','RMSE_cabeceo_deg','RMSE_rumbo_deg'});
    writetable(X,fullfile(carpeta,'Planta_y_respuesta.csv'));
    try
        auvTIF_graficar(resultado); % Un fallo grafico no elimina las evidencias numericas.
        if O.Animacion,auvSL_vista3D('guardar',carpeta);end
    catch causa
        warning('AUV11:Graficos','Datos guardados. No se pudo exportar una figura: %s',causa.message);
    end
end
assignin('base','resultadoHIL',resultado);disp(table2struct(resultado.metricas));
if isfield(resultado,'perfil'),disp(resultado.perfil);end
fprintf('Evidencias guardadas en: %s\n',carpeta);
if ~A.completo,warning('AUV11:Parada','Ensayo interrumpido. %s',A.fallo);end
if ~resultado.metricas.Equivalencia_aprobada
    warning('AUV11:Equivalencia','Equivalencia no aprobada: revisar diferencias y completitud.');
end
if O.TiempoReal && ~resultado.metricas.Plazos_cumplidos
    warning('AUV11:Tiempo','Hubo plazos incumplidos o el ensayo no termino. Revisar Tiempos_HIL.csv.');
end
fprintf('USB y MATLAB de escritorio proporcionan ritmo aproximado, no tiempo real duro.\n');
end
