# TEVISTO — Informe de evolución a producto profesional

Fecha: 4 de diciembre de 2026 · Versión resultante: **0.2.1+3**

---

## 1. Problemas encontrados (auditoría)

| # | Problema | Gravedad |
|---|----------|----------|
| 1 | Al sustituir o quitar la foto de una prenda, los archivos anteriores se borraban ANTES de guardar; cancelar destruía fotos de la ficha | Crítico |
| 2 | La clave API de IA se guardaba en TEXTO PLANO dentro de la tabla `ajustes` de SQLite | Crítico |
| 3 | La copia de seguridad exportaba la clave API dentro del ZIP | Crítico |
| 4 | `_guardarTodo()` de importación guardaba prenda a prenda sin transacción: fallos a mitad de lote dejaban guardados parciales y duplicados al reintentar | Crítico |
| 5 | Base de datos en versión 1 sin estrategia de migraciones; borrar una prenda dejaba referencias huérfanas en `outfit_items` | Alto |
| 6 | Restauración de copias sin validar versión, estructura, referencias ni límites (ZIP bombs, rutas manipuladas `../../`) | Alto |
| 7 | `ConfigIA.valida` exigía clave API SIEMPRE: Ollama local era imposible de usar | Alto |
| 8 | Todo error del reconocimiento IA se tragaba devolviendo `null`: sin distinción entre sin conexión, clave rechazada, timeout o modelo sin visión | Alto |
| 9 | `_Pendiente` de importación solo guardaba nombre/categoría/colores: se PERDÍAN el resto de atributos que la IA había detectado | Alto |
| 10 | El reconocimiento exigía pulsar un segundo botón «Identificar con IA» | Medio |
| 11 | El selector de color era una cuadrícula fija de 22 colores (sin HEX/RGB/HSL) | Medio |
| 12 | La detección de color analizaba la imagen completa: devolvía el color del FONDO, no de la prenda | Medio |
| 13 | Decodificado de imágenes en el isolate principal (tirones de interfaz) | Medio |
| 14 | Borrar una prenda eliminaba los archivos ANTES de confirmar la base de datos | Medio |
| 15 | Las fotos huérfanas (ediciones interrumpidas) nunca se limpiaban | Bajo |
| 16 | Archivos de firma: la APK de `dist\` estaba firmada con un keystore debug ya inexistente en ese PC | Bloqueante para actualizaciones |

## 2. Problemas corregidos

Todos los de la tabla anterior, con estas soluciones:

1. **Ciclo de vida de fotos** (`item_form_screen.dart`): las sustituciones son cambios PENDIENTES (`_fotoNueva`, `_fotoQuitada`). Los archivos originales solo se eliminan cuando la base de datos confirma el guardado; si cancelas, la ficha y sus fotos quedan intactas.
2. **Credenciales** (`almacen_seguro.dart` + `app_providers.dart`): la clave API vive en el almacenamiento seguro del sistema (Keystore en Android, DPAPI en Windows) vía `flutter_secure_storage`. Migración automática de claves antiguas de la BD al almacén seguro en el arranque.
3. **Copias sin secretos** (`backup_service.dart`): la exportación excluye cualquier ajuste sensible (`config_ia` sin `clave`, `clave_api_*`, `token`, `secret`); la restauración, además, descarta credenciales de copias antiguas en lugar de importarlas.
4. **Importación transaccional** (`item_repository.insertarVarias` + `importar_screen.dart`): el lote completo se guarda en UNA transacción de Drift; si algo falla no se guarda nada y el mensaje lo deja claro; reintentar no duplica.
5. **Migraciones versionadas** (`app_database.dart`): esquema v2 con `onUpgrade` puramente aditivo (11 columnas nuevas en `items`), limpieza de referencias huérfanas históricas en `beforeOpen`, y pruebas que verifican con una base v1 REAL que no se pierde ningún dato.
6. **Copias endurecidas**: validación de versión/estructura/referencias, límites anti ZIP-bomb (entradas, tamaño por entrada, total, número de prendas/fotos), nombres de entrada seguros (anti path-traversal), extracción a carpeta temporal adoptada SOLO si la transacción confirma, y limpieza de temporales si falla.
7. **Ollama sin clave**: `ConfigIA.valida` ahora distingue endpoints locales (localhost, 127.0.0.1, rangos privados) de nube; los locales funcionan sin clave y solo se envía `Authorization` si hay clave y al proveedor configurado.
8. **Errores tipados**: `ErrorIA` con 9 tipos (configuración, conexión, timeout, autenticación, cuota, servidor, modelo incompatible, respuesta inválida, desconocido) y mensajes claros en español, sin exponer nunca la clave.
9. **Ficha completa en importación**: `_Pendiente` conserva TODO (nombre, subcategoría, colores, estilo, formalidad, material, estaciones, temperaturas, manga, cuello, corte, ajuste, longitud, cierre, estampado, textura, detalles) y todo es editable antes de guardar.
10. **Análisis automático**: al elegir/capturar foto, la IA se lanza sola (si está configurada); queda el botón «Volver a analizar» para repetirla.
11. **Selector cromático profesional** (ver sección 8).
12. **Detección de color con separación de fondo** (ver sección 5).
13. **Isolates**: la optimización de fotos (decodificar/redimensionar/codificar) corre en un isolate aparte.
14. **Borrado seguro**: `eliminarConReferencias` hace transacción (prenda + `outfit_items`) y devuelve las rutas para borrar archivos SOLO tras confirmar.
15. **Limpieza de huérfanos**: al arrancar (10 s después), se borran los archivos sin referencia con más de 2 h.
16. **Firma de actualizaciones** (ver sección 12).

## 3. Archivos modificados o creados

**Servicios y datos**
- `lib/data/database/tables.dart` — 11 columnas nuevas (v2)
- `lib/data/database/app_database.dart` — migraciones, limpieza de huérfanos
- `lib/data/repositories/item_repository.dart` — `insertarVarias`, `eliminarConReferencias`, `rutasFotosReferidas`
- `lib/data/services/almacen_seguro.dart` — NUEVO (almacenamiento seguro)
- `lib/data/services/reconocimiento_service.dart` — reescrito (respuesta estructurada, validación, errores tipados, presets, Ollama)
- `lib/data/services/image_service.dart` — separación de fondo, k-means, isolates, `limpiarHuerfanos`
- `lib/data/services/backup_service.dart` — endurecido completo

**Dominio**
- `lib/domain/busqueda/busqueda_natural.dart` — NUEVO (búsqueda en lenguaje natural)
- `lib/domain/utils/duplicados.dart` — NUEVO (detección de duplicados)
- `lib/domain/outfit/motor_outfits.dart` — armonía con colores secundarios (aditivo)
- `lib/core/utils/colores.dart` — HSL↔RGB, validación HEX, `coloresParecidos`, contraste

**Proveedores**
- `lib/providers/app_providers.dart` — almacén seguro, migración de clave, `coloresRecientesProvider`, `resumenArmarioProvider`, `prendasRecientesProvider`

**Interfaz**
- `lib/ui/widgets/dialogo_paleta.dart` — selector cromático completo (CustomPainter)
- `lib/ui/screens/item_form_screen.dart` — reescrito (foto protagonista, IA automática, secciones, ciclo de vida seguro)
- `lib/ui/screens/importar_screen.dart` — reescrito (progreso por foto, edición completa, guardado transaccional, reintento)
- `lib/ui/screens/ajustes_screen.dart` — clave enmascarada, presets de proveedor, aviso http, textos de privacidad
- `lib/ui/screens/armario_screen.dart` — búsqueda natural, ordenación, filtro cromático, filtros combinables, edición rápida
- `lib/ui/screens/home_screen.dart` — resumen de inventario y añadidas recientemente
- `lib/ui/screens/rotacion_screen.dart` — tarjeta de posibles duplicados
- `lib/ui/screens/root_shell.dart` — limpieza de huérfanos al arrancar
- `lib/core/theme/app_theme.dart` — identidad visual refinada

**Compilación y firma**
- `android/app/build.gradle.kts` — firma estable con keystore propio
- `android/key.properties` + `android/key/tevisto-release.jks` — firma (NO versionados)
- `pubspec.yaml` — versión 0.2.0+2, `flutter_secure_storage ^11.2.0`

**Pruebas**
- `test/migracion_test.dart`, `test/colores_test.dart`, `test/busqueda_test.dart` — NUEVOS
- `test/reconocimiento_test.dart`, `test/backup_test.dart`, `test/image_service_test.dart` — ampliados

## 4. Nuevas funcionalidades

- **Reconocimiento automático SIN API para todo el mundo**: la app incluye un **clasificador abierto integrado** (MobileNet v2 ONNX, 14 MB, ejecución 100 % en el dispositivo, sin conexión, sin clave y sin coste) que reconoce el tipo de prenda y rellena la ficha con la categoría, la subcategoría y un nombre compuesto con el color detectado («Camiseta azul marino»). Los colores los detecta el motor local de separación de fondo y las temperaturas/estaciones salen de los valores por defecto de la categoría. Si el usuario configura además su IA, esta añade el análisis rico; si no, la ficha sale completa igualmente.
- **Reconocimiento IA opcional de alto detalle**: foto → análisis → formulario relleno → revisión → guardar. 25+ atributos con confianza por atributo (para quien quiera más precisión con su propio proveedor).
- **Búsqueda en lenguaje natural**: «camisetas azul marino», «ropa para días fríos», «prendas deportivas», «pantalones para verano»…
- **Filtros combinables** (categoría + estación + estilo + disponibilidad + color) y **ordenación** (recientes, nombre, categoría, más/menos usadas).
- **Filtro cromático** con la paleta o cualquier color exacto del nuevo selector.
- **Detección de posibles duplicados** en Rotación.
- **Colores recientes** persistidos y **color anterior** recuperable.
- **Colores secundarios ilimitados**.
- **Presets de proveedores IA** (OpenAI, Azure, Ollama local, LM Studio local).

## 4b. Interfaz renovada (identidad visual)

- **Tipografía propia**: Outfit (geométrica, de moda) en títulos y cifras; Inter en el cuerpo. Ambas de licencia abierta, incluidas en la app (sin descargas).
- **Tarjetas de armario tipo revista**: fotografía a sangre, degradado con el nombre sobre la imagen, pastilla de estado (En uso/Lavándose/No disponible) y punto del color principal.
- **Inicio con cabecera personal**: saludo según la hora, fecha en español, y resumen del armario (prendas / disponibles / ocupadas).
- Botones, chips, tarjetas y deslizadores con radios y densidades coherentes; NavigationRail y barra inferior con indicadores pulidos; transiciones predictivas en Android y zoom en Windows.

## 5. Detección visual de colores (local, sin coste)

Algoritmo 100% local en `image_service.dart`:
1. Muestra reducida de la imagen.
2. Estimación del fondo con los colores dominantes del BORDE (k-means k=3).
3. Relleno desde los bordes (flood fill con tolerancia en color): marca como fondo todo lo conectado y parecido al fondo, absorbiendo gradaciones e iluminación.
4. k-means (k=4) sobre los píxeles de la PRENDA descartando sombras duras y brillos.
5. Color principal + hasta 3 secundarios, con indicadores `fondoSeparado` y `cubrimiento` para avisar cuando conviene revisar a mano.
6. Si el usuario corrigió un color a mano, la detección NO lo sobrescribe (salvo pulsación explícita de «Detectar de la foto»).

Evaluado: no se añadió ningún servicio de pago ni dependencia nueva para esto (ML Kit exigiría Google Play Services y no funciona igual en Windows).

## 6. Arquitectura del reconocimiento (local + IA opcional)

```
UI (ItemForm / Importar)
   │  foto optimizada (1024 px, isolate aparte)
   ▼
