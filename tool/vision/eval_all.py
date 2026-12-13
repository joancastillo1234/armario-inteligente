"""Compara los modelos candidatos sobre el conjunto de pruebas de Commons.

Modelos:
  - EfficientNet-Lite4 ImageNet (modelo actual de la app).
  - Wargon Clothing Classifier (ViT-base, 27 clases de prenda, Apache-2.0).
  - CLIP ViT-B/32 zero-shot (MIT) con prompts por grupo semántico.

Genera tool/vision/informe_modelos.json y un resumen por consola.
"""
from __future__ import annotations

import json
import os
import sys
from collections import defaultdict

import numpy as np
import onnxruntime as ort
import torch
from PIL import Image
from transformers import (
    AutoImageProcessor,
    AutoModelForImageClassification,
    CLIPModel,
    CLIPProcessor,
)

DATA = "test/datos/commons"
MODEL_ONNX = "assets/models/clasificador_prendas.onnx"
LABELS_JSON = "assets/models/etiquetas_imagenet.json"

# slug -> grupo semántico esperado (independiente de las categorías de la app)
ESPERADO = {
    "chaqueta_moto": "chaqueta",
    "chaqueta_denim": "chaqueta",
    "chaqueta_cuero": "chaqueta",
    "camiseta": "camiseta",
    "camisa": "camisa",
    "jersey": "jersey",
    "sudadera": "sudadera",
    "pantalon": "pantalon",
    "vaqueros": "pantalon",
    "vestido": "vestido",
    "falda": "falda",
    "zapatillas": "calzado",
    "botas": "calzado",
    "mochila": "mochila",
    "bolso": "bolso",
    "gafas": "gafas",
    "reloj": "reloj",
    "gorro": "gorro",
    "bufanda": "bufanda",
    "guantes": "guantes",
}

GRUPOS = sorted(set(ESPERADO.values()))

# Prompts de CLIP por grupo.
CLIP_PROMPTS = {
    "chaqueta": ["a photo of a jacket", "a photo of a leather biker jacket", "a photo of an outerwear jacket"],
    "camiseta": ["a photo of a t-shirt", "a photo of a tee shirt"],
    "camisa": ["a photo of a dress shirt", "a photo of a button-up shirt"],
    "jersey": ["a photo of a sweater", "a photo of a knitted jumper"],
    "sudadera": ["a photo of a hoodie", "a photo of a sweatshirt"],
    "pantalon": ["a photo of trousers", "a photo of jeans", "a photo of pants"],
    "vestido": ["a photo of a dress", "a photo of a woman's dress"],
    "falda": ["a photo of a skirt"],
    "calzado": ["a photo of shoes", "a photo of sneakers", "a photo of boots"],
    "mochila": ["a photo of a backpack", "a photo of a rucksack"],
    "bolso": ["a photo of a handbag", "a photo of a purse"],
    "gafas": ["a photo of sunglasses", "a photo of eyeglasses"],
    "reloj": ["a photo of a wristwatch", "a photo of a watch"],
    "gorro": ["a photo of a beanie", "a photo of a knitted hat", "a photo of a cap"],
    "bufanda": ["a photo of a scarf"],
    "guantes": ["a photo of gloves", "a photo of mittens"],
}

# Reglas equivalentes a ClasificadorLocal.construirMapaRopa (Dart), ampliadas
# con el grupo semántico para comparar de forma justa.
REGLAS = [
    (["t-shirt", "tee shirt"], "camiseta"),
    (["jersey"], "jersey"),
    (["sweatshirt"], "sudadera"),
    (["cardigan"], "jersey"),
    (["jean"], "pantalon"),
    (["trousers"], "pantalon"),
    (["miniskirt"], "falda"),
    (["running shoe"], "calzado"),
    (["cowboy boot"], "calzado"),
    (["loafer"], "calzado"),
    (["sandal"], "calzado"),
    (["clog"], "calzado"),
    (["cowboy hat"], "gorro"),
    (["sombrero"], "gorro"),
    (["bonnet"], "gorro"),
    (["shower cap"], "gorro"),
    (["crash helmet"], "gorro"),
    (["sunglass"], "gafas"),
    (["mitten"], "guantes"),
    (["sock"], "guantes"),
    (["bikini"], "ropaDeportiva"),
    (["swimming trunks"], "ropaDeportiva"),
    (["parka"], "chaqueta"),
    (["trench coat"], "chaqueta"),
    (["fur coat"], "chaqueta"),
    (["poncho"], "chaqueta"),
    (["gown"], "vestido"),
    (["abaya"], "vestido"),
    (["kimono"], "vestido"),
    (["pajama"], "ropaDeportiva"),
    (["military uniform"], "camisa"),
    (["suit"], "chaqueta"),
    (["apron"], "ropaDeportiva"),
    (["neck brace"], "otros"),
    (["wing collar"], "camisa"),
    (["hair slide"], "otros"),
    (["backpack", "knapsack", "rucksack", "haversack"], "mochila"),
    (["handbag"], "bolso"),
    (["purse"], "bolso"),
    (["briefcase"], "bolso"),
    (["wallet"], "bolso"),
    (["umbrella"], "otros"),
    (["shopping basket"], "otros"),
    (["watch"], "reloj"),
    (["necklace"], "otros"),
]

