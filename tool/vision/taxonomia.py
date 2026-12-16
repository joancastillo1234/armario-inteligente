"""Taxonomía única de prendas para el clasificador CLIP local.

Cada etiqueta declara:
- subcategoría: texto humano que se guarda en la ficha de la prenda,
- categoría TEVISTO: el enum donde se almacena (no se puede inventar),
- prompts: descripciones visuales en inglés para el codificador de texto.

Las etiquetas genéricas y las específicas conviven a propósito: la genérica
actúa de red de seguridad cuando la prenda no muestra señales suficientes
para una distinción fina (oxford frente a lino, por ejemplo). La interfaz
muestra siempre alternativas en lugar de una certeza falsa.
"""
from __future__ import annotations

# (subcategoría, categoría, prompts)
ETIQUETAS: list[tuple[str, str, list[str]]] = [
    # --- Camisetas -----------------------------------------------------------
    ("camiseta", "camisetas", [
        "a photo of a t-shirt",
        "a plain short-sleeved cotton t-shirt laid flat",
        "a casual crew neck t-shirt",
    ]),
    ("camiseta de manga larga", "camisetas", [
        "a photo of a long-sleeved t-shirt",
        "a plain long sleeve cotton top",
    ]),
    # --- Camisas -------------------------------------------------------------
    ("camisa", "camisas", [
        "a photo of a button-up shirt",
        "a collared shirt with buttons",
        "a long-sleeved shirt laid flat",
    ]),
    ("camisa de vestir", "camisas", [
        "a photo of a formal dress shirt",
        "a crisp white business shirt with a stiff collar",
        "a smart button-up shirt for a suit",
    ]),
    ("camisa oxford", "camisas", [
        "a photo of an oxford shirt",
        "a button-down oxford cotton shirt with a soft collar",
        "a light blue oxford cloth button-down shirt",
    ]),
    ("camisa de cuadros", "camisas", [
        "a photo of a plaid shirt",
        "a checked flannel shirt",
        "a tartan button-up shirt",
    ]),
    ("camisa de lino", "camisas", [
        "a photo of a linen shirt",
        "a loose linen button-up shirt with a relaxed collar",
        "a wrinkled linen summer shirt",
    ]),
    # --- Polos ---------------------------------------------------------------
    ("polo", "polos", [
        "a photo of a polo shirt",
        "a short-sleeved polo shirt with a collar and two buttons",
        "a piqué cotton polo shirt",
    ]),
    # --- Jerseys y punto -----------------------------------------------------
    ("jersey", "jerseys", [
        "a photo of a knitted sweater",
        "a wool jumper laid flat",
        "a knitted pullover",
    ]),
    ("jersey de cuello redondo", "jerseys", [
        "a photo of a crew neck sweater",
        "a round neck knitted jumper",
    ]),
    ("jersey de cuello pico", "jerseys", [
        "a photo of a v-neck sweater",
        "a knitted jumper with a v-shaped neckline",
    ]),
    ("jersey de cuello vuelto", "jerseys", [
        "a photo of a turtleneck sweater",
        "a roll neck knitted jumper",
        "a high neck merino turtleneck",
    ]),
    ("cárdigan", "jerseys", [
        "a photo of a cardigan",
        "a knitted cardigan with front buttons",
        "an open front knit cardigan",
    ]),
    ("sudadera", "sudaderas", [
        "a photo of a sweatshirt",
        "a crew neck cotton sweatshirt with ribbed cuffs",
        "a plain pullover sweatshirt without a hood",
    ]),
    ("sudadera con capucha", "sudaderas", [
        "a photo of a hoodie",
        "a hooded sweatshirt with a kangaroo pocket",
        "a zip-up hoodie with a drawstring hood",
    ]),
    # --- Chaquetas -----------------------------------------------------------
    ("chaqueta", "chaquetas", [
        "a photo of a jacket",
        "a casual outer jacket laid flat",
    ]),
    ("americana", "chaquetas", [
        "a photo of a blazer",
        "a tailored suit jacket",
        "a formal single-breasted blazer",
    ]),
    ("chaqueta bomber", "chaquetas", [
        "a photo of a bomber jacket",
        "a zip-up bomber jacket with ribbed cuffs",
        "an MA-1 bomber jacket with a utility pocket on the sleeve",
    ]),
    ("chaqueta vaquera", "chaquetas", [
        "a photo of a denim jacket with long sleeves",
        "a blue denim trucker jacket with a collar and chest pockets",
        "a jean jacket",
    ]),
    ("chaqueta de cuero", "chaquetas", [
        "a photo of a leather jacket",
        "a black leather biker jacket with a zip",
        "a smooth leather moto jacket",
        "a black leather motorcycle jacket with an asymmetric diagonal "
        "zipper and metal hardware",
        "a leather biker jacket with a snap-down collar and zipped cuffs, "
        "no hood",
        "a heavy biker jacket with lapels and a diagonal front zip",
    ]),
    # La moto merece etiqueta propia: comparte material con la chaqueta de
    # cuero, pero el usuario la busca y la corrige como «chaqueta de moto».
    # Las dos etiquetas son aceptadas en el banco para no castigar esa
    # ambigüedad real; la interfaz muestra siempre las alternativas.
    ("chaqueta de moto", "chaquetas", [
        "a photo of a motorcycle jacket",
        "a black leather biker jacket with a diagonal front zipper",
        "a moto jacket with shoulder panels and zipped pockets",
        "a leather motorcycle riding jacket with metal zippers and no hood",
    ]),
    # --- Abrigos -------------------------------------------------------------
    ("abrigo", "abrigos", [
        "a photo of a winter coat",
        "a wool overcoat laid flat",
        "a long warm coat",
    ]),
    ("abrigo de paño", "abrigos", [
        "a photo of a wool coat",
        "a tailored wool overcoat",
        "a double-breasted peacoat",
    ]),
    ("gabardina", "abrigos", [
        "a photo of a trench coat",
        "a belted trench coat in cotton gabardine",
    ]),
    ("parka", "abrigos", [
        "a photo of a parka",
        "a hooded parka with a fur trim",
    ]),
    ("plumífero", "abrigos", [
        "a photo of a puffer jacket",
        "a quilted down winter jacket",
    ]),
    # --- Pantalones ----------------------------------------------------------
    ("pantalón", "pantalones", [
        "a photo of trousers",
        "a pair of pants laid flat",
    ]),
    ("pantalón chino", "pantalones", [
        "a photo of chinos",
        "a pair of cotton chino trousers",
    ]),
    ("vaquero", "pantalones", [
        "a photo of jeans",
        "a pair of blue denim jeans trousers",
        "a pair of denim pants with pockets and belt loops",
    ]),
    ("pantalón de vestir", "pantalones", [
        "a photo of dress pants",
        "a pair of tailored suit trousers with a crease",
    ]),
    ("bermuda", "bermudas", [
        "a photo of shorts",
        "a pair of Bermuda shorts",
    ]),
    ("pantalón deportivo", "ropaDeportiva", [
        "a photo of track pants",
        "a pair of joggers",
        "a pair of running leggings",
    ]),
    ("ropa deportiva", "ropaDeportiva", [
        "a photo of sportswear",
        "a photo of gym clothes",
        "a sports top",
    ]),
    # --- Calzado -------------------------------------------------------------
    ("zapatillas", "calzado", [
        "a photo of sneakers",
        "a pair of white trainers",
        "a pair of running shoes",
    ]),
    ("zapatos de vestir", "calzado", [
        "a photo of dress shoes",
        "a pair of black leather oxford shoes",
        "a pair of formal derby shoes",
    ]),
    ("mocasines", "calzado", [
        "a photo of loafers",
        "a pair of brown leather penny loafers",
        "a pair of suede loafers",
    ]),
    ("botas", "calzado", [
        "a photo of boots",
        "a pair of leather boots",
        "a pair of chelsea boots",
    ]),
    ("sandalias", "calzado", [
        "a photo of sandals",
        "a pair of leather sandals",
    ]),
    # --- Accesorios ----------------------------------------------------------
    ("cinturón", "cinturones", [
        "a photo of a leather belt",
        "a leather belt with a metal buckle",
    ]),
    ("reloj", "relojes", [
        "a photo of a wristwatch",
        "a watch with a leather strap",
    ]),
    ("sombrero", "sombreros", [
        "a photo of a hat",
        "a fedora hat",
        "a wide-brimmed hat",
    ]),
    ("gorro de lana", "sombreros", [
        "a photo of a knitted beanie",
        "a wool winter hat",
        "a knitted winter cap",
    ]),
    ("gorra", "gorras", [
        "a photo of a baseball cap",
        "a cotton cap with a curved brim",
    ]),
    ("bufanda", "bufandas", [
        "a photo of a scarf",
        "a wool scarf",
    ]),
    ("guantes", "guantes", [
        "a photo of gloves",
        "a pair of leather gloves",
        "a pair of mittens",
    ]),
    ("gafas", "gafas", [
        "a photo of sunglasses",
        "a pair of eyeglasses",
    ]),
    ("mochila", "otrosComplementos", [
        "a photo of a backpack",
        "a rucksack",
    ]),
    ("bolso", "otrosComplementos", [
        "a photo of a handbag",
        "a shoulder bag",
        "a leather purse",
    ]),
    # --- Sin categoría propia en TEVISTO ------------------------------------
    # Se mantienen para no forzar una falda o un vestido dentro de pantalón.
    ("falda", "otrosComplementos", [
        "a photo of a skirt",
        "a pleated skirt",
    ]),
    ("vestido", "otrosComplementos", [
        "a photo of a dress",
        "a woman's dress",
    ]),
]