1) DETECCIÓN DE COLOR LOCAL (siempre)
   fondo estimado por bordes + relleno + k-means → principal y secundarios
   ▼
2) CLASIFICADOR LOCAL INTEGRADO (siempre, sin conexión ni clave)
   MobileNet v2 ONNX en el dispositivo → tipo de prenda (top-10 sobre las
   1000 clases de ImageNet filtrado por palabras clave de ropa) →
   categoría + subcategoría + nombre compuesto con el color
   ▼
3) IA DEL USUARIO (opcional, si está configurada)
   ReconocimientoIA.analizar() → 25+ atributos ricos; si falla o no hay
   IA, el paso 2 ya dejó la ficha completa
      ▼
El usuario revisa y corrige cada campo antes de guardar.
```

Privacidad: **sin IA configurada, ninguna foto sale del dispositivo en ningún caso** (el clasificador va dentro de la app). Con IA activada, la foto solo va al proveedor configurado.

## 7. Proveedores compatibles

| Proveedor | Endpoint | Clave |
|---|---|---|
| OpenAI | `https://api.openai.com/v1/chat/completions` | Sí (obligatoria) |
| Azure OpenAI | `https://TU-RECURSO.openai.azure.com/...` (formato Chat Completions) | Sí (cabecera `api-key` + Bearer) |
| Ollama local | `http://localhost:11434/v1/chat/completions` | **No** (funciona sin clave) |
| LM Studio / llama.cpp local | `http://localhost:1234/v1/chat/completions` | No |
| Cualquier otro compatible | configurable | Según caso |

