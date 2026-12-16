# Armario Inteligente (TEVISTO)

Asesor de vestuario personal con IA: gestiona tu armario (hasta 1.000 prendas),
elige cada día qué ponerte según la meteorología de tu localidad y rota todo tu
inventario sin repetir combinaciones innecesarias.

Funciona en **Android** y en **Windows** con la misma base de código (Flutter).

---

## Características

- **Inicio**: meteorología real (Open-Meteo, sin clave API) y outfit
  recomendado del día con fotografías, botón «Me pongo esto», «Otra
  combinación», selector de ocasión (normal / formal / paseo / deporte) y
  marcado rápido de prendas en uso, lavándose o no disponibles.
- **Armario**: cuadrícula con búsqueda, filtros por categoría, temporada y
  disponibilidad. Ficha completa: foto, categoría, subcategoría, colores
  (principal y secundarios), estaciones múltiples, rango de temperaturas,
  estilo, formalidad, material, disponibilidad, fecha de alta y estadísticas
  de uso.
- **Importación por lotes**: elige varias fotografías (galería en Android,
  carpeta en Windows, cámara en el teléfono). Se optimizan automáticamente
  (máx. 1024 px, JPEG calidad 85 + miniatura 256 px) y se detecta el color
  principal sin conexión.
- **Identificación local en el dispositivo**: clasificador CLIP ViT-B/32
  cuantizado en ONNX, con 50 etiquetas de prenda y dos pasadas de refuerzo
  cuando hay duda (p. ej. chaqueta de cuero / de moto / bomber). Sin conexión
  y sin enviar fotos a ningún servidor. También admite un proveedor externo
  opcional (OpenAI, Azure, Ollama local…), cuya clave se guarda solo en este
  dispositivo. Si no hay confianza suficiente, la app no inventa la categoría.
- **Avatar real por usuario**: tu cuerpo es una fotografía tuya (frontal, de
  lado y de espalda), no un maniquí. Las medidas las escribes tú con cinta
  métrica y tienen prioridad; la estimación desde foto es solo orientativa y
  se etiqueta como tal. Incluye un aviso visible de que ninguna medida es
  100 % precisa. Si no subes foto, se muestra una silueta proporcionada.
  Todo se guarda solo en el dispositivo (base de datos v5, carpeta `avatar/`).
- **Probador**: pruébate un conjunto guardado sobre tu foto real o una prenda
  de una tienda online (enlace con imagen Open Graph o foto/captura propia)
  con una talla concreta. Compara tus medidas con la talla estándar o con las
  medidas reales de la prenda y muestra si te quedará muy ajustada, bien o
  demasiado grande, con borde y escala visibles. Es una simulación 2D
  orientativa, no un render fotorrealista.
- **Motor de outfits local** (sin depender de IA): reglas + puntuación que
  tienen en cuenta temperatura, lluvia, viento, estación, color, estilo,
  formalidad, disponibilidad y rotación.
- **Rotación inteligente**: favorece prendas sin estrenar y con muchos días
  sin usar; no repite un outfit completo durante el periodo configurado
  (por defecto 60 días) y, si no hay alternativa, lo explica.
- **Historial y calendario**: qué te pusiste cada día, outfits planificados
  para fechas futuras y condiciones meteorológicas de cada día.
- **Rotación del armario**: % de prendas usadas, sin estrenar, menos usadas,
  outfits distintos, con filtros por categoría y temporada.
- **Copias de seguridad**: exportar/importar todo (fichas, outfits, ajustes y
  fotografías) en un ZIP, válido para pasar el inventario entre Windows y
  Android.
- **Privacidad**: todo local salvo la previsión del tiempo y las fotos que tú
  decidas enviar a la IA. Telemetría de Flutter/Dart desactivada.

---

## Estructura del proyecto

