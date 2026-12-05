# TEVISTO — Informe de rediseño visual (0.3.0)

Fecha: 5 de diciembre de 2026 · Versiones: 0.2.6+3005 (antes) → 0.3.0+3006 (después)

---

## 1. Estado visual inicial

- Paleta azul índigo genérica (`#3D5AFE`) idéntica a miles de apps Material.
- Tipografía Outfit+Inter correcta pero sin voz editorial en titulares.
- Pantallas Rotación/Calendario/Historial/Ajustes con estilo por defecto.
- Tarjetas de outfit como lista plana de chips.
- Saludo con emoji, metadatos con punto medio, cabeceras planas.
- Windows reutilizando la rejilla de móvil (punto de ruptura único en 900).

## 2. Problemas encontrados (auditoría)

| Gravedad | Problema |
|---|---|
| Alta | Identidad de color genérica (azul IA por defecto) |
| Alta | Titulares sin personalidad tipográfica |
| Alta | La recomendación diaria no era protagonista |
| Media | Punto de ruptura único 900 (fuera del estándar M3 600/840) |
| Media | Rail sin jerarquía tipográfica propia |
| Media | Sin marcador de favorita en las tarjetas |
| Media | Outfit presentado como chips en lugar de fotografías editoriales |
| Baja | Sin háptica en selecciones |
| Baja | Sin tokens de espaciado/radios centralizados |

## 3. Dirección artística elegida

**«Editorial de moda»** — Minimalismo suizo con fotografía protagonista:

- **Color de marca**: rosa moda profundo `#BE185D` (primario), oro
  `#B45309` como único acento (favoritas e IA), papel rosado casi blanco
  `#FCF7F9`, superficie blanca, tinta `#0F172A`.
- **Tipografía en tres voces**: Playfair Display (titulares editoriales),
  Outfit (interfaz), Inter (cuerpo). Todas locales, sin descargas.
- **La fotografía manda**: las tarjetas son ventanas a la prenda; el
  texto vive sobre degradados controlados.
- **Un solo lugar audaz**: la recomendación del día es el héroe; el resto
  se mantiene disciplinado.
- Modo oscuro integrado con carbón cálido (`#171216`) en lugar de gris
  azulado.

Dirección verificada con la base de datos de estilos/paletas de
ui-ux-pro-max (Minimalismo suizo + paleta «Fashion rose + gold» + pareja
tipográfica editorial) y contrastada con los anti-patrones de
frontend-design (nada de cremas+serif+terracota por defecto, nada de
tarjetas idénticas con sombra única, nada de emojis ni flechas «→»).

## 4. Sistema de diseño implementado

- `AppTokens` (ThemeExtension con `lerp`): radios (tarjeta 16/22, botón 12,
  campo 12, chip 9, diálogo 20, píldora 20), espaciado (4/8/16/24/32),
  ancho máximo de contenido (720). Accesibles vía `context.tokens`.
- `ColorScheme.fromSeed(#BE185D)` con papel y superficies ajustadas por
  modo; componentes (tarjetas, botones, campos, chips, navegación,
  sliders, diálogos, tooltips) tematizados a nivel ThemeData.
- Jerarquía tipográfica completa: display/headline en Playfair, title en
  Outfit, body/label en Inter.

## 5-8. Skills: matriz de estados

| Skill | Procedencia | Función | Instalada | Cargada | Aplicada | Verificada en resultado |
|---|---|---|---|---|---|---|
| frontend-design | anthropics/skills | Dirección artística, anti-plantilla | ✅ npx skills add | ✅ SKILL.md leído | ✅ dirección editorial, anti-tells (sin emoji, sin metadatos con puntos medios, boldness en el héroe) | ✅ Inicio/TarjetaOutfit |
| ui-ux-pro-max | nextlevelbuilder | Base de estilos/paletas/tipografías + checklist | ✅ npx skills add | ✅ SKILL.md + ejecución de `--design-system` | ✅ paleta rosa+oro, tipografía Playfair/Inter, prioridades UX (contraste, táctil 48dp) | ✅ tema + ajustes |
| flutter-ui-craft | vgonpa/mobile-dev-agency (find-skills, 16 instalaciones) | M3 + ThemeExtension + breakpoints M3 + háptica + Semantics | ✅ npx skills add | ✅ SKILL.md leído | ✅ AppTokens con lerp, breakpoints 600/840, háptica de selección | ✅ tema + armario |
| find-skills | vercel-labs/skills | Descubrimiento | ✅ (ya presente en el entorno) | ✅ búsqueda «Flutter theming accessibility animations» | ✅ selección de flutter-ui-craft | ✅ instalada y aplicada |
| flutter-build-responsive-layout | dart/flutter (ya presente) | Layouts adaptables | ✅ (preinstalada) | — | Referida (breakpoints, LayoutBuilder) | ✅ root_shell |
| flutter-fix-layout-issues | dart/flutter (ya presente) | Overflows | ✅ (preinstalada) | — | De reserva; sin overflows detectados en las pruebas | — |
| flutter-animating-apps / theming / accessibility / testing (lote del enunciado) | flutter/agent-plugins | — | ❌ No instalada | — | — | El repo no expone esos nombres de skill (el comando falló); cubierto con flutter-ui-craft (theming+animaciones+accesibilidad en un solo paquete) y las skills ya presentes |
| flutter-add-widget-test / flutter-testing-apps | (enunciado) | — | ❌ No instaladas | — | — | Ya existían pruebas de widgets de la app (app_test); se mantuvieron en verde |

