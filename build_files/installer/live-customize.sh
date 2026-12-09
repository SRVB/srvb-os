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
usermod -aG systemd-journal liveuser

test -f /etc/greetd/config.toml || {
	echo "greetd configuration is missing from the image" >&2
	exit 1
}

# Mark Noctalia onboarding as complete for the live user.
live_home=$(getent passwd liveuser | cut -d: -f6)
noctalia_state_dir="$live_home/.local/state/noctalia"
live_group=$(id -gn liveuser)
install -d -o liveuser -g "$live_group" "$noctalia_state_dir"
install -o liveuser -g "$live_group" /dev/null "$noctalia_state_dir/.setup-complete"

# Pre-seed a blank-password login keyring so GNOME Keyring never prompts in
# the autologin live session (same approach as Raspberry Pi OS live images).
keyring_dir="$live_home/.local/share/keyrings"
install -d -m 700 -o liveuser -g "$live_group" "$live_home/.local" "$live_home/.local/share" "$keyring_dir"
cat >"$keyring_dir/login.keyring" <<'EOF'
[keyring]
display-name=login
ctime=0
mtime=0
lock-on-idle=false
lock-after=false
EOF
printf '%s' login >"$keyring_dir/default"
chown liveuser:"$live_group" "$keyring_dir/login.keyring" "$keyring_dir/default"
chmod 600 "$keyring_dir/login.keyring" "$keyring_dir/default"

# Auto-login the live user into Umbriel via greetd.
awk '
  /^[[:space:]]*\[/ {
    skip = ($0 ~ /^[[:space:]]*\[initial_session\][[:space:]]*(#.*)?$/)
  }
  !skip { print }
' /etc/greetd/config.toml >/etc/greetd/config.toml.new
printf '\n[initial_session]\nuser = "liveuser"\ncommand = "%s"\n' "$session" >>/etc/greetd/config.toml.new
mv /etc/greetd/config.toml.new /etc/greetd/config.toml

systemctl enable --force greetd.service
ln -sfn /usr/lib/systemd/system/greetd.service /etc/systemd/system/display-manager.service
systemctl set-default graphical.target
systemctl enable NetworkManager.service
systemctl mask \
	srvb-flatpak-preinstall.service \
	bootloader-update.service \
	ublue-os-media-automount.service
