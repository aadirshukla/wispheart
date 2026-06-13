# WISP — WiFi Presence & Motion Sensing

**Turn any ESP32 into a through-wall motion sensor using WiFi CSI.**

WISP captures Channel State Information (CSI) from ESP32-S3 nodes and turns radio signal disturbances into real-time presence, motion, and coarse localization — no cameras, no wearables.

![ESP32 Ready](https://img.shields.io/badge/ESP32--S3-CSI%20streaming-purple.svg)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## How it works

Every WiFi frame disturbs the radio environment. When a person moves through a room, the subcarrier amplitudes and phases shift measurably. WISP reads those shifts from ESP32-S3 nodes running in promiscuous mode and streams the data to a Rust sensing server that drives a live dashboard.

```
ESP32-S3 (CSI capture) → UDP → sensing-server (Rust) → WebSocket → Observatory (browser)
```

---

## Hardware

- **ESP32-S3** (~$9 each) — the only supported chip; dual-core Xtensa required for CSI DSP
- 1 node: presence + motion detection
- 2–3 nodes: coarse bistatic localization (energy-weighted position along node baseline)

---

## Quick start

### 1. Flash firmware

```bash
python -m esptool --chip esp32s3 --port /dev/cu.usbmodem101 --baud 460800 \
  write_flash 0x0 firmware/esp32-csi-node/build/bootloader/bootloader.bin \
  0x8000 firmware/esp32-csi-node/build/partition_table/partition-table.bin \
  0xf000 firmware/esp32-csi-node/build/ota_data_initial.bin \
  0x20000 firmware/esp32-csi-node/build/esp32-csi-node.bin
```

### 2. Provision WiFi

```bash
python firmware/esp32-csi-node/provision.py \
  --port /dev/cu.usbmodem101 \
  --ssid "YourNetwork" --password "yourpassword" \
  --target-ip 192.168.x.x \
  --node-id 1 --tdm-slot 0 --tdm-total 1
```

### 3. Start the sensing server

```bash
cd v2
cargo build -p wifi-densepose-sensing-server --bin sensing-server
./target/debug/sensing-server --source esp32 --http-port 8080 --ws-port 8765 --udp-port 5005
```

### 4. Open the dashboard

```
http://localhost:8080/ui/observatory.html
```

---

## Multi-node setup (2–3 ESP32s)

Provision each board with a different `--node-id` and matching `--tdm-slot`:

| Board | node-id | tdm-slot | tdm-total |
|-------|---------|----------|-----------|
| Node 1 | 1 | 0 | 3 |
| Node 2 | 2 | 1 | 3 |
| Node 3 | 3 | 2 | 3 |

The server fuses all nodes for coarse 2D position tracking.

---

## Project layout

```
firmware/esp32-csi-node/   ESP32 C firmware (CSI capture, self-ping, NVS config)
v2/crates/
  wifi-densepose-sensing-server/   Rust Axum server (UDP ingest, WS broadcast)
ui/observatory/                    Live presence dashboard (three.js figure)
```

---

## Requirements

- **ESP-IDF v5.4** — required for split driver components
- **Rust 1.85+**
- Python 3.10+ with `esptool`, `pyserial`

---

## License

MIT