# Grupos del banco de pruebas: subcategorías aceptables por slug.
# Sirve para medir tanto el acierto de categoría como el de subcategoría fina.
ACEPTADAS: dict[str, tuple[str, ...]] = {
    "camiseta": ("camiseta", "camiseta de manga larga"),
    "camisa": ("camisa", "camisa de vestir", "camisa oxford",
               "camisa de cuadros", "camisa de lino"),
    "jersey": ("jersey", "jersey de cuello redondo", "jersey de cuello pico",
               "jersey de cuello vuelto"),
    "sudadera": ("sudadera", "sudadera con capucha"),
    "chaqueta_moto": ("chaqueta de moto", "chaqueta de cuero", "chaqueta"),
    "chaqueta_denim": ("chaqueta vaquera", "chaqueta"),
    "chaqueta_cuero": ("chaqueta de cuero", "chaqueta de moto", "chaqueta"),
    "pantalon": ("pantalón", "pantalón chino", "pantalón de vestir"),
    "vaqueros": ("vaquero",),
    "vestido": ("vestido",),
    "falda": ("falda",),
    "zapatillas": ("zapatillas",),
    "botas": ("botas",),
    "mochila": ("mochila",),
    "bolso": ("bolso",),
    "gafas": ("gafas",),
    "reloj": ("reloj",),
    "gorro": ("gorro de lana", "gorra"),
    "bufanda": ("bufanda",),
    "guantes": ("guantes",),
}

# Subcategoría esperada cuando el banco permite varias: la primera es la fina.
ESPERADO_FINO: dict[str, str] = {
    "chaqueta_moto": "chaqueta de moto",
    "chaqueta_denim": "chaqueta vaquera",
    "chaqueta_cuero": "chaqueta de cuero",
    "gorro": "gorro de lana",
}


def indice_por_subcategoria() -> dict[str, int]:
    return {sub: i for i, (sub, _, _) in enumerate(ETIQUETAS)}
