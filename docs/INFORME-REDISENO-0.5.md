# Informe de rediseño v0.5

Cambios de identidad y UX sobre la base de 0.4.0. Todas las pantallas conservan
el idioma español y los flujos existentes; lo que cambia es la dirección
artística, la navegación móvil y la transparencia del análisis.

## Identidad

| | 0.4.0 | 0.5.0 |
| --- | --- | --- |
| Luz | blanco cálido `#F8F4EF` | **marfil/piedra** `#F5F1EA` con superficies `#FDFBF7` |
| Oscuro | negro con temperatura `#100E0C` | tinta cálida `#161310`, superficies `#1E1B16` |
| Acento | champagne `#E5BE93` / tostado | champagne + **latón** `#9C7A3C` para destacados |
| Neutros | grises cálidos | **tinta/marrón profundo** `#241F1A`, variante `#5D554A` |
| Titulares | Outfit w600 | **Outfit editorial**: tamaños 19-56 px, tracking −0.6, interlineado 1.05 |
| Cuerpo | Inter | Inter con altura 1.5 (más aire editorial) |

## Pantallas

- **Inicio**: cabecera editorial con saludo en tipo display, hero del
  conjunto con foto grande, chip meteorológico, resumen del armario y acceso
  rápido. La tarjeta del outfit muestra ahora el **estado del conjunto**
  (completo o incompleto) y los requisitos pendientes.
- **Armario**: cuadrícula de fotografías protagonistas; tarjetas con color
  dominante y subcategoría; sin cambios de estructura respecto a 0.4.0 salvo
  el nuevo tema.
- **Añadir prenda**: pipeline único de análisis (ver abajo), paleta detectada
  con **presencia % y nombre del tono**, chips de colores editables
  (añadir/editar/borrar), marcadores de procedencia por campo
  (detectado / estimado / inferido por reglas / escrito por ti) y botón
  «Regenerar nombre».
- **Conjuntos**: recomendaciones con estado completo/incompleto, explicaciones
  de sastrería y valoraciones que alimentan el motor.
- **Calendario**: misma estructura; la etiqueta de pestaña «Calendario» ya no
  parte en dos líneas en móvil.
- **Historial / Estadísticas / Perfil / Ajustes / Avatar**: misma información,
  nuevo tema y tipografía.

## Navegación móvil (definitivo)

El desbordamiento venía del escalado de texto del sistema: «Calendario» se
partía y «Otra combinación» se recortaba. Se resuelve de raíz en `app.dart`
con `MediaQuery.withClampedTextScaling(0.9 … 1.2)` para toda la app, además de
`maxLines/overflow` ya presentes en las etiquetas. No se reduce el texto de
forma ilegible: se mantiene la accesibilidad hasta un 20 % de aumento.

## Motor (transparencia)

- **Nivel A (obligatorio)**: reloj en el 100 % de los conjuntos; cinturón a
  juego con el zapato (color **y acabado**; negro+nunca con marrón;
  ante/serraje no con piel lisa); abrigo con frío; sombrero de invierno con
  sensación ≤ 13 °C o mínima ≤ 8 °C en normal/formal; gorra en paseo/deporte
  y días soleados; camisa bajo jersey de cuello pico o cárdigan en
  normal/formal.
- **Nivel B (preferencias)**: rotación de todo el armario (todas las
  categorías incluyen accesorios), armonía de color principal **y
  secundarios**, formalidad, estilo, favoritos con techo, valoraciones y
  evitación de combinaciones recientes.
- **Estado explícito**: `ConjuntoSugerido.pendientes` + `EstadoOutfit`. Cuando
  el armario no puede cumplir un requisito, la tarjeta lo dice y explica qué
  falta; el motor nunca inventa prendas ni finge un conjunto completo.
- **Modelo de capas compartido**: `capas.dart` (abrigo → americana/chaqueta →
  cárdigan → jersey → camisa → base) usado por el motor **y** por la tarjeta;
  orden visual sombrero/gorra → abrigo → … → cinturón → reloj.

## Pipeline único de análisis

`AnalisisPrendaService` ejecuta, en aislados y una sola vez por fotografía:
segmentación de la prenda → paleta (principal + secundarios con presencia,
nombre humano y confianza) → recorte → CLIP local sobre el recorte → atributos
por reglas → nombre combinado conservador. Ficha e importación comparten el
mismo resultado (`ResultadoAnalisisPrenda`), sin análisis duplicados.

## Notas de honestidad

- Las clases débiles del clasificador (sudadera, vaquero, falda, vestido) se
  muestran con confianza, margen y alternativas; nunca como certeza.
- El color detectado con poca presencia no entra en el nombre automático.
- En x86_64 (emulador de este entorno) el clasificador ONNX no está disponible
  (el APK solo embarca ABI arm); la validación del emulador cubre
  navegación, temas y desbordamiento, no la inferencia.
