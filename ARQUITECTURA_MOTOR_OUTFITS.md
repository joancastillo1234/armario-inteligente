# Arquitectura del motor de outfits de TEVISTO

Archivo principal: `lib/domain/outfit/motor_outfits.dart` (reescrito).
Metadatos: `lib/domain/outfit/metadatos_prenda.dart`.
Color: `lib/core/utils/colores.dart`.
Apoyo: `lib/domain/outfit/capas.dart`, `lib/domain/outfit/perfil_estilo.dart`,
`lib/domain/models/enums.dart`.

## 1. Principio de diseño

El motor es un **filtro duro + puntuación blanda + desempate determinista**:

1. Se parte de las prendas disponibles del usuario y se excluyen las que no
   se pueden usar (lavado, no disponible, descarte, incompatible con el
   clima).
2. Se construyen candidatos válidos respetando **restricciones duras** que no
   pueden ser compensadas por ninguna puntuación.
3. Entre los candidatos válidos se calcula una puntuación multicriterio.
4. La selección es determinista: se ordena por puntuación y se desempata por
   número de repeticiones y por la clave ordenada de IDs de las prendas. No
   se usa `Random` en ninguna decisión. El parámetro `aleatorio` del
   constructor se conserva por compatibilidad de API y se ignora.
5. Si no existe ningún candidato válido se devuelve `null`. Si falta un
   requisito de sastrería/clima pero el armario tiene una base vestible, se
   devuelve un conjunto `EstadoOutfit.incompleto` con la lista `pendientes`
   (nunca se rellena con una prenda cualquiera ni se presenta como completo).

## 2. Modelo de metadatos (`metadatos_prenda.dart`)

`metadatosDe(Prenda)` combina los campos explícitos de la ficha con reglas
deterministas de respaldo, sin inventar atributos que no consten ni en los
datos ni en pistas textuales:

- **Rol estructural**: camiseta, camisa, polo, jersey, cardigan, sudadera,
  chaqueta, cazadora, blazer, abrigo, pantalón, bermuda, deportiva, calzado,
  reloj, cinturón, sombrero, gorra, bufanda, guantes, gafas, complemento.
- **Nivel de capa**: 1 base, 2 intermedia, 3 exterior ligera, 4 abrigo.
- **Estructura**: `estructurada`, `semiestructurada`, `fluida`
  (`EstructuraPrenda`).
- **Familia de material**: lana, algodón, lino, denim, piel, ante, punto,
  tejidos técnicos, etc. (`FamiliaMaterial`). Si no hay material ni pista
  textil en el nombre/descripción, queda `desconocido`; un texto no
  reconocido queda `otro` (no se adivina lana/algodón).
- **Tipo de cuello** (`TipoCuello`): redondo, pico, camisero, alto, etc., con
  la propiedad `estructurado` para distinguir cuellos protagonistas.
- **Aislamiento** orientativo 0–4, **solapa**, **modo de uso**
  (`abierta`/`cerrada`/`ambas`), **silueta** (`slim`, `regular`, `relaxed`,
  `oversize`), **temporada** y **compatibilidad entre capas**.
- Propiedades derivadas: `esCapaExterior` (nivel ≥ 3), `esAbrigo` (nivel 4),
  `esExteriorLigeroAbierto`, `funcionExterior` (sirve para detectar
  redundancia funcional), `puedeAbierta`/`puedeCerrada`.

Los campos nuevos de la ficha (`nivelCapa`, `rolEstructural`, `estructura`,
`aislamiento`, `solapa`, `modoUso`) son editables en `item_form_screen.dart`
y se guardan en la base de datos; si están vacíos, se derivan por reglas
locales a partir de la categoría/subcategoría, nunca por azar.

## 3. Contexto y bandas térmicas

