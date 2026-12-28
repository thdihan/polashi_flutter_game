"""Makes every sound in assets/sounds from scratch, so there is nothing to
license. Needs numpy. Run from the project folder: python3 tool/make_sounds.py
"""

import wave

import numpy as np

RATE = 22050
rng = np.random.default_rng(1757)


def silence(seconds):
    return np.zeros(int(RATE * seconds))


def add(track, sound, at, volume=1.0):
    start = int(RATE * at)
    end = min(len(track), start + len(sound))
    track[start:end] += volume * sound[: end - start]


def pluck(freq, seconds):
    """A plucked string, a little like a sitar."""
    n = int(RATE * seconds)
    period = int(RATE / freq)
    string = rng.uniform(-1, 1, period)
    out = np.empty(n)
    for i in range(n):
        out[i] = string[i % period]
        string[i % period] = 0.4985 * (string[i % period] + string[(i + 1) % period])
    return out * 0.6


def drum(freq=95, seconds=0.5, snap=0.25):
    t = np.arange(int(RATE * seconds)) / RATE
    pitch = freq * (1 + 0.8 * np.exp(-t * 30))
    body = np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.exp(-t * 9)
    return body + snap * rng.uniform(-1, 1, len(t)) * np.exp(-t * 90)


def swish(seconds=0.16, dark=6):
    n = int(RATE * seconds)
    noise = np.convolve(rng.uniform(-1, 1, n), np.ones(dark) / dark, "same")
    return noise * np.sin(np.pi * np.arange(n) / n) ** 2


def save(name, track):
    fade = int(RATE * 0.03)
    track[-fade:] *= np.linspace(1, 0, fade)
    track = track / np.abs(track).max() * 0.7
    with wave.open(f"assets/sounds/{name}.wav", "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((track * 32767).astype("<i2").tobytes())


def tune(seconds, notes, drums=()):
    track = silence(seconds)
    for freq, at in notes:
        add(track, pluck(freq, seconds - at), at)
    for at in drums:
        add(track, drum(), at, 0.9)
    return track


SA, GA, MA, PA, DHA, SA2 = 220.0, 277.2, 293.7, 329.6, 370.0, 440.0
KOMAL_RE, KOMAL_GA, KOMAL_DHA = 233.1, 261.6, 349.2

deal = silence(0.8)
for i in range(5):
    add(deal, swish(), i * 0.13)
save("deal", deal)

flip = silence(0.22)
add(flip, swish(0.12, 3), 0)
add(flip, drum(180, 0.12, 0.5), 0.09, 0.4)
save("flip", flip)

save("approved", tune(1.0, [(SA, 0), (PA, 0.14)], [0]))
save("rejected", tune(1.0, [(PA / 2, 0), (KOMAL_GA / 2, 0.18)], [0, 0.18]))
save("won", tune(1.7, [(SA, 0), (GA, 0.14), (PA, 0.28), (SA2, 0.42)], [0, 0.42]))
save("lost", tune(1.7, [(PA, 0), (KOMAL_GA, 0.2), (KOMAL_RE / 2, 0.45)], [0, 0.45]))

# A roll that quickens until the card turns over, 2.3 seconds in.
suspense = silence(2.6)
at, gap = 0.0, 0.32
while at < 2.2:
    add(suspense, drum(80, 0.4, 0.15), at, 0.35 + 0.65 * at / 2.2)
    at += gap
    gap = max(0.07, gap * 0.88)
save("suspense", suspense)

save("victory", tune(2.8, [(SA, 0), (GA, 0.16), (PA, 0.32), (DHA, 0.48), (PA, 0.64),
                           (SA2, 0.86), (PA, 0.86), (GA, 0.86)], [0, 0.32, 0.64, 0.86]))
save("defeat", tune(2.8, [(SA2, 0), (KOMAL_DHA, 0.25), (PA, 0.5), (KOMAL_GA, 0.8),
                          (KOMAL_RE, 1.1), (SA / 2, 1.45)], [0, 0.8, 1.45]))
