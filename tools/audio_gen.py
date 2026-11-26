#!/usr/bin/env python3
"""KAALRATRI original audio generator.

All music and sound effects in the game are synthesized here from scratch with
numpy (no samples, no copyrighted material). Output: 44.1 kHz WAV / OGG.
"""
import hashlib
import math
import os
import re
import subprocess
import sys
import wave

import numpy as np

SR = 44100
RNG = np.random.default_rng(20260826)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MUSIC = os.path.join(ROOT, "assets", "audio", "music")
SFX = os.path.join(ROOT, "assets", "audio", "sfx")
VOICE = os.path.join(ROOT, "assets", "audio", "voice")
for d in (MUSIC, SFX, VOICE):
    os.makedirs(d, exist_ok=True)


# ----------------------------------------------------------------- utilities
def ns(dur):
    return max(1, int(dur * SR))


def tt(dur):
    return np.arange(ns(dur)) / SR


def env_ad(n, attack=0.01, decay=0.4, power=2.0):
    a = max(1, int(attack * SR))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a) ** 0.6
    d = np.linspace(0, 1, n - a) if n > a else np.array([])
    e[a:] = (1 - d) ** power
    return e


def env_adsr(n, a=0.01, d=0.1, s=0.7, r=0.2):
    e = np.zeros(n)
    ai = min(n, max(1, int(a * SR)))
    di = min(n - ai, max(1, int(d * SR)))
    ri = min(n - ai - di, max(1, int(r * SR)))
    si = max(0, n - ai - di - ri)
    e[:ai] = np.linspace(0, 1, ai)
    if di:
        e[ai:ai + di] = np.linspace(1, s, di)
    if si:
        e[ai + di:ai + di + si] = s
    if ri:
        e[ai + di + si:] = np.linspace(s, 0, ri)
    return e


def osc(freq, dur, kind="sine", phase=0.0):
    n = ns(dur)
    t = np.arange(n) / SR
    f = np.asarray(freq) if np.ndim(freq) else np.full(n, float(freq))
    if np.ndim(freq):
        f = np.interp(np.arange(n), np.linspace(0, n - 1, len(freq)), freq)
    ph = 2 * np.pi * np.cumsum(f) / SR + phase
    if kind == "sine":
        return np.sin(ph)
    if kind == "saw":
        return 2.0 * ((ph / (2 * np.pi)) % 1.0) - 1.0
    if kind == "tri":
        return 2.0 * np.abs(2.0 * ((ph / (2 * np.pi)) % 1.0) - 1.0) - 1.0
    if kind == "square":
        return np.sign(np.sin(ph))
    return np.sin(ph)


def lowpass(x, cutoff, order=2):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    mask = 1.0 / (1.0 + (f / max(cutoff, 20.0)) ** (2 * order))
    return np.fft.irfft(X * mask, len(x))


def highpass(x, cutoff, order=2):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    mask = 1.0 - 1.0 / (1.0 + (f / max(cutoff, 20.0)) ** (2 * order))
    return np.fft.irfft(X * mask, len(x))


def bandpass(x, center, width):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    mask = np.exp(-0.5 * ((f - center) / max(width, 20.0)) ** 2)
    return np.fft.irfft(X * mask, len(x))


def formants(x, pairs):
    """pairs: [(center, width, gain), ...]"""
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    mask = np.zeros_like(f)
    for c, w, g in pairs:
        mask += g * np.exp(-0.5 * ((f - c) / max(w, 20.0)) ** 2)
    return np.fft.irfft(X * mask, len(x))


def reverb(x, rt=2.0, mix=0.28, seed=1):
    r = np.random.default_rng(seed)
    n = ns(rt)
    ir = r.normal(0, 1, n) * np.exp(-np.arange(n) / (rt * SR / 3.0))
    ir[:int(0.012 * SR)] *= np.linspace(0, 1, int(0.012 * SR))
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    L = len(x) + len(ir) - 1
    nfft = 1 << (L - 1).bit_length()
    wet = np.fft.irfft(np.fft.rfft(x, nfft) * np.fft.rfft(ir, nfft), nfft)[:len(x)]
    return (1 - mix) * x + mix * wet


def pluck(freq, dur, bright=0.5, decay=0.996, bend=0.0):
    n = ns(dur)
    N = max(2, int(SR / freq))
    buf = RNG.uniform(-1, 1, N)
    out = np.zeros(n)
    idx = 0
    for i in range(n):
        v = buf[idx]
        nxt = buf[(idx + 1) % N]
        buf[idx] = decay * (bright * v + (1 - bright) * 0.5 * (v + nxt))
        out[i] = v
        idx = (idx + 1) % N
    if bend:
        # subtle upward sitar-like bend
        out *= (1.0 + bend * np.linspace(0, 1, n))
    return out * env_ad(n, 0.003, dur, 1.6)


def bell(freq, dur=4.0, amp=1.0, bright=1.0):
    n = ns(dur)
    out = np.zeros(n)
    partials = [(1.0, 1.0, 1.0), (2.01, 0.55, 0.65), (2.76, 0.35, 0.45),
                (4.07, 0.22, 0.3), (5.43, 0.14, 0.2), (6.79, 0.08, 0.12)]
    for ratio, a, d in partials:
        k = np.exp(-np.arange(n) / (SR * d * dur * 0.28))
        out += a * np.sin(2 * np.pi * freq * ratio * np.arange(n) / SR) * k
    out *= env_ad(n, 0.004, 0.2, 2.2)
    out = lowpass(out, 3500 + 6000 * bright)
    return out * amp


