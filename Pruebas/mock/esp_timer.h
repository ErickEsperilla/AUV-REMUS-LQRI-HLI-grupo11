#pragma once
#include <cstdint>
// Reloj artificial para verificar el adaptador; no mide rendimiento del hardware.
inline int64_t esp_timer_get_time() { static int64_t t=0; t+=10; return t; }
