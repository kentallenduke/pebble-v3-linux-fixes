#!/bin/sh
# Install both Pebble V3 fixes for the current user (no root needed).
set -e
cd "$(dirname "$0")"

install -Dm644 wireplumber/51-bt-software-volume.conf \
	"$HOME/.config/wireplumber/wireplumber.conf.d/51-bt-software-volume.conf"
install -Dm755 bin/pebble-reconnect "$HOME/.local/bin/pebble-reconnect"
install -Dm644 systemd/pebble-reconnect.service \
	"$HOME/.config/systemd/user/pebble-reconnect.service"

systemctl --user daemon-reload
systemctl --user reenable pebble-reconnect.service

echo "Installed. To turn on the volume fix now, run:"
echo "  systemctl --user restart wireplumber"
echo "(audio stops for a second), or sign out and back in."
