"""Procedural placeholder sound effects (mono 16-bit WAV, 22.05 kHz)."""
import os
import wave
import numpy as np

SR = 22050
rng = np.random.default_rng(7)


def t(d):
    return np.linspace(0, d, int(SR * d), endpoint=False)


def env(n, a=0.005, r=0.1, d=None):
    """Attack / exponential release envelope over n samples."""
    x = np.arange(n) / SR
    e = np.minimum(1.0, x / max(a, 1e-4))
    if r:
        e *= np.exp(-x / r)
    return e


def lowpass(x, k):
    # cheap one-pole low-pass, k in (0,1]: smaller = darker
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc)
        y[i] = acc
    return y


def highpass(x, k):
    return x - lowpass(x, k)


def noise(d):
    return rng.uniform(-1, 1, int(SR * d))


def save(path, x, gain=0.9):
    x = np.asarray(x, dtype=np.float64)
    peak = np.max(np.abs(x)) or 1.0
    x = np.clip(x / peak * gain, -1, 1)
    data = (x * 32767).astype("<i2").tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


def flame_loop():
    d = 1.6
    n = noise(d)
    body = lowpass(n, 0.08) * 1.6 + lowpass(n, 0.3) * 0.4
    # slow roar modulation
    tt = t(d)
    body *= 0.8 + 0.2 * np.sin(2 * np.pi * 2.5 * tt) * np.sin(2 * np.pi * 0.625 * tt)
    # crackles
    for _ in range(40):
        p = rng.integers(0, len(body) - 200)
        body[p:p + 60] += rng.uniform(-1, 1, 60) * np.exp(-np.arange(60) / 10) * 1.2
    # make loop seamless: crossfade tail into head
    f = int(SR * 0.15)
    head, tail = body[:f].copy(), body[-f:].copy()
    ramp = np.linspace(0, 1, f)
    body[:f] = head * ramp + tail * (1 - ramp)
    return body[:-f]


def flame_start():
    d = 0.35
    n = noise(d)
    x = lowpass(n, 0.12)
    sweep = np.linspace(0.05, 0.4, len(x))
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(n):
        acc += sweep[i] * (v - acc)
        y[i] = acc
    return (y * 1.5 + x) * env(len(x), 0.01, 0.15)


def sputter():
    out = np.zeros(int(SR * 0.45))
    for k in range(4):
        p = int(SR * (0.02 + k * 0.1 + rng.uniform(0, 0.03)))
        n = int(SR * 0.04)
        out[p:p + n] += lowpass(noise(0.04), 0.25)[:n] * env(n, 0.001, 0.012)
    return out


def enemy_die():
    d = 0.3
    tt = t(d)
    f = 180 * np.exp(-tt * 9) + 40
    tone = np.sin(2 * np.pi * np.cumsum(f) / SR)
    sq = lowpass(noise(d), 0.2)
    return (tone * 0.8 + sq * 0.9) * env(len(tt), 0.002, 0.08)


def meat_sold():
    out = np.zeros(int(SR * 0.35))
    for i, (fr, st) in enumerate([(1568, 0.0), (2093, 0.07)]):
        p = int(SR * st)
        tt = t(0.25)
        s = (np.sin(2 * np.pi * fr * tt) + 0.4 * np.sin(2 * np.pi * fr * 2.01 * tt)) * env(len(tt), 0.001, 0.07)
        out[p:p + len(s)] += s[: len(out) - p]
    out[:300] += noise(300 / SR) * np.linspace(1, 0, 300) * 0.6
    return out


def hurt():
    # a furious squeal
    d = 0.42
    tt = t(d)
    f = 650 + 500 * np.sin(np.pi * tt / d) + 35 * np.sin(2 * np.pi * 28 * tt)
    ph = np.cumsum(f) / SR
    s = np.sign(np.sin(2 * np.pi * ph)) * 0.5 + np.sin(2 * np.pi * ph * 2) * 0.5
    s = lowpass(s, 0.35)
    return s * env(len(tt), 0.01, 0.2)