def noise(dur, low=20, high=12000):
    n = ns(dur)
    x = RNG.normal(0, 1, n)
    x = lowpass(x, high)
    x = highpass(x, low)
    return x


def thump(freq=55, dur=0.5, amp=1.0, click=0.0):
    n = ns(dur)
    t = np.arange(n) / SR
    f = freq * (1.0 + 2.2 * np.exp(-t * 18))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 7.0)
    if click:
        x[:int(0.01 * SR)] += RNG.normal(0, click, int(0.01 * SR))
    return x * amp


def add(track, sound, at):
    i = int(at * SR)
    j = min(len(track), i + len(sound))
    if i >= len(track):
        return
    track[i:j] += sound[:j - i]


def normalize(x, peak=0.92):
    m = np.max(np.abs(x)) + 1e-9
    return x / m * peak


def loopify(x, fade=0.35):
    f = int(fade * SR)
    if len(x) < f * 3:
        return x
    head = x[:f].copy()
    tail = x[-f:].copy()
    x[:f] = head * np.linspace(0, 1, f) + tail * np.linspace(1, 0, f)
    return x[:-f]


def write_wav(path, x, sr=SR, stereo=False):
    if stereo:
        if x.ndim == 1:
            x = np.stack([x, x], axis=1)
    else:
        if x.ndim == 2:
            x = x.mean(axis=1)
    x = np.clip(x, -1.0, 1.0)
    data = (x * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(2 if stereo else 1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(data.tobytes())


def to_ogg(wav_path, ogg_path, quality=4):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path,
                    "-c:a", "libvorbis", "-q:a", str(quality), ogg_path],
                   check=False)
    try:
        os.remove(wav_path)
    except OSError:
        pass


def stereoize(mono, width=0.14, seed=1):
    d = int(width * SR)
    r = np.random.default_rng(seed).normal(0, 1, len(mono))
    right = np.copy(mono)
    right[d:] = mono[:-d]
    right = 0.88 * right + 0.12 * r
    return np.stack([mono, right], axis=1)


# --------------------------------------------------------------------- music
def drone(freqs, dur, amp=0.2, detune=0.12, lfo=0.07):
    n = ns(dur)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for i, f in enumerate(freqs):
        for d in (-detune, 0.0, detune):
            out += np.sin(2 * np.pi * (f + d) * t + i * 0.7) / (1.0 + i)
    l = 0.7 + 0.3 * np.sin(2 * np.pi * lfo * t)
    out *= l
    out = lowpass(out, 900)
    return out * amp


def tanpura(freq, dur, period=2.0, amp=0.16):
    out = np.zeros(ns(dur))
    pattern = [1.0, 0.5, 0.75, 0.5, 1.0, 0.66, 0.5, 0.75]
    t = 0.0
    k = 0
    while t < dur:
        f = freq * pattern[k % len(pattern)]
        p = pluck(f, min(4.0, dur - t), 0.45, 0.995)
        add(out, p * amp, t)
        t += period / 2.0
        k += 1
    return out


def bansuri(freq, dur, amp=0.12):
    n = ns(dur)
    t = np.arange(n) / SR
    vib = 1.0 + 0.006 * np.sin(2 * np.pi * 5.2 * t + 0.5)
    x = osc(freq * vib, dur, "sine")
    x += 0.25 * osc(freq * 2 * vib, dur, "sine")
    x += 0.08 * osc(freq * 3 * vib, dur, "sine")
    breath = bandpass(RNG.normal(0, 1, n), freq * 1.4, freq * 0.6)
    x = x * 0.7 + breath * 0.25
    x *= env_adsr(n, 0.12, 0.2, 0.75, 0.6)
    return x * amp


def choir(freqs, dur, amp=0.12):
    out = np.zeros(ns(dur))
    for i, f in enumerate(freqs):
        for det in (-0.25, 0.0, 0.25):
            out += osc(f + det, dur, "saw") / (3.0 + i)
    out = formants(out, [(520, 120, 1.0), (850, 160, 0.6), (2400, 500, 0.25)])
    out = lowpass(out, 3000)
    out *= env_adsr(len(out), 1.5, 1.0, 0.8, 2.0)
    return out * amp


def drum_kick(dur=0.35, amp=0.9):
    n = ns(dur)
    t = np.arange(n) / SR
    f = 90 * np.exp(-t * 10) + 42
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 8)
    x += RNG.normal(0, 0.15, n)[:n] * np.exp(-t * 40)
    return x * amp


def drum_frame(dur=0.5, amp=0.5):
    x = noise(dur, 80, 2400) * env_ad(ns(dur), 0.002, dur, 3.0)
    x += thump(120, dur, 0.4, 0.2)
    return x * amp


def hat(dur=0.09, amp=0.18):
    return highpass(noise(dur, 4000, 16000), 5000) * env_ad(ns(dur), 0.001, dur, 3.0) * amp


