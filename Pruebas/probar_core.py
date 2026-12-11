"""UNSA, Ingenieria Electronica. Sistema de Control Avanzado. Grupo 11, 2026-B.
Funcion: compilar el mismo nucleo C++ y contrastarlo con un oraculo numerico independiente.
Uso: python Pruebas/probar_core.py. Requiere Python 3 y g++ en la computadora.
No demuestra ejecucion ESP32, equivalencia Simulink ni rendimiento fisico del AUV.
Las ganancias de prueba son deliberadamente distintas de las del proyecto para detectar constantes ocultas.
"""
from pathlib import Path  # Construye rutas que no dependen del directorio actual.
import math  # Proporciona funciones trigonometricas para la referencia independiente.
import random  # Genera entradas reproducibles que no pertenecen a una simulacion del AUV.
import subprocess  # Compila y ejecuta el nucleo compartido con el firmware.
import json  # Guarda un resumen legible y verificable de las pruebas ejecutadas.
import tempfile  # Mantiene los binarios temporales fuera de la entrega.
import shutil  # Localiza el compilador disponible en PATH.

def main():  # Organiza compilacion, pruebas de algoritmo y casos del protocolo.
    root = Path(__file__).resolve().parents[1]  # Localiza la carpeta principal del proyecto.
    compiler = shutil.which("g++")  # Busca un compilador C++ sin asumir una ruta del sistema.
    assert compiler, "Se necesita g++ para esta prueba de computadora."  # Explica el requisito si no existe.
    with tempfile.TemporaryDirectory() as tmp:  # Elimina automaticamente el ejecutable al finalizar.
        exe = Path(tmp) / "control_test"  # Elige una salida temporal para el programa.
        subprocess.run([compiler, "-std=c++17", "-O2", "-Wall", "-Wextra", "-Werror", "-pedantic",
                        str(root / "Pruebas/host_controller.cpp"), "-o", str(exe)], check=True)  # Compila con advertencias como errores.
        proc = subprocess.Popen([str(exe)], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)  # Inicia el protocolo interactivo.
        def exchange(line):  # Envia y recibe exactamente una linea por solicitud.
            proc.stdin.write(line + "\n"); proc.stdin.flush()  # Entrega la solicitud completa al proceso.
            reply = proc.stdout.readline().strip()  # Lee su respuesta sin el terminador LF.
            assert reply, "El nucleo termino sin responder."  # Detecta cierre inesperado.
            return reply  # Permite comparar la respuesta con lo esperado.
        assert exchange("HELLO") == "AUV11,1"  # Comprueba identificacion de version.
        assert exchange("STEP,41,0,0,0,0") == "ERR,SESSION"  # Impide controlar antes de configurar.
        h, kq, ke, ki, bias, limit = .05, -1.7, -2.1, -.45, .013, .35  # Define parametros de prueba independientes.
        config = f"CFG,41,{h},{kq},{ke},{ki},{bias},{limit}"  # Forma el mensaje que usaria MATLAB.
        assert exchange(config) == "ACK,41"  # Inicia sesion e integral cero.
        assert exchange("STEP,42,0,0,0,0") == "ERR,SESSION"  # Rechaza otra sesion.
        assert exchange("STEP,41,2,0,0,0") == "ERR,SEQUENCE"  # Rechaza saltar muestras.
        assert exchange("STEP,41,0,0,nan,0").startswith("ERR,")  # Rechaza datos no finitos sin avanzar xi.
        rng = random.Random(11)  # Fija una semilla para poder repetir los casos numericos.
        xi, maximum, blocked, duplicates = 0.0, 0.0, 0, 0  # Inicializa las metricas de validacion.
        cases = [(0, 1, 0)]*40 + [(0, -1, 0)]*40 + [(0, 0.01, -0.05)]*40  # Fuerza saturacion y recuperacion.
        cases += [(rng.uniform(-4,4), rng.uniform(-4,4), rng.uniform(-1,1)) for _ in range(2000)]  # Explora errores envueltos y velocidades.
        for seq, (desired, estimated, q) in enumerate(cases):  # Evalua muestras manteniendo la memoria integral.
            err = math.atan2(math.sin(estimated-desired), math.cos(estimated-desired))  # Obtiene el error angular independiente.
            terms = (-kq*q, -ke*err, -ki*xi)  # Calcula los tres aportes al control.
            raw = bias + sum(terms)  # Obtiene la orden sin limitar.
            delta = max(-limit, min(limit, raw))  # Limita el actuador fisico supuesto.
            direction = -ki*err  # Determina la direccion del incremento integral.
            gate = (raw > limit and direction > 0) or (raw < -limit and direction < 0)  # Evalua anti-windup.
            nxt = xi if gate else xi+h*err  # Actualiza la referencia integral solo si corresponde.
            line = f"STEP,41,{seq},{desired:.17g},{estimated:.17g},{q:.17g}"  # Conserva precision de doble en las entradas.
            reply = exchange(line); fields = reply.split(",")  # Recupera la respuesta del nucleo real C++.
            assert fields[:3] == ["OUT", "41", str(seq)] and len(fields) == 14  # Comprueba sesion, secuencia y ancho.
            actual = list(map(float, fields[3:]))  # Convierte salidas para su comparacion numerica.
            expected = [delta, raw, err, xi, nxt, int(gate), *terms, bias, 0]  # Define el orden del protocolo.
            difference = max(abs(a-b) for a,b in zip(actual, expected))  # Busca la peor discrepancia por muestra.
            maximum = max(maximum, difference); blocked += int(gate)  # Acumula metricas reales de la prueba.
            assert difference < 1e-11, (seq, actual, expected)  # Rechaza discrepancias antes de continuar.
            if seq % 37 == 0:  # Comprueba periodicamentente reintentos de comunicacion.
                assert exchange(line) == reply  # El duplicado debe devolver lo mismo, sin integrar otra vez.
                assert exchange(f"STEP,41,{seq},0,0,2") == "ERR,DUPLICATE_MISMATCH"  # Rechaza cambiar datos de una secuencia ya usada.
                duplicates += 1  # Cuenta duplicados comprobados.
            xi = nxt  # Propaga la memoria del oraculo para la muestra siguiente.
        assert blocked > 0  # Confirma que efectivamente se ejercito el anti-windup.
        assert exchange("STOP,41") == "STOPPED,41"  # Comprueba cierre de sesion.
        assert exchange("STEP,41,0,0,0,0") == "ERR,SESSION"  # Impide continuar despues de STOP.
        assert exchange(config) == "ACK,41"  # Comprueba un nuevo ensayo con memoria reiniciada.
        again = list(map(float, exchange("STEP,41,0,0,0,0").split(",")[3:]))  # Consulta una muestra de error cero.
        assert again[3] == 0 and abs(again[0]-bias) < 1e-14  # Verifica integral cero y accion nominal.
        proc.stdin.close(); proc.wait(timeout=5)  # Finaliza el programa compartido de forma ordenada.
        report = {"compilacion_host": "APROBADA", "muestras": len(cases), "diferencia_maxima": maximum,
                  "muestras_con_antiwindup": blocked, "duplicados_sin_reintegracion": duplicates,
                  "sesion_secuencia_nan_reinicio": "APROBADO", "ESP32_ejecutado": False,
                  "Simulink_ejecutado": False}  # Distingue lo ejecutado de las comprobaciones pendientes.
        target = root / "Pruebas/Resultado_host.json"  # Guarda evidencia reproducible, no datos inventados del AUV.
        target.write_text(json.dumps(report, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")  # Publica el resumen de esta ejecucion.
        print(json.dumps(report, indent=2, ensure_ascii=False))  # Muestra las comprobaciones obtenidas.

if __name__ == "__main__":  # Permite ejecutar la prueba desde la terminal.
    main()  # Inicia las comprobaciones con errores que detienen el proceso si algo falla.
