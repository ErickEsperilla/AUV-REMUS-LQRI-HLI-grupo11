# Nota de revisión1.1

Procedimiento actual en README.md de la raíz. Dependencias y evidencia en docs/DEPENDENCIAS.md y docs/VALIDACION.md.

# Explicación para comprender y sustentar el TIF


## Qué cambia en esta etapa

El método de control y el diseño reducido se conservan. Cambia el lugar de
cálculo del cabeceo: lo ejecuta la ESP32 física. La computadora manda tres
entradas por USB y recibe orden, integral, aportes y diagnóstico. Luego aplica
esa orden a los actuadores virtuales y avanza el REMUS.

Esto es un ensayo con controlador físico y planta simulada en lazo cerrado.
La prueba `PRUEBA_LQRI_USB` comprueba primero la aritmética con entradas
artificiales. El ensayo `EJECUTAR_TIF_HIL` añade dinámica, realimentación,
seguimiento, perturbación y medición de tiempos.

El título académico habla de control longitudinal; el canal embebido de esta
entrega es **cabeceo**. El rumbo sigue siendo un lazo auxiliar calculado en PC.
No se afirma control integral de profundidad ni de trayectoria espacial.

## Modelo, estados y condiciones

El vector completo es

\[
x=[u,v,w,p,q,r,N,E,D,\phi,\theta,\psi]^T.
\]

| Variable | Significado | Unidad |
|---|---|---|
| u, v, w | Velocidades longitudinal, lateral y vertical en el cuerpo | m/s |
| p, q, r | Velocidades angulares del cuerpo | rad/s |
| N, E, D | Posición Norte, Este y profundidad positiva hacia abajo | m |
| phi, theta, psi | Balanceo, cabeceo y rumbo | rad |
| delta_r, delta_s | Ángulo de timón y planos de cabeceo | rad |
| RPM | Velocidad de hélice | rev/min |

Se usa `remus100.m`, incluido con sus dependencias MSS y licencia MIT.
La forma marina general es

\[
M\dot\nu+C(\nu)\nu+D(\nu)\nu+g(\eta)=\tau,
\qquad \dot\eta=J(\eta)\nu.
\]

`remus100` calcula la derivada efectiva del modelo; estas matrices no se vuelven
a implementar en la ESP32. La planta no lineal se integra mediante RK4 en MATLAB.

Condiciones del tanque: 100 × 12 × 5 m; inicio [10,6,2.5] m; u inicial 2.1 m/s;
hélice 1300 rpm; corriente 0.05 m/s a 90 grados; h=0.05 s; duración30s;
límite de planos y timón ±20 grados. La corriente usada para diseñar el modelo
reducido precede al ajuste de condiciones del tanque en `auvSL_parametros`.
No confundir ese punto de diseño con la condición del ensayo.

La referencia de cabeceo, antes del filtro, es 0 grados hasta5s, −3 grados hasta15s,
+3 grados hasta25s y0 después. La referencia de rumbo es5 grados entre10 y20s.
`refModel` suaviza ambos escalones. Entre12 y14s se aplica la perturbación de
momentos declarada en P. Los sensores son virtuales y usan semilla26 para una
comparación reproducible. La vista 3D ilustra el movimiento calculado; no modela
contacto, deformaciones ni hidrodinámica de las paredes del tanque.

## Diseño del LQRi

La referencia de cabeceo se denota theta_d, la estimación theta_est y la velocidad
angular medida q. La convención del proyecto es estimado menos deseado:

\[
e_k=\operatorname{atan2}\big(\sin(\theta_{est,k}-\theta_{d,k}),
\cos(\theta_{est,k}-\theta_{d,k})\big).
\]

La envoltura evita un salto artificial de 2pi al cruzar ±pi. Todo el cálculo
interno usa radianes. Las gráficas convierten a grados al mostrar los resultados.

El modelo reducido usa q y error de cabeceo; `auvSL_diseno` obtiene Ac y Bc con
diferencias centrales alrededor del punto nominal usado por el proyecto.
La orden nominal delta0 se determina anulando la aceleración angular de cabeceo
en ese cálculo. Es un equilibrio del subsistema congelado; no prueba trimado
completo de los 6 grados de libertad.

La discretización ZOH se obtiene de la exponencial de la matriz aumentada:

\[
\exp\left(\begin{bmatrix}A_c&B_c\\0&0\end{bmatrix}h\right)
=\begin{bmatrix}A_d&B_d\\0&1\end{bmatrix}.
\]

Para z=[q,e,xi]^T y acumulación Euler del error:

