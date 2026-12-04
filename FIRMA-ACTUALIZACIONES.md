# Firma de la aplicación y actualizaciones sin perder datos

## Cómo funciona

Android conserva los datos de una app (base de datos y fotografías del
armario) al instalar una actualización **solo si**:

1. El APK nuevo tiene el **mismo nombre de paquete** (`es.tevisto.tevisto`), y
2. Está firmado con la **misma clave** que la versión instalada.

## FIRMA ACTIVA (la de los móviles): `tevisto-instalada.keystore`

Las apps instaladas en los móviles están firmadas con el certificado debug
del PC donde se compiló la 0.1.0 (huella SHA-256 `6215D824…`). Ese keystore
está ahora en el proyecto como:

- `android/key/tevisto-instalada.keystore` (alias `androiddebugkey`,
  contraseñas `android`, descritas en `android/key.properties`).

**TODAS las APK de publicación deben firmarse con ella** mientras los
móviles lleven esa firma: así cada versión se instala encima, conservando
todo. Está excluida del repositorio: guarda copia de `android/key/` en
USB o nube privada.

## Reglas de versionado

- Las compilaciones antiguas por arquitectura usaban versionCode
  multiplicado por ABI (1001 arm32, 2001 arm64).
- La instalada ahora es la 0.2.3 con versionCode 3002. Las nuevas llevan
  pubspec `version: X.Y.Z+3003` o superior; **nunca bajar de 3003**.

## Compilar una actualización desde cualquier ordenador

1. Instala Flutter y el SDK de Android (`flutter doctor`).
2. Clona el repositorio y haz `flutter pub get`.
3. Copia la carpeta `android/key/` desde la copia de seguridad.
4. Si se reparó la caché de pub, vuelve a aplicar el parche del plugin
   `onnxruntime` (`compileSdkVersion 33` → `36` en
   `onnxruntime-1.4.1/android/build.gradle`; el proyecto además lo fuerza
   desde `android/build.gradle.kts`).
5. `flutter build apk --release` → `dist\ArmarioInteligente.apk`.
6. Copiar al teléfono y abrir: se instala encima conservando todos los
   datos.

## Historial

- v0.1.0 (mar 2026): APK por arquitectura firmadas con debug del otro PC
  (`6215D824…`, versionCode 1001/2001) — las que estaban instaladas.
- v0.2.1+3000 (dic 2026): primera actualización firmada con
  `tevisto-instalada.keystore` (misma huella) — se instaló correctamente
  encima en los móviles.
- v0.2.2+3001 (dic 2026): clasificador local afinado (recorte central,
  top-20 con umbral 1,5 %, nombres limpios compuestos tipo «Jersey azul
  marino», sin códigos del nombre de archivo).
- v0.2.3+3002 (dic 2026): añadidas al mapa las clases de bolsos y
  accesorios (mochila, bolso, maletín, cartera, paraguas…) — antes una
  mochila se clasificaba como «delantal» — y corregido el detector de
  color para prendas negras (los píxeles oscuros ya no se descartan como
  sombras).
- `tevisto-release.jks` (alias `tevisto`, huella `93194C9B…`) queda como
  alternativa NO activa: usarla exigiría desinstalar una vez en cada
  móvil.