Errores diferenciados: autenticación (401/403), cuota (402/429), modelo incompatible (400/404), servidor (5xx), conexión, timeout y respuesta inválida.

## 8. Funcionamiento del selector cromático

`dialogo_paleta.dart` con CustomPainter (sin dependencias nuevas):
- **Rueda de tono 360°** (ángulo = tono, marcador circular), gesto táctil y ratón.
- **Cuadrado saturación × luminosidad** con marcador.
- **Deslizadores H/S/L** con valores numéricos.
- **Entrada HEX** (6 dígitos, valida y normaliza; mensaje de error si es inválido) y **entrada RGB** (0-255, validada).
- **Vista previa inmediata** grande con el HEX y texto en contraste.
- **Colores recientes** (persistidos, máx. 12) y botón **«Anterior»** para recuperar el color de partida.
- Formato de base de datos INVARIABLE: `#RRGGBB`.

## 9. Pruebas ejecutadas y resultados (reales)

| Comando | Resultado |
|---|---|
| `flutter analyze` | **No issues found!** |
| `flutter test` | **94 pruebas — todas pasan** (antes 35) |
| `dart run build_runner build --delete-conflicting-outputs` | OK (81 salidas, esquema v2 generado) |
| `flutter build apk --release` | **OK** (103,6 MB: incluye el modelo local ONNX de 14 MB y sus librerías nativas; firma estable verificada `93194C9B…`) |
| `flutter build windows --release` | **OK** (`Release\tevisto.exe`, incluye el modelo local) |

