# Arquitectura de cuentas, perfiles y base de datos de TEVISTO

## 1. Decisión de backend: Supabase frente a Firebase

No existe backend ni credenciales configuradas en el proyecto. Se evaluaron
ambas opciones para una futura sincronización real; **ninguna se ha conectado
ni simulado**. La implementación actual es local-first y se describe en la
sección 2.

| Criterio | Supabase | Firebase |
|---|---|---|
| Modelo | PostgreSQL gestionado + Auth + Storage + Realtime/API REST | Firestore/Realtime DB + Auth + Storage + Cloud Functions |
| Seguridad por fila | **RLS nativa de PostgreSQL** por fila/columna, expresable con `auth.uid()` | Reglas de seguridad de Firestore/Storage por documento/ruta; no es SQL/RLS |
| Aislamiento multi-dispositivo | Bueno con RLS por `owner_id` en cada tabla | Bueno con reglas por `request.auth.uid` en cada documento |
| Coste / plan gratuito | Plan gratuito con cuota de base de datos, almacenamiento y usuarios activos; proyectos inactivos pueden pausarse. El límite exacto debe revisarse en la web del proveedor antes de contratar | Plan Spark gratuito con cuotas diarias de lecturas/escrituras/borrados y almacenamiento; al superar cuotas hay que pasar a Blaze (pago por uso) |
| Límites prácticos | SQL y transacciones relacionales; cuotas de tamaño de BD/Storage/MAU | Muy escalable y sencillo en tiempo real; las lecturas/escrituras se facturan por operación y las consultas complejas son más costosas |
| Integración Flutter | `supabase_flutter`, SDK maduro, SQL directo | `firebase_core` + plugins por producto; más piezas y configuración |
| Seguridad de secretos | La `anon key` es pública por diseño; la `service_role` **nunca** debe ir en Flutter. La seguridad real depende de RLS | La configuración web es pública por diseño; la seguridad depende de reglas. Las claves de servicio/Admin SDK nunca van en Flutter |
| Sincronización/conflictos | Offline-first se construye con cola local + `updated_at`/versión; no trae resolución mágica | Firestore tiene caché offline y resolución last-write-wins por campo, pero no resuelve reglas de negocio de conflictos |

**Elección razonada**: para el modelo relacional de TEVISTO (prendas,
outfits, relaciones N:M, preferencias) Supabase encaja mejor por RLS y SQL,
pero la decisión de producto actual es **no introducir una dependencia de
nube sin backend/credenciales reales**. Se mantiene Drift/SQLite local y la
transferencia entre dispositivos mediante backups ZIP restaurables. En el
futuro, el esquema de entidades de la tabla siguiente está preparado para
mapearse a tablas Supabase con RLS `owner_id = auth.uid()`. **Nunca se
incrustarán claves `service_role`/admin en la app Flutter.**

## 2. Arquitectura local-first implementada

- **Almacenamiento**: Drift/SQLite local (`AppDatabase`), esquema v6.
- **Cuentas**: servicio local real `CuentaService`
  (`lib/data/services/cuenta_service.dart`) con UI `CuentaScreen`.
- **Perfil**: tabla `perfiles` separada de credenciales.
- **Sesión**: token aleatorio de 32 bytes; en la base solo se guarda su hash
  SHA-256; el token en claro se guarda en la tabla local `ajustes`
  (`sesion_token`) para mantener la sesión entre arranques. Caducidad
  configurable (`duracionSesion`, por defecto 30 días) y limpieza de token y
  caché al caducar o cerrar sesión.
- **Caché de perfil**: `sesion_perfil_cache` guarda
  `{usuarioId, nombre, apellidos}` de la sesión vigente para fallback de
  lectura; se borra al cerrar sesión, al caducar y al restablecer contraseña.
  Solo se usa si existe token de sesión actual; nunca se muestra el nombre de
  otra cuenta.
- **Transferencia/recuperación de armario entre dispositivos**: copia ZIP
  (`CopiaSeguridadService`) que incluye prendas/outfits/ajustes permitidos y
  puede exportarse/restaurarse; el avatar y las fotos corporales quedan fuera
  de la copia por privacidad (comportamiento heredado de 0.7.0). El ZIP se
  puede guardar con “Guardar en…” en Descargas/nube para transferirlo. La
  restauración conserva claves/IDs del JSON y la base local, y rechaza
  versiones futuras, path traversal, duplicados y referencias inválidas.
- **Trazabilidad local**: tabla `sincronizaciones` con `usuarioId`,
  `dispositivoId`, `ultimaVersion`, `ultimaSync`, `estado`. Registra
  transferencias/estado local; no finge conexión remota.

### Limitaciones reales de la sincronización

No hay servidor, autenticación remota ni resolución de conflictos entre
dispositivos. Dos dispositivos que editen a la vez el mismo armario no se
fusionan automáticamente: el usuario debe exportar/restaurar copias y elegir
cuál conservar. No se implementa verificación de email ni recuperación por
correo: la recuperación usa un código de un solo uso mostrado al registrarse
(hash con sal en la base, regenerado tras usarlo).

## 3. Entidades y mapeo al modelo de datos

Entidades solicitadas y su correspondencia:

| Entidad futura (nube) | Tabla/modelo local actual | Notas |
|---|---|---|
| Users | `usuarios` (`Usuario`) | id, username único, email único, hash/sal/iteraciones PBKDF2, hash/sal del código de recuperación, emailVerificado, fechas |
| Profiles | `perfiles` (`PerfilUsuario`) | 1:1 con `usuarios.id`; nombre, apellidos, foto, fecha nacimiento, altura, medidas, tallas, preferencias, estilo, colores favoritos/rechazados, formalidad habitual, privado |
| Wardrobes | No hay tabla separada: el armario es el conjunto de `items` del propietario | En nube: tabla `wardrobes` o `owner_id` en `garments` |
| Garments | `items` (`Prenda`) | Datos de prenda + metadatos de sastrería/capas + `propietarioId` (nullable: herencia local) |
| GarmentImages | `fotoPath`/`thumbPath` de `items` + archivos en dispositivo; `AvatarFotos` para fotos corporales | Las fotos de prenda se copian a almacenamiento local; el avatar va aparte |
| Outfits | `outfits` (`Conjunto`) | fecha, aceptado, planificado, ocasión, meteo, nota, `propietarioId` |
| OutfitGarments | `outfit_items` (`ItemDeConjunto`) | conjuntoId, prendaId, rol |
| UserPreferences | `perfiles` (columnas de preferencias) y `Valoraciones`/aprendizaje | Estilo, colores, formalidad; valoraciones de outfits |
| OutfitHistory | `outfits` aceptados/planificados + históricos derivados | Fechas y uso registrados en prendas (`vecesUsado`, `ultimoUso`) |
| OutfitFeedback | `valoraciones` (`Valoracion`) | fecha, idsPrendas CSV, valoración; `propietarioId` |
| UserSettings | `ajustes` (clave/valor) | Tema, backup mensual, ubicación, IA; `config_ia` se excluye de backups y la clave API va en almacenamiento seguro |

### Esquema Drift v6 (resumen)

- **Aditivo sobre v5**: no elimina datos. Migración idempotente con
  `anadirColumna` y `crearTablaSiFalta`; `app_database.g.dart` regenerado con
  `dart run build_runner build --delete-conflicting-outputs`.
- `items`: nuevas columnas `propietarioId`, `nivelCapa`, `rolEstructural`,
  `estructura`, `aislamiento`, `solapa`, `modoUso`, `compatibilidadCapas`,
  `origenAtributos`, `confianzaAtributos`.
- `outfits` y `valoraciones`: `propietarioId`.
- Nuevas tablas: `usuarios`, `perfiles`, `sesiones`, `sincronizaciones`.
- Se conservan `avatar` y `avatar_fotos` (v4/v5), `ajustes`, `meteo_cache`,
  relaciones y datos existentes.

## 4. Seguridad de cuentas

- Contraseñas: PBKDF2-HMAC-SHA256 (RFC 8018) con sal aleatoria por usuario y
  120 000 iteraciones por defecto; derivación en isolate para no bloquear la
  UI. Nunca se guarda la contraseña en claro.
- Código de recuperación: 4 bloques de 4 caracteres de alfabeto sin
  ambigüedades; hash con sal propia; un solo uso (se regenera al restablecer);
  restablecer invalida todas las sesiones anteriores.
- Token de sesión: 32 bytes aleatorios (`Random.secure`), se guarda su hash;
  comparaciones de hashes en tiempo constante.
- Validaciones: username `[a-z0-9._-]{3,30}` normalizado, email con formato
  válido normalizado a minúsculas, contraseña mínima de 8 caracteres,
  unicidad de username/email al registrar y al actualizar credenciales.
- La sesión en ajustes y la caché de perfil se limpian en logout, caducidad y
  restablecimiento de contraseña.

## 5. Flujo del saludo personalizado

1. `sesionProvider` (`SesionNotificador.build`) llama a
   `CuentaService.usuarioDeSesionActual()`.
2. Si no hay token/sesión activa o caducó → `SesionEstado.sinSesion()` →
   saludo `Hola`.
3. Si hay usuario → `perfilObligatorio(usuario.id)` → `nombre` del perfil de
   **esa** cuenta.
4. `SesionEstado.saludo` → `saludoPersonalizado(nombre)`:
   - con nombre → `Hola, [nombre]`;
   - sin nombre, vacío o solo espacios → `Hola`.
5. En UI (`home_screen.dart`): mientras `sesionProvider` está en `loading`
   se muestra un `CircularProgressIndicator` discreto
   (`Key('saludo-cargando')`), nunca un nombre anterior. En error se muestra
   `Hola` (`Key('saludo-home')`).
6. Si falla la lectura principal, se usa `perfilEnCache()` solo si existe
   token de sesión vigente; si no, `Hola`.
7. `actualizarPerfil` actualiza el estado en el mismo frame; `cerrarSesion`
   limpia nombre de inmediato; un login posterior sustituye la sesión y la
   caché.

## 6. Aislamiento y pruebas

- **Probado** (`test/cuenta_service_test.dart`): credenciales únicas,
  PBKDF2 contra vector estándar, registro/login/logout, recuperación,
  cambio de contraseña, sesión caducada, edición y persistencia de perfil,
  dos cuentas no comparten perfil/sesión/caché, saludos Joan/María/Carlos,
  usuario sin nombre → `Hola`, renombrado inmediato, logout/login no filtra
  nombre anterior, fallback offline con caché de la sesión actual, error sin
  caché → `Hola`.
- **Pendiente/limitación**: las tablas `items`, `outfits` y `valoraciones`
  tienen `propietarioId`, pero los repositorios locales no filtran todavía
  las consultas por propietario. Por tanto, el aislamiento de credenciales y
  perfiles está garantizado y probado, mientras que el aislamiento de filas
  de armario entre dos cuentas en el mismo dispositivo no está completo; en
  un backend con RLS sí debería aplicarse `owner_id = auth.uid()` en todas
  las tablas personales. No se ha conectado ningún backend ni se simula.
- **Backups**: `test/backup_test.dart` verifica exportación/restauración,
  rechazo de ZIP inválidos/versiones futuras/path traversal/duplicados,
  exclusión de la clave API, restauración con fotos, copia mensual
  automática desactivada/activada/una por mes y restaurable en otra base.
