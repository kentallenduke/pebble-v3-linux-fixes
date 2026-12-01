#!/bin/sh
# Remove the login-screen reconnect (needs root).
systemctl --global disable pebble-reconnect.service 2>/dev/null
rm -f /etc/systemd/user/pebble-reconnect.service /usr/local/bin/pebble-reconnect
echo "Removed the login-screen reconnect."