def armor_hit():
    d = 0.35
    tt = t(d)
    s = sum(np.sin(2 * np.pi * f * tt) * a for f, a in [(523, 1), (1187, 0.6), (1863, 0.4), (2771, 0.25)])
    return (s + highpass(noise(d), 0.3) * 0.6 * env(len(tt), 0.001, 0.01)) * env(len(tt), 0.001, 0.09)


def siren():
    d = 1.4
    tt = t(d)
    f = 520 + 300 * (0.5 - 0.5 * np.cos(2 * np.pi * tt / 0.7))
    ph = np.cumsum(f) / SR
    s = np.sign(np.sin(2 * np.pi * ph)) * 0.4 + np.sin(2 * np.pi * ph) * 0.6
    s = lowpass(s, 0.3)
    e = np.minimum(1, tt / 0.05) * np.minimum(1, (d - tt) / 0.2)
    return s * e


def horn():
    d = 0.9
    tt = t(d)
    out = np.zeros(len(tt))
    for st, ln in [(0.0, 0.22), (0.3, 0.5)]:
        m = (tt >= st) & (tt < st + ln)
        local = tt[m] - st
        s = (np.sign(np.sin(2 * np.pi * 349 * local)) + np.sign(np.sin(2 * np.pi * 440 * local))) * 0.5
        out[m] += s * np.minimum(1, local / 0.01) * np.minimum(1, (ln - local) / 0.03)
    return lowpass(out, 0.25)


def death():
    d = 1.2
    tt = t(d)
    f = 420 * np.exp(-tt * 1.8) + 60
    ph = np.cumsum(f) / SR
    s = np.sign(np.sin(2 * np.pi * ph)) * 0.6 + np.sin(2 * np.pi * ph * 0.5) * 0.4
    s = lowpass(s, 0.15)
    return s * env(len(tt), 0.02, 0.6)


def ui_click():
    d = 0.05
    tt = t(d)
    return np.sin(2 * np.pi * 1400 * tt) * env(len(tt), 0.0005, 0.008)


def craft():
    out = np.zeros(int(SR * 0.7))
    for k, st in enumerate([0.0, 0.22, 0.44]):
        p = int(SR * st)
        s = armor_hit()[: int(SR * 0.22)] * (1.0 - 0.15 * k)
        out[p:p + len(s)] += s
    return out


def buy():
    out = np.zeros(int(SR * 0.5))
    for i, fr in enumerate([784, 988, 1175, 1568]):
        p = int(SR * i * 0.06)
        tt = t(0.2)
        s = np.sign(np.sin(2 * np.pi * fr * tt)) * 0.3 * env(len(tt), 0.001, 0.06)
        out[p:p + len(s)] += s[: len(out) - p]
    return lowpass(out, 0.4)


def threat_up():
    d = 0.9
    tt = t(d)
    kick = np.sin(2 * np.pi * np.cumsum(90 * np.exp(-tt * 6) + 40) / SR) * env(len(tt), 0.002, 0.25)
    growl = lowpass(noise(d), 0.05) * np.sin(2 * np.pi * 30 * tt) * env(len(tt), 0.1, 0.4)
    return kick + growl * 1.5


def crate():
    out = np.zeros(int(SR * 0.45))
    for i, fr in enumerate([523, 659, 784, 1047]):
        p = int(SR * i * 0.05)
        tt = t(0.3)
        s = np.sin(2 * np.pi * fr * tt) * env(len(tt), 0.001, 0.09)
        out[p:p + len(s)] += s[: len(out) - p]
    return out


ALL = {
    "flame_loop": (flame_loop, 0.75), "flame_start": (flame_start, 0.8), "sputter": (sputter, 0.8),
    "enemy_die": (enemy_die, 0.8), "meat_sold": (meat_sold, 0.7), "hurt": (hurt, 0.85),
    "armor_hit": (armor_hit, 0.7), "extract_start": (siren, 0.7), "extract_success": (horn, 0.8),
    "death": (death, 0.85), "ui_click": (ui_click, 0.5), "craft": (craft, 0.7), "buy": (buy, 0.7),
    "threat_up": (threat_up, 0.85), "crate": (crate, 0.7),
}


def build(folder):
    os.makedirs(folder, exist_ok=True)
    for name, (fn, gain) in ALL.items():
        save(os.path.join(folder, name + ".wav"), fn(), gain)
