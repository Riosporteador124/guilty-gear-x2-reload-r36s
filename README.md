<h1 align="center">Guilty Gear X2 #Reload</h1>
<p align="center"><strong>Port por Dani · R36S</strong><br>PC · 60 FPS</p>
<p align="center">
  <a href="https://github.com/Riosporteador124/guilty-gear-x2-reload-r36s/releases/tag/r36s-2026-12-23"><img src="guilty-gear-x2-reload.webp" width="760" alt="Guilty Gear X2 #Reload · Dani"></a>
</p>
<p align="center">
  <a href="https://github.com/Riosporteador124/guilty-gear-x2-reload-r36s/releases/download/r36s-2026-12-23/guilty-gear-x2-reload-r36s.zip"><img src="https://img.shields.io/badge/Descargar_port-ZIP-c81f35?style=for-the-badge" alt="Descargar port en ZIP"></a>
  <a href="https://riosporteador124.github.io/ports-by-dani/#ports"><img src="https://img.shields.io/badge/Ports_by_Dani-Catálogo-24292f?style=for-the-badge" alt="Catálogo de Ports by Dani"></a>
</p>
<p align="center"><a href="#instalación">Instalación</a> · <a href="#controles">Controles</a> · <a href="#si-no-arranca">Ayuda</a> · <a href="https://github.com/Riosporteador124/guilty-gear-x2-reload-r36s/releases/tag/r36s-2026-12-23">Ver release</a></p>

**Sistemas compatibles según Dani** · dArkOSClone · ArkOSClone · dArkOSRE · dArkOSEN · DavOS

[SHA-256](SHA256SUMS.txt)

> **Copia original** · Necesitas tu propia copia original del juego de PC. El port utiliza los archivos directamente. El ZIP del port no incluye el juego.

Adquiere el juego en [Steam](https://store.steampowered.com/app/314030/Guilty_Gear_X2_Reload/?l=spanish).

**Versión requerida** · Windows de 32 bits · ZOO Digital Publishing

**Probado por Dani en dArkOSRE, dArkOSClone, dArkOSEN y ArkOSClone.**

**Rendimiento en R36S** · 60 FPS estables en combate según Dani, con mediciones entre 58 y 61 FPS.

## Código del port

[Explorar el código en GitHub](src/) · [Guilty Gear X2 Reload.sh](src/Guilty%20Gear%20X2%20Reload.sh)

El lanzador localiza los archivos del juego y configura el arranque. Los scripts de compatibilidad preparan los gráficos, la memoria y las bibliotecas.

- [memory-session.sh](src/ggx2reload/compat/memory-session.sh)
- [native-graphics.sh](src/ggx2reload/compat/native-graphics.sh)
- [portcompat.sh](src/ggx2reload/compat/portcompat.sh)
- [portlibs.sh](src/ggx2reload/compat/portlibs.sh)

La carpeta `src/` reúne los archivos de código disponibles en el paquete de distribución. Es una publicación parcial. Faltan componentes para recompilar el port completo desde cero. Para jugar, descarga el ZIP de [Releases](https://github.com/Riosporteador124/guilty-gear-x2-reload-r36s/releases/latest) y usa tu propia copia del juego.

## Instalación

1. Extrae guilty-gear-x2-reload-r36s.zip en ports/ de la microSD. Deja Guilty Gear X2 Reload.sh junto a la carpeta ggx2reload/.
2. Copia la instalación de PC en ports/ggx2reload/gamedata/. Incluye ggx2.exe (1 818 624 bytes), los siete archivos cddata00.bin a cddata06.bin y music/22k/ con 01.ogg a 42.ogg.
3. Abre Guilty Gear X2 Reload desde Ports. El lanzador comprueba el ejecutable y los tamaños. Pulsa Start y luego A para entrar en Arcade.

## Controles

- Cruceta o stick izquierdo · movimiento
- A · patada (K) / B · Slash (S)
- X · Heavy Slash (HS) / Y · puñetazo (P)
- L1 · provocación / R1 · Dust (D)
- L2 y R2 · teclas 9 y 7 respectivamente
- R3 · mostrar u ocultar los FPS
- Select + Start · salir

## Cómo se adaptó

El ejecutable Linux ARM64 usa SDL2, ALSA y OpenGL ES 2 o 3. Con GLES 3 en pantallas mayores, el port dibuja a 640 × 480 y escala por hardware a pantalla completa. Decodifica sprites y música Ogg Vorbis sin bloquear el hilo principal de audio. Esta compilación omite las películas MPG de DirectShow.

## Si no arranca

Comprueba la edición de PC y consulta `ggx2reload/log.txt`. Conserva `ggx2reload/state/` al actualizar.

SHA-256 de referencia de `ggx2.exe`

```text
af688cac37b25830b504d866d30fc74ca2038915b25b0cf9ee1431ae2c7a61e5
```

## Créditos y licencias

Port para Linux ARM por **Dani**. Los derechos del juego y sus recursos corresponden a sus autores. Cada componente de terceros conserva su licencia. Consulta los avisos incluidos en la descarga.
