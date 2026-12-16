# Informe final de implementación — TEVISTO 0.8.0+3014

Fecha: 2026-12-16/17
Base: release `0.7.0+3013` (commit `75291ad`), paquete `es.tevisto.tevisto`,
clave de firma y base de datos locales intactas.

Documentos complementarios: `AUDITORIA_INTEGRAL_TEVISTO.md`,
`ARQUITECTURA_MOTOR_OUTFITS.md`, `ARQUITECTURA_CUENTAS_Y_BD.md`.

## 1. Archivos modificados

- `pubspec.yaml` — versión `0.8.0+3014`; dependencia `crypto` (PBKDF2).
- `lib/app.dart` — aplica el tema persistido (`TemaApp`) en `MaterialApp`.
- `lib/core/utils/colores.dart` — teoría del color ampliada: complementarios
  saturados penalizados, familias de cuero/marrón, compatibilidad de reloj,
  temperatura cromática, contraste, acentos.
- `lib/data/database/tables.dart` — esquema v6 aditivo: sastrería/capas y
  `propietarioId` en `items`/`outfits`/`valoraciones`; tablas `usuarios`,
  `perfiles`, `sesiones`, `sincronizaciones`.
- `lib/data/database/app_database.dart` + `app_database.g.dart` — migración
  idempotente v6 y código Drift regenerado.
- `lib/data/repositories/ajustes_repository.dart` — tema, backup mensual
  (`backup_mensual_activado`, `ultimo_backup_mensual`),
  `leerUltimoBackupMensual()`.
- `lib/data/services/analisis_prenda_service.dart` — orígenes y confianzas
  independientes por atributo en el pipeline local.
- `lib/data/services/atributos_locales.dart` — nuevos atributos de sastrería
  (rol estructural, nivel de capa, estructura, aislamiento, solapa, modo de
  uso, estaciones, rango térmico) y `confianzas()` por atributo.
- `lib/data/services/backup_service.dart` — `exportar({momento})`,
  `backupMensualAutomaticoSiToca({ahora})`.
- `lib/data/services/image_service.dart` — ajustes del pipeline de
  colores/recorte del Probador y ficha.
- `lib/domain/outfit/motor_outfits.dart` — motor reescrito (multicriterio,
  determinista, restricciones duras, umbrales configurables).
- `lib/providers/app_providers.dart` — `temaProvider`, `SesionEstado`,
  `SesionNotificador`, `saludoPersonalizado()`, `sesionProvider`,
  `cuentaServiceProvider`.
- `lib/ui/screens/ajustes_screen.dart` — tema claro/oscuro/sistema,
  backup mensual (`SwitchListTile`), diálogo “Guardar en…” con
  `FilePicker.saveFile`, cabecera de perfil dinámica.
- `lib/ui/screens/home_screen.dart` — saludo desde la sesión, loader discreto
  durante la carga, sin nombres fijos.
- `lib/ui/screens/item_form_screen.dart` — orígenes/confianza por campo
  guardados en JSON, nuevos campos editables de sastrería/capas, override del
  usuario que la IA nunca pisa, persistencia en la ficha.
- `lib/ui/screens/probador_screen.dart` — Probador por capas con recortes
  transparentes y modos de visualización.
- `lib/ui/screens/root_shell.dart` — comprobación del backup mensual al
  arrancar con aviso.

## 2. Archivos creados

- `lib/core/theme/tema_app.dart` — `TemaApp { oscuro, claro, sistema }`.
- `lib/data/services/cuenta_service.dart` — cuentas locales (PBKDF2,
  sesiones, recuperación, perfiles, caché, trazabilidad).
- `lib/data/services/origen_atributo.dart` — `OrigenAtributo`.
- `lib/domain/outfit/metadatos_prenda.dart` — metadatos de sastrería/capas.
- `lib/ui/screens/cuenta_screen.dart` — registro/login/recuperación/perfil.
- `lib/ui/widgets/prenda_vestida.dart` — prenda vestida por capas.
- `test/cuenta_service_test.dart` — 15 pruebas de cuentas/saludo.
- `test/motor_outfits_multicriterio_test.dart` — pruebas del motor nuevo.
- `AUDITORIA_INTEGRAL_TEVISTO.md`, `ARQUITECTURA_MOTOR_OUTFITS.md`,
  `ARQUITECTURA_CUENTAS_Y_BD.md`, `INFORME_FINAL_IMPLEMENTACION.md`.

## 3. Problemas corregidos

1. Saludo fijo `"¡Hola, Joan!"` e identidad de desarrollador (`'JC'`,
   `'Joan Castillo'`) eliminados de `lib/` (búsqueda global sin resultados).
   El saludo sale de la sesión → perfil de esa cuenta → nombre; sin nombre o
   sin sesión, `Hola`; nunca un nombre de otra cuenta ni de desarrollador.
2. Motor: eliminada la aleatoriedad; restricciones duras inquebrantables
   (cuellos, capas, formalidad, accesorios, clima) antes de puntuar; salida
   honesta `null`/`pendientes`.
3. Color: complementarios saturados ya no ganan por poco; `-8` cuando
   saturación alta y contraste bajo.
4. Reconocimiento: origen y confianza independientes por atributo
   (detectado/estimado/regla/usuario); correcciones del usuario con
   prioridad; datos guardados sin mapa se tratan como del usuario.
