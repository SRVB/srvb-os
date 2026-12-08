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
printf '\n[initial_session]\nuser = "liveuser"\ncommand = "env WLR_RENDERER_ALLOW_SOFTWARE=1 %s"\n' "$session" >> "$config"
chmod --reference=/etc/greetd/config.toml "$config"
mv "$config" /etc/greetd/config.toml
trap - EXIT

# The live ISO often runs in VMs without a GPU; allow wlroots/scenefx to fall
# back to software rendering for greetd and all sessions it spawns.
mkdir -p /etc/systemd/system/greetd.service.d
printf '[Service]\nEnvironment=WLR_RENDERER_ALLOW_SOFTWARE=1\n' > /etc/systemd/system/greetd.service.d/10-live-software-rendering.conf
grep -q '^WLR_RENDERER_ALLOW_SOFTWARE=' /etc/environment 2>/dev/null ||
  printf 'WLR_RENDERER_ALLOW_SOFTWARE=1\n' >> /etc/environment

if test -f /usr/lib/systemd/system/gdm.service; then
  systemctl disable gdm.service
fi
systemctl enable --force greetd.service
ln -sfn /usr/lib/systemd/system/greetd.service /etc/systemd/system/display-manager.service
systemctl set-default graphical.target
systemctl enable NetworkManager.service
systemctl mask srvb-flatpak-preinstall.service
