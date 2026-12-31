"""Corta una grabación de alguien escribiendo en teclas sueltas, para los diálogos. python herramientas/teclado.py grabacion.mp3

Elige las que no tienen otra tecla encima y las deja en sonidos/cosas/teclado_*.ogg; la más grave queda de barra espaciadora.
La que usa el juego es "Clicking keyboard ASMR", de Pixabay: https://pixabay.com/es/sound-effects/pel%C3%ADculas-y-efectos-especiales-clicking-keyboard-asmr-sfx-356115/
"""
import subprocess
import sys
from scipy.signal import find_peaks
from sintesis import *

TECLAS = 10


def cortar(ruta):
    x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", ruta, "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True, check=True).stdout, "f4").astype(float)
    x = pasa(x, "high", 90)
    n = int(0.002 * SR)
    fuerza = np.sqrt(np.convolve(pasa(x, "high", 1500) ** 2, np.ones(n) / n, "same"))
    golpes, _ = find_peaks(fuerza, height=fuerza.max() * 0.08, distance=int(0.03 * SR))
    buenas = []
    for i, p in enumerate(golpes):
        antes = p - golpes[i - 1] if i else SR
        libre = (golpes[i + 1] if i + 1 < len(golpes) else len(x)) - p
        if antes < 0.045 * SR or libre < 0.07 * SR or fuerza[p] < fuerza.max() * 0.25:
            continue
        a = p - int(0.006 * SR)
        y = x[a:p + min(libre - int(0.008 * SR), int(0.13 * SR))].copy()
        y[:int(0.002 * SR)] *= np.linspace(0, 1, int(0.002 * SR))
        cola = int(0.025 * SR)
        y[-cola:] *= np.linspace(1, 0, cola) ** 1.5
        buenas.append((fuerza[p], y))
    buenas = [y for _, y in sorted(buenas, key=lambda b: -b[0])[:TECLAS + 1]]
    f = lambda y: (np.abs(np.fft.rfft(y, SR)) ** 2 * np.arange(SR // 2 + 1)).sum() / (np.abs(np.fft.rfft(y, SR)) ** 2).sum()
    buenas.sort(key=f)                                     # de grave a aguda
    return buenas


if __name__ == "__main__":
    teclas = cortar(sys.argv[1])
    for i, y in enumerate(teclas):
        energia = np.sqrt((y ** 2).sum() / (0.05 * SR))        # todas igual de fuertes, duren lo que duren
        y = np.tanh(y / energia * 0.16 / 0.85) * 0.85
        guardar("cosas/teclado_" + (str(i) if i else "espacio"), y, 5)
        print("espacio" if i == 0 else i, "%d ms" % (len(y) * 1000 / SR), "pico %.2f" % np.abs(y).max())
