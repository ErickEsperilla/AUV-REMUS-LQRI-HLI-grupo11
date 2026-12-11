% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_diseno.m
% Objetivo: Linealiza q/theta alrededor del nominal, discretiza, aumenta con integral y resuelve Riccati sin Control System Toolbox. Entrada P; salida L con matrices y K.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function L=auvSL_diseno(P)
% Modelo reducido: estados [q; theta], entrada delta_s FISICA.
% Se congelan velocidades lineales y demas grados de libertad en un punto
% nominal. NO es una reduccion exacta ni un trim completo del AUV de 6 GDL.
% Se resuelve qdot=0 ajustando delta0 en ese subsistema congelado.
% El estado integral usa xi[k+1]=xi[k]+h*(theta[k]-theta_d[k]).
% Esta convencion y->r es opuesta a la de lqi; se aumenta explicitamente.
% Fija u0=2.1 m/s y w0=0.1 m/s; son velocidades nominales ilustrativas en ejes del cuerpo.
L.uNominal=2.1; L.wNominal=0.1; % m/s, nominales ilustrativos del ensayo previo
% Calcula theta0=atan2(w0,u0), unos 2.726 grados; no demuestra equilibrio completo del AUV.
L.thetaNominal=atan2(L.wNominal,L.uNominal);
% Calcula o asigna vector nominal de doce estados del REMUS; conserva el orden de operaciones escrito en la expresion.
x0=[L.uNominal;0;L.wNominal;0;0;0;0;0;10;0;L.thetaNominal;0];
% Calcula o asigna funcion o fuerza especifica utilizada en este calculo local; conserva el orden de operaciones escrito en la expresion.
f=@(d) tasaQ(x0,d,P);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(f(-P.limiteTimones)*f(P.limiteTimones)<=0, ...
    'No se pudo equilibrar qdot dentro del limite de planos. Revisar punto nominal.');
% Busca el angulo nominal de planos que anula qdot con los demas estados congelados.
L.delta0=fzero(f,[-P.limiteTimones P.limiteTimones]);
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.xNominal=x0;
% Derivadas centrales; se compara con paso mitad para comprobar sensibilidad.
% Perturba q, theta y delta_s para calcular derivadas centrales del modelo no lineal.
[Ac,Bc]=jacobianoCabeceo(x0,L.delta0,P,1e-5);
% Repite el Jacobiano con la mitad del paso para evaluar sensibilidad numerica.
[A2,B2]=jacobianoCabeceo(x0,L.delta0,P,0.5e-5);
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.errorJacobiano=max(abs([Ac(:)-A2(:);Bc(:)-B2(:)]));
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(L.errorJacobiano<1e-3,'Jacobiano sensible al paso numerico.');
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.Ac=Ac;L.Bc=Bc;
% Discretizacion exacta ZOH del modelo de dos estados, sin usar c2d.
% Calcula la exponencial aumentada que produce la discretizacion ZOH exacta del modelo lineal de dos estados.
F=expm([Ac Bc;zeros(1,3)]*P.h);
% Extrae Ad de dimension 2x2 y Bd de dimension 2x1 del bloque exponencial.
Ad=F(1:2,1:2);Bd=F(1:2,3);
% El integrador se discretiza por Euler, exactamente como en la simulacion.
% Agrega xi: fila inferior [0 h 1]; Ba termina en cero porque la integral no recibe entrada directa.
Aa=[Ad zeros(2,1);P.h*[0 1] 1];Ba=[Bd;0];
% Construye [Ba Aa*Ba Aa^2*Ba], matriz de controlabilidad del modelo de tres estados.
W=[Ba Aa*Ba Aa^2*Ba];
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.rangoControlabilidad=rank(W);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(L.rangoControlabilidad==3,'El modelo aumentado no es controlable.');
% Ponderaciones iniciales de Bryson, no optimizadas con resultados del ensayo.
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.qEscala=5*pi/180;       % rad/s
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.thetaEscala=5*pi/180;   % rad
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.xiEscala=20*pi/180;     % rad*s
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.deltaEscala=10*pi/180;  % rad
% Aplica pesos de Bryson: inversos de los cuadrados de las escalas de q, theta y xi.
Q=diag(1./[L.qEscala L.thetaEscala L.xiEscala].^2);
% Penaliza la correccion de planos usando el inverso del cuadrado de su escala de 10 grados.
R=1/L.deltaEscala^2;
% Resuelve Riccati discreta y obtiene K, matriz de costo S y polos del modelo aumentado controlado.
[K,S,polos,diagnostico]=resolverRiccatiDiscreta(Aa,Ba,Q,R);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(all(isfinite(K)) && max(abs(polos))<1, ...
    'El diseno discreto no produjo polos dentro del circulo unidad.');
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.Ad=Ad;L.Bd=Bd;L.Aa=Aa;L.Ba=Ba;L.Q=Q;L.R=R;L.K=K;L.S=S;
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.polos=polos;
% Calcula o asigna estructura de resultados del diseno; conserva el orden de operaciones escrito en la expresion.
L.solverRiccati=diagnostico;
% Guardar residuo de todas las dinamicas: muestra que no es trim completo.
% Guarda las doce derivadas nominales: solo qdot fue equilibrada, no todas las dinamicas.
L.residuoModeloCompleto=remus100(x0,[0;L.delta0;P.RPMFinal],P.Vc,P.betaVc,P.wc);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('DISENO LQRi REDUCIDO: estados [q, error_theta, integral_error_theta].\n');
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Delta nominal fisica: %.5f grados\n',L.delta0*180/pi);
% Muestra el resultado calculado para que pueda comprobarse.
disp('Ac =');disp(Ac);disp('Bc =');disp(Bc);
% Muestra el resultado calculado para que pueda comprobarse.
disp('K discreta =');disp(K);disp('Polos discretos nominales =');disp(polos);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Rango controlabilidad = %d/3; maximo modulo de polos = %.8f\n', ...
    L.rangoControlabilidad,max(abs(polos)));
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Riccati: %d iteraciones, residuo relativo %.3g (MATLAB base).\n', ...
    diagnostico.iteraciones,diagnostico.residuoRelativo);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Esta comprobacion lineal NO garantiza estabilidad global del AUV no lineal.\n');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function [A,B]=jacobianoCabeceo(x0,d0,P,e)