def make_menu():
    dur = 42.0
    out = np.zeros(ns(dur))
    add(out, drone([73.42, 110.0, 146.83], dur, 0.22), 0)
    add(out, tanpura(146.83, dur, 2.4, 0.12), 0)
    scale = [293.66, 349.23, 392.0, 440.0, 523.25, 587.33]
    times = [2, 7.5, 12, 19, 24, 31, 37]
    for i, t in enumerate(times):
        f = scale[i % len(scale)] * (0.5 if i % 3 == 0 else 1.0)
        add(out, bansuri(f, 4.5, 0.10), t)
        add(out, bell(f * 2, 5.0, 0.05), t + 0.2)
    for i in range(8):
        add(out, bell(146.83 * 2, 5.0, 0.035, 0.5), 3 + i * 5.3)
    add(out, thump(42, 0.8, 0.1), 0.5)
    out = reverb(out, 2.8, 0.32, 3)
    return loopify(normalize(out, 0.82))


def make_explore():
    dur = 48.0
    out = np.zeros(ns(dur))
    add(out, drone([98.0, 146.83, 196.0], dur, 0.18, 0.16, 0.05), 0)
    add(out, tanpura(196.0, dur, 3.0, 0.08), 0)
    scale = [196.0, 220.0, 233.08, 293.66, 311.13, 392.0]
    for i in range(14):
        t = 1.5 + i * 3.3
        if t > dur - 4:
            break
        f = scale[i % len(scale)]
        add(out, pluck(f, 3.5, 0.5, 0.994), t)
        if i % 4 == 1:
            add(out, bell(f * 2, 4.0, 0.04), t + 0.5)
    wind = lowpass(RNG.normal(0, 1, ns(dur)), 600)
    wind *= 0.4 + 0.3 * np.sin(2 * np.pi * 0.035 * np.arange(ns(dur)) / SR)
    add(out, wind * 0.08, 0)
    out = reverb(out, 3.2, 0.3, 5)
    return loopify(normalize(out, 0.78))


def make_haunt():
    dur = 40.0
    out = np.zeros(ns(dur))
    add(out, drone([73.42, 77.78, 110.0, 146.83], dur, 0.17, 0.22, 0.03), 0)
    # dissonant high string cluster
    for i, f in enumerate([466.16, 493.88, 554.37]):
        x = osc(f, dur, "saw") * 0.03
        x *= 0.5 + 0.5 * np.sin(2 * np.pi * (0.05 + i * 0.01) * np.arange(ns(dur)) / SR)
        add(out, lowpass(x, 1800), 0)
    for i in range(16):
        t = 1.0 + i * 2.4
        if t > dur - 3:
            break
        add(out, noise(1.4, 300, 5000) * 0.05 * env_ad(ns(1.4), 0.2, 1.2, 1.5), t)
        if i % 4 == 2:
            add(out, bell(110 * (i % 5 + 1), 4.0, 0.05, 0.2), t + 0.8)
    for bi in range(10):
        add(out, thump(38, 0.5, 0.16), bi * 3.9)
        add(out, thump(36, 0.4, 0.12), bi * 3.9 + 0.28)
    out = reverb(out, 3.8, 0.35, 7)
    return loopify(normalize(out, 0.8))


def make_chase():
    bpm = 126.0
    beat = 60.0 / bpm
    bars = 16
    dur = bars * 4 * beat
    out = np.zeros(ns(dur))
    add(out, drone([73.42, 146.83, 155.56], dur, 0.14, 0.2, 0.2), 0)
    for b in range(bars * 4):
        t = b * beat
        if b % 4 in (0, 2):
            add(out, drum_kick(0.35, 0.8), t)
        if b % 4 in (1, 3):
            add(out, drum_frame(0.35, 0.5), t)
        add(out, hat(0.07, 0.12 if b % 2 == 0 else 0.07), t)
        if b % 8 == 7:
            add(out, noise(0.3, 2000, 12000) * 0.15, t)
    bass_notes = [73.42, 73.42, 87.31, 73.42, 82.41, 73.42, 77.78, 69.3]
    for bar in range(bars):
        f = bass_notes[bar % len(bass_notes)]
        for q in range(8):
            t = bar * 4 * beat + q * beat / 2
            x = lowpass(osc(f, beat * 0.42, "saw"), 300) * env_ad(ns(beat * 0.42), 0.004, 0.2, 2.0)
            add(out, x * 0.20, t)
    for i in range(bars * 2):
        t = i * 2 * beat
        f = [233.08, 246.94, 293.66][i % 3]
        add(out, bandpass(osc(f, 0.8, "saw"), 900, 500) * 0.05 * env_ad(ns(0.8), 0.02, 0.7, 2), t)
    out = reverb(out, 1.6, 0.18, 9)
    return loopify(normalize(out, 0.9))


