#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Instalador del Interruptor de Cámara ASUS (Arch Linux / GNOME) ==="

# 1. Crear directorio local de binarios si no existe
mkdir -p "$HOME/.local/bin"

# 2. Copiar script ejecutable
cp "$SCRIPT_DIR/toggle-camera.sh" "$HOME/.local/bin/toggle-camera.sh"
chmod +x "$HOME/.local/bin/toggle-camera.sh"

# 3. Aplicar regla de udev para permisos sin contraseña
sudo cp "$SCRIPT_DIR/99-camera-led.rules" /etc/udev/rules.d/99-camera-led.rules
sudo chmod 644 /etc/udev/rules.d/99-camera-led.rules
sudo chmod 666 /sys/bus/usb/drivers/uvcvideo/bind /sys/bus/usb/drivers/uvcvideo/unbind 2>/dev/null || true
sudo udevadm control --reload-rules && sudo udevadm trigger

# 4. Configurar atajo de teclado en GNOME
CUSTOM_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom_asus_camera/"

CURRENT_BINDINGS=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)
if [[ "$CURRENT_BINDINGS" != *"$CUSTOM_PATH"* ]]; then
    if [ "$CURRENT_BINDINGS" = "@as []" ] || [ "$CURRENT_BINDINGS" = "[]" ]; then
        NEW_BINDINGS="['$CUSTOM_PATH']"
    else
        NEW_BINDINGS=$(echo "$CURRENT_BINDINGS" | sed "s|]|, '$CUSTOM_PATH']|")
    fi
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW_BINDINGS"
fi

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH name 'Interruptor de Cámara ASUS'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH command "$HOME/.local/bin/toggle-camera.sh"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH binding 'WebCam'

echo "--------------------------------------------------------"
echo "¡Instalación completada con éxito!"
echo "Presiona la tecla de la cámara para verificar el funcionamiento."
echo "--------------------------------------------------------"
