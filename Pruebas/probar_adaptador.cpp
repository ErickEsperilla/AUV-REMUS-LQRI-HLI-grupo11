/* TIF AUV REMUS - Control LQRi - Grupo 11.
 * Ejecuta setup/loop reales con Serial y reloj simulados en PC.
 * Verifica tramas fragmentadas, CRLF, desbordamiento y duplicados.
 * No acredita compilacion del SDK, carga ni ejecucion sobre una ESP32.
 */
#include "../ESP32_LQRi_HIL/ESP32_LQRi_HIL.ino"
#include <cassert>
#include <iostream>
int main() {
    setup();
    assert(Serial.baud==460800 && Serial.output.back()=="AUV11,1");
    Serial.feed("HEL"); loop();
    assert(Serial.output.size()==1); // No procesa solicitudes incompletas.
    Serial.feed("LO\r\nCFG,7,.05,-1.7,-2.1,-.45,.013,.35\n"); loop();
    assert(Serial.output[1]=="AUV11,1" && Serial.output[2]=="ACK,7");
    Serial.feed(std::string(500,'X')+"\n"); loop();
    assert(Serial.output.back()=="ERR,LENGTH");
    Serial.feed("STEP,7,0,0,.1,0\n"); loop();
    const std::string first=Serial.output.back();
    assert(first.find("OUT,7,0,")==0);
    Serial.feed("STEP,7,0,0,.1,0\n"); loop();
    assert(Serial.output.back()==first); // No vuelve a integrar al repetir.
    Serial.feed("STEP,7,2,0,0,0\nSTOP,7\nHELLO\n"); loop();
    const auto n=Serial.output.size();
    assert(Serial.output[n-3]=="ERR,SEQUENCE");
    assert(Serial.output[n-2]=="STOPPED,7" && Serial.output[n-1]=="AUV11,1");
    std::cout<<"Adaptador Arduino con perifericos simulados en PC: APROBADO\n";
}
