# Informe de rediseño e identificación local

## Qué había

- Un rediseño visual previo (noir cálido + champagne) que dejaba pantallas
  sin terminar: el acceso rápido de Inicio amontonaba cuatro tarjetas en una
  fila, el calendario mostraba el selector de formato en inglés y sin efecto,
  y las pantallas de Avatar, Historial y Estadísticas se abrían sin barra de
  título ni botón de volver.
- La identificación de prendas dependía de un proveedor externo (Ollama,
  LM Studio o una nube con clave). Sin servidor, añadir una foto no
  identificaba nada y la app lo presentaba como si hubiera funcionado.
- No había forma de saber qué modelo se estaba usando, ni su licencia,
  tamaño, hash o rendimiento real.

## Qué hay ahora

- **Motor local real**: CLIP ViT-B/32 (MIT) convertido a ONNX, cuantizado a
  int8 dinámico y empaquetado en el APK. El codificador de texto no viaja:
  las 25 incrustaciones de etiqueta se calculan al exportar el modelo y se
  validan con SHA-256. La foto se procesa en el dispositivo, en NCHW, con
  recorte central 224×224 y normalización CLIP.
- **Estados tipados, sin éxitos falsos**: `AnalisisLocalOk`,
  `AnalisisLocalSinCoincidencia` y `AnalisisLocalError` con motivo
  (`imagenIlegible`, `motorNoDisponible`, `inferenciaFallida`, …). La ficha
  muestra la hipótesis, la confianza, las alternativas y un botón para
  reintentar; la importación marca cada foto como analizada, dudosa o
  fallida. El umbral fiable es 35 % y el mínimo 15 %; por debajo se avisa
  de que hace falta revisar.
- **Ajustes honestos**: modelo, arquitectura, licencia, tamaño, entrada y
  salida, cuantización, SHA-256, estado real del motor, último análisis,
  latencia media y un diagnóstico que ejecuta una inferencia sintética.
  El proveedor externo queda en «Avanzado», cerrado y marcado como no
  automático.
- **Un solo motor de outfits**: se eliminó `motor_recomendacion.dart`, que
  era un duplicado incompleto de `MotorOutfits`, y
  `on_device_ai_manager.dart`, que duplicaba el clasificador con un ciclo de
  vida roto.
- **Rediseño de pantallas**:
  - Inicio: accesos rápidos en rejilla 2×2 con icono, título y subtítulo,
    en lugar de cuatro tarjetas comprimidas.
  - Armario: estado vacío con jerarquía real (círculo champagne, texto
    explicativo y acciones para añadir o importar) y el mismo lenguaje en
    Conjuntos.
  - Calendario: cabecera única con mes en mayúsculas, flechas, selector
    Mes/Semana en español y botón «Hoy» junto al día seleccionado.
  - Avatar: portada con silueta en círculo champagne, texto centrado y
    barra de título con botón de volver.
  - Historial y Estadísticas: ahora se abren como pantallas completas con
    barra de título; antes no había forma de volver en escritorio.
- **Información de compilación**: Ajustes muestra versión, canal, commit,
  rama, fecha, firma y SHA-256 del APK inyectados con `--dart-define`.

## Capturas

Las capturas están hechas sobre la misma app Flutter en Windows de
escritorio (ventana 430×900), porque en el entorno de compilación no hay
dispositivo Android conectado por ADB. Los widgets, tipografías y colores
son los mismos que se empaquetan en el APK.

### Antes / después

| Pantalla | Antes | Después |
| --- | --- | --- |
| Inicio | ![Inicio antes](capturas/antes/01_inicio.png) | ![Inicio después](capturas/despues/01_inicio.png) |
| Armario vacío | ![Armario antes](capturas/antes/02_armario.png) | ![Armario después](capturas/despues/02_armario.png) |
| Calendario | ![Calendario antes](capturas/antes/04_calendario.png) | ![Calendario después](capturas/despues/05_calendario.png) |
| Motor local | ![Motor antes](capturas/antes/06_motor.png) | ![Motor después](capturas/despues/09_motor.png) |

### Resto de pantallas

| Pantalla | Captura |
| --- | --- |
| Añadir prenda | ![Formulario](capturas/despues/03_formulario.png) |
| Conjuntos | ![Conjuntos](capturas/despues/04_conjuntos.png) |
| Perfil | ![Perfil](capturas/despues/06_perfil.png) |
| Avatar | ![Avatar](capturas/despues/07_avatar.png) |
| Preferencias de estilo | ![Estilo](capturas/despues/08_estilo.png) |

## Verificación

- `flutter analyze`: sin incidencias.
- `flutter test`: 139 pruebas correctas, incluidas las de contrato del
  modelo (archivo, hash, etiquetas, metadatos) y la prueba de extremo a
  extremo con fotografías reales.
- Prueba real del clasificador en Windows: mochila → mochila 99,1 %
  (98,4 % recortada), chaqueta de motorista → chaqueta, camisa doblada →
  chaqueta 53,8 % en 251 ms; bytes inválidos → error tipado
  `imagenIlegible`.

## Pendiente y límites

- **No se ha probado en un Android físico**: no hay dispositivo conectado
  por ADB en este entorno. El APK se compila, se firma y se verifica, pero
  la prueba en dispositivo queda pendiente y así se indica en la release.
- La precisión del modelo es 71,7 % top-1 y 85,0 % top-3 sobre 60 fotos
  reales con licencia (detalle en `INFORME-VISION.md`). Sudadera, falda,
  vestido y vaquero son las clases más débiles; la app las muestra como
  hipótesis y nunca rellena la ficha como si fuera un acierto.
- Las capturas «antes» de Avatar y del formulario no existen: la captura
  anterior falló al navegar a esas rutas. No se presentan como si las
  hubiera.