def make_boss():
    bpm = 96.0
    beat = 60.0 / bpm
    bars = 16
    dur = bars * 4 * beat
    out = np.zeros(ns(dur))
    add(out, drone([55.0, 82.41, 110.0, 116.54], dur, 0.2, 0.25, 0.12), 0)
    for b in range(bars * 4):
        t = b * beat
        if b % 4 == 0:
            add(out, drum_kick(0.6, 1.0), t)
            add(out, thump(45, 1.0, 0.5), t)
        if b % 4 == 2:
            add(out, drum_frame(0.6, 0.6), t)
        if b % 2 == 1:
            add(out, drum_frame(0.3, 0.35), t + beat * 0.5)
        if b % 8 == 4:
            add(out, noise(1.4, 300, 9000) * 0.10, t)
    for bar in range(bars):
        t0 = bar * 4 * beat
        root = [55.0, 55.0, 58.27, 51.91][bar % 4]
        for q, f in enumerate([root, root * 2, root * 1.5, root * 2]):
            x = formants(osc(f, beat * 1.1, "saw"), [(400, 120, 1), (800, 200, 0.7), (2600, 700, 0.2)])
            add(out, x * 0.06 * env_ad(ns(beat * 1.1), 0.05, 0.9, 2.0), t0 + q * beat)
        if bar % 4 == 3:
            add(out, bell(root * 4, 4.0, 0.08), t0)
    # chanting-like formant texture
    chant = formants(osc(110.0, dur, "saw") + 0.5 * osc(55.0, dur, "saw"),
                     [(700, 130, 1.0), (1220, 220, 0.55), (2600, 600, 0.2)])
    chant *= (0.5 + 0.5 * np.sin(2 * np.pi * 0.25 * np.arange(ns(dur)) / SR))
    add(out, chant * 0.07, 0)
    out = reverb(out, 2.4, 0.24, 11)
    return loopify(normalize(out, 0.92))


def make_mystic():
    dur = 44.0
    out = np.zeros(ns(dur))
    add(out, drone([110.0, 146.83, 220.0], dur, 0.13, 0.1, 0.04), 0)
    add(out, tanpura(220.0, dur, 3.2, 0.07), 0)
    add(out, choir([220.0, 261.63, 329.63], dur, 0.10), 0)
    for i in range(11):
        t = 1.0 + i * 4.0
        if t > dur - 5:
            break
        f = [220.0, 293.66, 329.63, 440.0][i % 4]
        add(out, bell(f, 6.0, 0.09, 0.8), t)
    melody = [(293.66, 4), (329.63, 2), (440.0, 5), (392.0, 3), (329.63, 4)]
    t = 4.0
    for f, d in melody:
        add(out, bansuri(f, d, 0.09), t)
        t += d + 1.5
        if t > dur - 6:
            break
    out = reverb(out, 4.0, 0.38, 13)
    return loopify(normalize(out, 0.8))


def make_tension():
    dur = 36.0
    out = np.zeros(ns(dur))
    add(out, drone([55.0, 110.0, 155.56], dur, 0.16, 0.12, 0.15), 0)
    for i in range(int(dur * 2)):
        t = i * 0.5
        x = lowpass(osc(55, 0.12, "square"), 220) * env_ad(ns(0.12), 0.002, 0.1, 2)
        add(out, x * 0.08, t)
    for i in range(7):
        add(out, thump(40, 0.6, 0.2), 1 + i * 4.8)
    for i in range(9):
        x = noise(0.05, 3000, 12000) * 0.05
        add(out, x, 2.2 + i * 1.7)
    out = reverb(out, 2.6, 0.25, 15)
    return loopify(normalize(out, 0.8))


def make_emotional():
    dur = 40.0
    out = np.zeros(ns(dur))
    chords = [(146.83, 174.61, 220.0), (116.54, 146.83, 174.61), (174.61, 220.0, 261.63), (130.81, 164.81, 196.0)]
    for i, ch in enumerate(chords * 2):
        t = i * 5.0
        if t > dur - 6:
            break
        pad = np.zeros(ns(5.5))
        for f in ch:
            pad += osc(f, 5.5, "sine") * 0.6 + osc(f * 2, 5.5, "sine") * 0.15
        pad *= env_adsr(ns(5.5), 1.3, 0.4, 0.8, 2.0)
        add(out, lowpass(pad, 1600) * 0.08, t)
    for i, (f, d) in enumerate([(440.0, 5), (392.0, 4), (349.23, 5), (293.66, 7)]):
        add(out, bansuri(f, d, 0.1), 3.0 + i * 6.0)
    add(out, bell(293.66, 6.0, 0.05), 2.0)
    out = reverb(out, 3.4, 0.4, 17)
    return loopify(normalize(out, 0.75))


def make_ending():
    dur = 34.0
    out = np.zeros(ns(dur))
    add(out, drone([73.42, 110.0, 146.83], dur, 0.16, 0.1, 0.03), 0)
    add(out, choir([293.66, 349.23, 440.0], dur, 0.08), 2)
    for i in range(7):
        add(out, bell([146.83, 220.0, 293.66, 440.0][i % 4], 6.0, 0.06), 2 + i * 4.6)
    add(out, tanpura(146.83, dur, 3.2, 0.06), 0)
    out = reverb(out, 4.2, 0.4, 19)
    return loopify(normalize(out, 0.78))


