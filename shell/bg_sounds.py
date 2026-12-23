#!/usr/bin/env python3
"""Procedural ambient audio synthesizer for Ambrosia Accessibility Background Sounds.

Generates original, continuous 24 kHz 16-bit signed little-endian stereo PCM to stdout
for all six macOS Background Sound profiles:
  Rain, Ocean, Stream, Balanced Noise, Bright Noise, Dark Noise.
"""
import argparse
import array
import math
import random
import shutil
import signal
import subprocess
import sys


RATE = 24000
CHUNK = 1200  # 50 ms per chunk


def make_generator(kind: str, volume: float, seed: int | None = None, eq: str = "Off"):
    rng = random.Random(seed)
    raw_vol = float(volume)
    vol = 0.0 if not math.isfinite(raw_vol) else max(0.0, min(1.0, raw_vol))
    gain = vol * vol * 0.42  # perceptual loudness curve, safe headroom
    name = (kind or "Rain").strip().lower()
    eq_mode = (eq or "Off").strip().lower()

    # Shared per-channel filter states (left, right)
    b0 = [0.0, 0.0]
    b1 = [0.0, 0.0]
    b2 = [0.0, 0.0]
    brown = [0.0, 0.0]
    lp = [0.0, 0.0]
    eq_lp = [0.0, 0.0]
    drop_env = [0.0, 0.0]
    drop_phase = [0.0, 0.0]
    drop_freq = [1800.0, 2100.0]
    t = 0

    def pink(ch: int, w: float) -> float:
        b0[ch] = 0.99765 * b0[ch] + w * 0.0990460
        b1[ch] = 0.96300 * b1[ch] + w * 0.2965164
        b2[ch] = 0.57000 * b2[ch] + w * 1.0526913
        return (b0[ch] + b1[ch] + b2[ch] + w * 0.1848) * 0.22

    def next_chunk(frames: int) -> bytes:
        nonlocal t
        buf = array.array("h", [0]) * (frames * 2)
        for i in range(frames):
            t += 1
            for ch in (0, 1):
                w = rng.uniform(-1.0, 1.0)
                if name == "dark noise":
                    brown[ch] = (brown[ch] + w * 0.06) * 0.985
                    s = brown[ch] * 1.9
                elif name == "bright noise":
                    lp[ch] = lp[ch] * 0.35 + w * 0.65
                    s = lp[ch] * 0.58
                elif name == "balanced noise":
                    s = pink(ch, w) * 0.92
                elif name == "ocean":
                    p = pink(ch, w)
                    brown[ch] = (brown[ch] + w * 0.05) * 0.988
                    # Slow stereo ocean wave swells (~9s and ~14s periods)
                    sec = t / RATE
                    phase = 0.0 if ch == 0 else 0.7
                    swell = 0.52 + 0.34 * math.sin(2.0 * math.pi * 0.11 * sec + phase) \
                        + 0.14 * math.sin(2.0 * math.pi * 0.07 * sec + phase * 1.3)
                    s = (brown[ch] * 1.5 + p * 0.55) * max(0.18, swell)
                elif name == "stream":
                    p = pink(ch, w)
                    lp[ch] = lp[ch] * 0.78 + p * 0.22
                    hp = p - lp[ch]
                    sec = t / RATE
                    ripple = 0.78 + 0.22 * math.sin(2.0 * math.pi * (0.45 + 0.13 * ch) * sec)
                    s = (lp[ch] * 0.75 + hp * 0.85) * ripple
                else:  # Rain (default)
                    p = pink(ch, w)
                    if rng.random() < 0.0018:
                        drop_env[ch] = rng.uniform(0.18, 0.45)
                        drop_freq[ch] = rng.uniform(1100.0, 2900.0)
                        drop_phase[ch] = 0.0
                    drop = 0.0
                    if drop_env[ch] > 0.002:
                        drop = math.sin(drop_phase[ch]) * drop_env[ch]
                        drop_phase[ch] += 2.0 * math.pi * drop_freq[ch] / RATE
                        drop_env[ch] *= 0.992
                    s = p * 0.82 + drop * 0.45

                if eq_mode == "warm":
                    eq_lp[ch] = eq_lp[ch] * 0.86 + s * 0.14
                    s = eq_lp[ch] * 1.25 + (s - eq_lp[ch]) * 0.45
                elif eq_mode == "soft":
                    eq_lp[ch] = eq_lp[ch] * 0.78 + s * 0.22
                    s = eq_lp[ch] * 1.05 + (s - eq_lp[ch]) * 0.65
                elif eq_mode == "crisp":
                    eq_lp[ch] = eq_lp[ch] * 0.82 + s * 0.18
                    s = eq_lp[ch] * 0.75 + (s - eq_lp[ch]) * 1.45
                elif eq_mode == "balanced":
                    eq_lp[ch] = eq_lp[ch] * 0.84 + s * 0.16
                    s = eq_lp[ch] * 1.0 + (s - eq_lp[ch]) * 1.05

                val = max(-0.98, min(0.98, s * gain))
                buf[i * 2 + ch] = int(val * 32767.0)
        return buf.tobytes()

    return next_chunk


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kind", default="Rain")
    ap.add_argument("--volume", type=float, default=0.6)
    ap.add_argument("--eq", default="Off")
    ap.add_argument("--frames", type=int, default=0, help="If >0, emit exactly N frames and exit")
    ap.add_argument("--seed", type=int, default=None)
    ap.add_argument("--play", action="store_true", help="Pipe PCM directly into pw-play/paplay with SIGTERM cleanup")
    args = ap.parse_args()

    gen = make_generator(args.kind, args.volume, args.seed, args.eq)
    proc = None
    out = sys.stdout.buffer
    if args.play:
        if shutil.which("pw-play"):
            cmd = ["pw-play", "--media-name", "Ambrosia Background Sounds", "--raw", "--rate", str(RATE), "--channels", "2", "--format", "s16", "-"]
        elif shutil.which("paplay"):
            cmd = ["paplay", "--client-name=Ambrosia Background Sounds", "--raw", f"--rate={RATE}", "--channels=2", "--format=s16le", "-"]
        else:
            return 0
        proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
        out = proc.stdin

    stop = False

    def handle_stop(_signum, _frame):
        nonlocal stop
        stop = True
        if proc is not None and proc.poll() is None:
            try:
                proc.terminate()
            except OSError:
                pass

    signal.signal(signal.SIGTERM, handle_stop)
    signal.signal(signal.SIGINT, handle_stop)

    remaining = max(0, args.frames)
    try:
        while not stop and out is not None:
            n = min(CHUNK, remaining) if remaining > 0 else CHUNK
            out.write(gen(n))
            out.flush()
            if remaining > 0:
                remaining -= n
                if remaining <= 0:
                    break
    except (BrokenPipeError, KeyboardInterrupt, OSError):
        pass
    finally:
        if proc is not None:
            try:
                if proc.stdin:
                    proc.stdin.close()
            except OSError:
                pass
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=1.0)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
