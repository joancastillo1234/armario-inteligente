# TEVISTO — Informe de calidad de producto profesional

Fecha: 5 de diciembre de 2026 · Versión resultante: **0.2.6+3005**

---

## 1. Estado inicial real (verificado, no asumido)

- `flutter analyze`: **sin incidencias**.
- `flutter test`: **96/96 pruebas** pasando antes de empezar.
- Firma Android intacta (`tevisto-instalada.keystore`, huella `6215D824…`,
  la de los móviles). Compilaciones de ambas plataformas viables.
- Git limpio, 9 commits previos documentando las fases anteriores.

Funcional completo: armario, fichas, importación con IA local + opcional,
motor de outfits, meteorología Open-Meteo, calendario, historial, rotación,
copias de seguridad endurecidas, credenciales en almacenamiento seguro,
migraciones v1→v2, selector cromático completo, búsqueda natural,
duplicados, maleta… (ver INFORME-EVOLUCION.md).

## 2. Problemas encontrados en esta pasada

| Problema | Solución |
|---|---|
| El motor no aprendía del usuario: recomendaba igual siempre | Valoraciones de outfits (Me gusta / No me gusta / Cambié algo) con aprendizaje local explicable y decaimiento temporal |
| Sin perfil de estilo | Perfil de estilo opcional: estilos preferidos, colores favoritos y a evitar, formalidad habitual — integrado en el motor con bonificaciones/penalizaciones moderadas |
| No había gestión de lavandería práctica | Sección Lavandería en Rotación con retorno rápido «Ya está limpia» |
| Estadísticas poco accionables | Añadidas: las más usadas, colores predominantes, además de las existentes |
| Planificar un viaje/semana era manual día a día | «Planificar los próximos 7 días» en Calendario (evita repetir combinaciones entre días) |
| No había forma de preparar un viaje | Maleta inteligente: fechas + tipo de viaje → propuesta con outfits por día, unión deduplicada de prendas, faltantes detectados, guardado en calendario |
| Prendas que al usuario no le gustan seguían saliendo | Marcado «No encaja con mi estilo» (excluida del motor, sigue en el armario) y «Favorita» (bonificada) |

## 3. Cambios realizados (BLOQUE C — Inteligente)

### Aprendizaje mediante feedback (local y explicable)
- Nueva tabla `valoraciones` (fecha, ids del conjunto, tipo).
- El motor recibe combinaciones **gustadas** (+18) y **rechazadas** (−35)
  dentro de una ventana de 2× los días de no-repetición.
- La explicación del outfit muestra la razón real («Evito una combinación
  parecida a otra que rechazaste», «Parecida a una combinación que te
  gustó»).
- Ninguna valoración individual desconfigura el motor: son ajustes de
  puntuación acotados, nunca exclusiones totales (salvo el rechazo, que
  empuja a alternativas).

### Perfil de estilo
- Nueva clase `PerfilEstilo` (serializable en ajustes): estilos
  preferidos, colores favoritos y a evitar, formalidad habitual.
- Efecto en el motor: favoritos +5 por prenda, evitados −15, estilos
  preferidos +6, favoritas +12; la formalidad objetivo mezcla la ocasión
  con el nivel habitual.
- UI nueva en Ajustes con chips, selector cromático y slider.

### Explicaciones reales
Las explicaciones salen de los factores de puntuación de la combinación
elegida (rotación, formalidad, temporada, colores, perfil, valoraciones).
No se generan textos que no correspondan a un factor real.

## 4. Funcionalidades nuevas (BLOQUE D)

### Lavandería (Rotación)
Lista de prendas «Lavándose» con botón «Ya está limpia» que las devuelve a
disponibles. Sin sistema de tareas complejo: un retorno rápido.

### Estadísticas ampliadas (Rotación)
«Las que más usas» (detección de concentración de uso) y «Colores
predominantes» (agrupación por tonos parecidos con conteos). Sin métricas
inventadas.

### Planificador semanal (Calendario)
«Planificar los próximos 7 días»: crea outfits planificados usando la
previsión meteorológica de cada día (o la estación) y evitando repetir
combinaciones entre días. Días ya ocupados se saltan. Editable después.

