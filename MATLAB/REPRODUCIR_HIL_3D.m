% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function REPRODUCIR_HIL_3D(resultado)
% Reproduce datos YA registrados. No envia STEP ni representa un ensayo nuevo.
if nargin<1
    [f,p]=uigetfile('REMUS_HIL_FINAL.mat','Selecciona un ensayo HIL guardado');
    if isequal(f,0),return;end
    D=load(fullfile(p,f),'resultado');resultado=D.resultado;
end
assert(isfield(resultado,'HIL') && ~isempty(resultado.HIL.t), ...
    'AUV11:Datos','No hay muestras HIL para reproducir.');
R.parametros=resultado.parametros;
R.casos={resultado.referenciaPID,resultado.HIL}; % Adaptador al reproductor existente.
REPRODUCIR_AUV_3D(R); % Pausa, velocidad y barra de tiempo de la version revisada.
end
