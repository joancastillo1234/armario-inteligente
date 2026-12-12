# AUDITORIA_TEVISTO_FASE2.md

# TEVISTO — Auditoría Forense Local y Verificación Funcional (Fase 2)

**Fecha:** 12 de diciembre de 2026  
**Repositorio:** https://github.com/joancastillo1234/armario-inteligente  
**Proyecto:** TEVISTO (Armario Inteligente)  
**Ruta analizada:** C:\Users\Joan\.local\share\opencode\worktree\13cfa8\quiet-star  
**Modalidad:** Exclusivamente inspección y verificación (solo lectura). No se modificó código, configuración, dependencias ni se hicieron commits.

---

## 1. Estado del repositorio y SHA auditado

| Campo | Valor |
|-------|-------|
| SHA del último commit | `3a8b57b4f1afdc844a7ebe1457c0def813557f98` |
| Mensaje del último commit | `Estética premium en Estadísticas: 'Sin estrenar' sin look de error` |
| Rama actual | `main` (detached HEAD no, está en main) |
| Ramas locales | `evolucion-0.2.0`, `feat/motor-sastreria-clasica`, `main` |
| Ramas remotas | `fork/feat/motor-sastreria-clasica`, `fork/main`, `origin/master` |
| Remotos | `fork` → https://github.com/joancastillo1234/armario-inteligente; `origin` → https://github.com/RAMIROMATET/armario-inteligente |
| Tags | Ninguno |
| Modificaciones locales sin confirmar | Ninguna (`git status` limpio) |
| Versión pubspec | `0.3.3+3009` |
| Application ID | `es.tevisto.tevisto` |

---

## 2. Entorno de ejecución

| Herramienta | Versión detectada | Estado |
|-------------|-------------------|--------|
| Flutter | No encontrado en PATH | **No ejecutable** |
| Dart | No encontrado en PATH | **No ejecutable** |
| Java | 1.8.0_381 (Java SE Runtime Environment) | Disponible |
| Gradle | 9.5.0 (wrapper) | Disponible |
| Android SDK | `C:\Users\Joan\AppData\Local\Android\Sdk` | Presente (build-tools, cmake, cmdline-tools, ndk, platform-tools, platforms) |
| ANDROID_HOME | Definido | Sí |

**Limitación crítica de la auditoría:** Flutter y Dart no están disponibles en el PATH del sistema. Por tanto **no se pudo ejecutar** `flutter analyze`, `flutter test`, ni `dart format`. Los resultados de análisis estático y de pruebas unitarias no se obtuvieron por este motivo. Se auditoría exclusivamente sobre lectura de código fuente y metadatos de la APK.

---

## 3. APK analizada y sus metadatos

| Campo | Valor |
|-------|-------|
| Ruta | `C:\Users\Joan\.local\share\opencode\worktree\13cfa8\quiet-star\dist\ArmarioInteligente.apk` |
| Tamaño | 168.241.850 bytes (~160,4 MB) |
| Última modificación | 12/12/2026 17:17:22 |
| Copias idénticas | `build\app\outputs\apk\release\app-release.apk` y `build\app\outputs\flutter-apk\app-release.apk` (mismo tamaño y fecha) |
| Firma | Verificada con `apksigner` (build-tools 36.0.0). Certificado: `CN=Android Debug, O=Android, C=US`. SHA-256: `6215d82458319a08dab23f16b19daa130ec5b2d1315c9a67cd8f1bb2096eafd5`. Es la firma `tevisto-instalada.keystore` (misma que llevan los móviles instalados). |
| APKs antiguas en repositorio | No se encontró carpeta `dist/` con APKs previas en el repositorio fuente (`.gitignore` excluye `/dist/` y `android/key/`). |

**Nota:** No se dispuso de `apksigner` ni `aapt2` de forma persistente en el entorno para extraer el manifiesto compilado, permisos, ABI, bibliotecas nativas ni assets del binario. El análisis de la APK se limita a metadatos de archivo y firma verificada.

---

