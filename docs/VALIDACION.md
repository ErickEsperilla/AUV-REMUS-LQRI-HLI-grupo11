# Qué se verificó y con qué evidencia

## Controlador real y HIL

El equipo ejecutó la revisión 1.1 en ESP32 con MATLAB como planta virtual.
Las tres pruebas HIL A/B/C aprobaron equivalencia y produjeron RMSE de 0.71886 grados.
Las métricas y su alcance constan en resultados/resumen_HIL_3_pruebas.csv.
Las diferencias pequeñas corresponden a implementaciones del mismo escenario,
no a precisión física del AUV. Las tres pruebas comparten semilla y condiciones;
no constituyen pruebas de robustez global frente a parámetros desconocidos.

PRUEBA_LQRI_USB ejercitó saturación y anti-windup con señales artificiales.
El HIL del tanque no activó bloqueo integral en el escenario mostrado. La vista 3D
es geometría calculada y puede reproducirse posteriormente; no es vehículo real.
El código de generación de Simulink corresponde al avance contrastado entre
Simulink y MATLAB; sus capturas anteriores figuran separadas de las del HIL.

## Comprobaciones de software en computadora

python Pruebas/verificar_entrega.py ejecuta 2120 muestras C++ contra referencia
independiente, además del adaptador con Serial/reloj simulados. También permite
análisis sintáctico opcional de MATLAB. El JSON de esa prueba usa false para
hardware/MATLAB porque describe SOLO lo ejecutado por ese banco PC, no niega las
pruebas físicas posteriores del equipo. No etiquetar ese JSON como certificado HIL.

## Límite de evidencia

Se recibieron posteriormente los registros originales en Resultados.rar.
Se incluyen en resultados/registros/ los cuatro HIL, dos pruebas USB y el
diagnóstico de enlace. Los HIL contienen 601 muestras cada uno; el RMSE y los
plazos se recalcularon y los CSV se contrastaron con los MAT. Ver
resultados/LEEME_REGISTROS.md y resultados/Auditoria_registros.json.
Los CSV resumidos previos se conservan como transcripciones identificadas.
Esta auditoría de archivos no equivale a una nueva ejecución física.

Ninguna ejecución aprobó todos los plazos de 50 ms; mantener esta limitación en
el informe. No hay validación experimental de un AUV sumergido físico.

## Interpretación y referencias metodológicas

El PID comparativo y el LQRi son dos configuraciones del escenario del equipo.
No se ajustó el PID con el mismo coste cuadrático del LQRi. El resultado no
establece superioridad general entre métodos. El RMS de deflexión describe
actuación angular y no permite inferir consumo eléctrico.

La formulación LQR discreta y la ecuación de Riccati se contrastaron con
https://www.mathworks.com/help/control/ref/lti.dlqr.html. La implementación del
proyecto resuelve Riccati por iteración; no se atribuye a dlqr ese cálculo.

La definición de HIL incluye una planta virtual en tiempo real:
https://www.mathworks.com/help/simulink/slref/simulink-concepts-model-development-processes.html.
En este banco se mantiene el paso virtual fijo, pero los plazos incumplidos no
permiten acreditar ejecución determinista a 50 ms.

Los dos esquemas de docs/diagramas se cotejaron con el código. Sus archivos DOT
permiten editar las figuras; SVG y PNG son exportaciones del mismo esquema.
El equipo ejecutó INICIAR_ENTREGA_TIF.m desde Run y aportó capturas el 11/12/2026.
La secuencia USB, HIL y reproducción posterior terminó y aprobó equivalencia.
La evidencia no acredita todos los modos del menú: la apertura de Simulink y el
modo de dibujo simultáneo no tienen una nueva verificación independiente en
esta ejecución. El lanzador se incluye con ese alcance de validación.

## Ejecución con el lanzador Run

La consola remitida muestra ciclo máximo de 80.308 ms, retraso de fin máximo de
520.38 ms, 7 ciclos con duración superior a h y 11.8136 % de muestras con plazo
incumplido. No hubo reintentos. La media del ciclo fue 19.81 ms y su P95 fue
28.173 ms. La equivalencia fue aprobada; no se cumplieron todos los plazos de
50 ms. Los resultados A/B/C anteriores se conservan como ensayos separados.

La consola incluye una ruta local y se mantiene fuera de la copia pública. El
perfil transcrito se identifica como tal y se acompaña de las seis capturas
de respuesta, cálculo, USB, tiempos y reproducción que no muestran esa ruta.
