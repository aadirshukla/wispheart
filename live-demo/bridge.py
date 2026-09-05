#!/usr/bin/env python3
"""
Wisp — single-link live motion/presence demo bridge.

One ESP32 (CSI receiver) listening to one WiFi transmitter (router/hotspot).
One radio link = one sensing path = one motion tripwire. Motion/presence only.
NO multi-zone, occupancy, localization, heart-rate, breathing, or pose.

Run:
    python3 bridge.py --serial /dev/cu.usbserial-XXatic   # live (ESP32-CSI-Tool firmware)
    python3 bridge.py                                      # live, auto-detect port
    python3 bridge.py --sim                                # no hardware, clearly flagged SIM

Then a browser opens to the demo page (or open index.html next to this file).

Console keys (when run in a terminal):  c = re-calibrate    m = inject motion (sim only)    q = quit
"""

import argparse
import asyncio
import json
import math
import os
import sys
import threading
import time
from collections import deque
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

# ============================================================================
# TUNABLES  — tweak these live during setup
# ============================================================================
WS_PORT          = 8765      # websocket port the web view connects to
HTTP_PORT        = 8766      # static server for the demo page
SERIAL_BAUD      = 115200    # ESP32-CSI-Tool default

WINDOW_SEC       = 1.0       # sliding window for the variance estimate (shorter = snappier, clears faster)
BASELINE_SEC     = 10.0      # empty-room calibration capture length
BASELINE_PCTL    = 0.30      # use a low percentile of calib samples (robust if someone moves)

NORM_SPAN        = 2.6       # variance ratio (window/baseline) that maps motion -> 1.0 (higher = less twitchy)
BASELINE_ADAPT   = 0.015     # slow EMA that tracks empty-room drift (only while EMPTY+calm)

PRESENT_ON       = 0.28      # motion >= this  -> become PRESENT (higher = needs clearer motion)
PRESENT_OFF      = 0.14      # motion <= this  counts as "low"
ABSENT_HOLD_SEC  = 0.8       # must stay low this long before returning to EMPTY (shorter = snappier clear)
MOTION_ON        = 0.42      # present + motion >= this -> MOTION  (else STILL)
MOTION_OFF       = 0.24      # present + motion <= this -> STILL

BROADCAST_HZ     = 120       # web-view poll cap (one frame per CSI packet, up to this rate)
SIM_HZ           = 30        # simulated packet rate
SIM_EVENT_PERIOD = 11.0      # seconds between automatic sim motion events
SIM_EVENT_LEN    = 2.0       # length of each automatic sim motion event
SIM_K            = 52        # simulated subcarrier count


# ============================================================================
# 1) CSI PARSER  — one small swappable function.
#    ESP32-CSI-Tool (Steven Hernandez) serial format: a CSV line beginning with
#    "CSI_DATA", ending in a bracketed space/comma-separated int array of
#    interleaved [imag, real] pairs per subcarrier. amplitude = sqrt(re^2+im^2).
#    Returns list[float] of per-subcarrier amplitudes, or None for any non-CSI
#    or malformed line. NEVER raises — a bad packet must not stop the loop.
# ============================================================================
def parse_csi_line(line: str):
    if "CSI_DATA" not in line:
        return None
    lb = line.find("[")
    rb = line.find("]", lb + 1)
    if lb < 0 or rb < 0:
        return None
    body = line[lb + 1:rb].strip()
    if not body:
        return None
    try:
        ints = [int(x) for x in body.replace(",", " ").split()]
    except ValueError:
        return None
    if len(ints) < 4:
        return None
    amps = []
    for i in range(0, len(ints) - 1, 2):
        im = ints[i]
        re = ints[i + 1]
        amps.append(math.sqrt(im * im + re * re))
    return amps or None


