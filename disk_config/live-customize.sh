#!/usr/bin/env bash
set -euo pipefail

session=$(command -v start-umbriel) || {
  echo "start-umbriel is missing from the image" >&2
  exit 1
}
getent passwd liveuser >/dev/null || {
  echo "Tacklebox did not create liveuser" >&2
  exit 1
}
if ! test -f /etc/greetd/config.toml || ! test -f /usr/lib/systemd/system/greetd.service; then
  echo "greetd configuration or service is missing from the image" >&2
  exit 1
fi
if ! grep -Eq '^[[:space:]]*\[default_session\][[:space:]]*(#.*)?$' /etc/greetd/config.toml; then
  echo "greetd configuration has no default_session" >&2
  exit 1
fi

config=$(mktemp /etc/greetd/config.toml.XXXXXX)
trap 'rm -f "$config"' EXIT
awk '
  /^[[:space:]]*\[/ {
    skip = ($0 ~ /^[[:space:]]*\[initial_session\][[:space:]]*(#.*)?$/)
  }
  !skip { print }
' /etc/greetd/config.toml > "$config"
printf '\n[initial_session]\nuser = "liveuser"\ncommand = "%s"\n' "$session" >> "$config"
chmod --reference=/etc/greetd/config.toml "$config"
mv "$config" /etc/greetd/config.toml
trap - EXIT

if test -f /usr/lib/systemd/system/gdm.service; then
  systemctl disable gdm.service
fi
systemctl enable --force greetd.service
ln -sfn /usr/lib/systemd/system/greetd.service /etc/systemd/system/display-manager.service
systemctl set-default graphical.target
systemctl enable NetworkManager.service
systemctl mask srvb-flatpak-preinstall.service
