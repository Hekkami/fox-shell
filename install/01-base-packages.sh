#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/utils.sh"

print_info "Installing essential system packages (with full system upgrade)..."
retry_command sudo pacman -Syu --needed --noconfirm \
  git base-devel tlp \
  chromium firefox \
  hyprland kitty hypridle brightnessctl playerctl hyprpolkitagent \
  quickshell \
  fish starship \
  awww \
  yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide resvg imagemagick mpv imv \
  nemo nemo-fileroller gvfs tumbler \
  xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk nwg-look adw-gtk-theme papirus-icon-theme capitaine-cursors \
  qt5-wayland qt6-wayland \
  gcc make ripgrep fd tree-sitter-cli unzip neovim lazygit zoxide \
  wl-clipboard grim slurp cliphist libnotify \
  ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji noto-fonts-cjk \
  xdg-user-dirs udisks2 udiskie xdg-utils less \
  bluez networkmanager \
  fastfetch

print_success "Base packages installed."

print_info "Creating home directories..."
xdg-user-dirs-update
print_success "Home directories created."

print_info "Enabling core system services (TLP, Bluetooth, NetworkManager)..."
# Conflict resolution for TLP
if systemctl is-active --quiet power-profiles-daemon 2>/dev/null || systemctl is-enabled --quiet power-profiles-daemon 2>/dev/null; then
  print_warning "power-profiles-daemon conflicts with tlp; disabling and masking it..."
  sudo systemctl disable --now power-profiles-daemon
  sudo systemctl mask power-profiles-daemon
fi

if sudo systemctl enable --now tlp.service; then
  print_success "TLP enabled."
else
  print_warning "Could not enable TLP. Run 'sudo systemctl enable --now tlp.service' manually."
fi

# Enable Bluetooth and NetworkManager daemons
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now NetworkManager.service
print_success "Bluetooth and NetworkManager services enabled."

print_info "Checking and installing audio stack if missing..."
for pkg in pipewire wireplumber pipewire-pulse pipewire-alsa; do
  if ! pacman -Qs "$pkg" >/dev/null; then
    print_info "Installing $pkg..."
    retry_command sudo pacman -S --needed --noconfirm "$pkg"
  else
    print_info "$pkg is already installed, skipping."
  fi
done
print_success "Audio stack configured."
