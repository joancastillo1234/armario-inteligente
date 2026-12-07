# TEVISTO — Informe VIRTUAL FITTING ROOM

Fecha: 6 de diciembre de 2026 · Base: v0.3.0+3006 + rediseño noir (d231932)

---

## 1. Auditoría inicial

- Arquitectura verificada: Flutter 3.50 + Riverpod 3 + Drift/SQLite (esquema
  versionado con migraciones aditivas) + ONNX Runtime (ya integrado con el
  clasificador EfficientNet-Lite4 local) + copias de seguridad ZIP endurecidas.
- El motor de outfits, el reconocimiento de prendas y la persistencia NO se
  tocaron. La nueva funcionalidad es un módulo aditivo.

## 2. Investigación de tecnologías (fuentes consultadas el 6/12/2026)

| Tecnología | Qué hace realmente | Licencia | ¿Utilizable en TEVISTO? |
|---|---|---|---|
| SMPL / SMPL-X (MPI) | Modelo paramétrico del cuerpo humano estándar de la industria | SMPL-X Model: **no comercial** (Meshcapade vende licencia comercial). SMPL-X *Body*: CC-BY-4.0 pero **sin shape blendshapes** (no permite personalizar el cuerpo) | ❌ sin pagar licencia |
| vid2smplx / ExMR / GVHMR / HaMeR | Reconstrucción de pose/cuerpo desde vídeo | Código MIT/Apache pero **pesos y modelos corporales no comerciales**; requieren Linux + GPU NVIDIA (8–16 GB VRAM) | ❌ |
| PIFu / PIFuHD (MIT) | Malla de persona vestida desde imágenes | MIT, research-grade, GPU necesaria, sin rig | ❌ para producción móvil |
| GEM-X (NVIDIA, Apache-2.0) + SOMA | Pose/movimiento 3D completo desde vídeo | **Apache-2.0 comercialmente usable** (pesos NVIDIA Open Model License) — pero produce pose, no un avatar vestible personalizado | ⚠️ base técnica futura |
| IDM-VTON, OOTDiffusion, CatVTON, FastFit | VTON fotorrealista por difusión | **CC BY-NC-SA 4.0 (no comercial)** | ❌ |
| FASHN VTON v1.5 | VTON comercial por difusión (pesos ~2 GB) | **Apache-2.0, uso comercial permitido** | ✅ requiere GPU en servidor |
| Qwen-Image-Edit + LoRA try-on | Editor de imágenes con try-on | Apache-2.0 (verificar cada LoRA) | ⚠️ modelo 20B, GPU grande |
| MediaPipe/BlazePose (Apache-2.0) | 33 keypoints 2D+3D en dispositivo | Apache-2.0 | ✅ (Android/iOS; sin Windows) |
| RTMW (mmpose, Apache-2.0) | 133 keypoints whole-body; export ONNX/TFLite (~66 MB fp16; ~6 ms en móvil) | Apache-2.0 | ✅ coherente con el onnxruntime ya presente |
| model_viewer_plus (Apache-2.0, activo) | GLB en WebView con rotación/zoom/AR | Apache-2.0 | ✅ solo Android/iOS/Web |
| three_js / flutter_scene / thermion | 3D nativo en Flutter | MIT/varios | ⚠️ three_js cubre Windows; flutter_scene en preview |

Referencias: smpl-x.is.tuebingen.mpg.de (licencias), github.com/articulab/vid2smplx,
github.com/freddysae0/video2mocap (tabla de licencias revisada 10/2026),
github.com/yisol/IDM-VTON, fashn.ai (comparativa VTON 2026), fashiolabs.com
(19 modelos abiertos: solo 2 comerciales), pub.dev/packages/model_viewer_plus,
litert-community/RTMW-m-WholeBody-LiteRT, github.com/mostafaelkabir/local-bodyscan
(método de medidas desde 4 fotos ancladas en landmarks), tensorflow.org (MoveNet).

## 3. Decisión arquitectónica (con la política del propietario)

Política confirmada por el propietario: se permiten servicios de terceros si
son **100 % gratuitos para el usuario, con límite independiente por usuario y
100 % integrados** (sin API key visible).