# ============================================================================
# 2) DETECTOR  — sliding-window variance vs rolling empty-room baseline,
#    presence by hysteresis. state = empty | still | motion.
# ============================================================================
class Detector:
    def __init__(self):
        self.win = deque()          # (timestamp, amps[])
        self.baseline = None        # empty-room mean-variance level
        self.present = False
        self.moving = False         # motion-state hysteresis latch
        self.low_since = None
        self.calibrating = False
        self._calib_until = 0.0
        self._calib_samples = []

    def start_calibration(self):
        self.calibrating = True
        self._calib_until = time.time() + BASELINE_SEC
        self._calib_samples = []

    def calib_remaining(self):
        return max(0.0, self._calib_until - time.time()) if self.calibrating else 0.0

    def _raw_motion(self):
        # mean across subcarriers of per-subcarrier variance over the window,
        # on PER-FRAME-NORMALIZED amplitudes. Dividing each CSI frame by its own
        # mean power cancels global power/AGC/rate bursts (which are NOT motion and
        # are bursty even in a still room) while keeping the relative subcarrier
        # shape changes that a moving hand/body actually causes.
        if len(self.win) < 3:
            return 0.0
        raw = [a for (_, a) in self.win]
        n = len(raw)
        k = min(len(a) for a in raw)
        if k == 0:
            return 0.0
        rows = []
        for a in raw:
            fm = 0.0
            for j in range(k):
                fm += a[j]
            fm = fm / k
            if fm < 1e-6:
                fm = 1e-6
            rows.append([a[j] / fm for j in range(k)])
        total = 0.0
        for j in range(k):
            s = 0.0
            for i in range(n):
                s += rows[i][j]
            m = s / n
            v = 0.0
            for i in range(n):
                d = rows[i][j] - m
                v += d * d
            total += v / n
        return total / k

    def add(self, amps, now):
        self.win.append((now, amps))
        cutoff = now - WINDOW_SEC
        while self.win and self.win[0][0] < cutoff:
            self.win.popleft()

        raw = self._raw_motion()

        if self.calibrating:
            self._calib_samples.append(raw)
            if now >= self._calib_until:
                vals = sorted(v for v in self._calib_samples if v > 0) or [raw]
                idx = min(len(vals) - 1, max(0, int(len(vals) * BASELINE_PCTL)))
                self.baseline = max(1e-6, vals[idx])
                self.calibrating = False
                self.present = False
                self.moving = False
                self.low_since = None
            return self._emit(now, 0.0, amps, present=False, state="empty")

        if self.baseline is None:               # not calibrated yet -> bootstrap
            self.baseline = max(1e-6, raw)

        ratio = raw / max(self.baseline, 1e-6)
        motion = (ratio - 1.0) / max(1e-6, (NORM_SPAN - 1.0))
        motion = 0.0 if motion < 0 else (1.0 if motion > 1.0 else motion)

        # presence hysteresis
        if motion >= PRESENT_ON:
            self.present = True
            self.low_since = None
        elif motion <= PRESENT_OFF:
            if self.low_since is None:
                self.low_since = now
            if self.present and (now - self.low_since) >= ABSENT_HOLD_SEC:
                self.present = False
        else:
            self.low_since = None

        # track empty-room drift only while genuinely empty + calm
        if not self.present and motion <= PRESENT_OFF:
            self.baseline = (1 - BASELINE_ADAPT) * self.baseline + BASELINE_ADAPT * raw

        # motion-vs-still hysteresis
        if motion >= MOTION_ON:
            self.moving = True
        elif motion <= MOTION_OFF:
            self.moving = False

        if not self.present:
            state = "empty"
        elif self.moving:
            state = "motion"
        else:
            state = "still"
        return self._emit(now, motion, amps, self.present, state)

    @staticmethod
    def _emit(now, motion, amps, present, state):
        return {
            "t": now,
            "motion": round(motion, 4),
            "present": bool(present),
            "state": state,
            "subcarriers": [round(a, 2) for a in amps],
        }


# ============================================================================
# Shared hub between the source thread and the asyncio websocket server.
# ============================================================================
class Hub:
    def __init__(self, live):
        self.live = live
        self.latest = {"t": time.time(), "live": live, "motion": 0.0,
                       "present": False, "state": "empty", "subcarriers": []}
        self.pps = 0.0
        self.connected = False        # serial port open / sim running
        self.calib_req = threading.Event()
        self.sim_motion_until = 0.0   # manual sim motion injection deadline
        self.stop = threading.Event()
        self.seq = 0                  # bumps on every new packet (drives true on-screen pkt/s)

    def publish(self, payload):
        payload["live"] = self.live
        self.latest = payload         # atomic reference swap
        self.seq += 1


# ============================================================================
# 3a) LIVE serial source
# ============================================================================
def autodetect_port():
    try:
        from serial.tools import list_ports
    except Exception:
        return None
    cands = []
    for p in list_ports.comports():
        dev = p.device or ""
        desc = (p.description or "") + " " + (p.manufacturer or "")
        score = 0
        low = (dev + " " + desc).lower()
        for kw in ("cp210", "ch340", "ch910", "wch", "slab", "usbserial", "espressif", "silicon labs"):
            if kw in low:
                score += 2
        if dev.startswith("/dev/cu."):   # prefer callout over tty on macOS
            score += 1
        if "usbmodem" in low:
            score += 1
        if score:
            cands.append((score, dev))
    cands.sort(reverse=True)
    return cands[0][1] if cands else None


