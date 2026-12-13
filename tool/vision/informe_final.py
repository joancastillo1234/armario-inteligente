"""Genera el informe de calidad del clasificador local a partir del
benchmark reproducible de `eval_all.py`.

Uso:
    python tool/vision/informe_final.py > docs/INFORME-VISION.md
"""

from __future__ import annotations

import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
INFORME = RAIZ / "tool" / "vision" / "informe_clip.json"
ETIQUETAS = RAIZ / "assets" / "models" / "clip_prendas_etiquetas.json"
MODELO = RAIZ / "assets" / "models" / "clip_prendas.onnx"


def sha256(ruta: Path) -> str:
    h = hashlib.sha256()
    with ruta.open("rb") as f:
        for bloque in iter(lambda: f.read(1 << 20), b""):
            h.update(bloque)
    return h.hexdigest()


def main() -> None:
    datos = json.loads(INFORME.read_text(encoding="utf-8"))
    meta = json.loads(ETIQUETAS.read_text(encoding="utf-8"))
    detalle = datos["int8"]["detalle"]

    clases = sorted({d["esperado"] for d in detalle})
    aciertos = [d for d in detalle if d["pred"] == d["esperado"]]
    top3 = [
        d for d in detalle if d["esperado"] in [t["etiqueta"] for t in d["top3"]]
    ]

    # Precisión y recuerdo por clase (una imagen = una predicción).
    tp = Counter(d["esperado"] for d in aciertos)
    predichas = Counter(d["pred"] for d in detalle)
    soporte = Counter(d["esperado"] for d in detalle)
    filas = []
    for c in clases:
        precision = tp[c] / predichas[c] if predichas[c] else 0.0
        recall = tp[c] / soporte[c] if soporte[c] else 0.0
        f1 = (
            2 * precision * recall / (precision + recall)
            if precision + recall
            else 0.0
        )
        filas.append((c, soporte[c], tp[c], precision, recall, f1))

    macro_p = sum(f[3] for f in filas) / len(filas)
    macro_r = sum(f[4] for f in filas) / len(filas)
    macro_f1 = sum(f[5] for f in filas) / len(filas)

    confusiones = Counter(
        (d["esperado"], d["pred"]) for d in detalle if d["pred"] != d["esperado"]
    )

    print("# Informe de visión local (CLIP ViT-B/32)")
    print()
    print(
        "Generado por `tool/vision/informe_final.py` a partir de "
        "`tool/vision/informe_clip.json`. Todas las cifras son reproducibles "
        "con las 60 fotografías con licencia de `test/datos/commons/`."
    )
    print()
    print("## Modelo embarcado")
    print()
    print("| Dato | Valor |")
    print("| --- | --- |")
    print(f"| Archivo | `assets/models/clip_prendas.onnx` |")
    print(f"| Tamaño | {MODELO.stat().st_size:,} bytes |")
    print(f"| SHA-256 | `{sha256(MODELO)}` |")
    print(f"| Arquitectura | {meta.get('arquitectura', 'CLIP ViT-B/32')} |")
    print(f"| Licencia | {meta.get('licencia', 'MIT (OpenAI CLIP)')} |")
    print(f"| Etiquetas | {len(meta['etiquetas'])} |")
    print(
        "| Preprocesado | redimensionar lado corto a 224, recorte central "
        "224×224, media/desviación CLIP, NCHW |"
    )
    print("| Cuantización | int8 dinámica (QUInt8, sin per-channel) |")
    print()
    print("## Conjunto de prueba")
    print()
    print(
        "60 fotografías reales de Wikimedia Commons con licencia CC0, "
        "CC BY o CC BY-SA (autoría y URL en "
        "`test/datos/commons/manifiesto.json`). 18 clases; 3 fotos por "
        "clase salvo chaqueta (9), para cubrir cuero, denim y plumas."
    )
    print()
    print("## Métricas globales (int8 embarcado)")
    print()
    print("| Métrica | Resultado |")
    print("| --- | --- |")
    print(f"| Top-1 | {len(aciertos)}/{len(detalle)} = {len(aciertos) / len(detalle):.1%} |")
    print(f"| Top-3 | {len(top3)}/{len(detalle)} = {len(top3) / len(detalle):.1%} |")
    print(f"| Precisión macro | {macro_p:.1%} |")
    print(f"| Recuerdo macro | {macro_r:.1%} |")
    print(f"| F1 macro | {macro_f1:.1%} |")
    print()
    print("## Por clase")
    print()
    print("| Clase | Soporte | Aciertos | Precisión | Recuerdo | F1 |")
    print("| --- | ---: | ---: | ---: | ---: | ---: |")
    for c, n, ok, p, r, f in filas:
        print(f"| {c} | {n} | {ok} | {p:.0%} | {r:.0%} | {f:.0%} |")
    print()
    print("## Confusiones más frecuentes")
    print()
    print("| Esperado | Predicho | Veces |")
    print("| --- | --- | ---: |")
    for (esperado, predicho), veces in confusiones.most_common(10):
        print(f"| {esperado} | {predicho} | {veces} |")
    print()
    print("## Límites conocidos")
    print()
    print(
        "- Las prendas de cuerpo completo (vestido, falda) y las sudaderas "
        "sin capucha se confunden con categorías cercanas; la app las "
        "presenta como hipótesis con alternativas, nunca como un hecho.\n"
        "- Los accesorios pequeños (gafas, reloj) dependen mucho del "
        "encuadre: en la app se recomienda una foto centrada y con fondo "
        "limpio.\n"
        "- TEVISTO no tiene categoría propia de vestido ni falda: ambas se "
        "guardan como «otros complementos» para no inventar taxonomía.\n"
        "- El codificador de texto no viaja en el APK: las 25 incrustaciones "
        "de etiqueta se calculan al exportar el modelo y se validan con "
        "suma de comprobación."
    )
    print()
    print("## Latencia")
    print()
    print(
        "Medición real en la prueba de integración de Dart (Windows x64, "
        "inferencia en isolate): 210–251 ms por fotografía, incluida la "
        "decodificación y el preprocesado. En Android no se ha podido "
        "medir todavía porque no hay un dispositivo conectado por ADB en "
        "el entorno de compilación; el motor es el mismo ONNX Runtime y la "
        "app muestra la latencia real de cada análisis en Ajustes."
    )


if __name__ == "__main__":
    main()
