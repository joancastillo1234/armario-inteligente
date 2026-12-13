"""Descarga un conjunto de pruebas de Wikimedia Commons con licencia comercial.

Guarda las imágenes en test/datos/commons/ y un manifiesto con autor,
licencia y URL de cada una. Solo se aceptan licencias que permiten uso
comercial (CC0, dominio público, CC BY y CC BY-SA).
"""
from __future__ import annotations

import json
import os
import re
import urllib.parse
import urllib.request

OUT = "test/datos/commons"
API = "https://commons.wikimedia.org/w/api.php"
UA = "TEVISTO-test-dataset/1.0 (https://github.com/joancastillo1234/armario-inteligente)"

QUERIES = {
    "chaqueta_moto": "motorcycle jacket",
    "chaqueta_denim": "denim jacket",
    "chaqueta_cuero": "leather jacket",
    "camiseta": "t-shirt",
    "camisa": "dress shirt",
    "jersey": "sweater clothing",
    "sudadera": "hoodie",
    "pantalon": "trousers",
    "vaqueros": "jeans",
    "vestido": "dress clothing",
    "falda": "skirt",
    "zapatillas": "sneakers",
    "botas": "boots",
    "mochila": "backpack",
    "bolso": "handbag",
    "gafas": "sunglasses",
    "reloj": "wristwatch",
    "gorro": "beanie",
    "bufanda": "scarf",
    "guantes": "gloves",
}

OK_LICENSE = re.compile(
    r"(cc0|public domain|cc[- ]by(?!-nc)|cc-by(?!-nc)|pd)", re.IGNORECASE
)


def api(params: dict) -> dict:
    params = {**params, "format": "json", "formatversion": "2"}
    url = API + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def clean(html: str) -> str:
    return re.sub(r"<[^>]+>", "", html or "").strip()


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    manifest = []
    for slug, query in QUERIES.items():
        try:
            data = api(
                {
                    "action": "query",
                    "generator": "search",
                    "gsrsearch": f"filetype:bitmap {query}",
                    "gsrnamespace": "6",
                    "gsrlimit": "12",
                    "prop": "imageinfo",
                    "iiprop": "url|extmetadata|size",
                    "iiurlwidth": "800",
                }
            )
        except Exception as exc:  # noqa: BLE001
            print("ERROR búsqueda", slug, exc)
            continue
        pages = (data.get("query") or {}).get("pages") or []
        saved = 0
        for page in pages:
            info = (page.get("imageinfo") or [{}])[0]
            meta = info.get("extmetadata") or {}
            license_name = clean((meta.get("LicenseShortName") or {}).get("value", ""))
            if not OK_LICENSE.search(license_name):
                continue
            thumb = info.get("thumburl")
            if not thumb or info.get("width", 0) < 500:
                continue
            dest = os.path.join(OUT, f"{slug}_{saved}.jpg")
            try:
                req = urllib.request.Request(thumb, headers={"User-Agent": UA})
                with urllib.request.urlopen(req, timeout=90) as r:
                    content = r.read()
                if len(content) < 15_000:
                    continue
                with open(dest, "wb") as fh:
                    fh.write(content)
            except Exception as exc:  # noqa: BLE001
                print("ERROR descarga", page.get("title"), exc)
                continue
            manifest.append(
                {
                    "slug": slug,
                    "consulta": query,
                    "archivo": dest,
                    "titulo": page.get("title"),
                    "licencia": license_name,
                    "autor": clean((meta.get("Artist") or {}).get("value", "")),
                    "url": info.get("descriptionurl"),
                }
            )
            saved += 1
            if saved >= 3:
                break
        print(f"{slug}: {saved} imágenes")

    with open(os.path.join(OUT, "manifiesto.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
    print("total:", len(manifest))


if __name__ == "__main__":
    main()
