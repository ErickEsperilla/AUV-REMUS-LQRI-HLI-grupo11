"""UNSA, Sistema de Control Avanzado, Grupo 11. TIF AUV LQRi.
Ejecuta pruebas PC; no presenta perifericos simulados como hardware real.
Uso: python Pruebas/verificar_entrega.py (Python3 y g++).
Analisis MATLAB opcional: pip install tree-sitter tree-sitter-matlab.
"""
from pathlib import Path
import json
import subprocess
import sys
import tempfile
import shutil

root = Path(__file__).resolve().parents[1]
subprocess.run([sys.executable, str(root/'Pruebas/probar_core.py')], check=True)
compiler = shutil.which('g++')
assert compiler, 'Se requiere g++.'
with tempfile.TemporaryDirectory() as tmp:
    exe = Path(tmp)/'adapter'
    subprocess.run([compiler, '-std=c++17', '-O2', '-Wall', '-Wextra', '-Werror',
                    '-pedantic', '-I', str(root/'Pruebas/mock'),
                    str(root/'Pruebas/probar_adaptador.cpp'), '-o', str(exe)], check=True)
    subprocess.run([str(exe)], check=True)
syntax = {'estado':'NO_EJECUTADO', 'motivo':'No instalado el analizador opcional.'}
try:
    from tree_sitter import Language, Parser
    import tree_sitter_matlab
except ImportError:
    pass
else:
    parser = Parser(Language(tree_sitter_matlab.language()))
    files = list((root/'MATLAB').rglob('*.m'))
    errors = [str(p.relative_to(root)) for p in files if parser.parse(p.read_bytes()).root_node.has_error]
    syntax = {'estado':'APROBADO' if not errors else 'FALLIDO',
              'archivos':len(files), 'errores':errors,
              'alcance':'Sintaxis; no ejecuta MATLAB ni comprueba sus APIs en tiempo de ejecucion.'}
    assert not errors, errors
report = {'version':'TIF-HIL-1.1',
          'nucleo_cpp_pc':json.loads((root/'Pruebas/Resultado_host.json').read_text()),
          'adaptador_ino_con_perifericos_simulados_pc':'APROBADO',
          'analisis_sintaxis_matlab':syntax,
          'compilacion_sdk_esp32':False, 'carga_y_ejecucion_esp32':False,
          'ejecucion_MATLAB':False, 'ejecucion_Simulink':False,
          'HIL_fisico_y_tiempos_medidos':False}
(root/'Pruebas/Verificacion_entrega.json').write_text(
    json.dumps(report, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
print(json.dumps(report, indent=2, ensure_ascii=False))
