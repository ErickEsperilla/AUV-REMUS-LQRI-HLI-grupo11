#pragma once
// Banco PC: interfaz simulada de Serial. No es el framework Arduino ni una ESP32.
#include <cstdint>
#include <cstddef>
#include <string>
#include <vector>
#include <algorithm>
#include <cmath>
struct FakeSerial {
    std::string input;
    size_t offset = 0;
    unsigned long baud = 0;
    std::vector<std::string> output;
    void begin(unsigned long b) { baud = b; }
    int available() { return static_cast<int>(input.size()-offset); }
    int read() { return offset<input.size() ? input[offset++] : -1; }
    void println(const char* s) { output.emplace_back(s); }
    void feed(const std::string& s) { input += s; }
};
inline FakeSerial Serial;
inline void delay(unsigned long) {}
// Reproduce las macros que pueden interferir con std::min y std::max.
#define min(a,b) ((a)<(b)?(a):(b))
#define max(a,b) ((a)>(b)?(a):(b))
