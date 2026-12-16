"""Recalcula solo las incrustaciones de texto de la taxonomía ampliada.

No vuelve a exportar ni cuantizar el codificador de imagen: el ONNX int8
incluido en la app no cambia, así que el coste es de segundos y el riesgo de
romper el modelo es cero. Evalúa el pipeline real (imagen int8 + texto
precalculado) contra el banco de imágenes con licencia y escribe el informe.

Uso:
    python tool/vision/expandir_etiquetas.py
"""
from __future__ import annotations

import json
import os
from collections import defaultdict

import numpy as np
import onnxruntime as ort
import torch
from PIL import Image
from transformers import CLIPModel, CLIPProcessor

from taxonomia import ACEPTADAS, ESPERADO_FINO, ETIQUETAS

MODEL_ID = "openai/clip-vit-base-patch32"
ONNX = "assets/models/clip_prendas.onnx"
OUT_LABELS = "assets/models/clip_prendas_etiquetas.json"
DATA = "test/datos/commons"
OUT_REPORT = "tool/vision/informe_clip_v2.json"

CATEGORIA_DE = {sub: cat for sub, cat, _ in ETIQUETAS}


def cargar_items():
    with open(os.path.join(DATA, "manifiesto.json"), encoding="utf-8") as fh:
        manifest = json.load(fh)
    return [(m["slug"], m["archivo"]) for m in manifest]


def texto_embeddings(model, proc):
    vectores = []
    for _, _, prompts in ETIQUETAS:
        with torch.no_grad():
            ent = proc(text=prompts, return_tensors="pt", padding=True)
            salida = model.text_model(**ent)
            emb = model.text_projection(salida.pooler_output)
            emb = emb / emb.norm(dim=-1, keepdim=True)
            media = emb.mean(dim=0)
            media = media / media.norm()
        vectores.append(media.numpy().astype(np.float32))
    return np.stack(vectores)


def preprocesar(proc, path):
    img = Image.open(path).convert("RGB")
    return proc(images=img, return_tensors="np")["pixel_values"]


def preprocesar_refuerzo(proc, path):
    """Tensores de la segunda pasada (encuadre completo y franja superior),
    idénticos a `_tensoresClipRefuerzo` del clasificador."""
    img = Image.open(path).convert("RGB")
    completo = proc(images=img.resize((224, 224)), return_tensors="np")[
        "pixel_values"
    ]
    w, h = img.size
    y0 = int(h * 0.06)
    y1 = int(h * 0.74)
    superior = proc(
        images=img.crop((0, y0, w, max(y0 + 8, y1))),
        return_tensors="np",
    )["pixel_values"]
    return completo, superior


