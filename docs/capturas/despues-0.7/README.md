# Capturas de TEVISTO 0.7.0+3013

Capturas tomadas en el emulador `tevisto_api35` (Android 15 / API 35,
x86_64) a **430 × 900 px**, densidad 176 (390 dp), el mismo formato que las
capturas de 0.6.0.

## Sobre los datos de las capturas

- El emulador se sembró con **12 prendas y 3 conjuntos de demostración**
  para revisar las pantallas con contenido. Esos datos viven **solo en la
  base de datos del emulador de pruebas**: no están en el APK, no se crean
  al instalar y no tocan la base de datos de ningún móvil.
- Las imágenes de esas prendas de demostración son fotografías de muestra
  del banco de pruebas local; algunas son deliberadamente ruidosas porque
  ese banco incluye casos difíciles. No representan el armario de nadie.
- La foto del avatar usada en el emulador es una **ilustración antigua de
  dominio público (CC0)** descargada solo para probar la subida desde la
  galería. No es una foto real de una persona ni viaja dentro del APK.
- Las medidas del avatar (altura 178 cm, pecho 100 cm, cintura 84 cm) se
  escribieron a mano en el emulador para probar la comparación de tallas.
  En la ficha aparecen marcadas como **«Medida tuya»**; las no registradas
  aparecen como «Aproximada».
- En el emulador x86_64 no carga `libonnxruntime.so`, así que la pose de la
  foto no se pudo detectar: las capturas muestran «Colocación aproximada
  (sin pose)» y las superposiciones usan proporciones estándar. Es el
  comportamiento honesto previsto cuando no hay pose.

## Archivos

| Archivo | Pantalla |
| --- | --- |
| `01_inicio.png` | Inicio con saludo, outfit del día y resumen |
| `02_perfil.png` | Perfil con «Mi avatar» y «Probador» |
| `03_avatar_foto_real.png` | Mi avatar: aviso de medidas aproximadas, selector de ángulos (Frontal / + Lado / + Espalda) y foto real del cuerpo |
| `04_avatar_medidas.png` | Medidas marcadas como «Medida tuya» o «Aproximada», talla superior y confianza explicada |
| `05_probador_mi_conjunto.png` | Probador > Mi conjunto: prendas superpuestas sobre la foto real del cuerpo, con aviso de estimación |
| `06_probador_prenda_online.png` | Probador > Prenda online: carga de una foto o captura de la prenda |
| `07_probador_talla_S.png` | Prenda online con talla S: borde rojo y distintivo «S · Muy ajustada» |
| `08_probador_resultado_S.png` | Resultado de talla S: explicación de los centímetros que faltan, tabla estándar, talla recomendada L y confianza |
| `09_probador_talla_XL.png` | La misma prenda con talla XL: se ve más ancha, borde ámbar y distintivo «XL · Holgada» |
| `10_probador_resultado_XL.png` | Resultado de talla XL: explicación de la holgura y tabla estándar estimada |
