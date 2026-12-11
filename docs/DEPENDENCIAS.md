# Dependencias externas y reproducción

Marine Systems Simulator de Thor I. Fossen y colaboradores:
https://github.com/cybergalactic/MSS
Licencia del proyecto externo: MIT, según la copia del avance.

El repositorio del grupo no incorpora los archivos .m de MSS. Para reproducir
exactamente el ensayo del equipo, copiar la carpeta MSS_incluido de la revisión1.1
ya probada a MATLAB/MSS_incluido de este checkout LOCAL. Git ignora esa carpeta.
Conservar los avisos de licencia de esa copia. docs/MSS_SHA256.txt identifica por
ruta y SHA256 los archivos externos concretos usados; no contiene su código.

No se afirma que descargar la versión más reciente de MSS produzca exactamente
las mismas métricas. La copia del avance no documentó un commit upstream único;
por ello se conserva la identificación por contenido y se declara esa limitación.
Una instalación completa externa puede elegirse con el selector del inicializador,
pero se deben contrastar versiones y hashes antes de comparar resultados.

MATLAB utiliza remus100, rk4, refModel, integralSMCheading y sus dependencias.
El firmware requiere el core ESP32 de Espressif para Arduino; no incluye su SDK.
Las bibliotecas estándar, MATLAB, Simulink, Arduino y Espressif son herramientas
externas. No deben atribuirse al Grupo11.