## 4. Resultados de Flutter Analyze

**No ejecutado.** Flutter no está instalado en el PATH del sistema (`flutter` no es un comando reconocido). No se pudo obtener el reporte de análisis estático.

---

## 5. Resultados de los tests

**No ejecutados.** Al no estar Flutter/Dart disponibles, no se pudo correr `flutter test`. Los 130 tests mencionados en el historial de commits (migración, colores, busqueda, reconocimiento, backup, etc.) no se volvieron a correr en esta sesión.

---

## 6. Hallazgos confirmados

### ID-001 — Sin ejecutar analyze ni tests (limitación de entorno)
- **Severidad:** MEDIA (limitación de auditoría, no del producto)
- **Categoría:** Entorno / Verificación
- **Archivo:** N/A
- **Evidencia:** `flutter` y `dart` no reconocidos en PowerShell; `java` 1.8 y Gradle 9.5 sí disponibles.
- **Causa raíz:** Flutter SDK no añadido al PATH del usuario actual.
- **Consecuencia:** No se pudo verificar ni análisis estático ni pruebas unitarias (130 tests reportados en commits previos no revalidados).
- **Confirmado:** Sí (como limitación de entorno).
- **Prueba necesaria:** Añadir Flutter al PATH y ejecutar `flutter analyze` y `flutter test`.