# ----------------------------------------------------------------------- sfx
def sfx_footstep(surface, seed):
    r = np.random.default_rng(seed)
    n = ns(0.22)
    if surface == "stone":
        x = bandpass(r.normal(0, 1, n), 2200, 1800) * env_ad(n, 0.001, 0.12, 3)
        tb = thump(110, 0.18, 0.35, 0.2)
        x[:len(tb)] += tb
    elif surface == "grass":
        x = bandpass(r.normal(0, 1, n), 900, 700) * env_ad(n, 0.002, 0.16, 2.5)
    elif surface == "mud":
        x = lowpass(r.normal(0, 1, n), 500) * env_ad(n, 0.003, 0.18, 2)
        tm = thump(70, 0.16, 0.4)
        x[:len(tm)] += tm
    else:
        x = bandpass(r.normal(0, 1, n), 450, 500) * env_ad(n, 0.004, 0.15, 2.2)
        t = thump(65, 0.18, 0.45)
        x[:len(t)] += t
    return normalize(x, 0.6)


def sfx_heartbeat(dur=2.0):
    out = np.zeros(ns(dur))
    add(out, thump(52, 0.22, 0.9, 0.1), 0)
    add(out, thump(48, 0.2, 0.7, 0.1), 0.28)
    add(out, thump(50, 0.3, 0.5, 0.05), 1.0)
    add(out, thump(46, 0.22, 0.35, 0.05), 1.24)
    return normalize(out, 0.8)


def sfx_thunder(seed, long=True):
    r = np.random.default_rng(seed)
    dur = 6.0 if long else 3.5
    n = ns(dur)
    t = np.arange(n) / SR
    x = lowpass(r.normal(0, 1, n), 180) * np.exp(-t * 1.1)
    x *= 1.0 + 0.7 * np.sin(2 * np.pi * 0.7 * t)
    crack = highpass(r.normal(0, 1, n), 1200) * np.exp(-t * 14)
    x += crack * 0.5
    swells = np.exp(-((t - 1.4) / 0.5) ** 2) + 0.6 * np.exp(-((t - 2.6) / 0.7) ** 2)
    x *= (0.4 + swells)
    return normalize(reverb(x, 2.4, 0.35, seed), 0.95)


def sfx_wind_loop():
    dur = 12.0
    n = ns(dur)
    t = np.arange(n) / SR
    x = lowpass(RNG.normal(0, 1, n), 700)
    x = bandpass(x, 500, 380)
    gust = 0.35 + 0.3 * np.sin(2 * np.pi * 0.08 * t) + 0.2 * np.sin(2 * np.pi * 0.13 * t + 1.0)
    x *= gust
    x += 0.03 * np.sin(2 * np.pi * 62 * t) * np.sin(2 * np.pi * 0.05 * t)
    return normalize(loopify(x, 0.8), 0.55)


def sfx_rain_loop():
    dur = 10.0
    n = ns(dur)
    x = noise(dur, 400, 12000) * 0.25
    # droplets
    for i in range(220):
        at = RNG.uniform(0, dur - 0.1)
        f = RNG.uniform(1800, 5000)
        d = RNG.uniform(0.01, 0.04)
        add(x, np.sin(2 * np.pi * f * np.arange(ns(d)) / SR) * np.exp(-np.arange(ns(d)) / (SR * d)) * 0.05, at)
    x = lowpass(x, 9000)
    return normalize(loopify(x, 0.6), 0.6)


def sfx_drip_loop():
    dur = 10.0
    n = ns(dur)
    x = lowpass(RNG.normal(0, 1, n), 200) * 0.05
    for i in range(18):
        at = RNG.uniform(0, dur - 0.4)
        f = RNG.uniform(600, 1600)
        d = 0.18
        drop = np.sin(2 * np.pi * f * np.arange(ns(d)) / SR) * np.exp(-np.arange(ns(d)) / (SR * 0.05))
        add(x, drop * 0.25, at)
    return normalize(loopify(x, 0.4), 0.5)


def sfx_fire_loop():
    dur = 8.0
    n = ns(dur)
    x = lowpass(RNG.normal(0, 1, n), 900) * 0.2
    for i in range(80):
        at = RNG.uniform(0, dur - 0.1)
        c = RNG.normal(0, 1, ns(0.03)) * np.exp(-np.arange(ns(0.03)) / (SR * 0.008))
        add(x, c * 0.12, at)
    return normalize(loopify(x, 0.4), 0.5)


def sfx_whisper(seed):
    r = np.random.default_rng(seed)
    dur = 1.8
    n = ns(dur)
    t = np.arange(n) / SR
    base = r.normal(0, 1, n)
    x = formants(base, [(700 + seed * 40, 90, 1.0), (1200 + seed * 60, 160, 0.6), (2600, 500, 0.25)])
    syll = np.abs(np.sin(2 * np.pi * (3.0 + seed * 0.4) * t)) ** 3
    x *= syll * env_ad(n, 0.2, 1.4, 1.2)
    return normalize(reverb(x, 1.2, 0.3, seed), 0.45)


def sfx_laugh(seed=1):
    r = np.random.default_rng(seed)
    dur = 2.4
    out = np.zeros(ns(dur))
    for i in range(6):
        at = i * 0.32 + 0.1
        f = 420 + 90 * math.sin(i * 1.7) - i * 28
        n = ns(0.28)
        t = np.arange(n) / SR
        x = osc(f * (1 + 0.05 * np.sin(2 * np.pi * 7 * t)), 0.28, "saw")
        x = formants(x, [(650, 110, 1), (1100, 200, 0.6), (2700, 500, 0.3)])
        x *= env_adsr(n, 0.03, 0.08, 0.5, 0.14)
        add(out, x * 0.5, at)
    out = reverb(out, 2.0, 0.35, seed)
    return normalize(out, 0.7)


