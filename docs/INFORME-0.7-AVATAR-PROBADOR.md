# TEVISTO 0.7.0 — Avatar real, Probador y chaqueta de moto

## Avatar basado en tu cuerpo, no en un maniquí

- **Tu foto es el avatar**: en «Mi avatar» se muestra la fotografía real del
  cuerpo que sube el usuario (frontal, de lado y/o de espalda), no el
  maniquí ni el muñeco anterior. El selector de ángulos es interactivo:
  cada chip cambia la foto visible o abre la hoja de subida ya preseleccionada
  en ese ángulo.
- **Galería o cámara**: la hoja «Tu foto de cuerpo» pide ángulo, altura y
  consentimiento explícito, y deja elegir entre **«Elegir de la galería»** o
  **«Tomar una foto ahora»**. La galería ya está disponible en Android.
- **Sin foto**: solo entonces se muestra una silueta genérica de
  proporciones, etiquetada como «Avatar genérico de proporciones (no eres
  tú): sube una foto de tu cuerpo para verte de verdad».
- **Tus medidas mandan**: las medidas que escribe el usuario con cinta
  métrica tienen prioridad y se etiquetan por origen («Medida tuya»,
  «Aproximada»…). Estimar medidas desde una foto es una opción aparte,
  orientativa. Un banner visible avisa siempre de que **ninguna medida ni
  estimación es 100 % precisa** y recomienda medirse con cinta.
- **Datos locales por usuario**: base de datos v5 con tabla `AvatarFotos`
  (ángulo, ruta, pose normalizada). Las fotos se guardan en una carpeta
  dedicada `avatar/` fuera de `fotos/` para que la limpieza de huérfanos del
  armario no las borre. Editar medidas actualiza la fila existente del
  avatar en lugar de recrearla, así que **no pierde las fotos**. Eliminar la
  foto de un ángulo borra solo esa foto; eliminar el avatar borra filas,
  fotos y pose. Las copias de seguridad siguen excluyendo fotos y avatar por
  diseño.

## Probador

- **«Probar en mi cuerpo»** aparece en las tarjetas de conjunto
  (recomendados, guardados, favoritos y planificados) y también se entra
  desde Perfil y desde Mi avatar.
- **Mi conjunto**: superpone las prendas del conjunto seleccionado sobre la
  foto real del cuerpo, colocándolas por zona (torso, piernas, pies, cabeza,
  cuello, mano) según la pose detectada o proporciones estándar si no hay
  pose. Un aviso recuerda que es una **simulación 2D orientativa**, no un
  render fotorrealista.
- **Prenda online**: acepta un **enlace de producto** (lee `og:title` y
  `og:image`, incluidas URLs relativas, con `twitter:image` y `<title>` como
  alternativas) o una **foto/captura propia** de la prenda desde galería o
  cámara, guardada en caché temporal.
- **Talla concreta**: se elige Superior (XS–XXL) o Pantalón (30–48), y
  opcionalmente el pecho/cintura real de la prenda si la tienda lo indica.
  El comparador usa tus medidas (o la tabla estándar, marcada como
  estimada), explica cuántos centímetros faltan o sobran, da la talla
  recomendada y la confianza.
- **Se ve el ajuste**: el tamaño de la superposición cambia con la holgura
  (más estrecha al probar S con pecho 100 cm; más ancha al probar XL), con
  borde de color y distintivo flotante «S · Muy ajustada» / «XL · Holgada».
  Los límites de anchura están acotados para que una pose muy ancha no
  desborde ni provoque errores de layout.

## Reconocimiento de prendas

- Nueva etiqueta **«chaqueta de moto»** con prompts específicos de moto
  (protecciones, cremalleras, cuero técnico, etc.) y una segunda pasada
  condicional de refuerzo (TTA) en Dart cuando la primera predicción es
  dudosa. Se añadió margen de ambigüedad y se regeneró el banco de etiquetas
  y el informe de CLIP. El caso de la chaqueta de moto ya no se queda en
  «sudadera 50 % / bomber 43 % / chaqueta 7 %».
- Sigue siendo identificación **local** (CLIP ViT-B/32 int8 en ONNX) y cada
  atributo conserva su procedencia (detectado / estimado / regla / usuario).
  Si no hay confianza suficiente, la app no inventa categoría.

## Compatibilidad

- Mismo `applicationId` `es.tevisto.tevisto`, misma clave de firma
  (certificado SHA-256 `6215D824…AFD5`) y misma base de datos: se instala
  con `adb install -r` sobre 0.6.0/0.5.0 sin perder prendas, fotos,
  conjuntos, valoraciones, historial, preferencias, avatar ni medidas. La
  migración automática actualiza la base al esquema v5.
- Versión `0.7.0+3013` (versionName `0.7.0`, versionCode `3013`), minSdk 24,
  targetSdk 36.

## Verificación

- `flutter analyze`: sin incidencias.
- `flutter test`: **191 tests** en verde, incluidos los nuevos de
  `PrendaOnlineService`, comparador de tallas (S/XL, pantalón, medidas
  reales), composición del probador con pose ancha, repositorio v5 sin
  perder fotos al editar medidas, pantalla del probador y pantalla estrecha
  con texto grande.
- APK de release construida: `app-release.apk` (209,9 MB,
  220 086 414 bytes), SHA-256
  `AB003EC810A5A5857CDA68577BC9662607168F92443F007F26E45EFB48607F1B`.
- Instalada con `adb install -r` sobre 0.6.0 en el emulador API 35; la base
  conserva 12 prendas, 3 conjuntos y pasa a `user_version 5`. Se comprobó en
  el emulador la subida de foto desde la galería (carpeta `avatar/`), el
  cambio de foto, el borrado de una foto, la conservación de la foto al
  editar medidas, el Probador sobre la foto real, la carga de una prenda
  desde galería y el cambio visible entre talla S y XL.
- Capturas a 430 × 900 en `docs/capturas/despues-0.7/`.

## Limitaciones declaradas

- No hay dispositivo Android físico conectado. El emulador x86_64 no carga
  `libonnxruntime.so`, así que la inferencia ONNX real (clasificador y
  detección de pose de la foto) no se ha podido validar ahí; en el emulador
  la pose queda como «colocación aproximada» y el comparador usa las
  medidas escritas a mano. El reconocimiento se validó con el banco de
  imágenes de escritorio.
- En el emulador no se encontró la foto real del usuario; la subida se
  validó con una ilustración CC0 de demostración, que no forma parte del
  APK.
- El Probador es una simulación 2D orientativa: no hace recorte de fondo ni
  reconstrucción 3D, y la comparación de tallas depende de las medidas
  reales del usuario y, si existen, de las medidas de la prenda.