\[
A_a=\begin{bmatrix}A_d&0\\h[0\;1]&1\end{bmatrix},
\qquad B_a=\begin{bmatrix}B_d\\0\end{bmatrix}.
\]

El criterio nominal es

\[
J=\sum_{k=0}^{\infty}(z_k^TQz_k+v_k^TRv_k),\quad v=\delta_s-\delta_0.
\]

Q y R ponderan los estados y el esfuerzo de mando. Con la solución S de Riccati:

\[
S=Q+A_a^TSA_a-A_a^TSB_a(R+B_a^TSB_a)^{-1}B_a^TSA_a,
\]
\[
K=(R+B_a^TSB_a)^{-1}B_a^TSA_a.
\]

El archivo de diseño contiene un solucionador iterativo para MATLAB base,
comprobación de controlabilidad y polos nominales discretos. La estabilidad
lineal nominal no garantiza estabilidad global del vehículo no lineal saturado.
En esta entrega se conserva el diseño; no se atribuye optimalidad global al
control con saturación y anti-windup.

Valores aproximados observados en las capturas del avance:
Ac=[−1.4342,−0.8013;1,0], Bc=[−1.3754;0],
K≈[−1.6885,−1.9614,−0.4699], delta0≈−3.86442 grados.
Son valores orientativos redondeados: el programa recalcula y envía los valores
completos por CFG. No copiar estos redondeos como constantes del firmware.

## Ley de mando e integral condicionada

\[
a_q=-K_q q_k,\quad a_e=-K_\theta e_k,\quad a_I=-K_I\xi_k,
\]
\[
\delta_{bruta,k}=\delta_0+a_q+a_e+a_I,
\qquad \delta_{s,k}=\max(-L,\min(L,\delta_{bruta,k})).
\]

El incremento potencial del aporte integral tiene sentido d=−K_I e_k.
Se bloquea la acumulación cuando se cumplen una de estas dos condiciones:

\[
b_k=(\delta_{bruta,k}>L\;\land\;d>0)\;\lor\;
(\delta_{bruta,k}<-L\;\land\;d<0).
\]

\[
\xi_{k+1}=\begin{cases}\xi_k,&b_k=1,\\\xi_k+h e_k,&b_k=0.\end{cases}
\]

La orden actual usa xi_k. Solo después se actualiza xi_{k+1}. Esta secuencia
es la misma del Unit Delay del controlador en bloques. No adelantar la integral
al calcular la orden ni invertir el signo del error.

| Símbolo / código | Qué representa | Unidad |
|---|---|---|
| h / P.h | Periodo matemático de muestreo | s |
| theta_d / desired | Cabeceo de referencia filtrado | rad |
| theta_est / estimated | Cabeceo estimado con sensores virtuales | rad |
| q | Lectura virtual de velocidad angular de cabeceo | rad/s |
| e / error | Error angular envuelto, estimado menos deseado | rad |
| xi | Error acumulado empleado en la muestra actual | rad·s |
| xi_next / xiSiguiente | Memoria para la muestra siguiente | rad·s |
| Kq, Ktheta, Ki | Ganancias sobre q, e y xi | s, 1 y 1/s, respectivamente |
| delta0 | Orden nominal de planos | rad |
| L / limit | Límite simétrico de planos | rad |
| blocked | Bandera de anti-windup | 0 o1 |

## Orden de actualización del simulador

1. Esperar el inicio absoluto programado, si se solicitó ritmo físico.
2. Usar el estado y la actuación actuales para generar los sensores virtuales.
3. Estimar actitud y actualizar las referencias filtradas.
4. Mandar theta_d, theta_est y q al ESP32, con sesión y secuencia.
5. Recibir delta_s, diagnósticos y xi siguiente calculados en la placa.
6. Calcular el mando auxiliar de rumbo en MATLAB.
7. Registrar estado actual, entradas, mandos, diferencias y errores.
8. Integrar la planta un paso RK4 con la actuación actual retenida.
9. Actualizar los servos con la orden recién recibida, límites y velocidad máxima.
10. Actualizar la vista cuando corresponda y registrar el fin del ciclo.

El orden de planta y servo es el del avance, incluyendo la retención de actuación.
No se cambia para intentar mejorar artificialmente la respuesta del nuevo ensayo.
La actualización del servo virtual es

\[
\Delta a=(1-e^{-h/\tau_s})(u-a),\quad
\Delta a\leftarrow\operatorname{sat}_{v_{max}h}(\Delta a),\quad
 a_{k+1}=\operatorname{sat}_L(a_k+\Delta a).
\]

