#!/usr/bin/env python3
"""Generate serene, pop-free bespoke Sky acoustic micro-SFX for HEUREKA.

Synthesizes 5 small 44.1kHz 16-bit mono WAV files in `assets/audio/`:
  - tap_cloud.wav          : Soft felt-glass ping (D5 + warm octave overtone)
  - collision_spark.wav    : Luminous ascending D-Lydian chord shimmer
  - mutate_chime.wav       : Crystalline fifth interval (A5 -> E6)
  - keep_orbit.wav         : Warm grounding dyad (G4 + D5)
  - save_constellation.wav : Serene starlight triad cadence (D5 -> A5 -> D6)
"""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

SAMPLE_RATE = 44_100
OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "audio"


def smooth_envelope(t: float, duration: float, attack: float = 0.008) -> float:
    if t < 0.0 or t >= duration:
        return 0.0
    if t < attack:
        # Half-cosine ramp up -> zero click
        return 0.5 * (1.0 - math.cos(math.pi * t / attack))
    decay_t = (t - attack) / max(1e-6, duration - attack)
    # Natural acoustic exponential decay + smooth tail fade to exact zero
    exp_decay = math.exp(-4.6 * decay_t)
    tail_fade = 1.0 if decay_t < 0.85 else 0.5 * (1.0 + math.cos(math.pi * (decay_t - 0.85) / 0.15))
    return exp_decay * tail_fade


def add_tone(
    buf: list[float],
    start_s: float,
    duration_s: float,
    freq: float,
    amp: float,
    harmonics: tuple[tuple[float, float], ...] = ((1.0, 1.0), (2.0, 0.24), (3.0, 0.06)),
    attack: float = 0.009,
) -> None:
    start_idx = int(start_s * SAMPLE_RATE)
    count = int(duration_s * SAMPLE_RATE)
    for i in range(count):
        idx = start_idx + i
        if idx >= len(buf):
            break
        t = i / SAMPLE_RATE
        env = smooth_envelope(t, duration_s, attack=attack)
        sample = 0.0
        for mult, weight in harmonics:
            # Subtle warm pitch drift on higher harmonics
            sample += weight * math.sin(2.0 * math.pi * (freq * mult) * t)
        buf[idx] += amp * env * sample


def write_wav(path: Path, samples: list[float], target_peak: float = 0.52) -> None:
    peak = max((abs(s) for s in samples), default=1.0)
    scale = (target_peak / peak) if peak > 1e-6 else 1.0
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * scale))
            frames.extend(struct.pack("<h", int(round(v * 32767))))
        wf.writeframes(bytes(frames))


def build_tap_cloud() -> list[float]:
    buf = [0.0] * int(0.16 * SAMPLE_RATE)
    add_tone(buf, 0.0, 0.15, 587.33, 0.85, ((1.0, 1.0), (2.0, 0.18)), attack=0.006)  # D5
    add_tone(buf, 0.005, 0.12, 1174.66, 0.22, ((1.0, 1.0),), attack=0.005)  # D6 shimmer
    return buf


def build_collision_spark() -> list[float]:
    buf = [0.0] * int(0.46 * SAMPLE_RATE)
    # Ascending D-Lydian bloom: D5 -> F#5 -> A5 -> C#6
    notes = [
        (0.000, 0.34, 587.33, 0.72),
        (0.048, 0.34, 739.99, 0.68),
        (0.096, 0.33, 880.00, 0.64),
        (0.145, 0.30, 1108.73, 0.55),
    ]
    for start, dur, freq, amp in notes:
        add_tone(buf, start, dur, freq, amp, ((1.0, 1.0), (2.0, 0.25), (3.0, 0.07)))
    return buf


def build_mutate_chime() -> list[float]:
    buf = [0.0] * int(0.28 * SAMPLE_RATE)
    # Crystalline rising fifth: A5 -> E6
    add_tone(buf, 0.000, 0.20, 880.00, 0.70, ((1.0, 1.0), (2.0, 0.22)), attack=0.007)
    add_tone(buf, 0.055, 0.22, 1318.51, 0.62, ((1.0, 1.0), (2.0, 0.15)), attack=0.007)
    return buf


def build_keep_orbit() -> list[float]:
    buf = [0.0] * int(0.32 * SAMPLE_RATE)
    # Warm grounding fifth dyad: G4 + D5
    add_tone(buf, 0.000, 0.30, 392.00, 0.78, ((1.0, 1.0), (2.0, 0.20)), attack=0.012)
    add_tone(buf, 0.025, 0.28, 587.33, 0.65, ((1.0, 1.0), (2.0, 0.16)), attack=0.012)
    return buf


def build_save_constellation() -> list[float]:
    buf = [0.0] * int(0.42 * SAMPLE_RATE)
    # Serene starlight cadence: D5 -> A5 -> D6
    add_tone(buf, 0.000, 0.28, 587.33, 0.68, ((1.0, 1.0), (2.0, 0.20)))
    add_tone(buf, 0.065, 0.28, 880.00, 0.66, ((1.0, 1.0), (2.0, 0.18)))
    add_tone(buf, 0.130, 0.28, 1174.66, 0.62, ((1.0, 1.0), (2.0, 0.12)))
    return buf


def main() -> None:
    specs = {
        "tap_cloud.wav": (build_tap_cloud(), 0.42),
        "collision_spark.wav": (build_collision_spark(), 0.56),
        "mutate_chime.wav": (build_mutate_chime(), 0.46),
        "keep_orbit.wav": (build_keep_orbit(), 0.48),
        "save_constellation.wav": (build_save_constellation(), 0.52),
    }
    total_bytes = 0
    for name, (samples, peak) in specs.items():
        out = OUT_DIR / name
        write_wav(out, samples, target_peak=peak)
        size = out.stat().st_size
        total_bytes += size
        print(f"Generated {out.name}: {size:,} bytes ({len(samples) / SAMPLE_RATE:.2f}s)")
    print(f"Total audio assets: {total_bytes:,} bytes across {len(specs)} files.")


if __name__ == "__main__":
    main()
