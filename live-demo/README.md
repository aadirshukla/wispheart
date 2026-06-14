# Wisp — Live single-link WiFi motion & presence sensing

Detect **presence and motion from ordinary WiFi**, with **one ESP32 and no cameras**.

One ESP32 listens (as a CSI receiver) to one WiFi transmitter — your router or a phone
hotspot. That single radio link is one sensing path: when someone moves through the space
between the ESP32 and the access point, the channel changes, and Wisp flips
**EMPTY → MOTION** in under ~1 second. No images, no identity, no tracking — just *"is the
space occupied, and is something moving."*

> **Honest scope:** one link = one motion tripwire. Presence + motion only. **Not** pose,
> heart rate, breathing, localization, or person-counting. Privacy-first by design.

## Why it matters

The point of camera-free sensing is **dignity**. The strongest applications are exactly
the places a camera can't ethically or legally go:

- **Safety / overdose / fall alerts** in shelters, supportive housing, and public restrooms
  — *present but not moving for too long* is the distress signal, with no camera.
- **Occupancy & capacity** for shelters and warming/cooling centers — fire-code compliance
  and resource planning without surveilling anyone.
- **Wellness check-ins** for isolated residents — "no movement for X hours → send a person."

Care, not surveillance: for safety and service, with consent — never for policing or eviction.

## Run it

```bash
cd live-demo
python3 bridge.py            # auto-detects the ESP32, opens the page, prints live pps/motion
python3 bridge.py --serial /dev/cu.usbmodemXXXX   # explicit port
python3 bridge.py --sim      # no hardware — synthetic CSI, clearly flagged SIM (stage backup)
```

Then move through the space between the ESP32 and the router. Keep the path clear during
the 10-second calibration. Deps: `pyserial` + `websockets` (no numpy — pure-Python math).

## How it works (the loop)

1. **CSI parser** (`bridge.py`, `parse_csi_line`) — the ESP32 (Steven Hernandez ESP32-CSI-Tool
   firmware) prints `CSI_DATA,...,[im,re,im,re,...]` over USB. We take the interleaved
   imaginary/real int pairs per subcarrier and compute amplitude = √(im² + re²). Malformed
   lines return `None` and never crash the loop.
2. **Detector** (`Detector`) — a ~1.6 s sliding window of per-subcarrier amplitudes. We measure
   the **variance** of each subcarrier, **but on per-frame-normalized amplitudes** (each frame
   divided by its own mean power). That cancels WiFi power/rate bursts — which are bursty even
   in a still room and otherwise read as fake motion — while keeping the *relative* subcarrier
   changes that real movement causes. Normalize against a calibrated empty-room baseline → a
   0–1 motion score. Presence uses **hysteresis** (two thresholds + a hold timer) so it never
   flickers. State = `empty` / `still` / `motion`. All thresholds are constants at the top.
3. **WebSocket** — broadcasts one frame per CSI packet:
   `{"t", "live", "motion", "present", "state", "subcarriers": [...]}`. Serves the page too.

The web view (`index.html`) shows a big state readout, a live motion meter, a scrolling
amber subcarrier **waterfall** (the proof the channel reacts), a LIVE/SIM badge, and live
pkt/s. In live mode, if real CSI ever stops, it shows **NO SIGNAL** — it can't fake EMPTY.

## Firmware (the ESP32 side)

Flash [ESP32-CSI-Tool](https://github.com/StevenMHernandez/ESP32-CSI-Tool) `active_sta` onto
an ESP32 (we used an ESP32-S3). It associates to your 2.4 GHz network and self-pings to
generate a steady ~25–100 CSI packets/sec, printed over USB.

Building for ESP32-S3 on esp-idf v5.4 needed four small patches (the tool predates idf v5):
remove `#include "esp_spi_flash.h"`; `#ifdef`-guard `CONFIG_ESP_CONSOLE_UART_BAUDRATE`; lower
the socket task priority from 100 to 5 (idf v5 caps at 25); zero-init `wifi_csi_config_t`.
And in `sdkconfig.defaults`: `CONFIG_ESP_WIFI_CSI_ENABLED=y`, `CONFIG_SHOULD_COLLECT_CSI=y`,
`CONFIG_SHOULD_COLLECT_ONLY_LLTF=y`, `CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG=y` (CSI over USB),
SSID/password, `CONFIG_WIFI_CHANNEL=0` (auto-scan).

```bash
docker run --rm -v "$PWD:/work" -w /work/active_sta espressif/idf:v5.4 \
  bash -c "idf.py set-target esp32s3 && idf.py build"
# flash from host (Docker on macOS can't see USB serial):
python3 -m esptool --chip esp32s3 --port <port> -b 460800 write_flash @build/flash_args
```

> S3 note: the *running app* enumerates on a different serial port than ROM/download mode.
> If it's silent, power-cycle the board (unplug/replug) and use the app's port.