Cobertura nueva: migraciones v1→v2 con datos reales simulados, copias de seguridad (secretos, versión futura, path traversal, duplicados, referencias rotas, fotos y temporales), reconocimiento (JSON parcial, HEX, rangos, sinónimos, errores 400/401, Ollama sin clave, aJson sin clave), búsqueda natural, utilidades de color (HSL ida y vuelta, RGB, contraste, armonía), detección de color con separación de fondo y limpieza de huérfanos.

## 10. Problemas pendientes

1. **Migración única de firma en los móviles** (ver sección 12): las APK ya instaladas están firmadas con una clave debug que ya no existe; la primera instalación de la APK 0.2.0 pide desinstalar una vez (con copia de seguridad previa) — después, TODAS las actualizaciones futuras se instalan encima sin perder nada.
2. El reconocimiento con IA depende de que el proveedor elegido admita modelos con visión; sin visión, la app lo comunica con un error claro (modelo incompatible).
3. `flutter_secure_storage` en Windows requiere ejecutar la app con el mismo usuario de Windows que guardó la clave (comportamiento esperado de DPAPI).
4. Búsqueda natural por palabras clave (no IA): entiende español, categorías, colores de la paleta, estaciones, estilos y temperatura; las palabras desconocidas se ignoran.

## 11. Versiones generadas