**Por qué la clave-embebida no escala**: cualquier usuario extrae la clave del
APK y agota el servicio para todos. La vía correcta para «cero configuración»
es un **proxy propio del proyecto**: endpoint fijo compilado en la app, cuota
por usuario en el servidor, clave de proveedor SOLO en el servidor. Las demos
gratuitas existentes (HF Spaces ZeroGPU) no son producción: se caen, cuota por
IP y mayoría de modelos no comerciales.

Arquitectura resultante:

- **FASE A (implementada, local, gratis e ilimitado)**: módulo de medidas
  corporales + recomendación de talla + silueta de proporciones. Sin red, sin
  límites, sin configuración, sin datos que salgan del dispositivo.
- **FASE B (arquitectura lista, pendiente de infraestructura)**: cliente VTON
  integrado contra el proxy del proyecto (FASHN v1.5 Apache-2.0 autohospedado
  o similar), con cola de trabajos, cancelación y cuota por usuario. El módulo
  `reconocimiento_service` ya demuestra el patrón de cliente HTTP tipado; el
  proxy añade autenticación anónima por instalación. No se implementa porque
  no existe el backend y fingirlo violaría las restricciones.
- **FASE C (pendiente)**: avatar 3D riggable (GLB paramétrico generado desde
  medidas) renderizado con three_js (Android+Windows) y VTON de tejido 3D.
  Documentado como evolución, sin prototipo engañoso.

## 4. Skills investigadas y aplicadas

| Skill | Resultado |
|---|---|
| find-skills | Buscadas especializaciones de visión 3D/try-on: no existen skills específicas del dominio en el ecosistema OpenCode; las de Flutter ya estaban cargadas en sesiones previas |
| frontend-design | Cargada y aplicada: restricciones anti-plantilla y honestidad del estado vacío en la pantalla Mi avatar |
| flutter-ui-craft / ui-ux-pro-max | Ya presentes (sesión de rediseño previa); tokens y háptica reutilizados para las pantallas nuevas |

No se instaló ninguna skill nueva: ninguna aportaba conocimiento del dominio
(reconstrucción 3D/VTON) que la investigación directa no cubriera mejor.

## 5. Implementado (Fase A + A2)

- `lib/domain/avatar/medidas.dart` — modelo de medidas con orígenes y
  confianza por medida + `MotorTallas` determinista y explicable (superiores
  por pecho real + margen de corte; pantalones por cintura en pulgadas).
  Sin medidas suficientes **no recomienda**: baja la confianza y lo explica.
- `lib/data/database/tables.dart` + `app_database.dart` — tabla `avatares`
  (esquema **v4**, migración puramente aditiva `createTable`). Regenerado con
  build_runner. Las fotos del escaneo NUNCA se guardan.
- `lib/data/repositories/avatar_repository.dart` — avatar único, upsert,
  borrado completo, conversión a dominio, confianza media real.
- `lib/ui/screens/avatar_screen.dart` — «Mi avatar»: presentación con
  privacidad explícita, hoja de medidas con **consentimiento obligatorio**
  (el botón está deshabilitado sin él), silueta paramétrica dibujada con las
  medidas reales (etiquetada «estimada»), ficha de medidas con confianza,
  recomendaciones de tallas con barra de confianza y explicaciones, y borrado
  total con confirmación.
- **A2 — Escaneo con foto (implementado)**: `pose_service.dart` integra
  **RTMW-m 256×192 ONNX (62,4 MB, Apache-2.0, OpenMMLab)** vía el ONNX
  Runtime ya presente en la app. Estrategia de dos pasadas sin detector de
  personas (coarse en la foto completa → bbox de keypoints → recorte 1,25×
  a 3:4 → pasada fina). `medidas_desde_pose.dart` convierte keypoints en
  medidas: escala fijada con hombros→tobillos (77,9 % de la estatura),
  anchos directos (hombros, cadera articular, pierna, manga) y perímetros
  inferidos con razones antropométricas (marcados como «inferida»).
  El flujo «Escanearme con una foto» analiza EN EL DISPOSITIVO, pide la
  altura, pre-rellena la ficha con la confianza por medida y la foto se
  descarta sin guardarse jamás.