def sfx_scream(seed=1, boss=0):
    dur = 1.8
    n = ns(dur)
    t = np.arange(n) / SR
    f0 = 620 if not boss else 160
    f = f0 * (1 + 0.35 * np.sin(2 * np.pi * 0.8 * t)) * (1 + 0.12 * np.sin(2 * np.pi * 7 * t))
    x = osc(f, dur, "saw")
    x = formants(x, [(800, 150, 1), (1400, 260, 0.6), (3000, 700, 0.25)])
    growl = lowpass(RNG.normal(0, 1, n), 1200) * 0.3
    x = (x + growl) * env_adsr(n, 0.08, 0.4, 0.7, 0.7)
    return normalize(reverb(x, 2.2, 0.35, seed), 0.8)


def sfx_bell(freq=440, dur=4.0, amp=0.7):
    return normalize(bell(freq, dur, amp, 0.8), 0.8)


def sfx_ui_tick(high=1800, dur=0.07, amp=0.5):
    n = ns(dur)
    x = np.sin(2 * np.pi * high * np.arange(n) / SR) * np.exp(-np.arange(n) / (SR * 0.012))
    x += RNG.normal(0, 1, n) * np.exp(-np.arange(n) / (SR * 0.004)) * 0.3
    return normalize(x, amp)


def sfx_swing():
    dur = 0.32
    n = ns(dur)
    t = np.arange(n) / SR
    x = bandpass(RNG.normal(0, 1, n), 900, 700)
    x *= np.sin(np.pi * t / dur) ** 2
    return normalize(x, 0.6)


def sfx_hit():
    dur = 0.4
    n = ns(dur)
    x = thump(90, dur, 0.9, 0.4)
    x += lowpass(RNG.normal(0, 1, n), 900) * np.exp(-np.arange(n) / (SR * 0.05)) * 0.4
    return normalize(x, 0.9)


def sfx_growl(low=52, dur=2.4):
    n = ns(dur)
    t = np.arange(n) / SR
    x = osc(low * (1 + 0.1 * np.sin(2 * np.pi * 0.7 * t)), dur, "saw")
    x = lowpass(x, 400) * 0.8
    x += lowpass(RNG.normal(0, 1, n), 700) * 0.5
    x *= env_adsr(n, 0.1, 0.3, 0.7, 0.9)
    return normalize(x, 0.85)


def sfx_breath():
    dur = 0.9
    n = ns(dur)
    x = bandpass(RNG.normal(0, 1, n), 700, 500) * env_adsr(n, 0.3, 0.2, 0.5, 0.3)
    return normalize(x, 0.4)


def sfx_cloth():
    dur = 0.3
    x = highpass(RNG.normal(0, 1, ns(dur)), 900) * env_ad(ns(dur), 0.005, 0.25, 2)
    return normalize(x, 0.4)


def sfx_water_drop():
    dur = 0.8
    n = ns(dur)
    f = 900 * np.exp(-np.arange(n) / (SR * 0.08)) + 300
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-np.arange(n) / (SR * 0.12))
    return normalize(reverb(x, 1.4, 0.3, 3), 0.6)


def sfx_impact_low(amp=0.9):
    n = ns(1.2)
    x = thump(46, 1.2, 1.0) + noise(1.2, 60, 900) * np.exp(-np.arange(n) / (SR * 0.18)) * 0.5
    return normalize(x, amp)


def sfx_stinger(freqs, dur=2.6, amp=0.7):
    out = np.zeros(ns(dur))
    for i, f in enumerate(freqs):
        x = bell(f, dur, 0.5, 0.6)
        add(out, x, i * 0.08)
    return normalize(reverb(out, 2.4, 0.3, 8), amp)


def sfx_torch_click():
    dur = 0.12
    n = ns(dur)
    x = highpass(RNG.normal(0, 1, n), 2500) * np.exp(-np.arange(n) / (SR * 0.01))
    x += np.sin(2 * np.pi * 1200 * np.arange(n) / SR) * np.exp(-np.arange(n) / (SR * 0.02)) * 0.5
    return normalize(x, 0.5)


def sfx_teleport():
    dur = 1.6
    n = ns(dur)
    t = np.arange(n) / SR
    f = 120 + 1400 * (t / dur) ** 2
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.3
    x += highpass(RNG.normal(0, 1, n), 3000) * 0.2
    x *= env_adsr(n, 0.1, 0.5, 0.5, 0.8)
    return normalize(reverb(x, 1.8, 0.35, 5), 0.65)


def sfx_swoosh():
    dur = 0.9
    n = ns(dur)
    t = np.arange(n) / SR
    x = bandpass(RNG.normal(0, 1, n), 1400, 900)
    x *= np.sin(np.pi * t / dur) ** 2
    return normalize(x, 0.5)


