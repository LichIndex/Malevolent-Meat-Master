#!/usr/bin/env python3
"""v0.9.18: the truck's engine start and the ambient score, synthesized (numpy + ffmpeg).

    python3 tools/audio/make_audio.py            # writes assets/audio/extract_start.wav and assets/audio/music/*.ogg

Everything is procedural and seeded, so the files can be regenerated. The music is in the spirit of a
post-apocalyptic ambient score: slow detuned drones, dissonant swells, sparse struck tones with a long
tail, wind and distant thuds. Two tracks: "wastes" (the Smokehouse) and "burn" (a run), each a seamless loop.
"""
import os, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

SR = 32000
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
OUT = os.path.join(ROOT, "assets", "audio")


def lp(x, hz, order=2):
    return sosfilt(butter(order, min(hz, SR * 0.49) / (SR * 0.5), "low", output="sos"), x)


def hp(x, hz, order=2):
    return sosfilt(butter(order, max(hz, 10.0) / (SR * 0.5), "high", output="sos"), x)


def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [max(lo, 10.0) / (SR * 0.5), min(hi, SR * 0.49) / (SR * 0.5)], "band", output="sos"), x)


def env(n, a, d, s, r, hold=None):
    """ADSR over n samples (seconds)."""
    t = np.arange(n) / SR
    total = n / SR
    e = np.ones(n) * s
    ia = t < a
    e[ia] = t[ia] / max(a, 1e-4)
    idd = (t >= a) & (t < a + d)
    e[idd] = 1.0 + (s - 1.0) * (t[idd] - a) / max(d, 1e-4)
    ir = t > total - r
    e[ir] *= np.clip((total - t[ir]) / max(r, 1e-4), 0.0, 1.0)
    return e


def reverb(x, rng, seconds=3.5, wet=0.35, pre=0.02):
    """A cheap diffuse tail: noise impulse with exponential decay, convolved (FFT)."""
    n = int(seconds * SR)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / (SR * seconds / 5.0))
    ir = lp(ir, 3500)
    ir[: int(pre * SR)] = 0.0
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    y = np.fft.irfft(np.fft.rfft(x, len(x) + n) * np.fft.rfft(ir, len(x) + n))[: len(x)]
    return x * (1.0 - wet) + y * wet * 3.0


def norm(x, peak=0.9):
    m = np.max(np.abs(x)) + 1e-9
    return x / m * peak


def write_wav(path, x):
    x = np.clip(x, -1.0, 1.0)
    wavfile.write(path, SR, (x * 32767.0).astype(np.int16))
    print("wrote", os.path.relpath(path, ROOT), "%.1fs" % (len(x) / SR))


