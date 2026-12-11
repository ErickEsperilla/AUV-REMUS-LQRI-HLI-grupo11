# Registros originales de los ensayos

Datos aportados por el equipo en Resultados.rar. Se conserva byte por byte cada
archivo seleccionado; no se alteraron valores, fechas ni rutas almacenadas.
Los MAT contienen rutas locales D: y E: del proyecto, sin nombres de usuario.
Los CSV son texto delimitado por comas; Excel puede abrirlos.

| Ensayo | Carpeta dentro de registros/ |
|---|---|
| HIL A | Resultados_TIF_HIL_20261211_054533_504 |
| HIL B | Resultados_TIF_HIL_20261211_054934_080 |
| HIL C | Resultados_TIF_HIL_20261211_055023_376 |
| HIL desde Run | Resultados_TIF_HIL_20261211_171818_375 |
| USB previo | Resultados_USB_20261211_054509_784 |
| USB desde Run | Resultados_USB_20261211_171756_897 |
| Diagnóstico de enlace | Resultados_ENLACE_20261211_054455_580 |

Cada HIL contiene REMUS_HIL_FINAL.mat, tres CSV con 601 muestras, métricas,
perfil temporal, estado y figuras exportadas (PNG y FIG editable).
Se omitieron únicamente los cuatro Preparacion.mat: son estados previos al
ensayo; el registro final ya conserva parámetros y referencias completos.
Las pruebas USB tienen 600 muestras cada una y el enlace 300 transacciones.

## Comprobación de datos

Auditoria_registros.json registra el contraste de MAT y CSV y el recálculo del
RMSE y los incumplimientos. Los cuatro HIL dieron RMSE de
0.7188605594186989 grados y 225, 57, 99 y 71 plazos incumplidos.
Las matrices de planta, control y tiempos coinciden entre MAT y CSV con el
redondeo decimal de exportación (diferencia máxima 4.98e-14).
Las diferencias de USB recalculadas desde CSV pueden variar alrededor de 1e-16
por ese redondeo; no sustituyen el máximo guardado con precisión completa.

Plazos_cumplidos en Metricas_HIL.csv es una bandera lógica: 1 indica que TODOS
los plazos se cumplieron; 0 indica que no. No es el número de muestras puntuales.
Los MAT contienen tablas MATLAB serializadas; para abrirlas con sus tipos
nativos y reproducir la vista se requiere MATLAB.

Esta revisión lee registros existentes; no constituye una nueva ejecución de
MATLAB o de la placa. La equivalencia numérica sigue sin acreditar tiempo real
determinista de 50 ms ni navegación de un vehículo físico.

Los dos CSV resumidos anteriores siguen identificados como transcripciones;
los datos originales auditables se consultan en registros/.