def run_serial(hub: Hub, det: Detector, port: str, baud: int):
    import serial
    cnt = 0
    t_pps = time.time()
    while not hub.stop.is_set():
        ser = None
        try:
            # Open WITHOUT asserting DTR/RTS — on an ESP32-S3 USB-Serial-JTAG board
            # the default open holds the chip in download mode (silent). Deassert first.
            ser = serial.Serial()
            ser.port = port
            ser.baudrate = baud
            ser.timeout = 1
            ser.dtr = False
            ser.rts = False
            ser.open()
            hub.connected = True
            print(f"[serial] connected {port} @ {baud}")
            time.sleep(0.2)
            ser.reset_input_buffer()
            while not hub.stop.is_set():
                try:
                    raw = ser.readline()
                except Exception as e:
                    print(f"[serial] read error: {e}; reconnecting...")
                    break
                if not raw:
                    continue
                line = raw.decode("utf-8", "replace").strip()
                amps = parse_csi_line(line)
                if amps is None:
                    continue
                now = time.time()
                if hub.calib_req.is_set():
                    det.start_calibration()
                    hub.calib_req.clear()
                    print(f"[calibrate] capturing {BASELINE_SEC:.0f}s empty-room baseline...")
                hub.publish(det.add(amps, now))
                cnt += 1
                if now - t_pps >= 1.0:
                    hub.pps = cnt / (now - t_pps)
                    cnt = 0
                    t_pps = now
        except Exception as e:
            hub.connected = False
            print(f"[serial] {e}; retrying in 2s (is the ESP32-CSI-Tool board on {port}?)")
            time.sleep(2)
        finally:
            try:
                if ser:
                    ser.close()
            except Exception:
                pass
        hub.connected = False


# ============================================================================
# 3b) SIM source — believable CSI with injectable motion. NEVER passed as live.
# ============================================================================
def run_sim(hub: Hub, det: Detector):
    import random
    base = [12.0 + 5.0 * math.sin(i * 0.3) + 2.0 * math.cos(i * 0.11) for i in range(SIM_K)]
    t0 = time.time()
    dt = 1.0 / SIM_HZ
    cnt = 0
    t_pps = time.time()
    hub.connected = True
    print(f"[sim] generating {SIM_HZ}Hz CSI, auto motion every {SIM_EVENT_PERIOD:.0f}s "
          f"(press 'm' to inject, 'c' to recalibrate)")
    while not hub.stop.is_set():
        now = time.time()
        auto_evt = ((now - t0) % SIM_EVENT_PERIOD) < SIM_EVENT_LEN
        manual_evt = now < hub.sim_motion_until
        moving = auto_evt or manual_evt
        sigma = 2.6 if moving else 0.22
        amps = []
        for i in range(SIM_K):
            v = base[i] + random.gauss(0, sigma)
            if moving and random.random() < 0.35:
                v += random.gauss(0, 1.8)     # occasional deeper fades when someone crosses
            amps.append(v if v > 0 else 0.0)
        if hub.calib_req.is_set():
            det.start_calibration()
            hub.calib_req.clear()
            print(f"[calibrate] capturing {BASELINE_SEC:.0f}s empty-room baseline...")
        hub.publish(det.add(amps, now))
        cnt += 1
        if now - t_pps >= 1.0:
            hub.pps = cnt / (now - t_pps)
            cnt = 0
            t_pps = now
        time.sleep(dt)


# ============================================================================
# Static page server + websocket server + console + keyboard
# ============================================================================
def serve_static(directory, port):
    handler = partial(SimpleHTTPRequestHandler, directory=directory)
    ThreadingHTTPServer.allow_reuse_address = True
    try:
        httpd = ThreadingHTTPServer(("127.0.0.1", port), handler)
    except OSError as e:
        print(f"[error] can't serve the page on port {port}: {e}")
        print(f"        another bridge already running? kill it (pkill -f bridge.py) or pass --http-port")
        sys.exit(1)
    httpd.daemon_threads = True
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd


def stdin_keys(hub: Hub):
    if not sys.stdin or not sys.stdin.isatty():
        return
    for line in sys.stdin:
        c = line.strip().lower()[:1]
        if c == "c":
            hub.calib_req.set()
        elif c == "m":
            hub.sim_motion_until = time.time() + 2.0
            print("[sim] motion injected")
        elif c == "q":
            print("bye"); hub.stop.set(); os._exit(0)