def evaluar(textos, items, proc):
    sesion = ort.InferenceSession(ONNX, providers=["CPUExecutionProvider"])
    entrada = sesion.get_inputs()[0].name
    aciertos_cat = 0
    top3_cat = 0
    aciertos_fino = 0
    top3_fino = 0
    detalle = []
    por_grupo = defaultdict(lambda: [0, 0])
    por_etiqueta = defaultdict(lambda: [0, 0])
    confianzas = []
    refinadas = 0
    for slug, path in items:
        pix = preprocesar(proc, path)
        emb = sesion.run(None, {entrada: pix})[0][0]
        emb = emb / np.linalg.norm(emb)
        refinada = False
        probs = _probs(textos, emb)
        orden = np.argsort(probs)[::-1]

        # Refinamiento condicional, igual que en la app: cuando la primera
        # pasada es dudosa se promedian recorte central (0.5), encuadre
        # completo (0.25) y franja superior (0.25).
        margen = float(probs[orden[0]] - probs[orden[1]])
        if probs[orden[0]] < 0.55 or margen < 0.12:
            c_full, c_sup = preprocesar_refuerzo(proc, path)
            e_full = sesion.run(None, {entrada: c_full})[0][0]
            e_sup = sesion.run(None, {entrada: c_sup})[0][0]
            e_full = e_full / np.linalg.norm(e_full)
            e_sup = e_sup / np.linalg.norm(e_sup)
            emb_ref = 0.5 * emb + 0.25 * e_full + 0.25 * e_sup
            emb_ref = emb_ref / np.linalg.norm(emb_ref)
            probs_ref = _probs(textos, emb_ref)
            orden_ref = np.argsort(probs_ref)[::-1]
            if probs_ref[orden_ref[0]] >= probs[orden[0]] - 0.02:
                emb = emb_ref
                probs = probs_ref
                orden = orden_ref
                refinada = True
                refinadas += 1

        sims = textos @ emb
        logits = sims * 100.0
        probs = np.exp(logits - logits.max())
        probs /= probs.sum()
        orden = np.argsort(probs)[::-1]
        pred = ETIQUETAS[int(orden[0])][0]
        pred_cat = ETIQUETAS[int(orden[0])][1]
        aceptadas = ACEPTADAS[slug]
        categorias_ok = {CATEGORIA_DE[s] for s in aceptadas}
        ok_cat = pred_cat in categorias_ok
        ok_fino = pred in aceptadas
        top3_cat += any(ETIQUETAS[int(i)][1] in categorias_ok for i in orden[:3])
        top3_fino += any(ETIQUETAS[int(i)][0] in aceptadas for i in orden[:3])
        aciertos_cat += ok_cat
        aciertos_fino += ok_fino
        por_grupo[slug][0] += ok_fino
        por_grupo[slug][1] += 1
        por_etiqueta[pred][0] += ok_fino
        por_etiqueta[pred][1] += 1
        confianzas.append(float(probs[orden[0]]))
        detalle.append({
            "slug": slug,
            "pred": pred,
            "categoria": pred_cat,
            "ok": ok_fino,
            "prob": float(probs[orden[0]]),
            "margen": float(probs[orden[0]] - probs[orden[1]]),
            "refinada": refinada,
            "top3": [
                {
                    "etiqueta": ETIQUETAS[int(i)][0],
                    "categoria": ETIQUETAS[int(i)][1],
                    "prob": round(float(probs[int(i)]), 4),
                }
                for i in orden[:3]
            ],
        })
    n = len(items)
    resumen = {
        "n": n,
        "top1_categoria": aciertos_cat / n,
        "top3_categoria": top3_cat / n,
        "top1_subcategoria": aciertos_fino / n,
        "top3_subcategoria": top3_fino / n,
        "confianza_media": float(np.mean(confianzas)),
        "confianza_min": float(np.min(confianzas)),
        "confianza_max": float(np.max(confianzas)),
        "analisis_reforzados": refinadas,
        "por_grupo": {k: v for k, v in sorted(por_grupo.items())},
        "por_etiqueta_predicha": {k: v for k, v in sorted(por_etiqueta.items())},
        "detalle": detalle,
    }
    print(
        f"top-1 categoría {resumen['top1_categoria']:.3f} | "
        f"top-3 {resumen['top3_categoria']:.3f} | "
        f"top-1 subcategoría {resumen['top1_subcategoria']:.3f} | "
        f"top-3 {resumen['top3_subcategoria']:.3f} | "
        f"reforzados {refinadas}"
    )
    print(
        f"confianza media {resumen['confianza_media']:.3f} "
        f"(min {resumen['confianza_min']:.3f}, max {resumen['confianza_max']:.3f})"
    )
    for grupo, (ok, total) in sorted(por_grupo.items()):
        if ok < total:
            print(f"  fallo {grupo:<14} {ok}/{total}")
    return resumen


def _probs(textos, emb):
    logits = (textos @ emb) * 100.0
    probs = np.exp(logits - logits.max())
    probs /= probs.sum()
    return probs


def main() -> None:
    torch.set_grad_enabled(False)
    model = CLIPModel.from_pretrained(MODEL_ID).eval()
    proc = CLIPProcessor.from_pretrained(MODEL_ID)
    textos = texto_embeddings(model, proc)
    print(f"{len(ETIQUETAS)} etiquetas, embeddings {textos.shape}")

    items = cargar_items()
    resumen = evaluar(textos, items, proc)

    etiquetas_json = {
        "modelo": MODEL_ID,
        "licencia": "MIT",
        "version": 3,
        "entrada": {
            "alto": 224,
            "ancho": 224,
            "media": [0.48145466, 0.4578275, 0.40821073],
            "desviacion": [0.26862954, 0.26130258, 0.27577711],
        },
        "escala_logits": 100.0,
        "etiquetas": [
            {
                "subcategoria": sub,
                "categoria": cat,
                "prompts": prompts,
                "embedding": [round(float(x), 6) for x in vec],
            }
            for (sub, cat, prompts), vec in zip(ETIQUETAS, textos)
        ],
    }
    with open(OUT_LABELS, "w", encoding="utf-8") as fh:
        json.dump(etiquetas_json, fh, ensure_ascii=False, indent=1)
    print(f"etiquetas -> {OUT_LABELS} "
          f"({os.path.getsize(OUT_LABELS) / 1e3:.1f} KB)")

    with open(OUT_REPORT, "w", encoding="utf-8") as fh:
        json.dump(resumen, fh, ensure_ascii=False, indent=2)
    print(f"informe -> {OUT_REPORT}")


if __name__ == "__main__":
    main()
