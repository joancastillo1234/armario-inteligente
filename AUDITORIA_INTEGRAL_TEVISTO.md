# Auditoría integral de TEVISTO

Fecha: 2026-12-16
Base auditada: release `0.7.0+3013` (commit `75291ad`) y cambios de trabajo
sobre esa base para la versión `0.8.0+3014`.

> Alcance real de esta auditoría: se revisaron directamente los archivos
> listados en la sección 1. No se afirma haber auditado archivos que no se
> abrieron ni se atribuyen verificaciones que no se ejecutaron. Las pruebas
> y análisis que figuran al final son los que se ejecutaron en este entorno.

## 1. Archivos efectivamente leídos durante la auditoría

- Configuración y proyecto: `pubspec.yaml`, `pubspec.lock`,
  `AndroidManifest.xml`, `android/app/build.gradle.kts`,
  `analysis_options.yaml`.
- Núcleo y tema: `lib/main.dart`, `lib/app.dart`, `lib/core/theme/app_theme.dart`,
  `lib/core/utils/colores.dart`.
- Base de datos: `lib/data/database/tables.dart`,
  `lib/data/database/app_database.dart`,
  `lib/data/database/app_database.g.dart`.
- Dominio: `lib/domain/models/enums.dart`,
  `lib/domain/outfit/motor_outfits.dart`, `lib/domain/outfit/capas.dart`,
  `lib/domain/outfit/perfil_estilo.dart`,
  `lib/domain/outfit/metadatos_prenda.dart`.
- Servicios: `lib/data/services/backup_service.dart`,
  `lib/data/services/reconocimiento_service.dart`,
  `lib/data/services/analisis_prenda_service.dart`,
  `lib/data/services/atributos_locales.dart`,
  `lib/data/services/clasificador_local.dart` (referenciado y probado a través
  del pipeline), `lib/data/services/image_service.dart`,
  `lib/data/services/avatar_foto_service.dart` (interfaz usada por el
  Probador), `lib/data/services/cuenta_service.dart`.
- Repositorios: `lib/data/repositories/ajustes_repository.dart`,
  `lib/data/repositories/item_repository.dart`,
  `lib/data/repositories/outfit_repository.dart`,
  `lib/data/repositories/avatar_repository.dart`.
- Proveedores: `lib/providers/app_providers.dart`,
  `lib/providers/outfit_diario_providers.dart`.
- UI: `lib/ui/screens/root_shell.dart`, `lib/ui/screens/home_screen.dart`,
  `lib/ui/screens/ajustes_screen.dart`,
  `lib/ui/screens/probador_screen.dart`,
  `lib/ui/screens/cuenta_screen.dart`,
  `lib/ui/screens/item_form_screen.dart`,
  `lib/ui/widgets/composicion_probador.dart`,
  `lib/ui/widgets/avatar_foto_view.dart`,
  `lib/ui/widgets/prenda_vestida.dart`.
- Pruebas: `test/motor_outfits_test.dart`,
  `test/motor_outfits_v2_test.dart`,
  `test/motor_outfits_multicriterio_test.dart`,
  `test/motor_aprendizaje_test.dart`, `test/colores_test.dart`,
  `test/backup_test.dart`, `test/app_test.dart`,
  `test/probador_screen_test.dart`, `test/avatar_test.dart`,
  `test/migracion_test.dart`, `test/analisis_prenda_test.dart`,
  `test/atributos_locales_test.dart`, `test/cuenta_service_test.dart`.

No forman parte de la auditoría directa (no leídos completos): el resto de
pantallas y servicios no enumerados arriba, los modelos ONNX en
`assets/models/`, los archivos nativos Android/kotlin y los scripts de
`tool/`.

## 2. Hallazgos y correcciones

La gravedad se expresa como Crítica / Alta / Media / Baja.

### 2.1 Saludo personalizado e identidad (Crítica → corregida)

- **Ubicación inicial**: `lib/ui/screens/home_screen.dart` (versión 0.7.0).
- **Problema**: el saludo `"¡Hola, Joan!"` estaba escrito a mano y aparecían
  referencias de identidad del desarrollador (`'JC'`, `'Joan Castillo'`) en la
  interfaz. Cualquier usuario veía un nombre ajeno y el saludo no dependía de
  la sesión.
