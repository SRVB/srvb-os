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
test -f /etc/greetd/config.toml || {
  echo "greetd configuration is missing from the image" >&2
  exit 1
}

# Auto-login the live user into Umbriel via greetd.
awk '
  /^[[:space:]]*\[/ {
    skip = ($0 ~ /^[[:space:]]*\[initial_session\][[:space:]]*(#.*)?$/)
  }
  !skip { print }
' /etc/greetd/config.toml > /etc/greetd/config.toml.new
printf '\n[initial_session]\nuser = "liveuser"\ncommand = "%s"\n' "$session" >> /etc/greetd/config.toml.new
mv /etc/greetd/config.toml.new /etc/greetd/config.toml

systemctl disable gdm.service 2>/dev/null || true
systemctl enable --force greetd.service
ln -sfn /usr/lib/systemd/system/greetd.service /etc/systemd/system/display-manager.service
systemctl set-default graphical.target
systemctl enable NetworkManager.service
systemctl mask srvb-flatpak-preinstall.service
