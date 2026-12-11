# Contenido seleccionado para la entrega

Se conserva una sola versión: revisión1.1 usada en las tres ejecuciones HIL.
Firmware: 3 archivos. Scripts MATLAB propios: 38 archivos, correspondientes a diseño,
control por bloques, planta integrada, sensores, representación3D y pruebas.
Las dependencias MSS no se incluyen y se identifican mediante hashes.

Se excluyen los aliases INICIAR_TODO_AUV y EJECUTAR_HIL_ESP32 porque duplican
entradas de ejecución. Se excluye COMPARAR_HIL_TIF, que no se necesita para
reproducir el ensayo ni tiene evidencia de ejecución aportada por el equipo.
No se incluye firmware ESP-IDF sustituido, paquetes completos de avances ni
registros de otros cursos. Los auxiliares de pruebas son específicos del núcleo
LQRi y del protocolo, no ejemplos genéricos de programación.

Los SLX se regeneran con los scripts conservados. No se presenta un SLX binario
nuevo como comprobado cuando no fue generado en esta preparación. Se conservan las capturas de bloques contrastados que no muestran datos
personales; se omite la vista del controlador aislado con nombres y CUI.

El estado de validación se declara por proceso (núcleo PC, bloques, USB, HIL),
no como garantía aislada de que cada función auxiliar tenga ensayos unitarios.

Los registros originales de cuatro HIL, dos pruebas USB y un diagnóstico de
enlace se conservan en resultados/registros/. Se omiten cuatro Preparacion.mat
previos al ensayo; los registros finales incluyen sus parámetros y referencias.
La correspondencia y comprobaciones constan en resultados/LEEME_REGISTROS.md.

Los dos esquemas explicativos de docs/diagramas acompañan las figuras nuevas
del informe. Se incluyen DOT, SVG y PNG para conservar la fuente editable.
