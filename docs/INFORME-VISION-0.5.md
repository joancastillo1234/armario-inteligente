# Informe de visión local v0.5 (taxonomía ampliada)

Generado por `tool/vision/expandir_etiquetas.py` sobre el mismo banco de 60
fotografías con licencia de `test/datos/commons/manifiesto.json`. El codificador
de imagen (ONNX int8 embarcado) no cambia: solo se regeneraron las
incrustaciones de texto con la taxonomía ampliada.

## Modelo embarcado

| Dato | Valor |
| --- | --- |
| Archivo | `assets/models/clip_prendas.onnx` (sin cambios) |
| Etiquetas | 49 (antes 25): genéricas + subcategorías finas |
| Clases finas nuevas | camisa de vestir/oxford/cuadros/lino, jerseys de cuello redondo/pico/vuelto, cárdigan, sudadera con capucha, americana, bomber, vaquera, cuero, abrigo de paño, gabardina, parka, plumífero, pantalón chino/vestir, zapatos de vestir, mocasines, gorro de lana… |
| Preprocesado | igual (lado corto → 224, recorte central, NCHW) |

## Métricas globales (int8 embarcado, 60 imágenes)

| Métrica | 0.4.0 (25 etiquetas) | 0.5.0 (49 etiquetas) |
| --- | ---: | ---: |
| Top-1 categoría | 71.7% | **80.0%** |
| Top-3 categoría | 85.0% | 83.3% |
| Top-1 subcategoría fina | — | 71.7% |
| Top-3 subcategoría fina | — | 80.0% |
| Confianza media del Top-1 | — | 0.64 (min 0.09, máx 1.00) |

La ampliación **sube la precisión de categoría** (71.7 → 80.0). El top-3 de
categoría baja ligeramente porque el reparto de probabilidad se reparte entre
las nuevas subcategorías de la misma prenda: para el usuario eso se mitiga
mostrando siempre las alternativas (la segunda hipótesis suele ser la misma
prenda genérica).

## Clases débiles (se mantienen, con aviso en la UI)

Las mismas de 0.4.0 siguen siendo difíciles para CLIP ViT-B/32 int8:

- **sudadera**: 1/3 (se confunde con bermuda y abrigo en fotos de felpa).
- **vaquero**: 0/3 (los vaqueros se confunden con chaqueta vaquera, chino o
  zapatillas; las tres fotos son planas y sin piernas claras).
- **falda/vestido**: ~1/3 cada uno.

La interfaz no las trata como certeza: muestra la confianza, el margen frente
a la segunda hipótesis y las alternativas para corregir con un toque. La
subcategoría solo entra en el nombre automático cuando la detección es fiable
(confianza ≥ 0.35 **y** margen ≥ 0.05).

## Confusiones más frecuentes (v0.5)

| Esperado | Predicho | Veces |
| --- | --- | ---: |
| jersey | plumífero | 1 |
| sudadera | bermuda / abrigo | 2 |
| pantalón | falda | 1 |
| vaqueros | chaqueta vaquera / zapatillas / chino | 3 |
| vestido | mochila | 1 |
| falda | bufanda / vestido | 2 |
| zapatillas | zapatos de vestir | 1 |
| botas | sandalias | 1 |

## Cómo se mitiga en producto

1. **CLIP solo sobre el recorte** de la prenda (segmentación por color de
   fondo + relleno desde bordes), nunca sobre la foto entera.
2. **Alternativas siempre visibles**: hasta 3 hipótesis con probabilidad para
   corregir con un toque.
3. **Margen**: una probabilidad alta pero empatada con otra etiqueta no se
   considera detección fiable (`AnalisisLocalOk.fiable`).
4. **Nombre automático conservador**: subcategoría solo si fiable; color solo
   si la paleta lo presenta con presencia y confianza; nunca «Imagen 123»,
   «Prenda», hashes ni el nombre del archivo; nunca sobreescribe un nombre
   escrito a mano; botón «Regenerar nombre».
5. **Clases sin categoría propia en TEVISTO** (falda, vestido, mochila, bolso)
   se agrupan en `otrosComplementos` y se avisan para clasificación manual.
