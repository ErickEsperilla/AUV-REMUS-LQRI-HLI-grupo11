% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function auvTIF_configurar(C,P)
% CFG reinicia integral y secuencia. Se usa tambien tras el calentamiento USB.
K=P.LQRi.K;
mensaje=sprintf('CFG,%u,%.17g,%.17g,%.17g,%.17g,%.17g,%.17g', ...
    C.sesion,P.h,K(1),K(2),K(3),P.LQRi.delta0,P.limiteTimones);
acuse=auv11_intercambio(C,mensaje,sprintf('ACK,%u',C.sesion));
assert(strcmp(acuse,sprintf('ACK,%u',C.sesion)), ...
    'AUV11:Sesion','Acuse de otra sesion.');
end