## Comunicación y consistencia

ASCII, 460800baud, terminador LF. CRLF también se acepta en la placa.

| Solicitud | Respuesta | Efecto |
|---|---|---|
| `HELLO` | `AUV11,1` | Identifica protocolo. |
| `CFG,sesion,h,Kq,Ktheta,Ki,delta0,L` | `ACK,sesion` | Configura y reinicia integral/secuencia. |
| `STEP,sesion,secuencia,theta_d,theta_est,q` | `OUT,...` | Calcula exactamente una muestra. |
| `STOP,sesion` | `STOPPED,sesion` | Reinicia memoria y desactiva la sesión. |

Secuencia empieza en0. Sesión identifica una ejecución. Los números reales se
transmiten con17 dígitos significativos para no redondear las ganancias a cuatro
decimales. Una solicitud repetida de la última muestra devuelve el resultado
guardado sin integrar otra vez. Repetir el número con otras entradas genera
`ERR,DUPLICATE_MISMATCH`. Sesión incorrecta, secuencia fuera de orden o NaN/Inf
se rechazan. El host no usa como mando su cálculo local de comprobación.

OUT tiene14 campos, en este orden:

`OUT,sesion,secuencia,delta,bruta,error,xi,xi_siguiente,bloqueo,aporte_q,aporte_e,aporte_i,delta0,calculo_us`

El vector diagnóstico de nueve canales que se compara con Simulink es:

`[error, xi_actual, aporte_q, aporte_e, aporte_i, delta0, bruta, limitada, bloqueo]`.

El tiempo `calculo_us` abarca solo el núcleo en la placa; excluye serialización,
transferencia USB, estimación, RK4 y dibujo. `ida_vuelta_s` mide la transacción
desde MATLAB, incluidos los reintentos que hayan sido necesarios.
En la revisión1.1 readline espera el terminador LF dentro de la API nativa.
Las lecturas USB no se suponen mensajes completos por sí mismas. No cambiar el protocolo en un solo extremo.

## Qué significa tiempo real en esta entrega

El periodo objetivo es50ms. El PC intenta iniciar la muestra k en t0+k h.
Se usa una espera hasta un instante absoluto, no `pause(h)` después del trabajo,
que acumularía el costo de cálculo en cada periodo.

Se miden inicio, recepción de orden y fin de cada ciclo. El plazo de fin es
k h+h. El costo de planta y dibujo se incluye. Se registra tanto el costo del
ciclo como el retraso acumulado respecto al reloj absoluto; un promedio pequeño
no puede ocultar una muestra que venció su plazo.

La planta sigue usando h fijo para conservar la comparación del algoritmo.
Cuando hay atrasos, el reloj virtual puede dejar de acompañar al físico: no se
pretende haber modelado el efecto dinámico de toda latencia variable de USB.
Un ensayo con plazos incumplidos no acredita ejecución al ritmo físico requerido,
aunque las salidas matemáticas coincidan. Se puede repetir sin vista en vivo y
reproducir el registro después. No llamar a esa reproducción una prueba simultánea.

No hay temporizador periódico autónomo en el firmware: la llegada de cada STEP
dispara una muestra y MATLAB coordina el ensayo. Un temporizador que integrase
sin entradas nuevas cambiaría el algoritmo y duplicaría el estado. Para requisitos
de tiempo real duro se necesitaría una plataforma y E/S deterministas y validar
la arquitectura temporal con el profesor; esa validación no se atribuye a USB
más MATLAB de escritorio.

## Mapa de archivos para estudiar el código