Búsquedas find-skills ejecutadas: «Flutter theming accessibility
animations» → resultados evaluados (flutter-ui-craft 16 instalaciones,
flutter-ui-practices 3, ui-craft 1.9K, saas-ui-master 144). Seleccionada
solo **flutter-ui-craft** por pertinencia Flutter concreta (theming con
ThemeExtension + háptica + Semantics); descartadas las demás por ser
genéricas de web/SaaS o tener trazas mínimas.

## 9. Pantallas rediseñadas

- **Tema global** (`app_theme.dart`): nuevo por completo.
- **Navegación** (`root_shell.dart`): breakpoints M3, rail con tipografía
  propia.
- **Inicio** (`home_screen.dart`): cabecera editorial (fecha como
  etiqueta rosa + saludo en Playfair), «Outfit de hoy» como titular
  hero, acciones y accesos con la nueva identidad.
- **TarjetaOutfit** (`tarjeta_outfit.dart`): reconstruida como pieza
  editorial — fotografías grandes con degradado y categoría firmada,
  lista de prendas con puntos de color, explicaciones del motor en bloque
  aparte.
- **PrendaCard** (`prenda_card.dart`): radios por tokens, marcador de
  favorita en oro junto al punto de color.
- **Armario** (`armario_screen.dart`): háptica en todos los filtros.
- **Ficha** (`item_form_screen.dart`): favorita y «No encaja con mi
  estilo» como interruptores en la sección Estado (v0.2.6) + herencia del
  nuevo tema.
- **Ajustes**: sección Perfil de estilo (v0.2.6) + herencia del tema
  (tarjetas, sliders, diálogos).
- **Diálogos** (`dialogo_paleta.dart` y resto): radios y colores por el
  tema global.

## 10. Archivos modificados

`pubspec.yaml` (Playfair Display + versión), `lib/core/theme/app_theme.dart`
(reescrito), `lib/ui/screens/root_shell.dart`, `lib/ui/screens/home_screen.dart`,
`lib/ui/widgets/tarjeta_outfit.dart` (reescrito), `lib/ui/widgets/prenda_card.dart`,
`lib/ui/screens/armario_screen.dart`, más los ya listados en informes previos.

## 11. Comparativa visual

- Antes: `build\capturas\antes_inicio.png` (0.2.6, azul genérico,
  capturada real de la app Windows maximizada).
- Después: `build\capturas\despues_inicio.png` (0.3.0, identidad rosa
  moda + Playfair, capturada real).

## 12. Pruebas ejecutadas

`flutter analyze` limpio · `flutter test` 110/110 · compilaciones
Android/Windows verificadas (sección 13-14). Las pruebas de widgets
existentes (arranque y navegación) siguen en verde con el nuevo tema.

## 13. Resultados Android

APK `dist\ArmarioInteligente.apk` 0.3.0+3006, 104,3 MB, firma
`6215D824…` verificada con apksigner (instalación directa encima).

## 14. Resultados Windows

`build\windows\x64\runner\Release\` — compilada y ejecutada para las
capturas.

## 15. Pendientes

- Capturas de Android no posibles en este entorno (sin emulador ni
  dispositivo conectado); el diseño es idéntico por tema compartido.
- Widgetbook (catálogo de componentes) queda como mejora futura; el
  sistema de tokens ya lo soporta.
