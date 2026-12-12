# FASE C — Avatar 3D riggable (pendiente)

## Estado: PENDIENTE (no implementado)

El informe de investigación (INFORME_VIRTUAL_FITTING_ROOM.md, apartado 3 y 10)
documentó que el avatar 3D riggable con GLB paramétrico y renderizado con
three_js queda como evolución futura. A continuación se fundamenta por qué no
se ha implementado en esta versión.

## Por qué no es viable hoy

### 1. Licencias de modelos paramétricos (bloqueante legal)
- **SMPL / SMPL-X** (el estándar de la industria para cuerpos paramétricos):
  el modelo completo tiene licencia **no comercial** (Meshcapade vende licencia
  comercial). SMPL-X Body es CC-BY-4.0 pero **no tiene shape blendshapes**, así
  que no permite personalizar el cuerpo (altura, pecho, cintura, cadera…).
- **vid2smplx / ExMR / GVHMR / HaMeR**: pesos y modelos corporales no
  comerciales; requieren Linux + GPU NVIDIA (8–16 GB VRAM).
- **PIFu / PIFuHD**: MIT, pero research-grade, GPU necesaria y sin rig.

### 2. Herramientas de modelado 3D no disponibles en este entorno
- Blender no está disponible en el catálogo de herramientas de Code Mode, por
  lo que no se puede generar ni exportar un modelo GLB base paramétrico.

### 3. Renderizado 3D en Flutter (three_js)
- `three_js` cubre principalmente Android + Web; en Windows y escritorio está
  menos maduro. Integrarlo añadiría complejidad y dependencias sin garantía de
  que funcione en todas las plataformas objetivo (Android + Windows).

## Qué SÍ está implementado (Fase A y A2 — verificadas)

- `lib/domain/avatar/medidas.dart`: modelo de medidas con orígenes y confianza
  por medida + `MotorTallas` determinista y explicable.
- `lib/data/database/tables.dart` + `app_database.dart`: tabla `avatares`
  (esquema v4, migración aditiva). Regenerado con build_runner.
- `lib/data/repositories/avatar_repository.dart`: avatar único, upsert, borrado
  completo, conversión a dominio, confianza media real.
- `lib/ui/screens/avatar_screen.dart`: «Mi avatar» con privacidad explícita,
  consentimiento obligatorio, silueta paramétrica 2D (CustomPaint) etiquetada
  como «estimada», ficha de medidas con confianza, recomendaciones de tallas,
  borrado total con confirmación.
- `lib/data/services/pose_service.dart`: RTMW-m 256×192 ONNX (62,4 MB,
  Apache-2.0) en dos pasadas, sin detector de personas.
- `lib/domain/avatar/medidas_desde_pose.dart`: convierte keypoints en medidas
  con escala por hombros→tobillos (77,9 % de la estatura).

## Próximos pasos para la Fase C (cuando haya recursos)

1. Conseguir un modelo paramétrico base con **license comercial libre** y
   shape blendshapes (alternativa a SMPL-X).
2. Generar un GLB base (una prenda) y escalarlo según las medidas confirmadas
   del avatar (altura, pecho, cintura, cadera, hombros).
3. Integrar `three_js` en Flutter para Android + Windows y renderizar el GLB
   con rotación/zoom.
4. Pantalla de vista 3D del avatar, etiquetada como «previsualización de
   proporciones».

## VTON (fase posterior)

Requeriría servidor propio con GPU (FASHN v1.5 Apache-2.0) + proxy del proyecto
con autenticación anónima por instalación y cuota por usuario. Documentado como
evolución, sin prototipo engañoso.
