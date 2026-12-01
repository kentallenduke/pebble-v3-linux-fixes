# Pebble V3 Linux fixes

Two fixes for the **Creative Pebble V3** speakers used over Bluetooth on Linux
(PipeWire + WirePlumber, e.g. Fedora or Ubuntu with GNOME).

## The problems

### 1. Volume keys do nothing

The Pebble V3 says it supports Bluetooth "absolute volume" (AVRCP), so PipeWire sends
the volume level to the speaker and does not turn the sound down itself. The speaker
ignores that level. The on-screen slider moves, but the sound stays the same, and the
dial on the speaker is the only thing that works.

**Fix:** `wireplumber/51-bt-software-volume.conf` turns Bluetooth hardware volume off
for devices named "Pebble V3", so PipeWire lowers the volume in software. Set the speaker's dial fairly high once, then
use the keyboard volume keys.

Only the Pebble is matched. Other Bluetooth headphones and speakers keep hardware
volume: turning it off for all of them left headphones quiet, stuck at their last own
volume level. If you renamed the speaker, change `device.description` in the file.

### 2. The speaker doesn't reconnect after signing in

Bluetooth audio belongs to your login session. Signing out disconnects the speaker, and
on the next sign-in nothing reconnects it: GNOME has no setting for this, and the speaker
doesn't call back on its own.

**Fix:** a small user service, `pebble-reconnect.service`, runs at every GNOME sign-in
(it starts with `gnome-session.target`, not `default.target`: your systemd user manager
keeps running across a sign-out while any other session of yours is open, so
`default.target` is reached only once). It finds the paired device named `Pebble V3` and
tries for about 40 seconds until the speaker shows up as an audio output in the session
it runs in. "Connected" alone isn't enough, because the session that's going away can
still hold the speaker for a moment. If the speaker is off, the service gives up quietly.

Optionally, the same service also runs on the GDM login screen (see below), so the
speaker is connected there too.

## Install

Pair the speaker once in Settings → Bluetooth first. Then:

```sh
git clone https://github.com/kentallenduke/pebble-v3-linux-fixes.git
cd pebble-v3-linux-fixes
./install.sh
systemctl --user restart wireplumber   # turns on the volume fix now (audio stops for a second)
```

Restarting WirePlumber drops the Bluetooth link; turn the speaker off and on, or run
`bluetoothctl connect <address>`, if it doesn't come back on its own.

No root needed: everything goes into your home folder.

| File | Installed to |
| --- | --- |
| `wireplumber/51-bt-software-volume.conf` | `~/.config/wireplumber/wireplumber.conf.d/` |
| `bin/pebble-reconnect` | `~/.local/bin/` |
| `systemd/pebble-reconnect.service` | `~/.config/systemd/user/` (enabled) |

### Also on the login screen (optional, needs root)

```sh
sudo ./install-login-screen.sh
```

The login screen runs as its own user (`gdm-greeter`), with its own PipeWire and its own
systemd user manager. This installs the service for every user, the login screen
included: `bin/pebble-reconnect` goes to `/usr/local/bin/`, and
`systemd/login-screen/pebble-reconnect.service` goes to `/etc/systemd/user/` (enabled
with `systemctl --global`). Your own copy from `install.sh` has the same name and takes
its place in your session, so it never runs twice. Remove it with
`sudo ./uninstall-login-screen.sh`.

If you renamed the speaker, add `Environment=PEBBLE_NAME=Your Name` under `[Service]` in
`~/.config/systemd/user/pebble-reconnect.service`, then run `systemctl --user daemon-reload`.

## Check that it works

- **Volume:** press the volume keys; the sound should change.
- **Reconnect:** sign out and back in with the speaker on. If it doesn't reconnect, see
  what the service tried: `journalctl --user -u pebble-reconnect -b`
- **Login screen:** sign out with the speaker on; it should reconnect while the login
  screen shows (the login screen's own sounds play on it).

## Uninstall

```sh
./uninstall.sh
systemctl --user restart wireplumber
```

## Alternative: USB audio

The Pebble V3 also plays audio over its USB cable. In USB mode it works like any USB
sound card: there's nothing to reconnect, and the volume keys work without these fixes.

## License

MIT