- Entrada «Mi avatar» en Perfil.
- Copias de seguridad: la tabla `avatares` queda **excluida** del ZIP
  ordinario (dato corporal sensible); restaurar una copia no toca el avatar.

## 6. Clasificación por funcionalidad

| Funcionalidad | Estado |
|---|---|
| Medidas corporales con confianza y consentimiento | IMPLEMENTADA Y VERIFICADA (unit + widget + persistencia) |
| Recomendación de talla superior (con corte ajustado/regular/oversize) | IMPLEMENTADA Y VERIFICADA |
| Recomendación de talla de pantalón con alternativa | IMPLEMENTADA Y VERIFICADA |
| Silueta de proporciones (previsualización etiquetada) | IMPLEMENTADA Y VERIFICADA (widget test) |
| Migración v4 aditiva sin pérdida de datos | IMPLEMENTADA Y VERIFICADA (tests de migración) |
| Exclusión del avatar de copias ordinarias | IMPLEMENTADA (por diseño del export selectivo) |
| **Pose automática local (RTMW-m ONNX, Apache-2.0)** | **IMPLEMENTADA Y VERIFICADA** (E2E con foto real: detecta persona, escala y calcula; rechaza fotos sin cuerpo entero) |
| **Escaneo con una foto guiada** | **IMPLEMENTADO, NO VERIFICADO EN DISPOSITIVO MÓVIL** (cámara vía image_picker en Android; en Windows se elige de galería) |
| Escaneo guiado 360° con vídeo | PENDIENTE (la foto frontal es suficiente para medidas; el 360° aporta reconstrucción 3D futura) |
| VTON fotorrealista integrado sin API del usuario | PENDIENTE (requiere proxy del proyecto con GPU; FASHN v1.5 es el candidato libre con licencia comercial) |
| Avatar 3D riggable con vista 360° | PENDIENTE (three_js viable en Android+Windows; sin modelo paramétrico con licencia comercial libre) |
| Probar ropa de tiendas por URL | DESCARTADO en esta fase (scraping de tiendas no autorizado; alternativa: foto del producto + tabla de tallas del fabricante cuando exista) |
| Evaluación de talla con tablas de marca reales | PARCIAL (motor con tabla estándar; tablas por marca pendientes de fuentes autorizadas) |

## 7. Pruebas ejecutadas (reales)

| Comando | Resultado |
|---|---|
| `flutter analyze` | **No issues found!** |
| `flutter test test/avatar_test.dart` | 10/10 pasan (motor de tallas: sin datos no inventa; holguras; bordes con alternativa; persistencia upsert/borrado) |
| `flutter test test/avatar_screen_test.dart` | 1/1 pasa (flujo completo con consentimiento) |
| Batería completa `flutter test` | **124/124 pasan** (110 previas + 14 nuevas) |
| `flutter build windows --release` | **OK** (compilación con módulo avatar) |

## 8. Privacidad (diseño)

- Solo números en la BD local; nunca fotografías corporales.
- Consentimiento explícito previo al guardado (UI lo impone).
- Exclusión del backup ordinario; borrado completo en un paso con confirmación.
- Nada sale del dispositivo en la Fase A. Fase B enviará fotos SOLO al proxy
  del proyecto con consentimiento específico en pantalla y borradizo tras
  procesar; no hay envío a terceros sin esa pantalla.

## 9. Limitaciones honestas

- La silueta es de **proporciones**, no una reconstrucción corporal: así está
  etiquetada en la interfaz.
- La recomendación de talla usa tablas estándar: indica siempre «consulta la
  tabla del fabricante» y no garantiza el ajuste.
- No se puede reconstruir un avatar 3D realista desde vídeo en el móvil con
  licencias comerciales libres hoy: cualquier producto que lo prometa usa
  GPUs de servidor pagadas por alguien.

## 10. Próximos pasos recomendados

1. Fase A2: captura guiada de 4 fotos + RTMW ONNX local (Apache-2.0) para
   estimar medidas automáticamente (confianza «estimada»), con verificación
   del usuario antes de guardar.
2. Proxy propio del proyecto (backend con FASHN v1.5) + cliente integrado con
   cuota por instalación: probador fotográfico real sin configuración.
3. Avatar 3D paramétrico GLB con three_js (Android + Windows) usando las
   medidas confirmadas.
