#!/usr/bin/env bash
# Run as your normal user (not root) on a fresh archinstall "Minimal" system.
# Safe to run again. Log: ~/install.log
set -Eeuo pipefail

here=$(cd "$(dirname "$0")" && pwd)
log="$HOME/install.log"
exec > >(tee -a "$log") 2>&1

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*"; exit 1; }
trap 'die "failed at line $LINENO: $BASH_COMMAND (see $log)"' ERR
list() { grep -vE '^\s*(#|$)' "$1"; }

# ---------- checks ----------
[ "$EUID" -ne 0 ] || die "run as your normal user, not root"
command -v pacman >/dev/null || die "this is not Arch Linux"
command -v sudo >/dev/null || die "install sudo and add your user to wheel first (see README)"
sudo -v || die "your user has no sudo rights (see README)"
while sleep 50; do sudo -n true; done 2>/dev/null &
keepalive=$!
trap 'kill $keepalive 2>/dev/null || true' EXIT
user=$(id -un)

# ---------- packages ----------
step "Updating the system"
sudo pacman -Syu --noconfirm

step "Installing repository packages"
mapfile -t pkgs < <(list "$here/packages/pacman.txt")
missing=()
for p in "${pkgs[@]}"; do pacman -Si "$p" >/dev/null 2>&1 || missing+=("$p"); done
[ ${#missing[@]} -eq 0 ] || die "not found in the repositories: ${missing[*]}"
sudo pacman -S --needed --noconfirm "${pkgs[@]}"

step "Installing yay"
if ! command -v yay >/dev/null; then
  tmp=$(mktemp -d)
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi

step "Installing AUR packages (pywal16, pywalfox)"
while read -r p; do
  yay -S --needed --noconfirm --answerclean None --answerdiff None "$p" </dev/null
done < <(list "$here/packages/aur.txt")

# ---------- graphics driver ----------
gpu=$(lspci | grep -Ei 'vga|3d|display' || true)
old_intel=0
if grep -qiE 'intel|2nd Generation Core|3rd Gen Core|4th Gen Core' <<<"$gpu"; then
  if grep -qiE '2nd Generation Core|3rd Gen Core|4th Gen Core' <<<"$gpu"; then
    old_intel=1
    sudo pacman -S --needed --noconfirm mesa libva-intel-driver
  else
    sudo pacman -S --needed --noconfirm mesa intel-media-driver
  fi
else
  sudo pacman -S --needed --noconfirm mesa
fi
grep -qi nvidia <<<"$gpu" && warn "NVIDIA GPU found: install its driver yourself before using Hyprland"

# ---------- dotfiles ----------
step "Copying dotfiles (old ones are backed up)"
backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$HOME/.config"
for d in "$here"/Dotfiles/*/; do
  name=$(basename "$d")
  if [ -e "$HOME/.config/$name" ]; then
    mkdir -p "$backup"
    mv "$HOME/.config/$name" "$backup/"
  fi
  cp -r "$d" "$HOME/.config/$name"
done
if [ "$old_intel" -eq 0 ]; then
  sed -i '/LIBVA_DRIVER_NAME/d; /GSK_RENDERER/d' "$HOME/.config/hypr/modules/env.lua"
fi

mkdir -p "$HOME/Themes" "$HOME/Pics/Wallpapers" "$HOME/Music" "$HOME/Videos"
[ -d "$HOME/Themes/tokyo-night" ] || cp -r "$here/themes/tokyo-night" "$HOME/Themes/"

step "Setting up GTK and applying the theme"
dbus-run-session bash "$HOME/.config/quickshell/gtk/setup.sh" || warn "GTK setup failed; rerun it after login"
bash "$HOME/.config/quickshell/themes/apply.sh" tokyo-night || warn "theme not fully applied; press Super+Alt+Space after login"

# ---------- Firefox + Pywalfox ----------
step "Connecting Pywalfox to Firefox"
policy=/etc/firefox/policies/policies.json
if [ -e "$policy" ]; then
  warn "$policy exists; add the Pywalfox extension in Firefox yourself"
else
  sudo install -d /etc/firefox/policies
  sudo tee "$policy" >/dev/null <<'JSON'
{
  "policies": {
    "ExtensionSettings": {
      "pywalfox@frewacom.org": {
        "installation_mode": "normal_installed",
        "install_url": "https://addons.mozilla.org/firefox/downloads/latest/pywalfox/latest.xpi"
      }
    }
  }
}
JSON
fi
pywalfox install || warn "run 'pywalfox install' after login"

# ---------- user, shell, groups ----------
step "Groups and shell"
sudo usermod -aG wheel,docker "$user"
echo '%wheel ALL=(ALL:ALL) ALL' | sudo tee /etc/sudoers.d/10-wheel >/dev/null
sudo chmod 440 /etc/sudoers.d/10-wheel
sudo visudo -cf /etc/sudoers.d/10-wheel >/dev/null
sudo chsh -s /usr/bin/zsh "$user"
[ -e "$HOME/.zshrc" ] || cat > "$HOME/.zshrc" <<'ZSH'
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS
autoload -Uz compinit && compinit
bindkey -e
PROMPT='%F{blue}%~%f %# '
ZSH

# ---------- services ----------
step "Enabling services (they start on reboot)"
sudo systemctl enable --force sddm.service
sudo systemctl enable bluetooth.service tailscaled.service docker.socket \
  "syncthing@$user.service" paccache.timer fstrim.timer

# ---------- cleanup ----------
step "Removing package caches"
sudo paccache -rk0
rm -rf "$HOME/.cache/yay"

step "Done. Reboot, pick the Hyprland session in SDDM, then run: sudo tailscale up"
