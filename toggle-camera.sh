#!/bin/bash

# ==============================================================================
# Script para alternar la cámara integrada ASUS desvinculando el driver uvcvideo
# Evita que el kernel o PipeWire reconecten automáticamente la cámara por error.
# No cierra procesos ni aplicaciones.
# ==============================================================================

LED_PATH="/sys/class/leds/asus::camera/brightness"

# Encontrar dinámicamente el dispositivo USB de la cámara (Vendor 3277, Product 0010)
CAM_DIR=""
for dev in /sys/bus/usb/devices/*; do
    if [ -f "$dev/idVendor" ] && [ -f "$dev/idProduct" ]; then
        if [ "$(cat "$dev/idVendor" 2>/dev/null)" = "3277" ] && [ "$(cat "$dev/idProduct" 2>/dev/null)" = "0010" ]; then
            CAM_DIR="$dev"
            break
        fi
    fi
done

if [ -z "$CAM_DIR" ]; then
    notify-send -i dialog-error "Error de Cámara" "No se encontró el dispositivo de la cámara USB integrada." -t 3000
    exit 1
fi

# Determinar si la cámara está activa revisando si existen interfaces vinculadas a uvcvideo
ACTIVE=0
for iface in "$CAM_DIR"/$(basename "$CAM_DIR"):*; do
    if [ -d "$iface" ]; then
        bname=$(basename "$iface")
        if [ -d "/sys/bus/usb/drivers/uvcvideo/$bname" ]; then
            ACTIVE=1
            break
        fi
    fi
done

if [ "$ACTIVE" -eq 1 ]; then
    # ESTADO: Conectada -> Procedemos a DESVINCULARLA del driver uvcvideo
    for iface in "$CAM_DIR"/$(basename "$CAM_DIR"):*; do
        if [ -d "$iface" ]; then
            bname=$(basename "$iface")
            echo "$bname" > /sys/bus/usb/drivers/uvcvideo/unbind 2>/dev/null || true
        fi
    done

    # Encender el LED de privacidad en el teclado
    [ -f "$LED_PATH" ] && echo 1 > "$LED_PATH" 2>/dev/null || true

    # Notificación de escritorio
    notify-send -i camera-disabled "Cámara Desconectada" "La cámara se ha desactivado de forma permanente." -t 2500
else
    # ESTADO: Desconectada -> Procedemos a REVINCULARLA al driver uvcvideo
    for iface in "$CAM_DIR"/$(basename "$CAM_DIR"):*; do
        if [ -d "$iface" ]; then
            bname=$(basename "$iface")
            echo "$bname" > /sys/bus/usb/drivers/uvcvideo/bind 2>/dev/null || true
        fi
    done

    # Apagar el LED de privacidad en el teclado
    [ -f "$LED_PATH" ] && echo 0 > "$LED_PATH" 2>/dev/null || true

    # Notificación de escritorio
    notify-send -i camera-web "Cámara Conectada" "La cámara web se ha reactivado." -t 2500
fi
