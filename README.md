# Interruptor de Cámara e Indicador LED para Laptops ASUS (Arch Linux)

Este paquete contiene la solución completa para activar y desactivar la cámara integrada de laptops ASUS mediante la tecla del teclado (`WebCam`), encendiendo y apagando la luz LED del teclado y permitiendo que programas como OBS, Zoom o navegadores sigan funcionando sin cerrarse.

---

## Estructura de archivos

* `toggle-camera.sh`: Script principal que desvincula y revincula el driver `uvcvideo` de la cámara USB y conmuta el LED `/sys/class/leds/asus::camera/brightness`.
* `99-camera-led.rules`: Regla de udev que otorga permisos de escritura sin contraseña para conmutar la cámara y el LED.
* `install.sh`: Script instalador automático en un solo paso.

---

## Cómo restaurar en un sistema nuevo

Si formateas el equipo o reinstalas el sistema operativo:

1. Abre una terminal dentro de esta carpeta (`asus-camera-toggle-backup`).
2. Dale permisos de ejecución al instalador:
   ```bash
   chmod +x install.sh
   ```
3. Ejecuta el instalador:
   ```bash
   ./install.sh
   ```
4. Te pedirá tu contraseña de `sudo` una sola vez para copiar la regla de udev. ¡Y listo! La tecla de la cámara funcionará automáticamente.
