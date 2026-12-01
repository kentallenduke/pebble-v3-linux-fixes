# Pebble V3 Linux fixes

Two fixes for the **Creative Pebble V3** speakers used over Bluetooth on Linux
(PipeWire + WirePlumber, e.g. Fedora or Ubuntu with GNOME).

## The problems

### 1. Volume keys do nothing

The Pebble V3 says it supports Bluetooth "absolute volume" (AVRCP), so PipeWire sends
the volume level to the speaker and does not turn the sound down itself. The speaker
ignores that level. The on-screen slider moves, but the sound stays the same, and the
dial on the speaker is the only thing that works.

**Fix:** `wireplumber/51-bt-software-volume.conf` turns Bluetooth hardware volume off,
so PipeWire lowers the volume in software. Set the speaker's dial fairly high once, then
use the keyboard volume keys.

This applies to every Bluetooth audio device. With it, headphones that have their own
volume buttons no longer sync those buttons with the system slider.

### 2. The speaker doesn't reconnect after signing in

Bluetooth audio belongs to your login session. Signing out disconnects the speaker, and
on the next sign-in nothing reconnects it: GNOME has no setting for this, and the speaker
doesn't call back on its own.

**Fix:** a small user service, `pebble-reconnect.service`, runs at sign-in. It finds the
paired device named `Pebble V3` and tries to connect it for about 30 seconds. If the
speaker is off, it gives up quietly.

## Install

Pair the speaker once in Settings → Bluetooth first. Then:

```sh
git clone https://github.com/kentallenduke/pebble-v3-linux-fixes.git
cd pebble-v3-linux-fixes
./install.sh
systemctl --user restart wireplumber   # turns on the volume fix now (audio stops for a second)
```

No root needed: everything goes into your home folder.

| File | Installed to |
| --- | --- |
| `wireplumber/51-bt-software-volume.conf` | `~/.config/wireplumber/wireplumber.conf.d/` |
| `bin/pebble-reconnect` | `~/.local/bin/` |
| `systemd/pebble-reconnect.service` | `~/.config/systemd/user/` (enabled) |

If you renamed the speaker, add `Environment=PEBBLE_NAME=Your Name` under `[Service]` in
`~/.config/systemd/user/pebble-reconnect.service`, then run `systemctl --user daemon-reload`.

## Check that it works

- **Volume:** press the volume keys; the sound should change.
- **Reconnect:** sign out and back in with the speaker on. If it doesn't reconnect, see
  what the service tried: `journalctl --user -u pebble-reconnect -b`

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
