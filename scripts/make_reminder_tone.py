"""Makes the sound of the reminder before the adhan, from nothing but arithmetic.

    python scripts/make_reminder_tone.py reminder.wav

Three soft strokes on one low bell, each quieter than the one before. The same note
three times, so it is a signal and not a melody. It copies no recording, which is why
it can be given away freely. `fetch_adhan_voices.ps1` turns the result into the MP3 of
the app, see assets/AUDIO_SOURCES.md.
"""

import math
import struct
import sys
import wave

RATE = 44100
SECONDS = 7.5
NOTE = 392.0

# Pitch relative to NOTE, loudness, and seconds until it has faded to a third. The
# two nearly equal pitches make the slow beating of a real bell.
PARTIALS = [
    (0.5, 0.35, 2.4),
    (1.0, 1.00, 1.7),
    (1.003, 0.45, 1.7),
    (2.0, 0.28, 0.9),
    (2.76, 0.12, 0.5),
    (5.40, 0.04, 0.2),
]
STROKES = [(0.0, 1.0), (1.8, 0.7), (3.6, 0.5)]


def sample(t: float) -> float:
    value = 0.0
    for start, strength in STROKES:
        age = t - start
        if age < 0:
            continue
        # 15 ms to swell, so that there is no click.
        attack = min(1.0, age / 0.015)
        for pitch, loudness, fade in PARTIALS:
            value += (
                strength
                * attack
                * loudness
                * math.exp(-age / fade)
                * math.sin(2 * math.pi * NOTE * pitch * age)
            )
    return value


def main(path: str) -> None:
    values = [sample(i / RATE) for i in range(int(RATE * SECONDS))]
    peak = max(abs(v) for v in values)
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(
            b"".join(struct.pack("<h", round(v / peak * 0.7 * 32767)) for v in values)
        )


if __name__ == "__main__":
    main(sys.argv[1])
