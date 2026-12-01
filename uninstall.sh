#!/bin/sh
# Remove both Pebble V3 fixes.
systemctl --user disable pebble-reconnect.service 2>/dev/null
rm -f "$HOME/.config/systemd/user/pebble-reconnect.service" \
	"$HOME/.local/bin/pebble-reconnect" \
	"$HOME/.config/wireplumber/wireplumber.conf.d/51-bt-software-volume.conf"
systemctl --user daemon-reload
echo "Removed. Run 'systemctl --user restart wireplumber' to restore hardware volume."
