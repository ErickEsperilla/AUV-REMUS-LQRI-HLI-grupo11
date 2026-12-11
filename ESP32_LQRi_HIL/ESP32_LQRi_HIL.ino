/* Universidad Nacional de San Agustin de Arequipa - Ingenieria Electronica.
 * Revision 1.1: enlace 460800 baud; algoritmo y protocolo conservados.
 * TIF: LQRi longitudinal del AUV REMUS. Firmware para ensayo HIL por USB.
 * MATLAB simula planta, sensores y actuadores; ESTA placa calcula el cabeceo.
 * La placa procesa una muestra por STEP; MATLAB gobierna el reloj del ensayo.
 * Sin pines de sensores ni PWM. Conservar ambos .hpp en esta misma carpeta.
 */
#include <Arduino.h>           // Serial, setup, loop y delay del entorno Arduino.
#include <esp_timer.h>         // Reloj ESP32 de 64 bits, en microsegundos.
#ifdef min                    // Evita colisiones de macros Arduino con C++.
#undef min
#endif
#ifdef max
#undef max
#endif
#include "protocol.hpp"       // Valida solicitudes y llama al nucleo LQRi.

auv11::Protocol protocolo;    // Conserva sesion, secuencia, integral y respuesta previa.
char entrada[384]{};          // Linea recibida, con espacio para el terminador nulo.
char respuesta[512]{};        // Resultado ASCII completo, sin memoria dinamica.
size_t usados = 0;            // Numero de caracteres recibidos de la linea actual.
bool desbordado = false;      // Descarta una linea demasiado larga hasta encontrar LF.

static int64_t relojMicrosegundos() { // Solo mide el calculo del nucleo, no el USB.
    return esp_timer_get_time();     // Evita el desbordamiento de micros() de 32 bits.
}

void setup() {                // Se ejecuta al encender o reiniciar la placa.
    Serial.begin(460800);     // Puerto USB-UART o CDC segun la placa seleccionada.
    Serial.println("AUV11,1"); // Identificacion; HELLO permite consultarla otra vez.
}

void loop() {                 // Atiende las solicitudes enviadas por MATLAB.
    while (Serial.available() > 0) { // No bloquea esperando un byte que aun no llego.
        const char c = static_cast<char>(Serial.read()); // Extrae un byte.
        if (c == '\r') continue; // Acepta CRLF ademas de LF.
        if (c == '\n') {      // Solo ejecuta el controlador con una linea completa.
            entrada[usados] = '\0'; // Convierte el buffer en cadena C valida.
            if (desbordado) {
                Serial.println("ERR,LENGTH"); // No ejecuta el prefijo de una linea larga.
            } else {
                protocolo.process(entrada, respuesta, sizeof(respuesta), relojMicrosegundos);
                Serial.println(respuesta); // Devuelve sesion, secuencia y diagnostico.
            }
            usados = 0;       // Prepara la siguiente solicitud.
            desbordado = false; // La integral permanece en protocolo hasta CFG/STOP.
        } else if (!desbordado) {
            if (usados + 1 < sizeof(entrada)) entrada[usados++] = c; // Reserva el nulo.
            else desbordado = true; // Descarta el resto; evita truncamiento silencioso.
        }
    }
    delay(1);                 // Cede CPU al sistema; no establece el periodo de control.
}
