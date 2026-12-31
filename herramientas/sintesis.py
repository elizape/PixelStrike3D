"""Piezas para fabricar sonido desde cero: osciladores, filtros, ecos y guardado. Lo usan musica.py y efectos.py."""
import os
import subprocess
import numpy as np
from scipy.signal import butter, fftconvolve, lfilter, sosfilt

SR = 44100
AQUI = os.path.dirname(os.path.abspath(__file__))
SALIDA = os.path.join(AQUI, "..", "sonidos")


def tiempo(seg):
    return np.arange(int(seg * SR)) / SR


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def pasa(x, tipo, corte, orden=2):
    corte = np.clip(np.asarray(corte, float), 20, SR * 0.45)
    return sosfilt(butter(orden, corte, tipo, fs=SR, output="sos"), x)


def fase(f, n):
    """Fase de un oscilador; f puede ser un número o una curva."""
    return np.cumsum(np.full(n, f) if np.isscalar(f) else f[:n]) / SR


def sierra(f, n, arm=24):
    """Diente de sierra por armónicos, sin el ruido digital de la versión directa."""
    p = 2 * np.pi * fase(f, n)
    fmax = f if np.isscalar(f) else float(np.max(f))
    x = np.zeros(n)
    for k in range(1, max(2, min(arm, int(15000 / fmax))) + 1):
        x += np.sin(k * p) / k
    return x * 0.6


def pulso(f, n, ancho=0.5, arm=24):
    p = 2 * np.pi * fase(f, n)
    fmax = f if np.isscalar(f) else float(np.max(f))
    x = np.zeros(n)
    for k in range(1, max(2, min(arm, int(15000 / fmax))) + 1):
        x += np.sin(np.pi * k * ancho) * np.cos(k * p) / k
    return x * 0.9


def triangulo(f, n):
    return 2 * np.abs(2 * (fase(f, n) % 1) - 1) - 1


def seno(f, n):
    return np.sin(2 * np.pi * fase(f, n))


def adsr(n, a, d, s, r):
    """La nota dura n muestras; la cola r va adentro."""
    a, d, r = (max(1, int(v * SR)) for v in (a, d, r))
    e = np.full(n, float(s))
    m = min(a, n)
    e[:m] = np.linspace(0, 1, a)[:m]
    m = max(0, min(d, n - a))
    if m:
        e[a:a + m] = np.linspace(1, s, d)[:m]
    m = min(r, n)
    e[-m:] *= np.linspace(1, 0, m)
    return e


def sala(seg, brillo=4000, semilla=1):
    """Respuesta de una sala: ruido que se apaga. Se usa como eco con fftconvolve."""
    r = np.random.default_rng(semilla)
    n = int(seg * SR)
    x = r.normal(size=(n, 2)) * np.exp(-6.0 * np.arange(n) / n)[:, None]
    x = np.stack([pasa(x[:, c], "low", brillo) for c in (0, 1)], 1)
    return x / np.sqrt((x ** 2).sum(0))


def con_sala(x, seg=1.0, cuanto=0.25, brillo=4000):
    """Agrega sala a un sonido mono y lo deja mono."""
    cola = fftconvolve(x, sala(seg, brillo)[:, 0])
    cola[:len(x)] += 0
    y = cola * cuanto
    y[:len(x)] += x
    return y


def pixel(x, frec=16000, bits=8):
    """Baja la calidad a propósito, como una consola vieja."""
    paso = SR / frec
    i = (np.floor(np.arange(len(x)) / paso) * paso).astype(int)
    m = np.max(np.abs(x)) + 1e-9
    q = 2 ** (bits - 1)
    return np.round(x[i] / m * q) / q * m


def nivelar(x, pico=0.85, rms=None):
    x = x - x.mean(0)
    if rms:
        x = x * rms / (np.sqrt((x ** 2).mean()) + 1e-9)
        x = np.tanh(x / pico) * pico
    return x * min(pico / (np.max(np.abs(x)) + 1e-9), 1e9 if not rms else 1.0)


def guardar(nombre, x, calidad=4):
    ruta = os.path.join(SALIDA, nombre + ".ogg")
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    canales = 1 if x.ndim == 1 else 2
    datos = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", str(canales), "-i", "-", "-map_metadata", "-1",
                    "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", str(calidad), ruta], input=datos, check=True)
