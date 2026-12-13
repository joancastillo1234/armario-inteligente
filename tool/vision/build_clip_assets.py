"""Construye los recursos locales del clasificador CLIP de prendas.

- Define el espacio de etiquetas (subcategoría -> categoría TEVISTO).
- Calcula las incrustaciones de texto medias por etiqueta (se guardan como
  asset; en el móvil NO se ejecuta el codificador de texto).
- Exporta el codificador de imagen + proyección a ONNX.
- Cuantiza a int8 dinámico y valida que la precisión se mantiene.
- Evalúa el pipeline completo (imagen int8 + texto precalculado).
"""
from __future__ import annotations

import json
import os
from collections import defaultdict

import numpy as np
import onnx
import onnxruntime as ort
import torch
from onnxruntime.quantization import QuantType, quantize_dynamic
from PIL import Image
from transformers import CLIPModel, CLIPProcessor

MODEL_ID = "openai/clip-vit-base-patch32"
OUT_ONNX_FP32 = "tool/vision/clip_prendas_fp32.onnx"
OUT_ONNX = "assets/models/clip_prendas.onnx"
OUT_LABELS = "assets/models/clip_prendas_etiquetas.json"
DATA = "test/datos/commons"

# subcategoría, categoría TEVISTO, prompts
ETIQUETAS = [
    ("camiseta", "camisetas", [
        "a photo of a t-shirt",
        "a photo of a short-sleeved cotton t-shirt",
        "a plain t-shirt laid flat",
    ]),
    ("camisa", "camisas", [
        "a photo of a button-up dress shirt",
        "a photo of a formal shirt with a collar",
        "a photo of a long-sleeved shirt",
    ]),
    ("polo", "polos", [
        "a photo of a polo shirt",
        "a polo shirt with a collar and buttons",
    ]),
    ("jersey", "jerseys", [
        "a photo of a knitted sweater",
        "a photo of a wool jumper",
        "a knitted pullover",
    ]),
    ("sudadera", "sudaderas", [
        "a photo of a hoodie",
        "a photo of a hooded sweatshirt",
        "a photo of a sweatshirt",
    ]),
    ("chaqueta", "chaquetas", [
        "a photo of a jacket",
        "a photo of a leather jacket",
        "a photo of a denim jacket",
        "a photo of a bomber jacket",
        "a photo of a biker jacket",
    ]),
    ("abrigo", "abrigos", [
        "a photo of a winter coat",
        "a photo of a long coat",
        "a photo of a parka",
        "a photo of a trench coat",
    ]),
    ("pantalón", "pantalones", [
        "a photo of trousers",
        "a photo of pants",
        "a photo of chinos",
        "a photo of dress pants",
    ]),
    ("vaquero", "pantalones", [
        "a photo of jeans",
        "a photo of blue denim jeans",
        "a pair of jeans",
    ]),
    ("bermuda", "bermudas", [
        "a photo of shorts",
        "a photo of Bermuda shorts",
    ]),
    ("falda", "otrosComplementos", [
        "a photo of a skirt",
        "a photo of a pleated skirt",
    ]),
    ("vestido", "otrosComplementos", [
        "a photo of a dress",
        "a photo of a woman's dress",
    ]),
    ("ropa deportiva", "ropaDeportiva", [
        "a photo of sportswear",
        "a photo of gym clothes",
        "a photo of a tracksuit",
        "a photo of leggings",
    ]),
    ("zapatillas", "calzado", [
        "a photo of sneakers",
        "a photo of running shoes",
        "a photo of trainers",
    ]),
    ("botas", "calzado", [
        "a photo of boots",
        "a photo of leather boots",
    ]),
    ("sandalias", "calzado", [
        "a photo of sandals",
    ]),
    ("mochila", "otrosComplementos", [
        "a photo of a backpack",
        "a photo of a rucksack",
    ]),
    ("bolso", "otrosComplementos", [
        "a photo of a handbag",
        "a photo of a purse",
        "a photo of a shoulder bag",
    ]),
    ("gafas", "gafas", [
        "a photo of sunglasses",
        "a photo of eyeglasses",
    ]),
    ("reloj", "relojes", [
        "a photo of a wristwatch",
        "a photo of a watch",
    ]),
    ("cinturón", "cinturones", [
        "a photo of a leather belt",
        "a photo of a belt",
    ]),
    ("sombrero", "sombreros", [
        "a photo of a hat",
        "a photo of a fedora",
    ]),
    ("gorra", "gorras", [
        "a photo of a baseball cap",
        "a photo of a beanie",
        "a photo of a knitted hat",
    ]),
    ("bufanda", "bufandas", [
        "a photo of a scarf",
        "a photo of a wool scarf",
    ]),
    ("guantes", "guantes", [
        "a photo of gloves",
        "a photo of leather gloves",
        "a photo of mittens",
    ]),
]

# Grupo esperado por slug del conjunto de pruebas.
ESPERADO = {
    "chaqueta_moto": "chaqueta",
    "chaqueta_denim": "chaqueta",
    "chaqueta_cuero": "chaqueta",
    "camiseta": "camiseta",
    "camisa": "camisa",
    "jersey": "jersey",
    "sudadera": "sudadera",
    "pantalon": "pantalón",
    "vaqueros": "vaquero",
    "vestido": "vestido",
    "falda": "falda",
    "zapatillas": "zapatillas",
    "botas": "botas",
    "mochila": "mochila",
    "bolso": "bolso",
    "gafas": "gafas",
    "reloj": "reloj",
    "gorro": "gorra",
    "bufanda": "bufanda",
    "guantes": "guantes",
}