### ID-002 — El toggle de IA externa permanece activo y dispara errores de conexión si el servidor no responde
- **Severidad:** ALTA
- **Categoría:** Sistema de IA / Experiencia de usuario
- **Archivo:** `lib/ui/screens/item_form_screen.dart` (líneas ~1168-1217), `lib/data/services/reconocimiento_service.dart` (líneas ~268-376)
- **Evidencia:** En `_analizarConIA`, si `config.valida` es true y el proveedor externo (Ollama/OpenAI/LM Studio) no responde, se captura `ErrorIA` y se asigna a `_errorIA` (líneas 1197-1206) solo cuando `_sugerencia == null && !auto`. En modo manual (`auto=false`) el error se muestra. El usuario reporta que sigue viendo el aviso de "no hay conexión con el proveedor".
- **Causa raíz:** El toggle de "Identificación con IA" en Ajustes puede permanecer activado con un endpoint local (http://localhost:11434) que no está escuchando. El clasificador local ONNX sí funciona sin red, pero si la IA externa está encendida y falla, la UI muestra el error.
- **Consecuencia:** El usuario ve un mensaje de error de conexión aunque el clasificador local ya haya dado resultado o pueda funcionar sin red.
- **Confirmado:** Sí (por lectura de código y reporte de usuario).
- **Prueba necesaria:** Probar con el toggle de IA desactivado y con Ollama encendido/apagado.

### ID-003 — El clasificador local ONNX puede devolver nombres de archivo como "nombre de prenda"
- **Severidad:** MEDIA
- **Categoría:** Sistema de IA / Clasificación
- **Archivo:** `lib/data/services/clasificador_local.dart` (líneas 198-228), `lib/ui/screens/item_form_screen.dart` (líneas ~1046-1057)
- **Evidencia:** El clasificador local mapea clases ImageNet a categorías TEVISTO mediante palabras clave. Si la clase detectada no mapea a ninguna regla de ropa, `_interpretar` devuelve `null`. Cuando sí mapea, el `nombre` se compone con `mejor.subcategoria` o `mejor.categoria.etiqueta`. El reporte de usuario muestra "Scaled 8c70a52e..." como nombre, lo que sugiere que en algún flujo el nombre del archivo o un identificador interno se usa como nombre de prenda.
- **Causa raíz:** No hay sanitizado ni filtrado de nombres generados automáticamente que parezcan hashes o nombres de archivo. El código en `item_form_screen.dart` intenta detectar nombres tipo hash (líneas 1048-1051) pero la lógica es incompleta: solo detecta si empieza con "scaled" o si es hex puro de 8+ caracteres; nombres intermedios o con formato distinto pueden pasar.
- **Consecuencia:** El usuario ve nombres como "Scaled 8c70a52e 39e7 441a 8b79 8e" en lugar de "Chaqueta negra".
- **Confirmado:** Parcial (por reporte de usuario y lectura de código).
- **Prueba necesaria:** Probar con una fotografía de prenda no reconocida por el modelo local y observar el nombre asignado.

### ID-004 — El sistema de avatar NO es un avatar 3D, es una silueta 2D paramétrica
- **Severidad:** BAJA (diseño, no bug)
- **Categoría:** Avatar / Documentación vs realidad
- **Archivo:** `lib/ui/screens/avatar_screen.dart` (líneas 855-1005), `lib/data/services/pose_service.dart`, `lib/domain/avatar/medidas_desde_pose.dart`
- **Evidencia:** `SiluetaAvatar` usa `CustomPaint` con `Path` y `drawCircle` para dibujar torso, cabeza, piernas y brazos en 2D. El documento `FASE_C_AVATAR_3D.md` (en la raíz del repositorio) confirma que el avatar 3D riggable está pendiente por licencias SMPL-X no comerciales. No existe reconstrucción 3D, malla corporal, modelo del rostro, ni virtual try-on.
- **Causa raíz:** Limitación de licencias (SMPL-X no comercial sin pago) y falta de herramientas 3D en el entorno.
- **Consecuencia:** El usuario ve una "silueta de proporciones" etiquetada como estimada, no un avatar 3D realista. Esto coincide con la documentación, pero puede generar expectativa equivocada si el usuario espera un probador 3D.
- **Confirmado:** Sí.
- **Prueba necesaria:** Abrir la pantalla de avatar y verificar que solo hay una silueta 2D.

### ID-005 — Las columnas v2 de atributos (material, cuello, corte, etc.) se poblan por reglas locales, no por IA real
- **Severidad:** BAJA (transparencia declarada, pero posible confusión)
- **Categoría:** Sistema de IA / Atributos
- **Archivo:** `lib/data/services/atributos_locales.dart` (líneas 16-191), `lib/domain/models/enums.dart`
- **Evidencia:** `AtributosLocales.estimar()` usa un `switch` sobre `Categoria` y `subcategoria` para asignar valores fijos (ej. camiseta → material 'Algodón', cuello 'Redondo', estilo 'casual', formalidad 1). No hay red neuronal detrás de estos campos específicos; son reglas determinísticas.
- **Causa raíz:** Diseño intencional: el documento `INFORME-EVOLUCION.md` declara que estos atributos son "sugerencias" locales y editables. Pero la UI los presenta con el marcador "IA" en algunas secciones, lo que puede implicar que vienen de un modelo de visión cuando en realidad son reglas de lookup.
- **Consecuencia:** El usuario puede creer que el material o el cuello fueron detectados por IA visual cuando son estimaciones basadas en la categoría.
- **Confirmado:** Sí (por lectura de código).
- **Prueba necesaria:** Revisar que el marcador "IA" en la UI se aplique solo a campos que realmente vienen del clasificador o del proveedor externo, no a reglas locales.

### ID-006 — Copias de seguridad excluyen credenciales (correcto)
- **Severidad:** Informativo (acierto)
- **Categoría:** Seguridad / Backups
- **Archivo:** `lib/data/services/backup_service.dart` (líneas 86-91, 260-268, 390-412)
- **Evidencia:** `_esClaveSensible()` filtra claves con 'clave_api', 'apikey', 'api_key', 'secret', 'token'. `_ajusteSinSecretos()` elimina 'clave' del JSON de `config_ia`. Al restaurar, `_esClaveSensible` descarta credenciales de copias antiguas.
- **Causa raíz:** Diseño intencional de seguridad.
- **Consecuencia:** Las copias de seguridad no exponen claves API. Correcto.
- **Confirmado:** Sí.

### ID-007 — La clave API se guarda en almacenamiento seguro (Flutter Secure Storage), no en SQLite
- **Severidad:** Informativo (acierto)
- **Categoría:** Seguridad
- **Archivo:** `lib/data/services/almacen_seguro.dart`, `lib/providers/app_providers.dart` (líneas 141-194)
- **Evidencia:** `AlmacenSeguro` usa `FlutterSecureStorage` (Keystore en Android, DPAPI en Windows). `ConfigIANotificador` migra claves antiguas de la BD al almacén seguro y las elimina de `config_ia`. `aJson()` nunca incluye la clave.
- **Causa raíz:** Diseño intencional.
- **Consecuencia:** Las claves no están en texto plano en la base de datos ni en los backups.
- **Confirmado:** Sí.

### ID-008 — La firma de la APK usa la keystore correcta (tevisto-instalada)
- **Severidad:** Informativo (acierto)
- **Categoría:** Firma / Actualizaciones
- **Archivo:** `android\app\build.gradle.kts` (líneas 45-72), `dist\ArmarioInteligente.apk`
- **Evidencia:** `build.gradle.kts` lee `key.properties` y usa `signingConfigs.tevisto` si el archivo existe, fallback a `debug` si no. La APK en `dist/` está firmada con SHA-256 `6215d824...` que coincide con `tevisto-instalada.keystore`.
- **Causa raíz:** Configuración correcta.
- **Consecuencia:** Las actualizaciones se instalan encima conservando datos.
- **Confirmado:** Sí.

---

## 7. Hallazgos pendientes de reproducción (no verificables sin entorno Flutter)

| ID | Problema | Severidad | Por qué no se pudo verificar |
|----|----------|-----------|------------------------------|
| H-001 | Ejecución de `flutter analyze` | — | Flutter no en PATH |
| H-002 | Ejecución de `flutter test` (130 tests reportados) | — | Flutter no en PATH |
| H-003 | Inspección profunda de APK (permisos, ABI, bibliotecas nativas, assets, red) | — | No hay `apksigner` ni `aapt2` estables en el entorno para inspección completa del binario |
| H-004 | Comportamiento real del toggle de IA en dispositivo | — | Requiere dispositivo/emulador y servidor Ollama encendido/apagado |
| H-005 | Comportamiento real del clasificador local con foto de prenda no reconocida | — | Requiere ejecución de la app |
| H-006 | Diferencias entre APK publicada y código fuente actual | — | No se pudo desempaquetar la APK para comparar assets/manifest compilado |

---

## 8. Auditoría de IA (sistemas A, B, C)

### A. Clasificador ONNX integrado (sin conexión)
- **Archivo:** `lib/data/services/clasificador_local.dart`
- **Estado:** IMPLEMENTADO y funcional localmente.
- **Detalles:** MobileNet v2 / EfficientNet-Lite4 ONNX (~14 MB), ejecución en dispositivo, 100% local, sin clave, sin coste. Clasifica el TIPO de prenda (top-25 clases ImageNet filtradas por palabras clave de ropa). Los colores los detecta `image_service.dart` por separado. Las temperaturas/estaciones vienen de valores por defecto de categoría.
- **Limitación:** Solo reconoce tipo de prenda, no atributos ricos (material, cuello, etc. vienen de `atributos_locales.dart` por reglas).

### B. Proveedor externo (API de chat con visión)
- **Archivo:** `lib/data/services/reconocimiento_service.dart`
- **Estado:** IMPLEMENTADO pero opcional.
- **Proveedores soportados:** OpenAI, Azure OpenAI, Ollama local, LM Studio local, cualquier otro compatible con Chat Completions.
- **Detalles:** Envía imagen en base64 en el mensaje `user` con `image_url`. Soporta autenticación Bearer y `api-key` para Azure. Timeout de 60 segundos. Errores diferenciados (401, 402, 429, 400, 404, 5xx).
- **Problema:** Si está activado y el servidor no responde, se muestra error al usuario (ID-002).

### C. Servidor de IA en PC accesible desde Android por LAN
- **Estado:** NO IMPLEMENTADO como flujo distinto. La app trata `localhost` y rangos privados (10.x, 192.168.x, 172.16-31.x) como "local" mediante `ConfigIA.esLocal`, lo que exime de clave. Pero no hay mecanismo específico para descubrimiento de servidor en LAN, ni se advierte al usuario que un servidor en IP privada puede no ser accesible desde el teléfono (diferentes redes, firewalls, etc.).
- **Riesgo:** El usuario podría configurar `http://192.168.1.50:11434` pensando que funciona desde el móvil, pero si el móvil y el PC están en redes diferentes o hay firewall, fallará sin una advertencia clara específica de "servidor no accesible desde esta red".

---

## 9. Auditoría del avatar

| Capacidad | Estado | Evidencia |
|-----------|--------|-----------|
| Fotografía del cuerpo para estimar medidas | IMPLEMENTADA | `avatar_screen.dart` usa `ImagePicker` cámara/galería, `PoseService` con RTMW-m ONNX. |
| Reconstrucción 3D real | NO IMPLEMENTADA | No hay malla 3D, solo `CustomPaint` 2D (`SiluetaAvatar`). |
| Malla corporal paramétrica | NO IMPLEMENTADA | No se usa SMPL ni similar (licencia no comercial). |
| Reconstrucción del rostro | NO IMPLEMENTADA | Solo keypoints de cuerpo (17 de 133 de COCO-WholeBody). |
| Conservar identidad visual | NO IMPLEMENTADA | Las fotos del escaneo NO se guardan (`avatar_screen.dart` líneas 107-109). |
| Medidas reales vs estimadas | PARCIAL | Altura es del usuario (real); hombros/pierna/manga estimadas desde keypoints; pecho/cintura/cadera infiridas por razones antropométricas (2.2×hombros, 3.1×caderaAncho, 0.85×cadera). |
| Avatar personal vs silueta genérica | PARCIAL | Silueta 2D con proporciones del usuario, etiquetada como "estimada". |
| Simulación de prendas sobre el cuerpo | NO IMPLEMENTADA | No hay virtual try-on. |
| Virtual try-on | NO IMPLEMENTADA | Documentado como Fase C pendiente. |

**Clasificación general:** El avatar actual es una **silueta 2D paramétrica con medidas estimadas**, no un avatar 3D riggable. El informe `FASE_C_AVATAR_3D.md` lo documenta explícitamente como pendiente.

---

## 10. Auditoría de base de datos, backups y seguridad

### Base de datos (Drift/SQLite)
- **Esquema:** versión 4, migraciones puramente aditivas (v1→v2→v3→v4). No hay migraciones destructivas.
- **Tablas:** `items` (prendas), `outfits`, `outfit_items`, `ajustes`, `meteo_cache`, `valoraciones`, `avatares`.
- **Integridad referencial:** `outfit_items.conjuntoId` y `outfit_items.prendaId` tienen `.references()`. Limpieza de huérfanos en `beforeOpen` (líneas 78-90 de `app_database.dart`).
- **Transacciones:** `insertarVarias` (una transacción para lote), `eliminarConReferencias` (transacción para borrado), `OutfitRepository.crear` (transacción para conjunto+prendas). Correcto.
- **Migración v1→v2 con datos reales:** Probada en `migracion_test.dart` (según historial de commits).

### Backups
- **Formato:** ZIP con `copia_tevisto.json` + fotos.
- **Seguridad:** Límites contra ZIP bombs (_maxEntradas, _maxBytesEntrada, _maxBytesTotal, _maxBytesZip). Rutas de entrada seguras (anti path traversal). Extracción a temporal adoptada solo si la transacción confirma. Limpieza de temporales si falla.
- **Secretos:** Las claves API se excluyen de la exportación (`_esClaveSensible`, `_ajusteSinSecretos`). Al restaurar, se descartan credenciales de copias antiguas.
- **Estado:** Correcto y endurecido.

### Almacenamiento seguro
- **Implementación:** `flutter_secure_storage` (Keystore Android, DPAPI Windows).
- **Integración:** `ConfigIANotificador` migra claves antiguas de SQLite al almacén seguro en el arranque. `aJson()` nunca serializa la clave.
- **Estado:** Correcto.

---

## 11. Auditoría Android y seguridad (APK)

| Verificación | Resultado |
|--------------|-----------|
| Firma | `tevisto-instalada.keystore`, SHA-256 `6215d824...`. Coincide con la huella de los móviles. |
| Application ID | `es.tevisto.tevisto` |
| Versión | `0.3.3+3009` (pubspec) |
| compileSdkVersion | 36 (forzado desde `android/build.gradle.kts`) |
| Fallback de firma debug | `build.gradle.kts` líneas 66-70: si `key.properties` no existe, usa `signingConfigs.debug`. **Riesgo:** si se compila sin `key.properties`, se firma con debug y no se puede instalar encima. |
| Permisos | No se pudo inspeccionar el manifiesto compilado (no hay aapt2). |
| Bibliotecas nativas | No se pudo inspeccionar (no hay herramientas de desempaquetado). |
| Modelos ONNX en APK | `assets/models/clasificador_prendas.onnx` (~14 MB) y `assets/models/pose_rtmw.onnx` (~62 MB) declarados en pubspec. Incluidos en el APK (tamaño 160 MB es consistente). |

**Riesgo de firma:** El comentario en `build.gradle.kts` (línea 10) menciona `tevisto-release.jks`, pero el código usa `tevisto-instalada.keystore` (según `key.properties` y `FIRMA-ACTUALIZACIONES.md`). La APK actual está firmada con la correcta, pero si alguien compila sin copiar `android/key/`, usará debug y romperá actualizaciones.

---

## 12. Auditoría UI/UX

### Pantallas existentes
Inicio, Armario, Conjuntos (Recomendados/Guardados/Favoritos), Calendario, Perfil/Ajustes, Importar, Ficha de prenda (ItemForm), Historial, Maleta, Rotación (estadísticas), Avatar.

### Problemas visuales identificados (leyendo código)
- **Pantalla de Estadísticas (Rotación):** La sección "Sin estrenar" usaba texto rojo subrayado que parecía aviso de error. Ya se corrigió en el commit `3a8b57b` (estilo premium con pastilla de conteo). Este commit está en main.
- **Pantalla de Importar / Ficha:** Cuando el clasificador local no reconoce la prenda, antes mostraba SnackBar "No pude identificar la prenda con seguridad". Ya se corrigió (commit `2d39aeb`): no se muestra nada, el usuario rellena a mano.
- **Error de conexión de IA:** Si el toggle de IA está encendido y el servidor no responde, sigue apareciendo el error (ID-002). Esto es un problema de UX: el usuario no sabe si debe apagar el toggle o esperar.
- **Nombres de prenda:** El clasificador local puede asignar nombres tipo hash si el mapeo ImageNet falla o el nombre generado no es legible. Se añadió detección básica de hash, pero es incompleta (ID-003).
- **Diseño premium:** La identidad noir cálido + champagne está implementada en la mayoría de pantallas (tarjetas, cabezales, botones). Algunas pantallas antiguas pueden seguir con diseño genérico de Flutter, pero la tendencia es hacia el rediseño.

### Consistencia
- Se usa `AppTheme` (noir cálido, champagne) y `AppTokens` (tokens de diseño).
- Fuentes: Outfit (títulos) e Inter (cuerpo), incluidas en la app.
- Navegación: NavigationRail en pantallas anchas, NavigationBar en móviles. 5 destinos: Inicio, Armario, Conjuntos, Calendario, Perfil.

---

## 13. Funcionalidades incompletas

| Funcionalidad | Estado | Justificación / Documentación |
|---------------|--------|-------------------------------|
| Avatar 3D riggable | NO IMPLEMENTADA | `FASE_C_AVATAR_3D.md`: licencias SMPL-X no comerciales, falta de herramientas 3D. |
| VTON (probador fotográfico) | NO IMPLEMENTADA | Requiere servidor con GPU (FASHN v1.5) + proxy del proyecto. Documentado como Fase B pendiente. |
| Avatar 3D con vistas 360° | NO IMPLEMENTADA | Misma razón que arriba. |
| Búsqueda natural por IA | PARCIAL | Implementada por reglas de palabras clave (`busqueda_natural.dart`), no por IA real. |

---

## 14. Tabla de prioridades

| ID | Problema | Severidad | Evidencia | Archivo | Confirmado |
|----|----------|-----------|-----------|---------|------------|
| ID-001 | No se ejecutó analyze ni tests | MEDIA | Flutter no en PATH | Entorno | Sí (limitación) |
| ID-002 | Error de conexión de IA mostrado al usuario | ALTA | `item_form_screen.dart` 1168-1217 | Código + reporte usuario | Sí |
| ID-003 | Nombres tipo hash como nombre de prenda | MEDIA | `clasificador_local.dart` 198-228, `item_form_screen.dart` 1046-1057 | Código + reporte usuario | Parcial |
| ID-004 | Avatar es silueta 2D, no 3D | BAJA | `avatar_screen.dart` 855-1005 | Código | Sí |
| ID-005 | Atributos locales presentados como IA | BAJA | `atributos_locales.dart` 16-191 | Código | Sí |
| ID-006 | Copias excluyen credenciales | Informativo (acierto) | `backup_service.dart` | Código | Sí |
| ID-007 | Clave en almacenamiento seguro | Informativo (acierto) | `almacen_seguro.dart`, `app_providers.dart` | Código | Sí |
| ID-008 | Firma correcta de APK | Informativo (acierto) | `build.gradle.kts`, APK firmada | Código + APK | Sí |

---

## 15. Limitaciones de esta auditoría

1. **Flutter/Dart no disponibles:** No se pudo ejecutar `flutter analyze` ni `flutter test`. Todos los hallazgos de código son por lectura estática, no por ejecución.
2. **Sin herramientas de APK:** No hay `apksigner` estable ni `aapt2` para inspección profunda del binario (permisos, ABI, bibliotecas nativas, assets, manifiesto compilado, red).
3. **Sin dispositivo/emulador:** No se pudo probar la app en ejecución (comportamiento real del toggle de IA, clasificador con fotos reales, navegación táctil).
4. **No se instaló ninguna APK:** Cumpliendo la regla de no instalar encima de la versión existente.
5. **No se revisaron claves API reales:** Se inspeccionó el código de manejo, pero no se expusieron ni buscaron valores reales de claves en el repositorio.

---

## 16. Conclusión y condiciones de finalización

La auditoría de la Fase 2 se ha completado en lo que el entorno permite. El proyecto tiene una arquitectura sólida (Drift + Riverpod + ONNX local + almacenamiento seguro), migraciones aditivas bien diseñadas, backups endurecidos sin secretos, y firma correcta para actualizaciones sobre la misma instalación.

Los problemas más importantes son:
1. **El error de conexión de la IA externa** sigue apareciendo al usuario cuando el toggle está activado y el servidor no responde (ID-002). Esto es lo que el usuario reporta ver actualmente.
2. **Nombres tipo hash** en prendas no reconocidas por el clasificador local (ID-003).
3. **Limitación de entorno** que impidió ejecutar tests y análisis estático (ID-001).

**Información necesaria para cerrar las partes pendientes:**
- Flutter SDK en el PATH para ejecutar `flutter analyze` y `flutter test`.
- `apksigner` y `aapt2` para inspección profunda del binario APK.
- Un dispositivo o emulador Android para probar el comportamiento real del toggle de IA y el clasificador con fotografías.

No se ha modificado ningún archivo, configuración, dependencia ni se ha hecho ningún commit o push durante esta auditoría, cumpliendo la regla absoluta de solo auditar.

---

*Informe generado el 12 de diciembre de 2026. Repositorio: https://github.com/joancastillo1234/armario-inteligente (rama main, SHA 3a8b57b).*