- **Android**: `dist\ArmarioInteligente.apk` (**0.2.1+3000**, arm64-v8a + armeabi-v7a + x86_64, 103,6 MB, firmada con la keystore estable `tevisto-release.jks`, huella `93194C9B…`; verificada con apksigner). El versionCode 3000 queda por encima de las compilaciones por arquitectura antiguas (1001/2001) para permitir actualizar desde cualquiera.
- **Windows**: `build\windows\x64\runner\Release\` — `tevisto.exe` + `flutter_windows.dll` + plugins (sqlite3, almacenamiento seguro, ONNX Runtime, selector de archivos) + modelo local. Copiar la carpeta COMPLETA para ejecutar.

Nota técnica: el plugin Android de `onnxruntime` declara `compileSdkVersion 33` en su copia de la caché de pub; el proyecto lo eleva a 36 (ver `android/build.gradle.kts`) y, si se repara la caché de pub, hay que reaplicar ese parche (`compileSdkVersion 33` → `36` en `onnxruntime-1.4.1/android/build.gradle`).

## 12. Firma de la APK y actualización sin perder datos

Situación encontrada: la app instalada en los móviles fue compilada en OTRO ordenador y firmada con su keystore debug, que no existe en este PC. El otro PC ya había creado una **keystore de release propia** (`tevisto-release.jks`, alias `tevisto`), cuyas contraseñas estaban en el `android/key.properties` de ese equipo (NO en el repositorio, por seguridad).

Configuración aplicada en este proyecto:
- `android/key/tevisto-release.jks` — la keystore (copiada desde el otro PC).
- `android/key.properties` — alias y contraseñas (copiado desde el otro PC).
- `android/app/build.gradle.kts` firma release con esa keystore; si faltara, usa la debug local para que la compilación nunca se rompa.

**Cómo actualizar los móviles (una sola vez):**
1. En cada móvil, dentro de la app actual: **Ajustes → Copia de seguridad → Exportar copia** y guarda el ZIP en Descargas o pásalo al PC.
2. Instala la APK nueva (`dist\ArmarioInteligente.apk`). Como la firma cambia respecto a la instalada, Android pedirá **desinstalar la antigua** primero.
3. Abre la app nueva y **Restaurar copia** con el ZIP. Vuelven prendas, fotos, historial y ajustes.
4. **A partir de aquí, todas las futuras actualizaciones (firmadas con esta misma keystore) se instalan directamente encima, sin desinstalar y sin perder nada.**

## 13. Instrucciones de instalación

**Android (actualización):** copia `dist\ArmarioInteligente.apk` al teléfono y ábrelo. Si Android avisa de firma distinta (solo la primera vez tras este cambio), sigue los 4 pasos del apartado 12.

**Windows:** copia la carpeta `build\windows\x64\runner\Release\` completa (necesita sus DLL) y ejecuta `Armario Inteligente.exe`. La base de datos y las fotos de la versión anterior de Windows se conservan (misma carpeta de datos de usuario; la migración v1→v2 es automática).

**Respaldo de la firma:** guarda `android\key\` (keystore + `key.properties`) en un sitio seguro (USB, nube privada). Si se pierde, ninguna futura APK podrá actualizar la app instalada.

---

*Todo lo descrito como «pruebas ejecutadas» se ha ejecutado realmente en este equipo (Flutter 3.50.1 estable; Visual Studio 2022 con MSVC v143, ATL y CMake instalados durante el trabajo). Las funciones que necesitan configuración externa (clave API de un proveedor de visión) quedan claramente marcadas.*