- **Consecuencia**: fuga de identidad, saludo incorrecto para todas las
  cuentas, imposibilidad de distinguir sesiones.
- **Solución**:
  - Eliminadas todas las cadenas `Joan`, `Castillo`, `'JC'` y `"¡Hola, ..."`
    fijas de `lib/` (verificado con búsqueda global sin resultados).
  - `lib/providers/app_providers.dart`: `SesionEstado`, `SesionNotificador`,
    `saludoPersonalizado()` y `sesionProvider`. La cadena es
    Auth (`CuentaService.usuarioDeSesionActual`) → `usuario.id` →
    `perfilDe(id)` → `nombre` → `Hola, [nombre]`. Sin nombre o sin sesión:
    solo `Hola`.
  - `home_screen.dart`: durante la carga muestra un indicador discreto
    (`Key('saludo-cargando')`), nunca un nombre obsoleto; error cae a `Hola`.
  - `cerrarSesion()` limpia estado, token y caché de perfil.
  - `actualizarPerfil()` actualiza el estado de sesión en el mismo frame.
- **Pruebas**: `test/cuenta_service_test.dart` cubre Joan, María, Carlos,
  usuario nuevo sin nombre, logout/login entre cuentas, renombrado inmediato,
  sesión caducada, fallback offline con caché de la sesión vigente y error sin
  caché. Todas pasan.

### 2.2 Cuentas, perfiles y seguridad (Alta → implementada base local real)

- **Ubicación**: no existía servicio de cuentas en 0.7.0; se creó
  `lib/data/services/cuenta_service.dart` y `lib/ui/screens/cuenta_screen.dart`.
- **Problema**: el usuario no podía registrarse, iniciar sesión, recuperar
  acceso ni editar un perfil privado.
- **Solución**:
  - Registro con validación de username/email/contraseña; unicidad de username
    y email normalizados.
  - Contraseñas con PBKDF2-HMAC-SHA256 (RFC 8018) y sal aleatoria por usuario,
    derivado en isolate. Verificado contra vector estándar
    (`password`/`salt`/1 iteración).
  - Sesiones con token aleatorio de 32 bytes, hash SHA-256 en tabla
    `sesiones`, caducidad configurable y limpieza al caducar/cerrar sesión.
  - Recuperación con código de un solo uso (hash con sal), invalidación de
    sesiones y regeneración del código.
  - Perfil privado editable: nombre, apellidos, foto, fecha de nacimiento,
    altura, medidas opcionales, tallas, preferencias, estilo, colores
    favoritos/rechazados y formalidad habitual.
  - Email marcado honestamente como `emailVerificado = false` (no hay servidor
    de correo).
- **Consecuencia si faltara**: suplantación trivial, contraseñas en claro,
  perfiles compartidos.
- **Pruebas**: `test/cuenta_service_test.dart` (registro, login/logout,
  recuperación, cambio de contraseña, edición de perfil, aislamiento de
  perfiles, credenciales únicas, sesión caducada). Pasan.

### 2.3 Motor de outfits: aleatoriedad y restricciones no negociables (Alta → corregido)

- **Ubicación**: `lib/domain/outfit/motor_outfits.dart`.
- **Problema**: el motor anterior usaba `Random` y puntuaciones que podían
  compensar combinaciones incoherentes (cuellos estructurados apilados, dos
  exteriores, formalidad dispar, accesorios incompatibles, abrigo forzado a
  15 °C, capas exteriores a 26 °C, etc.).
- **Solución**: reescritura como pipeline determinista sin `Random` (el
  parámetro `aleatorio` del constructor se conserva por compatibilidad de API
  y se ignora). Restricciones duras de exclusión/clima/capas/cuellos/
  formalidad/accesorios antes de puntuar; después scoring multicriterio
  ponderado y desempate determinista por clave ordenada de IDs. Si no hay
  outfit válido devuelve `null` con diagnóstico honesto; si falta una capa
  imprescindible y hay base vestible devuelve un degradado con `pendientes`.
- **Pruebas**: `test/motor_outfits_multicriterio_test.dart`,
  `motor_outfits_test.dart`, `motor_outfits_v2_test.dart`,
  `motor_aprendizaje_test.dart` (detalle en
  `ARQUITECTURA_MOTOR_OUTFITS.md`).