```
lib/
├── main.dart                     # Arranque + formato de fechas en español
├── app.dart                      # Tema, localización y navegación
├── core/
│   ├── theme/app_theme.dart      # Material 3
│   └── utils/colores.dart        # Hex ↔ Color, HSL, armonía de colores
├── domain/
│   ├── models/enums.dart         # Categorías, estaciones, estilos, ocasiones…
│   └── outfit/motor_outfits.dart # Motor de reglas y puntuación
├── data/
│   ├── database/                 # Drift (SQLite): tablas y conexión
│   ├── repositories/             # Acceso a datos (prendas, outfits, ajustes)
│   └── services/                 # Imágenes, IA, meteorología, copias
├── providers/                    # Riverpod: estado y dependencias
└── ui/
    ├── screens/                  # Inicio, Armario, Importar, Historial,
    │                             # Calendario, Rotación, Ajustes, Ficha
    └── widgets/                  # Tarjetas y componentes reutilizables
```

Base de datos local: `%APPDATA%\...\tevisto.db` en Windows y carpeta de datos
de la app en Android. Fotografías optimizadas en la subcarpeta `fotos`.

---

## Comandos para trabajar

Abre una terminal **nueva** (para que el PATH actualizado esté disponible) o
usa VS Code:

```powershell
# Comprobar el entorno
flutter doctor

# Ejecutar en modo desarrollo (elige dispositivo cuando lo pida)
flutter devices
flutter run

# Ejecutar en el emulador Android creado (Tevisto_Pixel7)
flutter emulators --launch Tevisto_Pixel7
flutter run

# Análisis estático y pruebas
flutter analyze
flutter test

# Regenerar el código de la base de datos (tras cambiar las tablas)
dart run build_runner build --delete-conflicting-outputs

# Compilar el APK instalable (Android)
flutter build apk --release
# Resultado: build\app\outputs\flutter-apk\app-release.apk

# Compilar la aplicación de Windows
flutter build windows --release
# Resultado: build\windows\x64\runner\Release\ (carpeta completa)
```

### Firma y actualizaciones (importante)

Los APK de publicación se firman con la keystore propia del proyecto
(`android/key/`, **no incluida en Git**). Gracias a eso, instalar un APK
nuevo encima del actual **conserva todos los datos del móvil**. Para compilar
desde otro ordenador, lee **[FIRMA-ACTUALIZACIONES.md](FIRMA-ACTUALIZACIONES.md)**:
necesitarás copiar la carpeta `android/key/` desde tu copia de seguridad.

### Instalar el APK en un teléfono Android

1. Copia `dist\ArmarioInteligente.apk` al teléfono (cable USB, correo…).
2. Ábrelo desde el teléfono y acepta «Instalar de origen desconocido» si te
   lo pide (es tu propia app).

También puedes instalarlo en el emulador desde el PC:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r dist\ArmarioInteligente.apk
```

---

## Primeros pasos con la app

1. **Importa fotografías** (Inicio → Importar, o Armario → icono de fotos).
   Se optimizan solas; revisa la categoría sugerida de cada prenda y guarda.
2. **Ajustes → Ubicación**: busca tu localidad para la meteorología.
3. **Inicio → Outfit de hoy**: elige la ocasión y acepta el conjunto o pide
   otro. Puedes marcar prendas «en uso / lavándose / no disponibles» con el
   botón de la esquina.
4. **Ajustes → Copia de seguridad**: exporta de vez en cuando; el ZIP sirve
   también para pasar el armario a otro dispositivo.

### Activar la IA (opcional)

Ajustes → Identificación con IA → activar → introduce punto de acceso,
modelo y tu clave API (solo se guarda en tu dispositivo). Ejemplo con OpenAI:
endpoint `https://api.openai.com/v1/chat/completions`, modelo `gpt-4o-mini`.
La app funciona perfectamente sin IA.

---

## Notas técnicas

- Flutter 3.50 (Dart 3.14), Material 3, Riverpod, Drift/SQLite,
  Open-Meteo, table_calendar, file_picker, image, archive.
- El motor de outfits es local y determinista salvo el desempate entre
  combinaciones casi iguales (para dar variedad).
- La meteorología se guarda en caché: sin conexión se muestra la última
  previsión indicando claramente que no está actualizada.
- Para compilar la versión de Windows hace falta **Visual Studio Build Tools
  con la carga de trabajo «Desarrollo para escritorio con C++»**:
  doble clic en `instalar-build-tools.cmd` (en la raíz del proyecto).