def sfx_creak():
    dur = 2.2
    n = ns(dur)
    t = np.arange(n) / SR
    f = 180 + 120 * np.sin(2 * np.pi * 1.2 * t) + 60 * np.sin(2 * np.pi * 5.7 * t)
    x = osc(f, dur, "saw") * 0.25
    x = formants(x, [(500, 120, 1), (1100, 300, 0.4)])
    x *= env_adsr(n, 0.05, 0.6, 0.4, 0.8)
    x += bandpass(RNG.normal(0, 1, n), 900, 700) * 0.2 * env_ad(n, 0.1, 2.0, 1.5)
    return normalize(x, 0.5)


def sfx_buzz(freq=80, dur=0.8):
    n = ns(dur)
    t = np.arange(n) / SR
    x = osc(freq, dur, "saw") * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 25 * t)))
    x = lowpass(x, 600) * env_ad(n, 0.01, 0.6, 2)
    return normalize(x, 0.5)


# --------------------------------------------------------------------- build
def build_music():
    tracks = {
        "menu": make_menu, "explore": make_explore, "haunt": make_haunt,
        "chase": make_chase, "boss": make_boss, "mystic": make_mystic,
        "tension": make_tension, "emotional": make_emotional, "ending": make_ending,
    }
    for name, fn in tracks.items():
        wav = os.path.join(MUSIC, name + ".wav")
        ogg = os.path.join(MUSIC, name + ".ogg")
        print("music:", name, flush=True)
        mono = fn()
        st = stereoize(mono, 0.09, seed=hash(name) & 0xffff)
        write_wav(wav, st, SR, stereo=True)
        to_ogg(wav, ogg, 5)


def build_sfx():
    print("sfx: writing", flush=True)
    for surface in ("dirt", "stone", "grass", "mud"):
        for i in range(1, 4):
            write_wav(os.path.join(SFX, f"footstep_{surface}_{i}.wav"), sfx_footstep(surface, 50 + i))
    write_wav(os.path.join(SFX, "footstep_dirt_4.wav"), sfx_footstep("dirt", 99))
    write_wav(os.path.join(SFX, "heartbeat.wav"), sfx_heartbeat())
    write_wav(os.path.join(SFX, "thunder_1.wav"), sfx_thunder(1, True))
    write_wav(os.path.join(SFX, "thunder_2.wav"), sfx_thunder(2, False))
    write_wav(os.path.join(SFX, "wind_loop.wav"), sfx_wind_loop())
    write_wav(os.path.join(SFX, "rain_loop.wav"), sfx_rain_loop())
    write_wav(os.path.join(SFX, "drip_loop.wav"), sfx_drip_loop())
    write_wav(os.path.join(SFX, "fire_loop.wav"), sfx_fire_loop())
    for i in (1, 2, 3):
        write_wav(os.path.join(SFX, f"whisper_{i}.wav"), sfx_whisper(i))
    write_wav(os.path.join(SFX, "chudail_laugh.wav"), sfx_laugh(1))
    write_wav(os.path.join(SFX, "chudail_laugh_1.wav"), sfx_laugh(2))
    write_wav(os.path.join(SFX, "chudail_laugh_2.wav"), sfx_laugh(3))
    write_wav(os.path.join(SFX, "chudail_laugh_3.wav"), sfx_laugh(4))
    write_wav(os.path.join(SFX, "scream.wav"), sfx_scream(2))
    write_wav(os.path.join(SFX, "boss_roar.wav"), sfx_growl(38, 2.8))
    write_wav(os.path.join(SFX, "enemy_scream.wav"), sfx_scream(4, 1))
    write_wav(os.path.join(SFX, "enemy_alert.wav"), sfx_stinger([330, 466], 1.6, 0.5))
    write_wav(os.path.join(SFX, "enemy_hurt.wav"), sfx_growl(120, 0.5))
    write_wav(os.path.join(SFX, "enemy_death.wav"), sfx_growl(55, 1.6))
    write_wav(os.path.join(SFX, "enemy_swing.wav"), sfx_swing())
    write_wav(os.path.join(SFX, "chase_breath.wav"), sfx_breath())
    write_wav(os.path.join(SFX, "swing.wav"), sfx_swing())
    write_wav(os.path.join(SFX, "hit_flesh.wav"), sfx_hit())
    write_wav(os.path.join(SFX, "slam.wav"), sfx_impact_low(0.95))
    write_wav(os.path.join(SFX, "blood_cast.wav"), sfx_teleport())
    write_wav(os.path.join(SFX, "blood_splat.wav"), sfx_hit())
    write_wav(os.path.join(SFX, "player_hurt.wav"), sfx_growl(95, 0.6))
    write_wav(os.path.join(SFX, "player_death.wav"), sfx_growl(42, 3.2))
    write_wav(os.path.join(SFX, "jump.wav"), sfx_cloth())
    write_wav(os.path.join(SFX, "land.wav"), sfx_impact_low(0.5))
    write_wav(os.path.join(SFX, "cloth.wav"), sfx_cloth())
    write_wav(os.path.join(SFX, "breath.wav"), sfx_breath())
    write_wav(os.path.join(SFX, "torch_click.wav"), sfx_torch_click())
    write_wav(os.path.join(SFX, "battery.wav"), sfx_torch_click())
    write_wav(os.path.join(SFX, "heal.wav"), sfx_stinger([523.25, 659.25], 2.0, 0.5))
    write_wav(os.path.join(SFX, "pickup.wav"), sfx_stinger([660, 880], 1.4, 0.5))
    write_wav(os.path.join(SFX, "secret.wav"), sfx_stinger([523, 659, 784, 1046], 2.6, 0.55))
    write_wav(os.path.join(SFX, "objective.wav"), sfx_stinger([392, 523], 1.2, 0.4))
    write_wav(os.path.join(SFX, "objective_complete.wav"), sfx_stinger([392, 523, 659, 784], 2.4, 0.55))
    write_wav(os.path.join(SFX, "puzzle_solved.wav"), sfx_stinger([220, 329, 440, 660], 3.4, 0.6))
    write_wav(os.path.join(SFX, "puzzle_fail.wav"), sfx_stinger([233, 220, 207], 2.4, 0.5))
    write_wav(os.path.join(SFX, "weapon_gain.wav"), sfx_stinger([110, 220, 440, 880], 3.4, 0.7))
    write_wav(os.path.join(SFX, "trishul_pickup.wav"), sfx_stinger([880, 1174, 1760], 3.0, 0.5))
    write_wav(os.path.join(SFX, "bell_temple.wav"), sfx_bell(196, 6.0, 0.7))
    write_wav(os.path.join(SFX, "bell_small.wav"), sfx_bell(587, 3.0, 0.5))
    write_wav(os.path.join(SFX, "stone_click.wav"), sfx_ui_tick(220, 0.16, 0.5))
    write_wav(os.path.join(SFX, "valve.wav"), sfx_buzz(60, 0.8))
    write_wav(os.path.join(SFX, "interact_heavy.wav"), sfx_ui_tick(140, 0.25, 0.6))
    write_wav(os.path.join(SFX, "door_creak.wav"), sfx_creak())
    write_wav(os.path.join(SFX, "ui_click.wav"), sfx_ui_tick(1900, 0.06, 0.4))
    write_wav(os.path.join(SFX, "ui_hover.wav"), sfx_ui_tick(2600, 0.04, 0.18))
    write_wav(os.path.join(SFX, "ui_back.wav"), sfx_ui_tick(1200, 0.08, 0.3))
    write_wav(os.path.join(SFX, "zone.wav"), sfx_stinger([330], 1.0, 0.25))
    write_wav(os.path.join(SFX, "cinematic.wav"), sfx_stinger([110, 165], 2.4, 0.35))
    write_wav(os.path.join(SFX, "cinematic_rise.wav"), sfx_stinger([82, 123, 164], 4.0, 0.5))
    write_wav(os.path.join(SFX, "dialogue.wav"), sfx_ui_tick(800, 0.08, 0.25))
    write_wav(os.path.join(SFX, "ending_sting.wav"), sfx_stinger([146, 220, 293, 440], 5.0, 0.65))
    write_wav(os.path.join(SFX, "teleport.wav"), sfx_teleport())
    write_wav(os.path.join(SFX, "whoosh.wav"), sfx_swoosh())
    write_wav(os.path.join(SFX, "fire.wav"), sfx_fire_loop())


