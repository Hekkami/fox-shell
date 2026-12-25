#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/install/utils.sh"

CONFIG_MODULES="hypr fox-themes kitty fish starship gtk-3.0 gtk-4.0 dfox nvim quickshell fastfetch"

find_backup() {
  local name="$1" dir
  for dir in $(ls -1d "$REPO_ROOT"/backups/*/ 2>/dev/null | sort); do
    if [[ -e "${dir%/}/$name" ]]; then
      echo "${dir%/}/$name"
      return 0
    fi
  done
  return 1
}

remove_link() {
  local dest="$1" target="$2" name="$3" backup
  if [[ -L "$dest" && "$(readlink "$dest")" == "$target" ]]; then
    rm "$dest"
    print_success "Removed link $dest"
    if backup="$(find_backup "$name")"; then
      cp -r "$backup" "$dest"
      print_success "Restored $name from $backup"
    else
      print_info "No backup for $name, nothing to restore."
    fi
  else
    print_info "$dest is not a fox-shell link."
  fi
}

echo "This will remove the fox-shell links from your home directory and restore"
echo "the files saved in $REPO_ROOT/backups when they exist."
read -r -p "Continue? [y/N]: " answer
[[ "$answer" =~ ^[Yy] ]] || {
  print_warning "Cancelled."
  exit 0
}

for mod in $CONFIG_MODULES; do
  remove_link "$HOME/.config/$mod" "$FOX_CORE/$mod" "$mod"
done

for file_path in "$FOX_CORE"/git/*; do
  [[ -e "$file_path" ]] || continue
  name=".$(basename "$file_path")"
  remove_link "$HOME/$name" "$file_path" "$name"
done

for binary in "$BIN_SRC"/*; do
  [[ -f "$binary" ]] || continue
  dest="$BIN_DEST/$(basename "$binary")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$binary" ]]; then
    rm "$dest"
    print_success "Removed link $dest"
  fi
done

rm -f "$HOME/.config/fox-shell/shell.initialized"

print_success "Done. Packages, SDDM settings and dconf values were not changed."
print_info "To undo the SDDM theme: sudo rm /etc/sddm.conf.d/zz-fox-shell.conf /etc/sddm.conf.d/fox-shell.conf /etc/X11/xorg.conf.d/90-fox-shell-touchpad.conf"
