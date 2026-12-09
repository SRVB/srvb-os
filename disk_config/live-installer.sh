#!/usr/bin/env bash
set -euo pipefail

dnf5 install -y flatpak skopeo polkit util-linux xfsprogs btrfs-progs dosfstools cryptsetup jq

release=$(curl --fail --location --retry 3 https://api.github.com/repos/tuna-os/installer/releases/latest)
asset=$(jq -er '
  [.assets[] | select(.name == "org.bootcinstaller.Installer.flatpak")]
  | if length == 1 then .[0] else error("Expected one GTK installer Flatpak in latest release") end
' <<<"$release")
bundle_url=$(jq -er '.browser_download_url' <<<"$asset")
bundle_sha256=$(jq -er '
  .digest
  | if test("^sha256:[0-9a-f]{64}$") then ltrimstr("sha256:")
    else error("Installer release has no valid SHA-256 digest") end
' <<<"$asset")
bundle=$(mktemp /tmp/srvb-installer.XXXXXX.flatpak)
trap 'rm -f "$bundle"' EXIT
curl --fail --location --retry 3 "$bundle_url" --output "$bundle"
printf '%s  %s\n' "$bundle_sha256" "$bundle" | sha256sum --check -
flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --system --noninteractive --assumeyes --bundle "$bundle"
flatpak info --system org.bootcinstaller.Installer

# Preload apps for the live session and Tuna's Flatpak copy to the target.
flatpak install --system --noninteractive --assumeyes flathub \
	org.gnome.TextEditor \
	app.zen_browser.zen \
	io.github.kolunmi.Bazaar

cp -avf installer_system_files/. /

if test -e /etc/bootc-installer/live-iso-mode; then
	echo "Offline installer mode is incompatible with the SRVB online installer" >&2
	exit 1
fi
