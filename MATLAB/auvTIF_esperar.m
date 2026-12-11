% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function auvTIF_esperar(reloj,objetivo)
% Espera cooperativa hasta una fecha absoluta; evita acumular pause(h) por ciclo.
% Es planificacion aproximada en el PC; no constituye un sistema de tiempo real duro.
restante=objetivo-toc(reloj); % Tiempo fisico restante para iniciar la muestra.
while restante>0
    pause(min(restante,.01)); % Pausas breves; permiten atender eventos de MATLAB.
    restante=objetivo-toc(reloj); % Reconsulta el reloj monotono tras cada pausa.
end
end