# --------------------------------------------------------------------- voice
def build_voice():
    """Generate Hindi TTS for all cutscene lines + NPC barks (espeak-ng)."""
    espeak = subprocess.run(["which", "espeak-ng"], capture_output=True, text=True).stdout.strip()
    if not espeak:
        print("voice: espeak-ng unavailable, skipping", flush=True)
        return
    src = open(os.path.join(ROOT, "scripts", "missions", "chapter_defs.gd"), encoding="utf-8").read()
    # Extract ["SPEAKER", "hindi", "english"] triples
    triples = re.findall(r'\["([A-Z][A-Z ]*)",\s*"([^"]+)",\s*"([^"]+)"\]', src)
    seen = set()
    count = 0
    for speaker, hi, en in triples:
        if not hi.strip() or hi in seen:
            continue
        seen.add(hi)
        key = hashlib.md5(hi.encode("utf-8")).hexdigest()[:12]
        out = os.path.join(VOICE, "line_" + key + ".wav")
        pitch = {"CHUDAIL": 18, "NARRATOR": 30, "MEERA": 52, "ARJUN": 38,
                 "BABA RUDRANATH": 25, "INSPECTOR VIKRAM": 40, "FOREST SPIRIT": 20}.get(speaker, 40)
        speed = {"CHUDAIL": 125, "NARRATOR": 135}.get(speaker, 145)
        subprocess.run([espeak, "-v", "hi", "-s", str(speed), "-p", str(pitch),
                        "-g", "6", "-w", out, hi], check=False,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if os.path.exists(out):
            count += 1
    npc = {
        "meera": "दीये जलाओ। अंधेरा सुन रहा है।",
        "baba": "पेड़ों को नाम से मत बुलाओ।",
        "vikram": "जो कुआँ में रहती है, वह इंसान नहीं है।",
    }
    for name, text in npc.items():
        out = os.path.join(VOICE, "npc_" + name + ".wav")
        subprocess.run([espeak, "-v", "hi", "-s", "142", "-p", "42", "-g", "5", "-w", out, text],
                       check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print("voice: generated", count, "cutscene lines", flush=True)


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    if which in ("all", "music"):
        build_music()
    if which in ("all", "sfx"):
        build_sfx()
    if which in ("all", "voice"):
        build_voice()
    print("audio complete", flush=True)
