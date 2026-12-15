#!/bin/bash
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ask() { read -rp "$1 [s/N] " a; [[ $a =~ ^[sSyY]$ ]]; }
backup() { [ -f "$1" ] && [ ! -f "$1.yorha-bak" ] && cp "$1" "$1.yorha-bak" || true; }
[ "$EUID" -ne 0 ] || { echo "No lo corras como root."; exit 1; }
command -v magick >/dev/null || { echo "Falta imagemagick (sudo pacman -S imagemagick)"; exit 1; }

for t in yorha yorha-dark; do
  [ -d ~/.config/omarchy/themes/$t ] || echo "Aviso: el theme $t no está instalado (omarchy-theme-install)."
done

# 1. GTK + hook (siempre)
mkdir -p ~/.config/yorha ~/.config/gtk-3.0 ~/.config/gtk-4.0
backup ~/.config/gtk-4.0/gtk.css; backup ~/.config/gtk-3.0/gtk.css
cp "$HERE"/gtk/*.css ~/.config/yorha/
cp "$HERE/bin/yorha-hook.sh" ~/.config/yorha/hook.sh
chmod +x ~/.config/yorha/hook.sh
HOOK=~/.config/omarchy/hooks/theme-set
mkdir -p "$(dirname "$HOOK")"
[ -f "$HOOK" ] || printf '#!/bin/bash\n' > "$HOOK"
grep -q 'yorha/hook.sh' "$HOOK" || echo '~/.config/yorha/hook.sh "$1"' >> "$HOOK"
chmod +x "$HOOK"

# 2. Hyprlock
if ask "¿Instalar el layout de Hyprlock? (reemplaza ~/.config/hypr/hyprlock.conf, con backup)"; then
  backup ~/.config/hypr/hyprlock.conf
  cp "$HERE/hyprlock/hyprlock.conf" ~/.config/hypr/hyprlock.conf
fi

# 3. Pantalla de desbloqueo por modo (Plymouth, usa sudo y regenera el initramfs)
if ask "¿Instalar el unlock (Plymouth) por modo? Usa sudo y regenera el initramfs"; then
  BASE=~/.local/share/omarchy/default/plymouth
  [ -d "$BASE" ] || { echo "No encuentro $BASE"; exit 1; }
  sudo install -d /usr/share/plymouth/themes/omarchy-nier /usr/local/share/yorha-unlock
  sudo install -m 644 "$HERE"/plymouth/omarchy-nier.* /usr/share/plymouth/themes/omarchy-nier/
  gen() {  # modo, color
    local logo=~/.config/omarchy/themes/$1/unlock.png
    [ -f "$logo" ] || { echo "Falta $logo, salteo $1"; return; }
    local tmp; tmp=$(mktemp -d)
    magick "$logo" -fill "$2" -colorize 100 "$tmp/logo.png"
    for f in entry lock bullet progress_bar; do
      magick "$BASE/$f.png" -fill "$2" -colorize 100 "$tmp/$f.png"
    done
    magick "$BASE/progress_box.png" -alpha set -channel A -evaluate set 0 "$tmp/progress_box.png"
    sudo install -d /usr/local/share/yorha-unlock/$1
    sudo install -m 644 "$tmp"/*.png /usr/local/share/yorha-unlock/$1/
    rm -rf "$tmp"
  }
  gen yorha "#231f20"
  gen yorha-dark "#cdc8b0"
  sudo install -m 755 -o root -g root "$HERE/bin/yorha-unlock-apply" /usr/local/bin/yorha-unlock-apply
  sudo rm -f /var/lib/yorha-unlock.mode
  echo
  echo "Para que el cambio de theme aplique el unlock solo, hace falta una regla de sudoers"
  echo "que permite SOLO: yorha-unlock-apply yorha | yorha-dark, sin contraseña."
  if ask "¿Agregarla?"; then
    tmp=$(mktemp)
    echo "$USER ALL=(root) NOPASSWD: /usr/local/bin/yorha-unlock-apply yorha, /usr/local/bin/yorha-unlock-apply yorha-dark" > "$tmp"
    sudo visudo -cf "$tmp" && sudo install -m 440 -o root -g root "$tmp" /etc/sudoers.d/yorha-unlock
    rm -f "$tmp"
  fi
fi

# 4. Login (SDDM)
if ask "¿Instalar el login de SDDM? (usa sudo)"; then
  sudo install -d /usr/share/sddm/themes/yorha /etc/sddm.conf.d
  sudo install -m 644 "$HERE"/sddm/yorha/* /usr/share/sddm/themes/yorha/
  printf '[Theme]\nCurrent=yorha\n' | sudo tee /etc/sddm.conf.d/yorha-theme.conf >/dev/null
fi

# 5. fastfetch
if ask "¿Instalar la config de fastfetch? (reemplaza la tuya, con backup)"; then
  mkdir -p ~/.config/fastfetch
  backup ~/.config/fastfetch/config.jsonc
  cp "$HERE"/fastfetch/* ~/.config/fastfetch/
fi

echo; echo "Listo. Aplicá un theme (omarchy-theme-set yorha-dark) para activar todo."