### 2.4 Armonía cromática (Media → corregida)

- **Ubicación**: `lib/core/utils/colores.dart`.
- **Problema**: los complementarios saturados se penalizaban demasiado poco
  (`-1`) y podían ganar a combinaciones clásicas; además faltaba distinguir
  familias de cuero/marrón para cinturón y reloj.
- **Solución**: teoría del color ampliada (círculo cromático, complementarios,
  análogos, monocromáticos, neutros, temperatura, saturación, luminosidad y
  contraste); los complementarios muy saturados con poco contraste se
  penalizan con `-8`; `compatibilidadCuero` agrupa negros, marrones y
  coñac/camel; compatibilidad de reloj de piel/metal/gamuza gris se evalúa en
  el motor.
- **Pruebas**: `test/colores_test.dart` y casos de armonía/reloj/cinturón en
  `test/motor_outfits_multicriterio_test.dart`.

### 2.5 Reconocimiento: confusión entre detectado y estimado (Media → corregida)

- **Ubicación**: `lib/data/services/reconocimiento_service.dart`,
  `analisis_prenda_service.dart`, `atributos_locales.dart`,
  `lib/ui/screens/item_form_screen.dart`.
- **Problema**: existía un `OrigenAtributo` básico, pero no se guardaba un
  origen y confianza independientes por atributo ni había campos de
  sastrería/capas editables; el usuario no podía distinguir con claridad qué
  era detección visual, estimación o regla local.
- **Solución**:
  - `lib/data/services/origen_atributo.dart` con `detectado`, `estimado`,
    `regla`, `usuario`.
  - `ResultadoAnalisisPrenda` incluye `origenesAtributos` y
    `confianzasAtributos` por campo, calculados independientemente para
    categoría/subcategoría/nombre (clasificador local), color principal y
    secundarios (detector de color con separación de fondo y presencia) y
    reglas locales (material, cuello, estructura, aislamiento, formalidad,
    temporada, rango térmico…).
  - `AtributosLocales` añade rol estructural, nivel de capa, estructura,
    aislamiento, solapa, modo de uso, estaciones y rango térmico estimados
    por reglas, con confianza independiente por atributo.
  - `item_form_screen.dart`: guarda `origenAtributos` y `confianzaAtributos`
    en JSON en la ficha; muestra icono/texto de origen y confianza por campo;
    nuevos campos editables (estructura, aislamiento, nivel de capa, rol
    estructural, solapa, modo de uso); cualquier edición del usuario marca el
    campo como `usuario` y los análisis posteriores no lo pisan. Al cargar una
    ficha ya guardada sin mapa de origen, sus valores se tratan como del
    usuario.
- **Limitación honesta**: no hay modelo de segmentación semántica en
  `assets/models`; la separación es determinista con el paquete `image`
  (color/fondo), no IA de segmentación. La clasificación usa el modelo ONNX
  local si está disponible; en el emulador x86_64 de pruebas no existe
  `libonnxruntime.so`, por lo que esa inferencia no se validó allí.
- **Pruebas**: `test/atributos_locales_test.dart`,
  `test/analisis_prenda_test.dart`.

### 2.6 Ajustes: tema y copias de seguridad (Media → corregida)

- **Ubicación**: `lib/core/theme/tema_app.dart`,
  `lib/providers/app_providers.dart`, `lib/app.dart`,
  `lib/data/repositories/ajustes_repository.dart`,
  `lib/data/services/backup_service.dart`,
  `lib/ui/screens/ajustes_screen.dart`, `lib/ui/screens/root_shell.dart`.
- **Problema**: el tema no se persistía con opciones oscuro/claro/sistema; el
  ZIP solo se generaba en una ruta interna poco visible y no existía copia
  mensual automática.
- **Solución**:
  - `TemaApp { oscuro, claro, sistema }`, `temaProvider`, persistencia en
    ajustes y aplicación en `TevistoApp` mediante `themeMode`.
  - `CopiaSeguridadService.backupMensualAutomaticoSiToca({ahora})`: si
    `backup_mensual_activado == 'true'` y `ultimo_backup_mensual` no coincide
    con `YYYY-MM`, exporta, registra el mes y devuelve la ruta. Se comprueba
    al arrancar en `RootShell` y avisa con `SnackBar`.
  - Botón `SwitchListTile` (`Key('backup-mensual')`); diálogo tras exportar
    con “Guardar en…” usando `FilePicker.saveFile` para elegir Descargas/nube
    y transferir el ZIP entre dispositivos.
  - El ZIP de copia no incluye la clave API de IA (se mantiene la exclusión de
    seguridad existente).
