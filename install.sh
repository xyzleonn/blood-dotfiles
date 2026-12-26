#!/usr/bin/env bash
# Standalone Blood dotfiles installer.
# Backs up any existing files before copying into ~/.config and ~/.local/share.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.local/state/blood-dotfiles-backup/$STAMP"

backup_and_copy() {
    local src="$1" dst="$2"
    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
        cp -a "$dst" "$BACKUP/${dst#$HOME/}"
    fi
    mkdir -p "$(dirname "$dst")"
    rm -rf "$dst"
    cp -a "$src" "$dst"
}

echo "▸ Installing Blood dotfiles..."
backup_and_copy "$ROOT/quickshell"       "$HOME/.config/quickshell"
backup_and_copy "$ROOT/rice/themes/blood.json" "$HOME/.config/rice/themes/blood.json"
backup_and_copy "$ROOT/rice/wallpapers/blood.png" "$HOME/.config/rice/wallpapers/blood.png"
backup_and_copy "$ROOT/rice/wallpapers/blood-tall.png" "$HOME/.config/rice/wallpapers/blood-tall.png"
backup_and_copy "$ROOT/rice/blood-icons" "$HOME/.config/rice/blood-icons"
backup_and_copy "$ROOT/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
backup_and_copy "$ROOT/fastfetch/blood-logo.txt" "$HOME/.config/fastfetch/blood-logo.txt"
backup_and_copy "$ROOT/fonts/blood"      "$HOME/.local/share/fonts/blood"
backup_and_copy "$ROOT/icons/Blood"      "$HOME/.local/share/icons/Blood"

mkdir -p "$HOME/.config/hypr/scripts"
for f in "$ROOT"/hypr/scripts/*; do
    s="${f##*/}"
    backup_and_copy "$f" "$HOME/.config/hypr/scripts/$s"
    [[ $s == *.sh ]] || chmod +x "$HOME/.config/hypr/scripts/$s"   # *.sh are only read by others
done

# Ensure rice settings default to Blood
mkdir -p "$HOME/.config/rice"
if [[ -f "$HOME/.config/rice/settings.json" ]] && command -v jq >/dev/null; then
    tmp="$(mktemp)"
    jq '.theme = "blood" | .themeWallpaper = true | .iconStyle = "blood" | .workspaceStyle = "stamps" | .rounding = 0 | .blur = false | .dark = true | .font = "OpenMono Kinky"' "$HOME/.config/rice/settings.json" > "$tmp"
    mv "$tmp" "$HOME/.config/rice/settings.json"
else
    cat <<'JSON' > "$HOME/.config/rice/settings.json"
{
    "theme": "blood",
    "themeWallpaper": true,
    "iconStyle": "blood",
    "workspaceStyle": "stamps",
    "rounding": 0,
    "blur": false,
    "dark": true,
    "font": "OpenMono Kinky"
}
JSON
fi

# Refresh font & icon caches
command -v fc-cache >/dev/null && fc-cache -f "$HOME/.local/share/fonts/blood" || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -f -t "$HOME/.local/share/icons/Blood" >/dev/null 2>&1 || true
command -v gsettings >/dev/null && gsettings set org.gnome.desktop.interface icon-theme Blood 2>/dev/null || true
command -v gsettings >/dev/null && gsettings set org.gnome.desktop.interface font-name "OpenMono Kinky 11" 2>/dev/null || true

# Build Blood app icons
if command -v magick >/dev/null && command -v rsvg-convert >/dev/null; then
    "$HOME/.config/hypr/scripts/app-icons" --force >/dev/null 2>&1 || true
fi

# Apply colors if wallpaper exists
if [[ -x "$HOME/.config/hypr/scripts/recolor" ]]; then
    "$HOME/.config/hypr/scripts/recolor" "$HOME/.config/rice/wallpapers/blood.png" >/dev/null 2>&1 || true
fi

echo "▸ Done. Backups (if any): $BACKUP"
echo "▸ Restart Quickshell or log back in to see everything."