WARGON_A_GRUPO = {
    "Blazer": "chaqueta",
    "Blouse": "camisa",
    "Cardigan": "jersey",
    "Dress": "vestido",
    "Hoodie": "sudadera",
    "Jacket": "chaqueta",
    "Jeans": "pantalon",
    "Nightgown": "vestido",
    "Outerwear": "chaqueta",
    "Pajamas": "ropaDeportiva",
    "Rain jacket": "chaqueta",
    "Rain trousers": "pantalon",
    "Robe": "vestido",
    "Shirt": "camisa",
    "Shorts": "pantalon",
    "Skirt": "falda",
    "Sweater": "jersey",
    "T-shirt": "camiseta",
    "Tank top": "camiseta",
    "Tights": "pantalon",
    "Top": "camiseta",
    "Training top": "camiseta",
    "Trousers": "pantalon",
    "Tunic": "camiseta",
    "Vest": "camiseta",
    "Winter jacket": "chaqueta",
    "Winter trousers": "pantalon",
}


def mapa_imagenet(nombres: list[str]) -> dict[int, str]:
    out = {}
    for i, nombre in enumerate(nombres):
        n = nombre.lower()
        for claves, grupo in REGLAS:
            if any(k in n for k in claves):
                out[i] = grupo
                break
    return out


def cargar_imagenes():
    manifest = json.load(open(os.path.join(DATA, "manifiesto.json"), encoding="utf-8"))
    return [(m["slug"], m["archivo"]) for m in manifest]


def eval_efficientnet(items):
    labels_json = json.load(open(LABELS_JSON, encoding="utf-8"))
    nombres = [labels_json[str(i)][1] for i in range(len(labels_json))]
    mapa = mapa_imagenet(nombres)
    sess = ort.InferenceSession(MODEL_ONNX, providers=["CPUExecutionProvider"])
    inp = sess.get_inputs()[0]

    def prep(path):
        im = Image.open(path).convert("RGB")
        w, h = im.size
        s = 256 / min(w, h)
        im = im.resize((round(w * s), round(h * s)), Image.BILINEAR)
        w, h = im.size
        left, top = (w - 224) // 2, (h - 224) // 2
        im = im.crop((left, top, left + 224, top + 224))
        a = np.asarray(im).astype(np.float32)
        return ((a - 127.0) / 128.0)[None, ...]

    res = []
    for slug, path in items:
        probs = sess.run(None, {inp.name: prep(path)})[0][0]
        orden = np.argsort(probs)[::-1]
        top, vistos = [], set()
        for i in orden[:40]:
            grupo = mapa.get(int(i))
            if grupo is None or grupo in vistos:
                continue
            vistos.add(grupo)
            top.append({"grupo": grupo, "prob": float(probs[i]), "clase": nombres[int(i)]})
            if len(top) >= 5:
                break
        res.append({"slug": slug, "top": top})
    return res


