#!/bin/sh
# Also reconnect the Pebble V3 on the GDM login screen (needs root).
# Installs a system-wide user unit: every user manager, the greeter's included,
# runs it when gnome-session.target starts. A user's own copy from install.sh
# has the same name and takes its place, so it never runs twice.
set -e
cd "$(dirname "$0")"

install -Dm755 bin/pebble-reconnect /usr/local/bin/pebble-reconnect
install -Dm644 systemd/login-screen/pebble-reconnect.service \
	/etc/systemd/user/pebble-reconnect.service
systemctl --global enable pebble-reconnect.service

echo "Installed for the login screen. It takes effect the next time GDM shows it."