async def ws_main(hub: Hub):
    import websockets
    clients = set()

    async def handler(ws):
        clients.add(ws)
        try:
            await ws.send(json.dumps(hub.latest))
            async for msg in ws:
                try:
                    data = json.loads(msg)
                except Exception:
                    continue
                if isinstance(data, dict) and data.get("cmd") == "calibrate":
                    hub.calib_req.set()
        except Exception:
            pass
        finally:
            clients.discard(ws)

    async def broadcaster():
        # send one frame per new packet (capped), so the page's pkt/s = the real CSI rate
        period = 1.0 / max(BROADCAST_HZ, 1)
        last = -1
        while True:
            if clients and hub.seq != last:
                last = hub.seq
                websockets.broadcast(clients, json.dumps(hub.latest))
            await asyncio.sleep(period)

    async def console(det: Detector):
        while True:
            await asyncio.sleep(1.0)
            p = hub.latest
            if det.calibrating:
                print(f"[calibrate] {det.calib_remaining():4.1f}s left  "
                      f"pps={hub.pps:5.1f}  (stay out of the path)")
            else:
                badge = "LIVE" if hub.live else "SIM "
                conn = "ok " if hub.connected else "..."
                bar = "#" * int(p['motion'] * 20)
                note = ""
                if hub.live and hub.pps < 0.5:
                    note = "   <- NO CSI: is this the ESP32-CSI-Tool board? nothing parsed"
                print(f"[{badge}] {conn} pps={hub.pps:5.1f}  motion={p['motion']:.2f} "
                      f"|{bar:<20}|  state={p['state'].upper():6}  present={p['present']}{note}")

    det = hub.detector
    async with websockets.serve(handler, "0.0.0.0", WS_PORT):
        print(f"[ws] listening on ws://localhost:{WS_PORT}")
        await asyncio.gather(broadcaster(), console(det))


def main():
    ap = argparse.ArgumentParser(description="Wisp single-link motion/presence bridge")
    ap.add_argument("--serial", metavar="PORT", help="serial port of the ESP32-CSI-Tool board (auto-detect if omitted)")
    ap.add_argument("--sim", action="store_true", help="generate fake CSI (no hardware) — flagged SIM, never live")
    ap.add_argument("--baud", type=int, default=SERIAL_BAUD)
    ap.add_argument("--http-port", type=int, default=HTTP_PORT, help="port for the demo page")
    ap.add_argument("--no-open", action="store_true", help="don't auto-open the browser")
    args = ap.parse_args()

    try:                                  # live console output (pps / motion) when piped or in a terminal
        sys.stdout.reconfigure(line_buffering=True)
    except Exception:
        pass

    here = os.path.dirname(os.path.abspath(__file__))
    det = Detector()
    det.start_calibration()                          # auto baseline on launch
    hub = Hub(live=not args.sim)
    hub.detector = det

    serve_static(here, args.http_port)
    url = f"http://localhost:{args.http_port}/index.html"
    print("=" * 64)
    print(f"  Wisp live motion/presence demo   {'[SIM — not live]' if args.sim else '[LIVE]'}")
    print(f"  open: {url}")
    print("=" * 64)

    if args.sim:
        threading.Thread(target=run_sim, args=(hub, det), daemon=True).start()
    else:
        port = args.serial or autodetect_port()
        if not port:
            print("[serial] no port given and none auto-detected.")
            print("         plug in the ESP32-CSI-Tool board, or run with --sim, or pass --serial /dev/cu.XXXX")
            sys.exit(1)
        print(f"[serial] using {port}")
        threading.Thread(target=run_serial, args=(hub, det, port, args.baud), daemon=True).start()

    threading.Thread(target=stdin_keys, args=(hub,), daemon=True).start()

    if not args.no_open:
        try:
            import webbrowser
            threading.Timer(0.8, lambda: webbrowser.open(url)).start()
        except Exception:
            pass

    try:
        asyncio.run(ws_main(hub))
    except OSError as e:
        print(f"[error] websocket port {WS_PORT} unavailable: {e}")
        print(f"        free it:  lsof -ti tcp:{WS_PORT} | xargs kill")
        sys.exit(1)
    except KeyboardInterrupt:
        hub.stop.set()
        print("\nbye")


if __name__ == "__main__":
    main()