`ContextoDia` contiene fecha, temperatura actual, mínima, máxima, sensación
térmica, probabilidad de lluvia, viento, humedad, ocasión y
`sinDatosMeteo`. El motor usa la **temperatura efectiva** combinando
sensación, actual y extremos (y la estación para coherencia térmica).

`UmbralesTermicos` es configurable y por defecto:

| Umbral | Valor |
|---|---|
| `frioExtremo` | 10 °C |
| `fresco` | 18 °C |
| `calor` | 25 °C |
| `lluviaProbable` | 50 % |
| `vientoFuerte` | 30 km/h |
| `frioCabezaSensacion` | 13 °C |
| `frioCabezaMinima` | 8 °C |

Bandas resultantes (`_BandaTermica`):

- **Frío**: `t < 10 °C` → Nivel 1 + Nivel 2 + Nivel 4 obligatorios; Nivel 3
  opcional solo si es compatible con las capas y no genera redundancia.
- **Fresco**: `10 ≤ t < 18 °C` → Nivel 1 + Nivel 2, o Nivel 1 + Nivel 3, o
  Nivel 1 + Nivel 2 + Nivel 3 solo si la exterior es ligera; un abrigo
  (Nivel 4) solo se justifica por frío real (sensación/mínima/viento/lluvia),
  nunca por defecto a 15 °C.
- **Templado**: `18 ≤ t < 25 °C` → Nivel 1 o Nivel 1 + Nivel 3 exterior
  ligera abierta.
- **Calor**: `t ≥ 25 °C` → solo Nivel 1, con preferencia por lino, algodón
  ligero o tejidos transpirables; se prohíben capas exteriores innecesarias.

Se evalúan también lluvia (descarta calzado abierto/sandalias y refuerza
prenda impermeable), viento fuerte (protección/cierre), humedad, frío de
cabeza (gorro/gorra/sombrero según ocasión y umbrales) y hora/fecha.

Temperaturas límite verificadas por pruebas: **9, 10, 14, 15, 17, 18, 24, 25
y 26 °C**, además de umbrales personalizados. En particular hay pruebas de que
no se fuerza abrigo a 15 °C y de que no se añaden capas exteriores a 26 °C.

## 4. Restricciones duras

Ninguna puntuación puede superar una violación de estas reglas:

1. **Disponibilidad real**: se excluyen prendas en lavado, no disponibles o
   marcadas en descarte; el armario vacío o sin base devuelve `null` con
   diagnóstico (`diagnosticarArmario`).
2. **Capas y cuellos**:
   - Nunca varios cuellos estructurados visibles a la vez; un solo cuello
     protagonista.
   - Se permite camisa bajo jersey de cuello redondo o pico y camisa bajo
     blazer.
   - Se evalúan solapas, aperturas y volumen compatible entre capas; una
     prenda fluida/voluminosa bajo una exterior muy ceñida se rechaza.
   - Se rechazan dos prendas exteriores con la misma función (p. ej. dos
     chaquetas) y redundancia visual de capas.
   - Un jersey de pico sin camisa debajo puede rechazarse en modo normal y
     resolverse colocando la camisa debajo.
3. **Formalidad**: diferencia máxima de 1 punto (escala 1–5) entre las
   prendas principales del outfit; se evalúa el conjunto completo incluyendo
   accesorios (un reloj deportivo no vale en un conjunto formal).
4. **Accesorios**:
   - Cinturón y zapatos compatibles: negro con negro, marrón con marrón,
     coñac/camel dentro de la familia de marrones compatibles; se rechaza
     cinturón negro con zapatos marrones.
   - Reloj: correa de piel negra prioriza zapatos negros; piel marrón prioriza
     zapatos marrones; acero/gamuza gris admite ambos.
   - Los accesorios participan en la evaluación antes de la selección final,
     no se añaden a posteriori ignorando el conjunto.
   - Reloj/cinturón exigidos por formalidad o modo cuando corresponde, con
     `pendientes` claros si faltan.
