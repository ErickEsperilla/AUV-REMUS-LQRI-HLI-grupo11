% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: auvSL_parametros.m
% Objetivo: Define escenario, sensores, actuadores y ruido reproducible; disena antes de cambiar las corrientes al tanque. Salida P con unidades SI.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function P=auvSL_parametros
% Mismos parametros y diseno nominal que el proyecto MATLAB anterior.
% El diseno se hace con las corrientes longitudinales, ANTES del tanque.
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.h=.05;P.T=30;P.semilla=26;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.Vc=.5;P.betaVc=30*pi/180;P.wc=.1;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.limiteTimones=20*pi/180;P.limiteRPM=1525;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.RPMInicial=1000;P.RPMFinal=1300;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.g=9.80665;P.B=[25;0;40];
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.sigmaAcc=.03;P.biasAcc=[.01;-.01;.02];
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.sigmaGyro=.05*pi/180;P.biasGyro=[.02;-.015;.03]*pi/180;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.sigmaMag=.2;P.tauTilt=1;P.tauYaw=2;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.LQRi=auvSL_diseno(P);
% Escenario de tanque identico al ejecutado por el equipo.
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.tanque=[100 12 5];P.inicio=[10 6 2.5];
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.Vc=.05;P.betaVc=pi/2;P.wc=0;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.RPMInicial=1300;P.RPMFinal=1300;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.longitudCuerpo=1.6;P.radioCuerpo=.095;P.margen=.15;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.tauServo=.15;P.velocidadServo=60*pi/180;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.pulsoInicio=12;P.pulsoFin=14;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.momentoPerturbador=[0;0;0;0;.12;.08];
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.x0=[2.1;zeros(5,1);P.inicio(:);0;0;0];
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
[~,~,M]=remus100();
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.Kp=M(5,5)*.8^2;P.Kd=M(5,5)*2*.8*.8;P.Ki=P.Kp*.8/10;
% Se generan tres randn(3,1) por muestra, en el orden del programa original.
% Outputs de Simulink NO modifica el generador aleatorio.
% Define prev para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
prev=rng;restaurar=onCleanup(@() rng(prev)); %#ok<NASGU>
% Fija o restaura el generador para reproducir el mismo ruido sensorial.
rng(P.semilla,'twister');
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.ruido=zeros(9,round(P.T/P.h)+1);
% Recorre los indices indicados para repetir el calculo, construir bloques o procesar muestras.
for k=1:size(P.ruido,2)
    % Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
    P.ruido(1:3,k)=randn(3,1);
    % Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
    P.ruido(4:6,k)=randn(3,1);
    % Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
    P.ruido(7:9,k)=randn(3,1);
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.modo=2;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.gq=-P.LQRi.K(1);P.ge=-P.LQRi.K(2);P.gi=-P.LQRi.K(3);
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.biasPlano=P.LQRi.delta0;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.animacion=true;P.fpsVisual=12;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.comparacionPID=[];
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.esquema='Tanque discreto: RK4 interno, sensores, LQRi/PID y servos';
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P.modeloREMUS=which('remus100');
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
