% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function C=auv11_conectar(puerto,P)
% Revision 1.1. Cargar primero el firmware de ESTA entrega, a 460800 baud.
if nargin<1 || isempty(puerto)
    disponibles=serialportlist('available');
    assert(~isempty(disponibles),'AUV11:Puerto','No hay un puerto disponible.');
    [j,ok]=listdlg('PromptString','Selecciona el puerto de la ESP32', ...
        'SelectionMode','single','ListString',cellstr(disponibles));
    assert(ok,'AUV11:Puerto','No se selecciono un puerto.');puerto=disponibles(j);
end
C.baud=460800;C.tiempoRespuesta=.25; % Ambos extremos usan la misma velocidad.
C.puerto=serialport(puerto,C.baud,'Timeout',C.tiempoRespuesta);
configureTerminator(C.puerto,'LF');
C.sesion=uint32(mod(floor(posixtime(datetime('now'))*1000),2^32-1));
try
    pause(2);flush(C.puerto); % Espera un posible reinicio al abrir el USB-UART.
    identidad=auv11_intercambio(C,'HELLO','AUV11,1');
    assert(strcmp(identidad,'AUV11,1'),'AUV11:Version','Protocolo no compatible.');
    auvTIF_configurar(C,P); % Inicia sesion e integral en cero.
    for k=0:29 % Ejercita APIs/protocolo ANTES del reloj del ensayo.
        D=auv11_enviarPaso(C,k,0,0,0); % Error cero; no representa movimiento del AUV.
        assert(abs(D.delta-P.LQRi.delta0)<1e-10 && abs(D.xiSiguiente)<1e-12, ...
            'AUV11:Arranque','No coincide la muestra de calentamiento.');
    end
    auvTIF_configurar(C,P); % Es indispensable volver a secuencia 0 e integral 0.
catch causa
    delete(C.puerto);rethrow(causa);
end
end
