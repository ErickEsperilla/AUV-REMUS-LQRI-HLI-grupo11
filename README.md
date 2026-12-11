# AUV REMUS: control LQRi de cabeceo con ESP32 y ensayo HIL

UNSA, Ingeniería Electrónica. Sistema de Control Avanzado, Grupo 11, 2026-B.

El controlador de cabeceo se ejecuta en la ESP32. MATLAB simula la planta REMUS
6 GDL, sensores, estimador y actuadores, y aplica la orden recibida por USB.
El rumbo se calcula como control auxiliar en PC y la hélice se fija en 1300 rpm.

## Resultado de la versión final evaluada

Tres ejecuciones HIL con 601 muestras y h = 0.05 s aprobaron equivalencia frente a
MATLAB, con RMSE de cabeceo de 0.71886 grados. Hubo 225, 57 y 99 plazos incumplidos.
Esto valida equivalencia numérica en el escenario ensayado; no demuestra tiempo
real duro ni una implementación física del vehículo. El código conserva estos
incumplimientos en sus resultados; no se han eliminado para favorecer una prueba.

## Estructura y alcance

| Carpeta | Relación con el proyecto |
|---|---|
| ESP32_LQRi_HIL | Firmware Arduino, núcleo LQRi y protocolo usados en placa. |
| MATLAB | Diseño, HIL, prueba USB, vista 3D y generadores de los bloques del avance. |
| Pruebas | Comprobaciones C++ y adaptador con periféricos simulados en PC. |
| resultados | Registros originales MAT/CSV, figuras, auditoría y resúmenes identificados. |
| evidencias | Capturas seleccionadas de las pruebas, sin duplicados de avances. |
| docs | Dependencias, autoría, alcance de validación e instrucciones. |

No contiene MSS, código de otros proyectos, versiones ESP-IDF antiguas, aliases
redundantes, ZIPs de avances ni datos inventados.

## Preparación y prueba

1. Leer docs/DEPENDENCIAS.md y colocar externamente el MSS usado en el avance en
   MATLAB/MSS_incluido. Es una carpeta local ignorada por Git, no parte de la entrega.
2. Abrir ESP32_LQRi_HIL/ESP32_LQRi_HIL.ino en Arduino IDE. Seleccionar la placa real,
   cargar y cerrar el monitor serie. Esta versión usa 460800 baudios en ambos extremos.
3. En MATLAB abrir MATLAB/INICIAR_ENTREGA_TIF.m y pulsar Run. Seleccionar
   «Validacion completa: prueba USB, HIL y reproduccion 3D» y elegir el puerto.
   El menú fue ejecutado por el equipo el 11/12/2026, con equivalencia aprobada.
   Si MSS no está configurado, seleccionar su carpeta local cuando se solicite.

También se pueden ejecutar las pruebas desde la ventana de comandos:

```matlab
clear functions
rEnlace = PROBAR_ENLACE_TIF("COM8");
rUSB = PRUEBA_LQRI_USB("COM8");
rHIL = EJECUTAR_TIF_HIL("COM8", "Animacion", false);
disp(table2struct(rHIL.metricas))
disp(rHIL.perfil)
```

Cambiar COM8 si corresponde. MATLAB R2020a o posterior. El HIL no necesita
Simulink ni un paquete MATLAB de soporte Arduino: usa serialport.
Para reproducir la ejecución guardada: REPRODUCIR_HIL_3D(rHIL). Es reproducción
posterior, no un nuevo ensayo ni visualización simultánea.

Con Simulink disponible, INICIAR_GRUPO11 regenera y verifica el controlador por
bloques y el tanque del avance. Ese ensayo ejecuta el control en PC; no reemplaza
el ensayo con la placa. Los SLX se generan localmente desde el código del proyecto.

## Evidencia y autoría

Ver docs/VALIDACION.md y docs/AUTORIA_Y_DEPENDENCIAS.md. Las capturas y los registros originales MAT/CSV
son evidencia aportada por el equipo. Ver resultados/LEEME_REGISTROS.md para
identificar cada ejecución y su auditoría; no se fabrican registros crudos.

Las dependencias y el modelo hidrodinámico tienen autoría externa. El control
LQRi utiliza un método conocido; el aporte de este proyecto es su diseño para
el subsistema, realización e integración, visualización y evaluación.

## Diagramas del informe

Los esquemas de [arquitectura PC/ESP32](docs/diagramas/arquitectura_pc_esp32.svg) y
[orden de cálculo LQRi](docs/diagramas/ley_lqri_memoria.svg) explican la distribución
de funciones y el uso de la integral actual antes de actualizar su memoria.
Se incluyen las fuentes DOT y exportaciones SVG/PNG; no sustituyen los generadores
de bloques Simulink ni las capturas de ejecución.

## Copia pública y última prueba desde Run

Se retiraron nombres personales y CUI de cabeceras, documentación y anotaciones
generadas por los modelos. Se mantiene Grupo 11 como identificación colectiva y
se conservan las atribuciones de dependencias externas. Una captura antigua del
controlador aislado se omite porque muestra identificadores personales.

La ejecución desde Run aportada por el equipo terminó en 30 s virtuales y aprobó
equivalencia. Conservó incumplimientos temporales (11.8136 % de las muestras).
Ver resultados/perfil_Run_2026-12-11.csv y evidencias/capturas/run_*.webp.
Los MAT/CSV originales se conservan en resultados/registros/. Los dos CSV de
resumen previos siguen identificados como transcripciones. La auditoría confirma
71 plazos incumplidos y RMSE de 0.7188605594186989 grados en el HIL desde Run.
