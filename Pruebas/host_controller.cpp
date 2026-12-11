/* TIF AUV REMUS - Control LQRi - Grupo 11.
 * Proyecto: Diseno de un controlador LQRi para el control longitudinal de un AUV experimental.
 * Funcion: compilar EXACTAMENTE las mismas cabeceras del firmware para probar su aritmetica en PC.
 * Entrada/salida: una linea de protocolo por stdin/stdout. No representa una ejecucion en ESP32.
 */
#include "../ESP32_LQRi_HIL/protocol.hpp" // Incluye el mismo nucleo que usa main.cpp.
#include <iostream> // Proporciona entrada y salida de lineas en la computadora.
#include <string> // Almacena cada linea leida del programa de pruebas.
int main() { // Comienza la aplicacion de validacion para computadora.
    auv11::Protocol protocol; // Mantiene configuracion e integral entre solicitudes.
    std::string line; char response[512]{}; // Reserva la linea de entrada y la respuesta ASCII.
    while (std::getline(std::cin, line)) { // Atiende solicitudes hasta cerrar stdin.
        protocol.process(line.c_str(), response, sizeof(response)); // Ejecuta las mismas operaciones del firmware.
        std::cout << response << std::endl; // Devuelve una linea y fuerza su envio al proceso de pruebas.
    } // Finaliza el recorrido de las solicitudes.
    return 0; // Informa que el programa termino normalmente.
} // Finaliza la prueba de protocolo en la computadora.
