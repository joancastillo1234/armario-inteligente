"""Evalúa el clasificador de prendas Wargon (ViT-base, 27 clases).

Uso: python tool/vision/eval_wargon.py [imagen ...]
"""
import glob
import json
import sys

import torch
from PIL import Image
from transformers import AutoImageProcessor, AutoModelForImageClassification

MODEL_ID = "wargoninnovation/wargon-clothing-classifier"


def main() -> None:
    proc = AutoImageProcessor.from_pretrained(MODEL_ID)
    model = AutoModelForImageClassification.from_pretrained(MODEL_ID).eval()
    labels = model.config.id2label

    paths = sys.argv[1:] or sorted(
        glob.glob("test/datos/*.jpg") + glob.glob("test/datos/*.jpeg")
        + glob.glob("test/datos/*.png")
    )
    with torch.no_grad():
        for path in paths:
            img = Image.open(path).convert("RGB")
            inputs = proc(images=img, return_tensors="pt")
            logits = model(**inputs).logits[0]
            probs = logits.softmax(-1)
            top = probs.topk(5)
            print("---", path)
            for score, idx in zip(top.values.tolist(), top.indices.tolist()):
                print(f"    {labels[idx]:<20} {score:.4f}")
            print("    entropía:", float(-(probs * probs.clamp_min(1e-9).log()).sum()))


if __name__ == "__main__":
    main()