5. **Clima**: lluvia descarta sandalias/calzado abierto y exige protección
   cuando procede; viento fuerte y frío condicionan capas y complementos.
6. **Aprendizaje y preferencias**: las combinaciones rechazadas por el
   usuario penalizan; las favoritas y aceptadas bonifican; las correcciones
   del perfil (colores rechazados, formalidad habitual, estilo) modulan el
   scoring, pero **nunca anulan las restricciones duras**.

## 5. Criterios blandos (puntuación multicriterio)

Pesos y funciones comprobables en el código:

- **Armonía cromática** (peso alto, 3.2): `colores.dart` calcula relación
  cromática (complementaria, análoga, monocromática, neutra), temperatura,
  saturación, contraste de luminosidad, número de acentos y armonía entre
  prendas. Los complementarios muy saturados con poco contraste se penalizan
  (`-8`); se favorecen combinaciones clásicas equilibradas y neutros.
- **Formalidad y estilo/ocasión**: coherencia con la ocasión, estilo de las
  prendas y estilo/formalidad habitual del perfil.
- **Materiales**: `_puntosMateriales` valora familias compatibles, acabados y
  temporada; detecta incompatibilidades de grosor/textura/acabado.
- **Silueta y proporciones**: `_puntosSilueta` evalúa `slim`, `regular`,
  `relaxed`, `oversize`, volumen, longitud y estructura, sin imponer una
  única silueta (combina equilibrios, no bloquea estilos válidos).
- **Rotación**: evita repetir el mismo outfit reciente (penalizaciones por
  repetición exacta/núcleo y prenda reciente) y bonifica lo no usado, pero la
  bonificación de rotación está acotada (máx. 12 + 8, no usada 20, reciente
  −8) para no sacrificar coherencia cromática/formalidad. Si no hay
  alternativas, puede marcar `repeticionParcial` antes que devolver nada.
- **Preferencias y aprendizaje local**: favoritos, valoraciones aceptadas y
  rechazadas, combinaciones no gustadas, perfil de estilo.

## 6. Salida y degradado honesto

`ConjuntoSugerido` incluye `porRol`, `puntuacion`, `explicaciones`,
`pendientes` y `repeticionParcial`. `EstadoOutfit.completo` solo cuando no
hay pendientes; si falta un requisito (p. ej. abrigo en frío extremo) se
devuelve incompleto con el requisito explicado para que el usuario añada la
prenda o cambie de contexto. `ordenDeVestir` y `enOrdenVisual` mantienen el
orden interior→exterior y exterior→interior para la UI.

## 7. Pruebas del motor

Ejecutadas y en verde:

- `test/motor_outfits_multicriterio_test.dart`: cuellos estructurados
  apilados, camisa+jersey redondo, camisa+blazer, exteriores duplicados,
  formalidad > 1, temperaturas límite 9/10/14/15/17/18/24/25/26 °C y umbrales
  configurables, sin abrigo forzado a 15 °C, sin capas exteriores a 26 °C,
  lluvia/sandalias/ante/lavado/descarte, viento, ausencia de base
  (`null` + diagnóstico), reloj piel negra/marrón/acero/gamuza gris,
  cinturón incompatible, repetición con alternativa, rotación frente a
  armonía, lluvia+viento en todas las ocasiones.
- `test/motor_outfits_test.dart`, `test/motor_outfits_v2_test.dart`,
  `test/motor_aprendizaje_test.dart`, `test/colores_test.dart`: regresiones
  de motor y aprendizaje local.

## 8. Limitaciones conocidas

- Los atributos ausentes en una ficha se estiman por reglas locales
  deterministas; si ni el material ni el nombre dan pista, el material queda
  desconocido y el motor es más conservador, no inventa composición.
- El aprendizaje es local (valoraciones y perfil); no hay modelo remoto ni
  sincronización en la nube.
- La validación de combinaciones se hace con pruebas unitarias de dominio;
  no se ha validado en dispositivo físico Android.