### Maleta inteligente (nueva pantalla, acceso en Inicio)
- Entradas: fechas, tipo de viaje (Casual/Trabajo/Playa/Evento formal).
- El generador reutiliza el motor día a día (combinabilidad garantizada),
  une y deduplica prendas, detecta faltantes (cobertura por rol, nº
  recomendado de partes inferiores/calzado según duración).
- Sin previsiones inventadas: si no hay datos meteorológicos lo explica y
  usa la estación.
- Marcar prendas como metidas (tachado) y «Guardar en el calendario»
  (crea los planificados del viaje).

## 5. Mejoras visuales
Ya incluidas en 0.2.2–0.2.4 (tipografía Outfit+Inter, tarjetas tipo
revista, saludo, pastillas de estado) más la coherencia de tema en las
pantallas nuevas (Maleta usa los mismos componentes del sistema).

## 6. Rendimiento
Sin regresiones: 96→106 pruebas en verde, compilaciones correctas. El
recorte clasificado de la prenda añade un decode extra solo en el análisis
(fuera del hilo principal), imperceptible.

## 7. Cambios arquitectónicos
- Esquema de base de datos **v3** (aditivo): `favorita`, `en_descarte`,
  tabla `valoraciones`. Migración probada desde bases v1 y v2 reales
  simuladas.
- `PerfilEstilo` (domain) persistido en ajustes; `MotorOutfits` acepta
  perfil y valoraciones como parámetros opcionales (compatibilidad total
  con llamadas existentes).

## 8. Pruebas ejecutadas y resultados (reales)

| Comando | Resultado |
|---|---|
| `flutter analyze` | **No issues found!** |
| `flutter test` | **106/106** (nuevas: aprendizaje del motor 8, maleta 6, migración v3 ampliada) |
| `dart run build_runner build --delete-conflicting-outputs` | OK (esquema v3) |
| `flutter build apk --release` | OK (ver sección 9) |
| `flutter build windows --release` | OK (ver sección 10) |

Pruebas nuevas destacables: combinación rechazada evitada; combinación
gustada repetida; favorita priorizada; colores evitados/favoritos
respetados; prendas en descarte nunca recomendadas; perfil serializable;
maleta cubre todos los días; deduplicación de la unión; faltantes
detectados; formalidad por tipo de viaje; sin meteo no se inventa; v1→v3
conserva datos.

## 9. Compilación Android

- `dist\ArmarioInteligente.apk` · versionName 0.2.6 · versionCode 3005.
- Firma verificada con apksigner: `6215D824…` (la de los móviles):
  instalación directa encima, sin desinstalar ni perder datos.

## 10. Compilación Windows

- `build\windows\x64\runner\Release\` (tevisto.exe + DLLs + modelo local).
- Compilación verificada tras los cambios.

## 11. Limitaciones pendientes

1. El clasificador local sigue siendo ImageNet «sencillito»: acierta bien
   en fotos claras de prenda; en casos ambiguos ofrece hipótesis y queda
   editable. 100 % automático no existe (ni para humanos).
2. El planificador semanal usa la previsión de Open-Meteo (7 días); más
   allá de eso, referencia estacional (explicado en la app).
3. La maleta no persiste el estado «metida» entre sesiones (es una
   propuesta puntual; el resultado puede guardarse en el calendario).

## 12. Riesgos conocidos
- Ninguna operación destructiva en esta pasada; migración v3 aditiva y
  probada.
- `android/key/` sigue excluido del repositorio: conservar su copia de
  seguridad es imprescindible para futuras actualizaciones.

## 13. Instalación y actualización
- Android: copiar `dist\ArmarioInteligente.apk` al teléfono y abrir. Se
  actualiza encima conservando todos los datos.
- Windows: copiar la carpeta `Release\` completa y ejecutar
  `tevisto.exe`. Los datos persisten en el perfil de usuario.
- Copias de seguridad: Ajustes → Copia de seguridad (sin secretos, con
  fotos).

---

*Todo lo listado como ejecutado se ha ejecutado realmente en este equipo.
Lo marcado como «compilado» ha pasado los comandos de build indicados.*