class VisionProyeccion(torch.nn.Module):
    def __init__(self, clip: CLIPModel) -> None:
        super().__init__()
        self.vision = clip.vision_model
        self.proyeccion = clip.visual_projection

    def forward(self, pixel_values: torch.Tensor) -> torch.Tensor:
        salida = self.vision(pixel_values=pixel_values)
        return self.proyeccion(salida.pooler_output)


def cargar_items():
    manifest = json.load(open(os.path.join(DATA, "manifiesto.json"), encoding="utf-8"))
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


def evaluar(nombre, vision_onnx, textos, items, proc):
    sesion = ort.InferenceSession(vision_onnx, providers=["CPUExecutionProvider"])
    entrada = sesion.get_inputs()[0].name
    aciertos = 0
    top3 = 0
    detalle = []
    por_grupo = defaultdict(lambda: [0, 0])
    for slug, path in items:
        pix = preprocesar(proc, path)
        emb = sesion.run(None, {entrada: pix})[0][0]
        emb = emb / np.linalg.norm(emb)
        sims = textos @ emb  # textos ya normalizados
        # temperatura CLIP (logit_scale = 100)
        logits = sims * 100.0
        probs = np.exp(logits - logits.max())
        probs /= probs.sum()
        orden = np.argsort(probs)[::-1]
        pred = ETIQUETAS[int(orden[0])][0]
        esperado = ESPERADO[slug]
        ok = pred == esperado
        aciertos += ok
        top3 += esperado in [ETIQUETAS[int(i)][0] for i in orden[:3]]
        por_grupo[esperado][1] += 1
        por_grupo[esperado][0] += ok
        detalle.append(
            {
                "slug": slug,
                "esperado": esperado,
                "pred": pred,
                "prob": float(probs[orden[0]]),
                "top3": [
                    {"etiqueta": ETIQUETAS[int(i)][0], "prob": float(probs[int(i)])}
                    for i in orden[:3]
                ],
            }
        )
    print(
        f"\n### {nombre}: top-1 {aciertos}/{len(items)} = {aciertos/len(items):.3f}"
        f" | top-3 {top3/len(items):.3f}"
    )
    for grupo, (ok, total) in sorted(por_grupo.items()):
        if ok < total:
            print(f"   fallo {grupo:<12} {ok}/{total}")
    return {
        "top1": aciertos / len(items),
        "top3": top3 / len(items),
        "por_grupo": {k: v for k, v in por_grupo.items()},
        "detalle": detalle,
    }


def main() -> None:
    torch.set_grad_enabled(False)
    model = CLIPModel.from_pretrained(MODEL_ID).eval()
    proc = CLIPProcessor.from_pretrained(MODEL_ID)
    textos = texto_embeddings(model, proc)
    print("texto embeddings:", textos.shape)

    items = cargar_items()

    # Exportar visión + proyección.
    envoltorio = VisionProyeccion(model).eval()
    dummy = torch.randn(1, 3, 224, 224)
    torch.onnx.export(
        envoltorio,
        dummy,
        OUT_ONNX_FP32,
        input_names=["pixel_values"],
        output_names=["embedding"],
        opset_version=17,
        dynamic_axes={"pixel_values": {0: "batch"}, "embedding": {0: "batch"}},
        do_constant_folding=True,
        dynamo=False,
    )
    print("ONNX fp32:", round(os.path.getsize(OUT_ONNX_FP32) / 1e6, 1), "MB")

    # Verificar paridad fp32.
    sesion = ort.InferenceSession(OUT_ONNX_FP32, providers=["CPUExecutionProvider"])
    pix = preprocesar(proc, items[0][1])
    ref = envoltorio(torch.from_numpy(pix)).numpy()
    obt = sesion.run(None, {"pixel_values": pix})[0]
    print("paridad fp32 max abs:", float(np.abs(ref - obt).max()))

    # Cuantizar int8 dinámico. QUInt8 sin per_channel conserva la geometría
    # del embedding (coseno fp32/int8 ≈ 0,98); QInt8 per_channel la rompe.
    quantize_dynamic(
        OUT_ONNX_FP32,
        OUT_ONNX,
        weight_type=QuantType.QUInt8,
        per_channel=False,
        reduce_range=False,
    )
    print("ONNX int8:", round(os.path.getsize(OUT_ONNX) / 1e6, 1), "MB")

    res_fp32 = evaluar("CLIP fp32 ONNX", OUT_ONNX_FP32, textos, items, proc)
    res_int8 = evaluar("CLIP int8 ONNX", OUT_ONNX, textos, items, proc)

    # Guardar etiquetas + embeddings de texto.
    etiquetas_json = {
        "modelo": "openai/clip-vit-base-patch32",
        "licencia": "MIT",
        "entrada": {"alto": 224, "ancho": 224, "media": [0.48145466, 0.4578275, 0.40821073],
                    "desviacion": [0.26862954, 0.26130258, 0.27577711]},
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
    print("etiquetas:", OUT_LABELS, round(os.path.getsize(OUT_LABELS) / 1e3, 1), "KB")

    with open("tool/vision/informe_clip.json", "w", encoding="utf-8") as fh:
        json.dump({"fp32": res_fp32, "int8": res_int8}, fh, ensure_ascii=False, indent=2)


if __name__ == "__main__":
    main()
