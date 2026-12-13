# Informe de visi├│n local (CLIP ViT-B/32)

Generado por `tool/vision/informe_final.py` a partir de `tool/vision/informe_clip.json`. Todas las cifras son reproducibles con las 60 fotograf├¡as con licencia de `test/datos/commons/`.

## Modelo embarcado

| Dato | Valor |
| --- | --- |
| Archivo | `assets/models/clip_prendas.onnx` |
| Tama├▒o | 88,548,867 bytes |
| SHA-256 | `003af4cd4ccddb99d9bf382a93a72b70aae8b23ca78d3a53d9ec1e4dc4f97888` |
| Arquitectura | CLIP ViT-B/32 |
| Licencia | MIT |
| Etiquetas | 25 |
| Preprocesado | redimensionar lado corto a 224, recorte central 224├ù224, media/desviaci├│n CLIP, NCHW |
| Cuantizaci├│n | int8 din├ímica (QUInt8, sin per-channel) |

## Conjunto de prueba

60 fotograf├¡as reales de Wikimedia Commons con licencia CC0, CC BY o CC BY-SA (autor├¡a y URL en `test/datos/commons/manifiesto.json`). 18 clases; 3 fotos por clase salvo chaqueta (9), para cubrir cuero, denim y plumas.

## M├®tricas globales (int8 embarcado)

| M├®trica | Resultado |
| --- | --- |
| Top-1 | 43/60 = 71.7% |
| Top-3 | 51/60 = 85.0% |
| Precisi├│n macro | 84.7% |
| Recuerdo macro | 69.8% |
| F1 macro | 73.2% |

## Por clase

| Clase | Soporte | Aciertos | Precisi├│n | Recuerdo | F1 |
| --- | ---: | ---: | ---: | ---: | ---: |
| bolso | 3 | 2 | 100% | 67% | 80% |
| botas | 3 | 2 | 100% | 67% | 80% |
| bufanda | 3 | 2 | 67% | 67% | 67% |
| camisa | 3 | 3 | 60% | 100% | 75% |
| camiseta | 3 | 3 | 100% | 100% | 100% |
| chaqueta | 9 | 8 | 89% | 89% | 89% |
| falda | 3 | 1 | 33% | 33% | 33% |
| gafas | 3 | 1 | 100% | 33% | 50% |
| gorra | 3 | 3 | 75% | 100% | 86% |
| guantes | 3 | 3 | 100% | 100% | 100% |
| jersey | 3 | 2 | 100% | 67% | 80% |
| mochila | 3 | 3 | 100% | 100% | 100% |
| pantal├│n | 3 | 2 | 50% | 67% | 57% |
| reloj | 3 | 2 | 100% | 67% | 80% |
| sudadera | 3 | 1 | 100% | 33% | 50% |
| vaquero | 3 | 1 | 100% | 33% | 50% |
| vestido | 3 | 1 | 50% | 33% | 40% |
| zapatillas | 3 | 3 | 100% | 100% | 100% |

## Confusiones m├ís frecuentes

| Esperado | Predicho | Veces |
| --- | --- | ---: |
| chaqueta | camisa | 1 |
| jersey | chaqueta | 1 |
| sudadera | bermuda | 1 |
| sudadera | abrigo | 1 |
| pantal├│n | falda | 1 |
| vaquero | sandalias | 1 |
| vaquero | pantal├│n | 1 |
| vestido | ropa deportiva | 1 |
| vestido | polo | 1 |
| falda | bufanda | 1 |

## L├¡mites conocidos

- Las prendas de cuerpo completo (vestido, falda) y las sudaderas sin capucha se confunden con categor├¡as cercanas; la app las presenta como hip├│tesis con alternativas, nunca como un hecho.
- Los accesorios peque├▒os (gafas, reloj) dependen mucho del encuadre: en la app se recomienda una foto centrada y con fondo limpio.
- TEVISTO no tiene categor├¡a propia de vestido ni falda: ambas se guardan como ┬½otros complementos┬╗ para no inventar taxonom├¡a.
- El codificador de texto no viaja en el APK: las 25 incrustaciones de etiqueta se calculan al exportar el modelo y se validan con suma de comprobaci├│n.

## Latencia

Medici├│n real en la prueba de integraci├│n de Dart (Windows x64, inferencia en isolate): 210ÔÇô251 ms por fotograf├¡a, incluida la decodificaci├│n y el preprocesado. En Android no se ha podido medir todav├¡a porque no hay un dispositivo conectado por ADB en el entorno de compilaci├│n; el motor es el mismo ONNX Runtime y la app muestra la latencia real de cada an├ílisis en Ajustes.
