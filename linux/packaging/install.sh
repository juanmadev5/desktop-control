#!/usr/bin/env bash
# Adds the application to the menu of the current user and, on GNOME, installs
# the extension that the browser controls need. Run it from the bundle, in the
# folder where it will stay. With --uninstall it removes everything again.
set -euo pipefail

readonly application_id='com.jmdev.app.desktop_control'
readonly extension_id='desktop-control@jmdev.com'

bundle="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data_folder="${XDG_DATA_HOME:-$HOME/.local/share}"
desktop_entry="$data_folder/applications/$application_id.desktop"
extension_folder="$data_folder/gnome-shell/extensions/$extension_id"

has_gnome() { command -v gnome-extensions >/dev/null; }

refresh_menu() {
  if command -v update-desktop-database >/dev/null; then
    update-desktop-database -q "$data_folder/applications"
  fi
}

uninstall() {
  if has_gnome; then
    gnome-extensions disable "$extension_id" 2>/dev/null || true
  fi
  rm -f "$desktop_entry" \
    "$data_folder"/icons/hicolor/*/apps/"$application_id.png"
  rm -rf "$extension_folder"
  refresh_menu
  echo 'Removed from the menu. The bundle itself can be deleted now.'
}

install_entry() {
  mkdir -p "$(dirname "$desktop_entry")" "$data_folder/icons"
  cp -r "$bundle/data/icons/hicolor" "$data_folder/icons/"
  cat >"$desktop_entry" <<ENTRY
[Desktop Entry]
Type=Application
Name=Desktop Control
Comment=Control this computer from a phone
Comment[es]=Controla este ordenador desde un teléfono
Exec="$bundle/desktop_control"
Icon=$application_id
StartupWMClass=$application_id
Categories=Utility;
Terminal=false
ENTRY
  refresh_menu
  echo 'Added to the applications menu.'
}

install_extension() {
  rm -rf "$extension_folder"
  mkdir -p "$extension_folder"
  cp "$bundle"/data/gnome-extension/* "$extension_folder/"
  # GNOME only finds new extensions when the session starts, but it already
  # accepts that they are enabled by name.
  if gnome-extensions enable "$extension_id" 2>/dev/null; then
    echo 'GNOME extension enabled.'
    return
  fi
  local enabled
  enabled="$(gsettings get org.gnome.shell enabled-extensions)"
  if [[ "$enabled" != *"'$extension_id'"* ]]; then
    if [[ "$enabled" == *'[]' ]]; then
      enabled="['$extension_id']"
    else
      enabled="${enabled%]}, '$extension_id']"
    fi
    gsettings set org.gnome.shell enabled-extensions "$enabled"
  fi
  echo 'GNOME extension installed: log out and back in to start it.'
}

if [[ "${1:-}" == '--uninstall' ]]; then
  uninstall
  exit
fi
install_entry
if has_gnome; then install_extension; fi