| Archivo | Secciones y función |
|---|---|
| `ESP32_LQRi_HIL.ino` | Inclusiones; buffers fijos; reloj; setup; recepción por bytes; ejecución al LF. |
| `lqri_core.hpp` | Parámetros válidos; memoria integral; error envuelto; tres aportes; saturación; anti-windup; confirmación del paso. |
| `protocol.hpp` | Conversión de números; HELLO; CFG; sesión; STOP; STEP; caché de duplicados; respuesta. |
| `PRUEBA_LQRI_USB.m` | Ganancias; señales artificiales; referencia por muestra; intercambio; comparación; exportación. |
| `EJECUTAR_TIF_HIL.m` | Opciones; diseño; referencias previas; apertura; ensayo; cierre; guardado; gráficas. |
| `auv11_recorridoHIL.m` | Preasignación; reloj; sensores; estimador; referencias; USB; dinámica; servos; registro; parada. |
| `auv11_conectar.m` | Selección de puerto; apertura; espera de arranque; HELLO; CFG. |
| `auv11_intercambio.m` | Lectura fragmentada, LF, sesión/secuencia esperadas, límite de reintentos. |
| `auv11_enviarPaso.m` | Construcción STEP; validación OUT; nombres y orden de canales; tiempos. |
| `auv11_cerrar.m` | STOP y liberación del puerto, también ante error. |
| `auv11_paso.m` | Referencia matemática por muestra; no acciona la planta en HIL. |
| `auvSL_diseno.m` | Punto nominal, linealización, ZOH, integral, Riccati y comprobaciones. |
| `auvSL_parametros.m` | Condiciones nominales y del tanque, sensores, servos, perturbación. |
| `auvSL_referenciaMATLAB.m` | Planta completa con control local para comparación independiente. |
| `auvTIF_esperar.m` | Espera hasta el siguiente instante absoluto del reloj físico. |
| `auvTIF_metricas.m` | Equivalencia, RMSE, holgura, tiempos y plazos, sin aprobar ensayos parciales. |
| `auvTIF_graficar.m` | Exporta las curvas del registro real del ensayo. |
| `auvSL_vista3D.m`, `auvSL_geometria3D.m`, `auvSL_muestra3D.m` | Ventana, geometría y selección de muestra del registro. |
| `REPRODUCIR_HIL_3D.m` | Adapta un registro HIL al reproductor con pausa y barra temporal. |
| `CREAR_CONTROL_LQRI_DETALLADO.m`, `auv11_controlNativo.m` | Construcción del controlador nativo por bloques. |
| `auvSL_crearModelo.m`, `auvSL_bloque.m`, `auvSL_calculos.m` | Generación y ejecución del modelo completo Simulink del avance. |
| `PROBAR_LQRI_BLOQUES.m`, `INICIAR_GRUPO11.m` | Verifica los bloques y ejecuta el ensayo de comparación en PC. |

Los archivos nuevos de firmware y del ensayo final incluyen comentarios en las
operaciones relevantes. Los auxiliares del avance se conservan para mantener el
modelo que el equipo ya revisó. Los archivos MSS son de terceros y conservan su
atribución; no se presentan como desarrollo original del grupo.

## Cómo evaluar y presentar los resultados

La equivalencia se acepta si el ensayo terminó, las muestras coinciden en tiempo,
la diferencia máxima de los nueve canales y xi siguiente es menor que1e−8 y la
diferencia de los estados de la planta es menor que1e−6. Son tolerancias de
implementación. El máximo sobre estados mezcla unidades y no debe interpretarse
como un error físico de posición.

Para seguimiento se usa error verdadero theta−theta_d, en grados, y

\[
RMSE=\sqrt{\frac1N\sum_{k=1}^{N}(\theta_k-\theta_{d,k})^2}.
\]

El error se envuelve antes de convertir a grados. El cálculo incluye desde t=0;
no se quitan transitorios para favorecer un resultado. Los aportes, saturación,
integral y plazos explican la respuesta, además del RMSE.

No exigir que el RMSE sea exactamente igual al valor redondeado de una captura:
se debe revisar configuración, precisión de ganancias y equivalencia entre
implementaciones. Los registros originales aportados por el equipo están en resultados/registros/;
su revisión no constituye una nueva medición de hardware.

Para la sustentación, mostrar la placa cargada y HELLO, la prueba USB aprobada,
el ensayo HIL y sus archivos, la respuesta del REMUS y el resumen de plazos.
Explicar que el LQRi calcula una deflexión de planos en la ESP32 y que el AUV
mostrado se integra en la computadora. El ensayo no demuestra desempeño de un
vehículo físico ni exactitud hidrodinámica experimental.

## Fuentes técnicas

- Código y capturas del avance del equipo: fuente del modelo y las condiciones.
- Fossen / Marine Systems Simulator, remus100 y auxiliares, MIT:
  https://github.com/cybergalactic/MSS
- MATLAB, serialport: https://www.mathworks.com/help/matlab/ref/serialport.html
- MATLAB, lectura de bytes: https://www.mathworks.com/help/matlab/ref/serialport.read.html
- MATLAB, LF: https://www.mathworks.com/help/matlab/ref/serialport.configureterminator.html
- Espressif, temporizador: https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-reference/system/esp_timer.html
- Espressif, selección de placa/USB: https://docs.espressif.com/projects/arduino-esp32/en/latest/guides/tools_menu.html
- Espressif, CDC y DFU: https://docs.espressif.com/projects/arduino-esp32/en/latest/tutorials/cdc_dfu_flash.html