# ----------------------------------------------------------------------------- the engine start
def engine_start(rng):
    """Key turn, the starter cranking (it labours, sags, coughs twice), the engine catching, a rev
    and the idle settling. About 4.6 s."""
    dur = 4.6
    n = int(dur * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    # key / solenoid click
    k = int(0.02 * SR)
    click = rng.standard_normal(k) * np.exp(-np.arange(k) / (SR * 0.004))
    out[int(0.05 * SR): int(0.05 * SR) + k] += hp(click, 1500) * 0.6
    # the starter: a pulse train at ~9 Hz (each tooth a filtered buzz), the motor whine under it,
    # the whole thing sagging as the battery works
    crank_t0, crank_t1 = 0.18, 2.75
    cr = (t >= crank_t0) & (t < crank_t1)
    tc = t[cr] - crank_t0
    rate = 9.5 - 1.6 * (tc / (crank_t1 - crank_t0))                # it slows
    phase = np.cumsum(rate) / SR
    tooth = np.exp(-((phase % 1.0) / 0.18) ** 2)                   # a thump per revolution
    buzz = np.sin(2 * np.pi * np.cumsum(55.0 + 25.0 * tooth) / SR)   # low grind
    buzz += 0.5 * np.sin(2 * np.pi * np.cumsum(110.0 + 50.0 * tooth) / SR)
    whine_hz = 1400.0 - 350.0 * (tc / (crank_t1 - crank_t0))
    whine = np.sin(2 * np.pi * np.cumsum(whine_hz) / SR) * 0.12
    grit = bp(rng.standard_normal(len(tc)), 400, 2600) * tooth * 0.5
    crank = (buzz * (0.45 + 0.55 * tooth) + whine + grit)
    crank *= env(len(tc), 0.05, 0.1, 0.9, 0.08)
    out[cr] += crank * 0.55
    # two coughs while cranking (a thump + exhaust puff), then it catches
    for ct in (1.35, 2.15):
        i0 = int(ct * SR)
        m = int(0.22 * SR)
        thump = np.sin(2 * np.pi * np.cumsum(np.linspace(90, 40, m)) / SR) * np.exp(-np.arange(m) / (SR * 0.06))
        puff = lp(rng.standard_normal(m), 900) * np.exp(-np.arange(m) / (SR * 0.09))
        out[i0: i0 + m] += thump * 0.8 + puff * 0.5
    # the catch: a rev that climbs then settles into an idle rumble (firing pulses at ~25 -> 14 Hz)
    c0 = crank_t1
    ic = t >= c0
    ti = t[ic] - c0
    rpm = 14.0 + 16.0 * np.exp(-ti / 0.45) * (1.0 - np.exp(-ti / 0.08))   # climbs fast, falls to idle
    ph = np.cumsum(rpm) / SR
    fire = np.exp(-((ph % 1.0) / 0.12) ** 2)
    rumble = np.sin(2 * np.pi * np.cumsum(rpm * 2.0) / SR) * 0.5 + np.sin(2 * np.pi * np.cumsum(rpm * 4.0) / SR) * 0.3
    exhaust = (lp(rng.standard_normal(len(ti)), 500) * (1.0 - np.exp(-ti / 0.4)) + lp(rng.standard_normal(len(ti)), 1400) * np.exp(-ti / 0.4)) * fire
    catch = (rumble * (0.5 + 0.5 * fire) + exhaust * 0.9)
    catch *= env(len(ti), 0.02, 0.3, 0.75, 1.1)
    out[ic] += catch * 0.9
    # a little room
    out = reverb(out, rng, seconds=0.6, wet=0.12, pre=0.005)
    return norm(lp(out, 6000), 0.85)


# ----------------------------------------------------------------------------- the ambient score
def tone(freq, n, rng, detune=0.4, harm=(1.0, 0.5, 0.25), wobble=0.15):
    """A detuned pad voice: a few slightly off oscillators with slow vibrato, low-passed."""
    t = np.arange(n) / SR
    y = np.zeros(n)
    for k in range(3):
        d = 1.0 + (k - 1) * detune / 100.0
        vib = 1.0 + 0.004 * np.sin(2 * np.pi * (wobble + 0.05 * k) * t + rng.uniform(0, 6.28))
        ph = np.cumsum(freq * d * vib) / SR
        for hi, amp in enumerate(harm):
            y += amp * np.sin(2 * np.pi * ph * (hi + 1) + rng.uniform(0, 6.28))
    return y / (3.0 * sum(harm))


def strike(freq, n, rng, bright=1.0):
    """A struck metal / dead-piano tone: inharmonic partials with their own decays."""
    t = np.arange(n) / SR
    y = np.zeros(n)
    partials = [(1.0, 1.0, 1.0), (2.76, 0.45, 0.6), (5.4, 0.25, 0.35), (8.9, 0.12, 0.22), (1.5, 0.3, 0.8)]
    for ratio, amp, dec in partials:
        y += amp * np.sin(2 * np.pi * freq * ratio * t + rng.uniform(0, 6.28)) * np.exp(-t / (dec * 2.2))
    y *= np.minimum(1.0, t / 0.004)
    return lp(y, 2500 * bright + 600)


def wind(n, rng):
    t = np.arange(n) / SR
    w = rng.standard_normal(n)
    # slow gusts move the band and the level
    g = 0.5 + 0.5 * np.sin(2 * np.pi * 0.031 * t + 1.0) * np.sin(2 * np.pi * 0.0073 * t)
    a = bp(w, 180, 900) * 0.6 + bp(w, 600, 2200) * 0.25 * g
    return a * (0.25 + 0.75 * g)


def track(name, seed, seconds, root_hz, scale, mood):
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    t = np.arange(n) / SR
    L = np.zeros(n)
    R = np.zeros(n)
    # --- drones: the root, a fifth under it, and a slow-moving dissonance (b2 / tritone) that comes and goes
    drone = tone(root_hz, n, rng, detune=0.5, harm=(1.0, 0.6, 0.3, 0.15), wobble=0.08)
    sub = tone(root_hz / 2.0, n, rng, detune=0.2, harm=(1.0, 0.2), wobble=0.05)
    diss_hz = root_hz * (2 ** (1 / 12.0)) if mood == "wastes" else root_hz * (2 ** (6 / 12.0))
    diss = tone(diss_hz, n, rng, detune=0.9, harm=(1.0, 0.4), wobble=0.21)
    swell = 0.5 + 0.5 * np.sin(2 * np.pi * t / 47.0 - 1.2)
    diss_env = np.clip((np.sin(2 * np.pi * t / 61.0 + 0.4) - 0.2) / 0.8, 0.0, 1.0) ** 2
    pad = drone * (0.35 + 0.25 * swell) + sub * 0.3 + diss * 0.22 * diss_env
    pad = lp(pad, 700 + 500 * swell.mean())
    L += pad
    R += pad * 0.95
    # --- slow chord swells: minor and sus voicings over the root, one every 20-30 s, long fades
    pos = 6.0
    while pos < seconds - 12.0:
        degs = rng.choice(len(scale), size=rng.integers(2, 4), replace=False)
        length = rng.uniform(10.0, 18.0)
        m = int(length * SR)
        i0 = int(pos * SR)
        for d in degs:
            f = root_hz * 2 ** (scale[d] / 12.0) * (2.0 if rng.random() < 0.35 else 1.0)
            v = tone(f, m, rng, detune=0.7, harm=(1.0, 0.35, 0.1), wobble=0.12) * env(m, length * 0.45, 0.0, 1.0, length * 0.5)
            v = lp(v, 1200)
            pan = rng.uniform(0.3, 0.7)
            L[i0: i0 + m] += v * 0.16 * (1.0 - pan)
            R[i0: i0 + m] += v * 0.16 * pan
        pos += rng.uniform(16.0, 28.0)
    # --- struck tones: sparse, a long reverb tail, far apart; a little more often in "burn"
    strikes = np.zeros(n)
    pos = rng.uniform(4.0, 9.0)
    gap = (11.0, 24.0) if mood == "wastes" else (7.0, 16.0)
    while pos < seconds - 8.0:
        f = root_hz * 2 ** (rng.choice(scale) / 12.0) * rng.choice([1.0, 2.0, 2.0, 4.0])
        m = int(rng.uniform(4.0, 7.0) * SR)
        i0 = int(pos * SR)
        s = strike(f, min(m, n - i0), rng, bright=rng.uniform(0.6, 1.3)) * rng.uniform(0.25, 0.6)
        strikes[i0: i0 + len(s)] += s
        if rng.random() < 0.35:                                  # an answer a few seconds later, quieter
            j0 = i0 + int(rng.uniform(1.5, 4.0) * SR)
            if j0 + len(s) < n:
                strikes[j0: j0 + len(s)] += s * 0.5
        pos += rng.uniform(*gap)
    sv = reverb(strikes, rng, seconds=5.0, wet=0.6, pre=0.03)
    L += sv * 0.9
    R += reverb(strikes, rng, seconds=5.5, wet=0.6, pre=0.05) * 0.9
    # --- wind, and distant thuds (something big, far off)
    w = wind(n, rng)
    L += w * (0.05 if mood == "wastes" else 0.035)
    R += wind(n, rng) * (0.05 if mood == "wastes" else 0.035)
    pos = rng.uniform(15.0, 30.0)
    while pos < seconds - 4.0:
        m = int(2.5 * SR)
        i0 = int(pos * SR)
        tt = np.arange(m) / SR
        th = np.sin(2 * np.pi * np.cumsum(np.linspace(48, 30, m)) / SR) * np.exp(-tt / 0.5)
        th += lp(rng.standard_normal(m), 250) * np.exp(-tt / 0.25) * 0.5
        th = reverb(th, rng, seconds=3.0, wet=0.5)
        a = rng.uniform(0.15, 0.3)
        L[i0: i0 + m] += th * a
        R[i0: i0 + m] += th * a * 0.9
        pos += rng.uniform(25.0, 50.0)
    if mood == "burn":
        # a slow pulse under a run: a muffled heartbeat-like thud every ~1.6 s that fades in and out
        beat = np.zeros(n)
        period = 1.6
        for b in np.arange(0.0, seconds, period):
            i0 = int(b * SR)
            m = int(0.3 * SR)
            if i0 + m >= n:
                break
            tt = np.arange(m) / SR
            beat[i0: i0 + m] += np.sin(2 * np.pi * np.cumsum(np.linspace(70, 45, m)) / SR) * np.exp(-tt / 0.07)
        pulse_env = np.clip(np.sin(2 * np.pi * t / 53.0) * 1.5, 0.0, 1.0)
        L += beat * pulse_env * 0.22
        R += beat * pulse_env * 0.22
    # --- loop seam: cross-fade the last 6 s into the first 6 s
    x = int(6.0 * SR)
    for ch in (L, R):
        fade = np.linspace(0.0, 1.0, x)
        head = ch[:x].copy()
        ch[-x:] = ch[-x:] * (1.0 - fade) + head * fade
        ch[:x] *= fade                                           # (and the very start rises out of the seam)
        ch[:x] += ch[-x:][::1] * 0.0
    mix = np.stack([L, R], axis=1)
    mix = mix / (np.max(np.abs(mix)) + 1e-9) * 0.7
    # soft knee
    mix = np.tanh(mix * 1.3) / np.tanh(1.3)
    return mix


def write_ogg(path, stereo):
    tmp = path + ".wav"
    wavfile.write(tmp, SR, (np.clip(stereo, -1, 1) * 32767.0).astype(np.int16))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "3", path], check=True)
    os.remove(tmp)
    print("wrote", os.path.relpath(path, ROOT), "%.0fs, %d KB" % (len(stereo) / SR, os.path.getsize(path) // 1024))


if __name__ == "__main__":
    os.makedirs(os.path.join(OUT, "music"), exist_ok=True)
    rng = np.random.default_rng(918)
    write_wav(os.path.join(OUT, "extract_start.wav"), engine_start(rng))
    # D minor-ish pitch sets, low: the wastes on D1 (36.7 Hz root, voiced an octave up in the pad), the burn on E1
    phryg = [0, 1, 3, 5, 7, 8, 10]
    aeol = [0, 2, 3, 5, 7, 8, 10]
    write_ogg(os.path.join(OUT, "music", "wastes.ogg"), track("wastes", 11, 150.0, 73.42, phryg, "wastes"))
    write_ogg(os.path.join(OUT, "music", "burn.ogg"), track("burn", 23, 140.0, 82.41, aeol, "burn"))