% Selecciona q y theta (indices 5 y 11 de remus100) e inicializa el Jacobiano reducido.
ind=[5 11];A=zeros(2);B=zeros(2,1);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for j=1:2
    % Define xp para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    xp=x0;xm=x0;xp(ind(j))=xp(ind(j))+e;xm(ind(j))=xm(ind(j))-e;
    % Define fp para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    fp=remus100(xp,[0;d0;P.RPMFinal],P.Vc,P.betaVc,P.wc);
    % Define fm para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
    fm=remus100(xm,[0;d0;P.RPMFinal],P.Vc,P.betaVc,P.wc);
    % Divide la diferencia de derivadas por 2*epsilon para aproximar una columna de Ac.
    A(:,j)=(fp(ind)-fm(ind))/(2*e);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Define fp para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fp=remus100(x0,[0;d0+e;P.RPMFinal],P.Vc,P.betaVc,P.wc);
% Define fm para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
fm=remus100(x0,[0;d0-e;P.RPMFinal],P.Vc,P.betaVc,P.wc);
% Aproxima Bc perturbando solo el angulo fisico de planos; conserva fijo el vector nominal.
B=(fp(ind)-fm(ind))/(2*e);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function qd=tasaQ(x,d,P)
% Calcula o asigna funcion o fuerza especifica utilizada en este calculo local; conserva el orden de operaciones escrito en la expresion.
f=remus100(x,[0;d;P.RPMFinal],P.Vc,P.betaVc,P.wc);qd=f(5);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end

% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function [K,S,polos,D]=resolverRiccatiDiscreta(A,B,Q,R)
% Iteracion de Riccati de horizonte creciente con coste terminal inicial Q.
% Para el sistema controlable y Q,R definidos positivos de este archivo,
% converge a la solucion estabilizante discreta. No cambia el problema LQR.
% Siguiente = Q + A'*S*A - A'*S*B*(R+B'*S*B)^(-1)*B'*S*A.
% Se usa division matricial, no inversas explicitas.
% Calcula o asigna matriz de costo obtenida mediante Riccati; conserva el orden de operaciones escrito en la expresion.
S=(Q+Q')/2;convergio=false;tol=1e-11;maxIter=50000;
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for it=1:maxIter
    % Calcula R+B^T*S*B para ponderar el costo de entrada de la siguiente iteracion.
    H=R+B'*S*B;
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(all(isfinite(H(:))) && min(eig((H+H')/2))>0, ...
        'Riccati: matriz de coste de entrada invalida.');
    % Resuelve H*Kpaso=B^T*S*A con division matricial, sin formar una inversa numerica.
    Kpaso=H\(B'*S*A);
    % Aplica la recurrencia de Riccati y restaura simetria para reducir errores de redondeo.
    Sn=Q+A'*S*A-A'*S*B*Kpaso;Sn=(Sn+Sn')/2;
    % Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
    assert(all(isfinite(Sn(:))),'La iteracion de Riccati no es finita.');
    % Mide cambio relativo entre matrices de costo con la norma de Frobenius.
    cambio=norm(Sn-S,'fro')/max(1,norm(Sn,'fro'));
    % Calcula o asigna matriz de costo obtenida mediante Riccati; conserva el orden de operaciones escrito en la expresion.
    S=Sn;
    % Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
    if cambio<tol,convergio=true;break;end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(convergio, ...
    'Riccati no convergio en 50000 iteraciones. No se ejecuta el controlador.');
% Calcula las ganancias definitivas para v=-K*x_a usando la solucion convergida.
K=(R+B'*S*B)\(B'*S*A);
% Evalua el residuo de la ecuacion algebraica de Riccati; deberia ser cercano a cero.
res=Q+A'*S*A-S-A'*S*B*K;
% Calcula o asigna residuo relativo de la ecuacion de Riccati; conserva el orden de operaciones escrito en la expresion.
resRel=norm(res,'fro')/max(1,norm(S,'fro'));
% Calcula los valores propios de A-B*K: su modulo debe ser menor que uno en tiempo discreto.
polos=eig(A-B*K);
% Detiene esta etapa si no se cumple la comprobacion indicada; evita aceptar resultados no validos.
assert(resRel<1e-8 && max(abs(polos))<1, ...
    'La solucion de Riccati no satisface residuo o estabilidad nominal.');
% Calcula o asigna diagnostico de la muestra calculada; conserva el orden de operaciones escrito en la expresion.
D=struct('metodo','Iteracion Riccati discreta MATLAB base', ...
    'iteraciones',it,'residuoRelativo',resRel,'ultimoCambioRelativo',cambio);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
