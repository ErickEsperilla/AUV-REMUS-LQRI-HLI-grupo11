/* Universidad Nacional de San Agustin de Arequipa.
 * Facultad de Ingenieria de Produccion y Servicios; Ingenieria Electronica.
 * Grupo 11, 2026-B. Proyecto: Diseno de un controlador LQRi para el control
 * longitudinal de un vehiculo AUV experimental.
 * Funcion: aplicar UNA muestra del LQRi con integral condicionada.
 * Entradas: referencia/estimacion en rad; giroscopio en rad/s; parametros SI.
 * Salidas: orden limitada, aportes y estados antes/despues de actualizar.
 * No lee sensores, no genera PWM, no simula REMUS y no resuelve Riccati.
 * La memoria xi pertenece a cada instancia; no hay variables globales.
 */
#pragma once // Evita que el compilador incluya dos veces estas declaraciones.
#include <algorithm> // Proporciona min/max para limitar la orden del actuador.
#include <cmath> // Proporciona funciones trigonometricas y comprobacion de finitud.

namespace auv11 { // Agrupa los nombres del proyecto y evita colisiones con otras bibliotecas.
struct Parameters { // Reune los seis parametros que MATLAB envia antes del ensayo.
    double h, kq, ktheta, ki, delta0, limit; // s; ganancias de K; angulos nominal y limite en rad.
    bool valid() const { // Rechaza configuraciones que no representan el problema declarado.
        return std::isfinite(h) && h > 0 && h <= 1 && // Exige un periodo finito y positivo.
            std::isfinite(kq) && std::isfinite(ktheta) && std::isfinite(ki) && // Valida las ganancias.
            std::isfinite(delta0) && std::isfinite(limit) && // Valida ambos angulos.
            limit > 0 && limit <= 1.5707963267948966 && std::abs(delta0) <= limit; // Comprueba limites.
    } // Finaliza la validacion de parametros.
}; // Finaliza la estructura de configuracion.
struct Output { // Expone los valores necesarios para comprobar y explicar cada muestra.
    double delta, raw, error, xi, xi_next, term_q, term_e, term_i; // Unidades: rad y rad*s segun campo.
    bool blocked; // Es verdadero cuando acumular error empujaria mas alla de la saturacion.
}; // Finaliza la estructura de resultados.
class Controller { // Implementa exclusivamente el algoritmo de cabeceo.
    Parameters p_{}; // Conserva las ganancias y el periodo de esta instancia.
    double xi_ = 0; // Guarda xi[k], inicialmente cero rad*s.
public: // A partir de aqui se declaran operaciones accesibles desde el programa principal.
    bool configure(const Parameters& p) { // Recibe parametros calculados fuera del microcontrolador.
        if (!p.valid()) return false; // No modifica la configuracion si los datos no son validos.
        p_ = p; // Copia una configuracion comprobada.
        reset(); // Inicia un ensayo con integral cero.
        return true; // Confirma que la configuracion fue aceptada.
    } // Finaliza la configuracion.
    void reset() { xi_ = 0; } // Reinicia solo la memoria integral.
    bool step(double desired, double estimated, double q, Output& out) { // Procesa una muestra.
        if (!p_.valid() || !std::isfinite(desired) || !std::isfinite(estimated) || !std::isfinite(q))
            return false; // Rechaza NaN/Inf antes de alterar la memoria.
        Output r{}; // Construye el resultado provisional sin modificar la salida del llamador.
        const double difference = estimated - desired; // Mantiene la convencion estimado menos deseado.
        r.error = std::atan2(std::sin(difference), std::cos(difference)); // Envuelve el error en [-pi,pi].
        r.xi = xi_; // Publica la integral ANTERIOR usada para producir esta orden.
        r.term_q = -p_.kq * q; // Calcula el aporte de amortiguamiento angular.
        r.term_e = -p_.ktheta * r.error; // Calcula el aporte del error actual.
        r.term_i = -p_.ki * xi_; // Calcula el aporte del error acumulado.
        r.raw = p_.delta0 + r.term_q + r.term_e + r.term_i; // Suma aportes y actuacion nominal.
        r.delta = std::max(-p_.limit, std::min(p_.limit, r.raw)); // Aplica el limite de angulo fisico.
        const double direction = -p_.ki * r.error; // Determina hacia donde empujaria la integral.
        r.blocked = (r.raw > p_.limit && direction > 0) || // Detecta acumulacion hacia el limite superior.
            (r.raw < -p_.limit && direction < 0); // Detecta acumulacion hacia el limite inferior.
        r.xi_next = r.blocked ? xi_ : xi_ + p_.h * r.error; // Integra por Euler solo si esta permitido.
        if (!std::isfinite(r.raw) || !std::isfinite(r.xi_next)) return false; // Evita propagar desbordamientos.
        xi_ = r.xi_next; // Confirma la memoria que se utilizara en la siguiente muestra.
        out = r; // Entrega todos los valores de una muestra aceptada.
        return true; // Confirma que el paso fue valido.
    } // Finaliza el calculo de una muestra.
}; // Finaliza el controlador con memoria independiente.
} // Finaliza el espacio de nombres auv11.
