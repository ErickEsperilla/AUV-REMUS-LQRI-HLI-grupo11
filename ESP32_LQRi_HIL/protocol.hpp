/* UNSA, Ingenieria Electronica. Sistema de Control Avanzado. Grupo 11, 2026-B.
 * Proyecto: Diseno de un controlador LQRi para el control longitudinal de un AUV experimental.
 * Funcion: intercambiar configuracion y muestras ASCII con MATLAB, con sesion y secuencia.
 * Una solicitud STEP valida produce exactamente una actualizacion integral.
 * Repetir la MISMA solicitud devuelve la respuesta guardada sin volver a integrar.
 * Las unidades son radianes, rad/s y segundos; el tiempo medido es solo el calculo del nucleo.
 */
#pragma once // Evita declaraciones duplicadas al incluir el protocolo.
#include "lqri_core.hpp" // Importa el algoritmo independiente de la plataforma.
#include <cstdint> // Declara identificadores enteros de 32/64 bits.
#include <cstdio> // Permite formatear respuestas con precision explicita.
#include <cstdlib> // Permite convertir campos numericos desde texto.
#include <cstring> // Permite separar y comparar comandos ASCII.
#include <cerrno> // Permite detectar desbordamientos en las conversiones.

namespace auv11 { // Mantiene las clases del proyecto bajo el mismo nombre de espacio.
class Protocol { // Procesa lineas terminadas externamente por LF.
    Controller controller_; // Instancia del controlador que conserva xi.
    bool configured_ = false, cached_ = false; // Indica configuracion activa y respuesta reutilizable.
    uint32_t session_ = 0, expected_ = 0; // Sesion actual y numero de la siguiente muestra aceptada.
    double last_[3]{}; // Guarda referencia, estimacion y velocidad de la ultima muestra.
    char cache_[512]{}; // Guarda su respuesta para reintentos sin doble integracion.
    static bool number(const char* s, double& v) { // Convierte un campo real completo.
        char* end = nullptr; errno = 0; // Inicializa comprobaciones de la conversion.
        v = std::strtod(s, &end); // Convierte el texto a double sin cambiar sus unidades.
        return end != s && *end == '\0' && errno == 0 && std::isfinite(v); // Rechaza basura, NaN e Inf.
    } // Finaliza la conversion de reales.
    static bool integer(const char* s, uint32_t& v) { // Convierte sesion o secuencia sin signo.
        if (*s == '-' || *s == '\0') return false; // Rechaza numeros negativos o campos vacios.
        char* end = nullptr; errno = 0; // Prepara validacion de rango y final del campo.
        const unsigned long long n = std::strtoull(s, &end, 10); // Lee el identificador decimal.
        if (end == s || *end != '\0' || errno || n > UINT32_MAX) return false; // Evita truncamientos.
        v = static_cast<uint32_t>(n); return true; // Devuelve un identificador comprobado.
    } // Finaliza la conversion de enteros.
public: // Expone el procesador de mensajes al host y a la placa.
    using Clock = int64_t (*)(); // Define un reloj opcional de microsegundos.
    void process(const char* input, char* output, size_t capacity, Clock clock = nullptr) {
        std::snprintf(output, capacity, "ERR,FORMAT"); // Define una respuesta por defecto ante formato incorrecto.
        if (std::strlen(input) >= 384) return; // Rechaza lineas que no caben en el buffer local.
        char line[384]; std::strcpy(line, input); // Copia para separar campos sin modificar la solicitud original.
        char* fields[16]{}; size_t count = 0; char* start = line; // Prepara campos y contador.
        for (char* p = line;; ++p) { // Recorre el mensaje conservando tambien campos vacios.
            if (*p == ',' || *p == '\0') { // Identifica separador o fin de linea.
                const bool final = *p == '\0'; // Guarda si termino el recorrido antes de modificar el caracter.
                if (count == 16) return; // Evita escribir fuera del arreglo de campos.
                *p = '\0'; fields[count++] = start; start = p + 1; // Termina un campo y comienza el siguiente.
                if (final) break; // Finaliza al encontrar el terminador del mensaje.
            } // Finaliza la separacion de un campo.
        } // Finaliza el recorrido de la solicitud.
        if (count == 1 && std::strcmp(fields[0], "HELLO") == 0) {
            std::snprintf(output, capacity, "AUV11,1"); return; // Identifica la version del protocolo.
        } // Finaliza la consulta de identificacion.
        uint32_t session = 0; // Guarda la sesion recibida, sin usarla hasta validarla.
        if (count < 2 || !integer(fields[1], session)) return; // Exige una sesion numerica para el resto.
        if (count == 8 && std::strcmp(fields[0], "CFG") == 0) {
            double v[6]{}; // Recibe h, Kq, Ktheta, Ki, delta0 y limite, en ese orden.
            for (size_t j = 0; j < 6; ++j) if (!number(fields[j+2], v[j])) return; // Valida todos los campos.
            Parameters p{v[0], v[1], v[2], v[3], v[4], v[5]}; // Construye la configuracion en unidades SI.
            if (!controller_.configure(p)) { std::snprintf(output, capacity, "ERR,CONFIG"); return; }
            session_ = session; expected_ = 0; cached_ = false; configured_ = true; // Comienza un ensayo nuevo.
            std::snprintf(output, capacity, "ACK,%u", unsigned(session_)); return; // Confirma el reinicio y las ganancias.
        } // Finaliza la configuracion del controlador.
        if (!configured_ || session != session_) { std::snprintf(output, capacity, "ERR,SESSION"); return; }
        if (count == 2 && std::strcmp(fields[0], "STOP") == 0) {
            controller_.reset(); configured_ = false; cached_ = false; // Desactiva la sesion sin accionar hardware.
            std::snprintf(output, capacity, "STOPPED,%u", unsigned(session_)); return; // Confirma el cierre.
        } // Finaliza el cierre del ensayo.
        if (count != 6 || std::strcmp(fields[0], "STEP") != 0) return; // Solo admite muestras con seis campos.
        uint32_t seq = 0; double v[3]{}; // Reserva secuencia y las tres entradas del LQRi.
        if (!integer(fields[2], seq)) return; // Rechaza secuencias fuera de rango.
        for (size_t j=0; j<3; ++j) if (!number(fields[j+3], v[j])) return; // Valida referencia, angulo y q.
        if (cached_ && expected_ > 0 && seq == expected_ - 1) { // Reconoce un posible reintento de la ultima muestra.
            if (v[0] == last_[0] && v[1] == last_[1] && v[2] == last_[2])
                std::snprintf(output, capacity, "%s", cache_); // Reenvia la respuesta sin modificar xi.
            else std::snprintf(output, capacity, "ERR,DUPLICATE_MISMATCH"); // Impide reutilizar un numero con otros datos.
            return; // Termina sin calcular un segundo paso.
        } // Finaliza el tratamiento de duplicados.
        if (seq != expected_ || seq == UINT32_MAX) { std::snprintf(output, capacity, "ERR,SEQUENCE"); return; }
        Output r{}; const int64_t t0 = clock ? clock() : 0; // Inicia la medida opcional del tiempo del nucleo.
        const bool ok = controller_.step(v[0], v[1], v[2], r); // Ejecuta UNA muestra del mismo algoritmo de Simulink.
        const int64_t elapsed = clock ? clock() - t0 : 0; // Excluye del tiempo la comunicacion y el formateo.
        if (!ok) { std::snprintf(output, capacity, "ERR,INPUT"); return; } // No confirma una muestra rechazada.
        std::snprintf(cache_, sizeof(cache_), "OUT,%u,%u,%.17g,%.17g,%.17g,%.17g,%.17g,%d,%.17g,%.17g,%.17g,%.17g,%lld",
            unsigned(session_), unsigned(seq), r.delta, r.raw, r.error, r.xi, r.xi_next, int(r.blocked),
            r.term_q, r.term_e, r.term_i, r.raw-r.term_q-r.term_e-r.term_i, static_cast<long long>(elapsed)); // Serializa resultados.
        for (size_t j=0; j<3; ++j) last_[j] = v[j]; // Guarda las entradas para reconocer reintentos.
        ++expected_; cached_ = true; // Avanza la secuencia solo despues de un calculo aceptado.
        std::snprintf(output, capacity, "%s", cache_); // Devuelve la respuesta ya almacenada.
    } // Finaliza el procesamiento de una linea.
}; // Finaliza el protocolo con sesion y memoria de respuesta.
} // Finaliza el espacio de nombres del grupo 11.