- **Pruebas**: `test/backup_test.dart` (incluye desactivado, una copia por mes y
  restaurable en otra base); `test/app_test.dart`.

### 2.7 Probador/avatar (Media → funcionalidad implementada, con límites)

- **Ubicación**: `lib/ui/screens/probador_screen.dart`,
  `lib/ui/widgets/prenda_vestida.dart`, `lib/data/services/image_service.dart`.
- **Problema**: el Probador mostraba prendas como tarjetas superpuestas y no
  las vestía por capas.
- **Solución**: recorte/segmentación local determinista con `image`, cutouts
  transparentes, composición por zonas corporales y capas (base, intermedia,
  exterior, abrigo), modos de visualización con color/textura distinta, sin
  tarjetas/burbujas superpuestas.
- **Limitación honesta**: no es segmentación semántica por IA; no se validó
  con fotografía corporal real de usuario ni en dispositivo físico.

### 2.8 Base de datos y migración (Alta → verificada)

- **Ubicación**: `lib/data/database/tables.dart`,
  `lib/data/database/app_database.dart`, `app_database.g.dart`.
- **Problema**: faltaban tablas de cuentas, perfiles, sesiones, trazabilidad
  de sincronización y metadatos de sastrería/capas; cualquier cambio debía ser
  aditivo para no perder datos de versiones previas.
- **Solución**: esquema v6 aditivo: columnas de sastrería/capas y
  `propietarioId` en `items`, `outfits` y `valoraciones`; nuevas tablas
  `usuarios`, `perfiles`, `sesiones`, `sincronizaciones`. Migración
  idempotente con `anadirColumna`/`crearTablaSiFalta`.
- **Pruebas**: `test/migracion_test.dart` (v1 → actual, idempotencia, base
  nueva, comprobación de tablas/columnas v6 y conservación de prendas) y
  `test/backup_test.dart` (restauración sin pérdida).

## 3. Hallazgos abiertos / limitaciones declaradas

1. **Sincronización en la nube real**: no hay backend ni credenciales de
   Supabase/Firebase en el proyecto. No se simula: las cuentas son locales
   (Drift/SQLite) y la transferencia entre dispositivos se realiza con backups
   ZIP restaurables. Existe la tabla local `sincronizaciones` para
   trazabilidad, pero no un motor remoto de sync/conflictos. Detalle en
   `ARQUITECTURA_CUENTAS_Y_BD.md`.
2. **Aislamiento de armario entre cuentas locales en el mismo dispositivo**:
   los perfiles, credenciales y sesiones están aislados y probados. Las
   prendas/outfits/valoraciones tienen columna `propietarioId`, pero las
   consultas actuales de `ItemRepository`/`OutfitRepository` no filtran por
   propietario (el armario es compartido en el dispositivo). Esto es una
   brecha frente al requisito de aislamiento total de filas personales si se
   usan varias cuentas en el mismo dispositivo; debe resolverse antes de
   afirmar aislamiento completo de datos de armario o nube.
3. **Segmentación de prendas por IA**: no hay modelo de segmentación en
   assets; el recorte es determinista por color/fondo.
4. **ONNX/pose en emulador x86_64**: no validado por ausencia de
   `libonnxruntime.so`; sin dispositivo físico Android.
5. **Verificación de email**: no disponible sin servidor; el estado queda
   explícitamente no verificado.
6. **Tema y UI**: validados con `flutter analyze`, pruebas y build; no hay
   validación visual exhaustiva en pantalla física.

## 4. Verificaciones ejecutadas

- `flutter analyze`: sin incidencias tras corregir los avisos de
  `ajustes_screen.dart` (resultado final en
  `INFORME_FINAL_IMPLEMENTACION.md`).
- `flutter test`: resultado final y recuento en
  `INFORME_FINAL_IMPLEMENTACION.md`.
- `flutter build apk --release`: resultado y SHA-256 en
  `INFORME_FINAL_IMPLEMENTACION.md`.
