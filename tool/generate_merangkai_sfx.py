#!/usr/bin/env python3
"""Generate short Merangkai game WAV assets (mono 44.1kHz 16-bit)."""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds"


def _env(i: int, n: int, attack: int, release: int) -> float:
    if n <= 0:
        return 0.0
    if i < attack:
        return i / attack if attack else 1.0
    if i > n - release:
        return max(0.0, (n - i) / release) if release else 0.0
    return 1.0


def sine(freq: float, duration: float, vol: float = 0.35, attack_ms: float = 2, release_ms: float = 8) -> list[float]:
    n = int(RATE * duration)
    attack = int(RATE * attack_ms / 1000)
    release = int(RATE * release_ms / 1000)
    return [
        vol * _env(i, n, attack, release) * math.sin(2 * math.pi * freq * (i / RATE))
        for i in range(n)
    ]


def noise_burst(duration: float, vol: float = 0.08) -> list[float]:
    import random

    random.seed(42)
    n = int(RATE * duration)
    release = int(RATE * 12 / 1000)
    return [
        vol * _env(i, n, 1, release) * (random.random() * 2 - 1)
        for i in range(n)
    ]


def concat(*parts: list[float]) -> list[float]:
    out: list[float] = []
    for p in parts:
        out.extend(p)
    return out


def write_wav(name: str, samples: list[float]) -> None:
    path = OUT / name
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.92 / peak if peak > 0 else 1.0
    frames = b"".join(
        struct.pack("<h", int(max(-32767, min(32767, s * scale * 32767)))) for s in samples
    )
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(frames)
    print(f"wrote {path} ({len(samples) / RATE * 1000:.0f} ms)")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    # Langkah 1-8: klik kayu + denting, naik per nada pentatonik (C D E G A)
    for step, semitone in enumerate([0, 2, 4, 7, 9, 12, 14, 16], start=1):
        ratio = 2 ** (semitone / 12)
        write_wav(
            f"merangkai_step_{step}.wav",
            concat(
                noise_burst(0.012, 0.05),
                sine(523.25 * ratio, 0.06, vol=0.22, release_ms=30),
            ),
        )

    # Lepas jari: nada turun singkat
    submit = concat(
        sine(520, 0.055, vol=0.2, release_ms=22),
        sine(390, 0.07, vol=0.16, release_ms=28),
    )

    # Kata valid: triad naik (puzzle-game)
    word_ok = concat(
        sine(523.25, 0.07, vol=0.26, release_ms=20),
        sine(659.25, 0.09, vol=0.24, release_ms=24),
        sine(783.99, 0.11, vol=0.22, release_ms=35),
    )

    # Miss: thud rendah, tidak menusuk
    word_miss = concat(
        sine(180, 0.09, vol=0.2, release_ms=40),
        sine(140, 0.08, vol=0.12, release_ms=50),
    )

    # Menang tantangan: arpeggio + sustain ringan
    win = concat(
        sine(523.25, 0.08, vol=0.24, release_ms=18),
        sine(659.25, 0.08, vol=0.24, release_ms=18),
        sine(783.99, 0.1, vol=0.26, release_ms=22),
        sine(1046.5, 0.16, vol=0.22, release_ms=80),
    )

    # Waktu / nyawa habis: tiga nada turun, lembut
    lose = concat(
        sine(392.0, 0.12, vol=0.22, release_ms=40),
        sine(329.63, 0.12, vol=0.2, release_ms=40),
        sine(261.63, 0.24, vol=0.2, release_ms=140),
    )

    write_wav("merangkai_submit.wav", submit)
    write_wav("merangkai_word_ok.wav", word_ok)
    write_wav("merangkai_word_miss.wav", word_miss)
    write_wav("merangkai_win.wav", win)
    write_wav("merangkai_lose.wav", lose)


if __name__ == "__main__":
    main()