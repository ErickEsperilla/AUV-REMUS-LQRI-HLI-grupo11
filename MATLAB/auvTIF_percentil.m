% Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
function y=auvTIF_percentil(v,p)
% Percentil lineal sobre posiciones 1..N. No requiere toolbox estadistico.
v=sort(v(:));assert(~isempty(v),'AUV11:Datos','No hay muestras.');
r=1+(numel(v)-1)*p/100;a=floor(r);b=ceil(r);
y=v(a)+(r-a)*(v(b)-v(a));
end
