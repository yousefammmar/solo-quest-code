"""Synthesises the app's three original sounds. No recordings are used."""
import sys, wave
import numpy as np
from pathlib import Path

RATE = 22050
rng = np.random.default_rng(7)


def save(path, x):
    x = np.clip(x / np.abs(x).max() * 0.8, -1, 1)
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def chime():
    t = np.arange(int(RATE * 5.0)) / RATE
    out = np.zeros_like(t)
    for start, f in ((0, 523.25), (0.55, 659.25), (1.1, 783.99), (1.9, 1046.5)):
        s = np.clip(t - start, 0, None)
        env = (t >= start) * np.minimum(1, s / 0.02) * np.exp(-s * 1.5)
        out += env * (np.sin(2 * np.pi * f * s) + 0.35 * np.sin(4 * np.pi * f * s) + 0.12 * np.sin(6.02 * np.pi * f * s))
    return out * np.minimum(1, (5 - t) / 0.4)


def noise(seconds, shape):
    """Noise shaped in the frequency domain, so its end meets its start."""
    n = int(RATE * seconds)
    f = np.fft.rfftfreq(n, 1 / RATE)
    return np.fft.irfft(shape(f) * np.exp(2j * np.pi * rng.random(len(f))), n)


def rain():
    x = noise(12, lambda f: np.where(f > 80, 1, 0) / (1 + (f / 1800) ** 1.4))
    drops = np.zeros_like(x)
    k = np.exp(-np.arange(400) / 45) * np.sin(np.arange(400) * 0.75)
    for i in rng.integers(0, len(x), 900):
        drops[(i + np.arange(400)) % len(x)] += k * rng.uniform(0.2, 1)
    return x / x.std() + 0.5 * drops / drops.std()


def night():
    x = noise(12, lambda f: np.where(f > 40, 1, 0) / (1 + (f / 300) ** 2))
    t = np.arange(len(x)) / RATE
    # Whole cycles over 12 s, so the crickets loop as well.
    crickets = np.sin(2 * np.pi * 4200 * t) * np.clip(np.sin(2 * np.pi * 14 * t), 0, 1) * np.clip(np.sin(2 * np.pi * t / 3), 0, 1) ** 2
    return x / x.std() + 0.35 * crickets


root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
c = chime()
for p in ("assets/sounds/soft_chime.wav", "android/app/src/main/res/raw/soft_chime.wav", "ios/Runner/soft_chime.wav"):
    save(root / p, c)
save(root / "assets/sounds/rain.wav", rain())
save(root / "assets/sounds/night.wav", night())
