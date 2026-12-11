% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function [respuesta,intentos,detalle]=auv11_intercambio(C,mensaje,prefijo)
% Revision 1.1: una lectura nativa espera la linea LF completa.
% Evita consultas repetidas de NumBytesAvailable y pause(.001) por fragmento.
% El timeout y el cache de STEP mantienen recuperacion sin doble integracion.
respuesta='';detalle=struct('envio_s',0,'lectura_s',0);
for intentos=1:3
    reloj=tic;writeline(C.puerto,mensaje); % Envia ASCII con LF.
    detalle.envio_s=detalle.envio_s+toc(reloj); % Incluye coste de API/driver, no solo cable.
    ventana=tic;
    while toc(ventana)<C.tiempoRespuesta
        reloj=tic;linea=readline(C.puerto); % Espera LF o el Timeout del puerto.
        detalle.lectura_s=detalle.lectura_s+toc(reloj);
        if isempty(linea) || ismissing(linea) || strlength(linea)==0,break;end
        linea=strtrim(char(linea)); % Acepta respuesta CRLF sin alterar los campos.
        assert(numel(linea)<512,'AUV11:Trama','Respuesta demasiado larga.');
        if startsWith(linea,'ERR,')
            error('AUV11:Firmware','La placa rechazo la solicitud: %s',linea);
        end
        if startsWith(linea,prefijo)
            respuesta=linea;return % El llamador comprueba los campos y su finitud.
        end
        % Ignora identificacion de arranque o respuestas antiguas; conserva el plazo.
    end
    % Descarta un resto incompleto al vencer el timeout. STEP se repite SIN cambiar
    % sesion/secuencia/entradas: si ya fue calculado, el firmware devuelve el cache.
    flush(C.puerto,'input');
end
error('AUV11:Comunicacion', ...
    'Sin respuesta valida tras tres intentos. Revisar placa, puerto y 460800 baud. %s',mensaje);
end
