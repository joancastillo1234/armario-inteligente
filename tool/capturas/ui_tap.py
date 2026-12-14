"""Navega el emulador por accesibilidad y captura pantallas.

Uso:
  python ui_tap.py dump
  python ui_tap.py tap "Armario"
  python ui_tap.py shot docs/capturas/x.png
  python ui_tap.py swipe up|down
"""
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

ADB = os.path.join(
    os.environ.get('ANDROID_HOME', os.path.expanduser(r'~\AppData\Local\Android\Sdk')),
    'platform-tools', 'adb.exe')


def adb(*args, binary=False):
    out = subprocess.run([ADB, *args], capture_output=True, check=False)
    return out.stdout if binary else out.stdout.decode('utf-8', 'replace')


def dump():
    for intento in range(4):
        adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml')
        xml = adb('exec-out', 'cat', '/sdcard/ui.xml')
        if xml.strip():
            try:
                return ET.fromstring(xml)
            except ET.ParseError:
                pass
        time.sleep(1)
    raise RuntimeError('uiautomator no devolvió un XML válido')


def describir(root):
    for node in root.iter('node'):
        d = node.get('content-desc', '')
        if not d:
            continue
        b = node.get('bounds', '')
        print(f'{b}\t{d[:160]!r}')


def centro(bounds):
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', bounds)
    x1, y1, x2, y2 = map(int, m.groups())
    return (x1 + x2) // 2, (y1 + y2) // 2


def tap(texto):
    root = dump()
    candidatos = []
    for node in root.iter('node'):
        d = node.get('content-desc', '')
        if texto.lower() in d.lower():
            candidatos.append((node, d))
    if not candidatos:
        print(f'No encontrado: {texto}')
        describir(root)
        return 1
    # El nodo más pequeño suele ser el control exacto.
    node, d = min(candidatos, key=lambda c: _area(c[0].get('bounds', '')))
    x, y = centro(node.get('bounds'))
    print(f'Tap {texto!r} en ({x},{y}) -> {d[:80]!r}')
    adb('shell', 'input', 'tap', str(x), str(y))
    return 0


def _area(bounds):
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', bounds)
    if not m:
        return 10 ** 9
    x1, y1, x2, y2 = map(int, m.groups())
    return (x2 - x1) * (y2 - y1)


def shot(path):
    parent = os.path.dirname(path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    data = adb('exec-out', 'screencap', '-p', binary=True)
    with open(path, 'wb') as f:
        f.write(data)
    print(f'capturada {path} ({len(data)} bytes)')


def swipe(direccion):
    if direccion == 'up':
        adb('shell', 'input', 'swipe', '215', '720', '215', '330', '350')
    else:
        adb('shell', 'input', 'swipe', '215', '330', '215', '720', '350')
    time.sleep(1)


if __name__ == '__main__':
    cmd = sys.argv[1] if len(sys.argv) > 1 else 'dump'
    if cmd == 'dump':
        describir(dump())
    elif cmd == 'tap':
        raise SystemExit(tap(sys.argv[2]))
    elif cmd == 'shot':
        shot(sys.argv[2])
    elif cmd == 'swipe':
        swipe(sys.argv[2] if len(sys.argv) > 2 else 'up')
    else:
        raise SystemExit(f'Comando desconocido: {cmd}')