5. Tema no persistente → persistido y aplicado; modo sistema soportado.
6. Backup difícil de transferir → mensual automático + “Guardar en…” (SAF:
   Descargas/nube) y ZIP restaurable en otro dispositivo.
7. Avisos de `flutter analyze` en `ajustes_screen.dart`
   (`unnecessary_null_comparison`, dos `deprecated_member_use` de
   `FilePicker.saveFile`) corregidos sin desactivar reglas.
8. Sin clase de cuentas → cuentas locales reales con hash seguro, sesiones
   caducables y recuperación de un solo uso.

## 4. Funcionalidades implementadas

- **Motor multicriterio** con metadatos por prenda, bandas térmicas
  configurables (9–26 °C verificados), reglas de cuellos/capas/solapas,
  formalidad ±1, accesorios (cinturón/zapatos/reloj), lluvia/viento, rotación
  acotada, aprendizaje local y desempate determinista.
- **Reconocimiento local** con confianza por atributo, distinción
  detectado/estimado/regla/usuario, campos de sastrería editables y override
  del usuario.
- **Cuentas y perfiles**: registro, login, logout, recuperación con código de
  un solo uso, cambio de contraseña, perfil privado completo, caché offline
  del saludo de la sesión vigente.
- **Saludo personalizado** con flujo Auth → usuario → perfil → nombre y
  estados de carga/error honestos.
- **Ajustes**: tema oscuro/claro/sistema persistido; copia mensual automática
  opcional con aviso al arrancar; exportar/restaurar ZIP y transferirlo.
- **Probador**: recorte local determinista, composición por capas por zonas
  corporales, sin tarjetas superpuestas.

## 5. Pruebas ejecutadas

Comandos reales ejecutados en este entorno (Windows, Flutter estable con
`C:\flutter\bin`):

- `flutter test` (completo): **230 pruebas, todas pasan**
  (`All tests passed!`). Incluye las suites de motor
  (`motor_outfits_test`, `motor_outfits_v2_test`,
  `motor_outfits_multicriterio_test`, `motor_aprendizaje_test`,
  `colores_test`), backup (`backup_test`), migración (`migracion_test`
  con comprobaciones v6), cuenta/saludo (`cuenta_service_test`),
  análisis/atributos (`analisis_prenda_test`, `atributos_locales_test`),
  UI (`app_test`, `probador_screen_test`, `avatar_test`) y el resto de suites
  existentes.
- `flutter analyze`: **No issues found!** (sin desactivar reglas).
- `dart run build_runner build --delete-conflicting-outputs`: ejecutado para
  regenerar `app_database.g.dart` tras el esquema v6 (previo a esta sesión;
  el generado está en el árbol y lo consumen las pruebas).

## 6. Build release

- Comando: `flutter build apk --release`.
- Versión: `0.8.0+3014`, paquete `es.tevisto.tevisto`, firma de release
  existente (SHA-256 del certificado
  `6215d82458319a08dab23f16b19daa130ec5b2d1315c9a67cd8f1bb2096eafd5`),
  minSdk 24 / targetSdk 36.
- Resultado: APK generado en `build/app/outputs/flutter-apk/app-release.apk`;
  tamaño y SHA-256 en la nota de release (verificados al publicar).

## 7. Limitaciones honestas

1. **Sincronización en la nube**: no implementada (no hay backend ni
   credenciales). Transferencia entre dispositivos por ZIP; tabla
   `sincronizaciones` solo como trazabilidad local.
2. **Aislamiento de armario entre cuentas en el mismo dispositivo**:
   credenciales/perfiles/sesiones aislados y probados; `propietarioId` existe
   en `items`/`outfits`/`valoraciones`, pero las consultas de repositorio
   aún no filtran por propietario. Pendiente para un futuro backend con RLS.
3. **Segmentación de prendas**: recorte determinista por color/fondo con el
   paquete `image`; no hay modelo de segmentación semántica en assets.
4. **ONNX/pose**: no validado en emulador x86_64 (falta `libonnxruntime.so`)
   ni en dispositivo físico; sin foto corporal real de usuario para el
   Probador.
5. **Verificación de email**: no disponible sin servidor; estado explícito
   `emailVerificado = false`.
6. **Calendario (`table_calendar`)**: su layout no se puede validar en pruebas
   de widget (limitación del paquete en entornos de test); se validó en
   emulador en la release 0.7.0.

## 8. Preservación y compatibilidad

- Paquete `es.tevisto.tevisto`, clave de firma y versionCode creciente
  (3013 → 3014): el APK se instala **encima** de las versiones previas sin
  desinstalar y conserva DB, fotos, prendas, conjuntos, valoraciones,
  historial, preferencias y avatar.
- Migración v5/v1 → v6 aditiva e idempotente, probada para no perder prendas,
  historial ni ajustes; los backups antiguos siguen restaurándose.
- Releases anteriores (`v0.5.0+3011` id `480693665`, `v0.6.0+3012` id
  `481515727`, `v0.7.0+3013` id `485417282`) no se tocan: se publica una
  release nueva en el fork (`joancastillo1234/armario-inteligente`), que es
  donde viven las releases del proyecto; `origin` (upstream) no recibe push.