def eval_wargon(items):
    mid = "wargoninnovation/wargon-clothing-classifier"
    proc = AutoImageProcessor.from_pretrained(mid)
    model = AutoModelForImageClassification.from_pretrained(mid).eval()
    import urllib.request

    with urllib.request.urlopen(
        f"https://huggingface.co/{mid}/raw/main/class_mappings.json", timeout=60
    ) as r:
        id2class = json.load(r)["id_to_class"]
    res = []
    with torch.no_grad():
        for slug, path in items:
            img = Image.open(path).convert("RGB")
            logits = model(**proc(images=img, return_tensors="pt")).logits[0]
            probs = logits.softmax(-1)
            top = probs.topk(5)
            res.append(
                {
                    "slug": slug,
                    "top": [
                        {
                            "grupo": WARGON_A_GRUPO.get(id2class[str(i)]),
                            "clase": id2class[str(i)],
                            "prob": float(p),
                        }
                        for p, i in zip(top.values.tolist(), top.indices.tolist())
                    ],
                }
            )
    return res


def eval_clip(items):
    mid = "openai/clip-vit-base-patch32"
    model = CLIPModel.from_pretrained(mid).eval()
    proc = CLIPProcessor.from_pretrained(mid)
    prompts, grupos = [], []
    for grupo, lista in CLIP_PROMPTS.items():
        for texto in lista:
            prompts.append(texto)
            grupos.append(grupo)
    with torch.no_grad():
        texto = proc(text=prompts, return_tensors="pt", padding=True)
        salida = model.text_model(**texto)
        emb = model.text_projection(salida.pooler_output)
        emb = emb / emb.norm(dim=-1, keepdim=True)

    res = []
    with torch.no_grad():
        for slug, path in items:
            img = Image.open(path).convert("RGB")
            ent = proc(images=img, return_tensors="pt")
            salida = model.vision_model(pixel_values=ent["pixel_values"])
            feats = model.visual_projection(salida.pooler_output)
            feats = feats / feats.norm(dim=-1, keepdim=True)
            sims = (feats @ emb.T)[0] * model.logit_scale.exp()
            probs = sims.softmax(-1)
            por_grupo = defaultdict(list)
            for grupo, p in zip(grupos, probs.tolist()):
                por_grupo[grupo].append(p)
            # media de los prompts de cada grupo
            media = {g: float(np.mean(ps)) for g, ps in por_grupo.items()}
            top = sorted(media.items(), key=lambda kv: -kv[1])[:5]
            res.append(
                {
                    "slug": slug,
                    "top": [{"grupo": g, "prob": p, "clase": g} for g, p in top],
                }
            )
    return res


def resumen(nombre, res):
    aciertos1 = aciertos3 = 0
    por_grupo = defaultdict(lambda: [0, 0])
    for r in res:
        esperado = ESPERADO[r["slug"]]
        grupos = [t["grupo"] for t in r["top"]]
        ok1 = bool(grupos) and grupos[0] == esperado
        aciertos1 += ok1
        aciertos3 += esperado in grupos[:3]
        por_grupo[esperado][1] += 1
        por_grupo[esperado][0] += ok1
    print(
        f"\n### {nombre}: top-1 {aciertos1}/{len(res)} = "
        f"{aciertos1/len(res):.3f} | top-3 {aciertos3/len(res):.3f}"
    )
    for grupo, (ok, total) in sorted(por_grupo.items()):
        print(f"   {grupo:<10} {ok}/{total}")
    return {
        "top1": aciertos1 / len(res),
        "top3": aciertos3 / len(res),
        "por_grupo": {k: v for k, v in por_grupo.items()},
    }


def main():
    items = cargar_imagenes()
    print("imágenes:", len(items))
    salida = {}
    pedidos = set(sys.argv[1:]) or {"efficientnet", "wargon", "clip"}
    for nombre, fn in [
        ("efficientnet", eval_efficientnet),
        ("wargon", eval_wargon),
        ("clip", eval_clip),
    ]:
        if nombre not in pedidos:
            continue
        print("\nEjecutando", nombre, "...")
        res = fn(items)
        salida[nombre] = {"resumen": resumen(nombre, res), "detalle": res}
    ruta = "tool/vision/informe_modelos.json"
    if os.path.exists(ruta) and pedidos != {"efficientnet", "wargon", "clip"}:
        previo = json.load(open(ruta, encoding="utf-8"))
        previo.update(salida)
        salida = previo
    with open(ruta, "w", encoding="utf-8") as fh:
        json.dump(salida, fh, ensure_ascii=False, indent=2)
    print("\nGuardado", ruta)


if __name__ == "__main__":
    main()
