% UNIVERSIDAD NACIONAL DE SAN AGUSTIN DE AREQUIPA
% FACULTAD DE INGENIERIA DE PRODUCCION Y SERVICIOS
% ESCUELA PROFESIONAL DE INGENIERIA ELECTRONICA
% Curso: Sistema de Control Avanzado | Grupo 11 | Periodo 2026-B
% Proyecto: Diseno de un controlador LQRi para el control longitudinal de un vehiculo AUV experimental
% Archivo: INICIAR_GRUPO11.m
% Objetivo: Prepara el diseno, prueba el controlador separado y ejecuta el ensayo Simulink con visualizacion. Uso: INICIAR_GRUPO11.
% Ejecucion: desde la carpeta principal; ver ../README.md.
% Los comentarios describen el codigo; no agregan operaciones al algoritmo.
% ----------------------------------------------------------------------------
% Declara esta funcion y sus argumentos de entrada y salida; las variables internas pertenecen a su ejecucion.
function resultado=INICIAR_GRUPO11
% Inicio de la entrega: verificacion del controlador separado y ensayo REMUS.
% Permite que MATLAB encuentre los archivos del proyecto o auxiliares MSS.
addpath(fileparts(mfilename('fullpath')));
% Ejecuta esta operacion auxiliar dentro de la etapa descrita; mantiene las variables y argumentos indicados en la linea.
auvSL_comprobarMSS;
% Calcula o asigna estructura de parametros del ensayo y del controlador; conserva el orden de operaciones escrito en la expresion.
P=auvSL_parametros;
% Conserva las matrices y ganancias completas que justifican el diseno.
EXPORTAR_DISENO_GRUPO11(P);
% Exige coincidencia entre el controlador en bloques y su referencia aritmetica antes del ensayo.
PROBAR_LQRI_BLOQUES(P);
% Define resultado para la operacion de esta etapa; la expresion a la derecha especifica su valor y dependencias.
resultado=INICIAR_SIMULINK_AUV;
% Deja la estructura calculada disponible en el Workspace o en el modelo indicado.
assignin('base','resultadoSimulinkAUV',resultado);
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('Modelo de control separado: Grupo11_LQRi_Solo_Control.slx\n');
% Escribe informacion numerica o instrucciones en la consola o archivo indicado.
fprintf('ESP32: cargar ESP32_LQRi_HIL y ejecutar PRUEBA_LQRI_USB o EJECUTAR_TIF_HIL.\n');
% Comprueba la condicion escrita para decidir si corresponde ejecutar esta rama.
if nargout==0,clear resultado;end
% Cierra el bloque de funcion, condicion o iteracion que contiene estas operaciones.
end
