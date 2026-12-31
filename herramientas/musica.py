"""Compone y graba la música del juego. python herramientas/musica.py [tema…]

Cada tema tiene dos pistas que suenan a la vez: `_a` (siempre) y `_b` (se suma cuando hay pelea).
Las melodías se escriben por grados de la escala, un compás por barra y ocho corcheas por compás:
número = nota, ' = octava arriba, , = octava abajo, # = medio tono más, - = sigue la anterior, . = silencio.

El motivo de Brandt son cinco notas: 1 2 3 5 y una más. En toda la Parte 3 suenan cuatro y un silencio.
La quinta aparece recién en el epílogo.
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from sintesis import *

MENOR = [0, 2, 3, 5, 7, 8, 10]
ARMONICA = [0, 2, 3, 5, 7, 8, 11]
MAYOR = [0, 2, 4, 5, 7, 9, 11]
FRIGIA = [0, 1, 3, 5, 7, 8, 10]
ARABE = [0, 1, 4, 5, 7, 8, 11]
DORICA = [0, 2, 3, 5, 7, 9, 10]


# ---------------------------------------------------------------------------- instrumentos
def _voz(nombre, m, seg):
    f = hz(m)
    cola = {"pad": 0.9, "coro": 0.9, "campana": 1.4, "piano": 0.9, "pluck": 0.35, "cuerdas": 0.5}.get(nombre, 0.08)
    n = int((seg + cola) * SR)
    t = np.arange(n) / SR
    vib = f * (1 + 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - 0.18) * 4, 0, 1))
    if nombre == "lead":
        return pasa(pulso(vib, n, 0.25), "low", 5200) * adsr(n, 0.006, 0.12, 0.7, cola)
    if nombre == "lead2":
        return pasa(pulso(vib, n, 0.5) * 0.7 + pulso(vib * 1.006, n, 0.35) * 0.5, "low", 3800) * adsr(n, 0.01, 0.2, 0.65, cola)
    if nombre == "flauta":
        aire = pasa(np.random.default_rng(m).normal(size=n), "band", [f, min(f * 3, 9000)]) * 0.12
        return (seno(vib, n) + 0.25 * seno(vib * 2, n) + aire) * adsr(n, 0.05, 0.1, 0.85, 0.1)
    if nombre == "bajo":
        x = triangulo(f, n) * 0.8 + pulso(f, n, 0.3, 10) * 0.45
        return pasa(x, "low", 900) * adsr(n, 0.004, 0.15, 0.7, 0.05) * 1.2
    if nombre == "bajo_sierra":
        x = sierra(f, n, 20) + sierra(f * 1.008, n, 20)
        lp = pasa(x, "low", 420) + pasa(x, "low", 1600) * np.exp(-t * 9)
        return np.tanh(lp * 1.4) * adsr(n, 0.004, 0.2, 0.75, 0.05) * 0.8
    if nombre == "pad":
        x = sum(sierra(f * k, n, 12) for k in (0.994, 1.0, 1.007)) / 3
        return pasa(x, "low", 1100) * adsr(n, 0.35, 0.4, 0.8, cola)
    if nombre == "cuerdas":
        x = sum(sierra(vib * k, n, 16) for k in (0.996, 1.005)) / 2
        return pasa(x, "low", 2400) * adsr(n, 0.09, 0.2, 0.8, cola)
    if nombre == "coro":
        x = sum(sierra(vib * k, n, 30) for k in (0.993, 1.0, 1.008)) / 3
        y = sum(pasa(x, "band", [c * 0.86, c * 1.16]) * g for c, g in ((520, 1.0), (920, 0.8), (2500, 0.25)))
        return y * adsr(n, 0.3, 0.3, 0.9, cola) * 2.2
    if nombre == "metal":
        x = sierra(f, n, 24) + sierra(f * 1.004, n, 24)
        k = np.exp(-t * 5)
        return (pasa(x, "low", 900) * (1 - 0.6 * k) + pasa(x, "low", 3200) * 0.6 * k) * adsr(n, 0.03, 0.2, 0.75, cola) * 0.8
    if nombre == "guitarra":
        x = sierra(f, n, 20) + sierra(f * 1.5, n, 20) * 0.8 + sierra(f * 2.003, n, 14) * 0.5
        return pasa(pasa(np.tanh(x * 5), "low", 3000), "high", 90) * adsr(n, 0.003, 0.25, 0.7, 0.05) * 0.5
    if nombre == "pluck":
        ind = np.exp(-t * 14) * 3
        return np.sin(2 * np.pi * f * t + ind * np.sin(2 * np.pi * f * 2 * t)) * np.exp(-t * 5.5) * adsr(n, 0.002, 0.01, 1, 0.05)
    if nombre == "campana":
        x = np.sin(2 * np.pi * f * t + 2.2 * np.exp(-t * 3) * np.sin(2 * np.pi * f * 3.5 * t))
        return x * np.exp(-t * 2.6) * adsr(n, 0.002, 0.01, 1, 0.1)
    if nombre == "piano":
        x = sum(np.sin(2 * np.pi * f * k * (1 + 0.0004 * k * k) * t) * np.exp(-t * (1.3 + k * 0.9)) / k ** 1.3 for k in range(1, 9))
        return x * adsr(n, 0.003, 0.01, 1, cola * 0.8) * 0.8
    if nombre == "organo":
        trem = 1 + 0.12 * np.sin(2 * np.pi * 6 * t)
        return sum(np.sin(2 * np.pi * f * k * t) * g for k, g in ((1, 0.6), (2, 0.4), (3, 0.3), (4, 0.2), (6, 0.12))) * trem * adsr(n, 0.01, 0.05, 0.95, cola)
    raise KeyError(nombre)


def _golpe(nombre):
    r = np.random.default_rng(7)
    def ruido(s): return r.normal(size=int(s * SR))
    if nombre == "bombo":
        t = tiempo(0.32)
        return np.tanh(np.sin(2 * np.pi * (48 * t + 9 * (1 - np.exp(-t * 32)))) * np.exp(-t * 9) * 1.8) + np.pad(pasa(ruido(0.012), "high", 2500) * 0.25, (0, len(t) - int(0.012 * SR)))
    if nombre == "caja":
        t = tiempo(0.24)
        return pasa(ruido(0.24)[:len(t)], "band", [900, 8500]) * np.exp(-t * 17) * 0.8 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 26) * 0.7
    if nombre == "palmas":
        t = tiempo(0.25)
        e = sum(np.where(t >= d, np.exp(-(t - d) * 60), 0) for d in (0, 0.011, 0.022)) * 0.5 + np.where(t > 0.03, np.exp(-(t - 0.03) * 18), 0) * 0.6
        return pasa(ruido(0.25)[:len(t)], "band", [900, 3500]) * e
    if nombre in ("hat", "abierto", "shaker"):
        s, k = {"hat": (0.06, 75), "abierto": (0.3, 13), "shaker": (0.09, 40)}[nombre]
        t = tiempo(s)
        return pasa(ruido(s)[:len(t)], "high", 7000 if nombre != "shaker" else 5000) * np.exp(-t * k) * 0.5
    if nombre in ("tom", "tom_grave", "timbal"):
        f, s, k = {"tom": (120, 0.35, 9), "tom_grave": (78, 0.5, 7), "timbal": (62, 1.0, 4)}[nombre]
        t = tiempo(s)
        return np.sin(2 * np.pi * (f * t + 3 * (1 - np.exp(-t * 25)))) * np.exp(-t * k) + pasa(ruido(s)[:len(t)], "low", 700) * np.exp(-t * 30) * 0.6
    if nombre == "fierro":
        t = tiempo(0.4)
        return sum(np.sin(2 * np.pi * f * t) for f in (523, 811, 1307, 1733, 2411)) * np.exp(-t * 14) * 0.25
    if nombre == "platillo":
        t = tiempo(1.8)
        return pasa(ruido(1.8)[:len(t)], "high", 4500) * np.exp(-t * 2.8) * 0.5
    raise KeyError(nombre)


class Tema:
    def __init__(self, nombre, bpm, tonica, escala, compases, sala_seg=1.6, humedad=0.2, tiempos=4):
        self.nombre, self.negra, self.tonica, self.escala = nombre, 60 / bpm, tonica, escala
        self.compas = tiempos
        self.largo = int(compases * tiempos * self.negra * SR)
        self.pistas = {k: np.zeros((self.largo + 5 * SR, 2)) for k in "ab"}
        self.mojado = {k: np.zeros((self.largo + 5 * SR, 2)) for k in "ab"}
        self.sala_seg, self.humedad = sala_seg, humedad
        self._cache = {}

    def _poner(self, pista, x, t, vol, pan, eco):
        i = int(t * SR) % self.largo
        izq, der = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
        x = x[:self.largo + 5 * SR - i]
        y = np.stack([x * izq, x * der], 1) * vol
        self.pistas[pista][i:i + len(x)] += y
        if eco:
            self.mojado[pista][i:i + len(x)] += y * eco

    def nota(self, pista, inst, compas, corchea, dur, midi, vol=0.3, pan=0.0, eco=1.0):
        """compás y corchea de entrada; dur en corcheas."""
        clave = (inst, midi, round(dur, 3))
        if clave not in self._cache:
            self._cache[clave] = _voz(inst, midi, dur * self.negra / 2)
        self._poner(pista, self._cache[clave], (compas * self.compas + corchea / 2) * self.negra, vol, pan, eco)

    def grado(self, g, octava=0, sost=0):
        g -= 1
        return self.tonica + 12 * (octava + g // 7) + self.escala[g % 7] + sost

    def melodia(self, pista, inst, compas, texto, vol=0.3, octava=1, pan=0.0, eco=1.0):
        for b, barra in enumerate(texto.split("|")):
            fichas = barra.split()
            paso = self.compas * 2 / len(fichas)
            i = 0
            while i < len(fichas):
                f = fichas[i]
                j = i + 1
                if f not in ".-":
                    while j < len(fichas) and fichas[j] == "-":
                        j += 1
                    g = int("".join(c for c in f if c.isdigit()))
                    m = self.grado(g, octava + f.count("'") - f.count(","), f.count("#"))
                    self.nota(pista, inst, compas + b, i * paso, (j - i) * paso * 0.96, m, vol, pan, eco)
                i = j

    def acordes(self, pista, inst, compas, grados, vol=0.12, octava=0, septima=False, eco=1.0):
        for b, g in enumerate(grados):
            for k, d in enumerate([0, 2, 4] + ([6] if septima else [])):
                m = self.grado(g + d, octava)
                while m > self.tonica + 12 * octava + 14:           # las voces quedan juntas
                    m -= 12
                self.nota(pista, inst, compas + b, 0, self.compas * 2 * 0.98, m, vol, (k - 1) * 0.5, eco)

    def arpegio(self, pista, inst, compas, grados, dibujo, vol=0.15, octava=1, paso=0.5, pan=0.4, eco=0.8):
        """dibujo: posiciones dentro del acorde (0 tónica, 1 tercera, 2 quinta, 3 octava…); -1 calla."""
        n = int(self.compas * 2 / paso)
        for b, g in enumerate(grados):
            for i in range(n):
                k = dibujo[i % len(dibujo)]
                if k >= 0:
                    self.nota(pista, inst, compas + b, i * paso, paso * 0.9, self.grado(g + [0, 2, 4][k % 3], octava + k // 3), vol, pan if i % 2 else -pan, eco)

    def bajo(self, pista, inst, compas, grados, ritmo, vol=0.4, octava=-2):
        """ritmo por semicorcheas: x tónica, o octava, q quinta, - sigue, . silencio."""
        for b, g in enumerate(grados):
            i = 0
            while i < len(ritmo):
                j = i + 1
                if ritmo[i] in "xoq":
                    while j < len(ritmo) and ritmo[j] == "-":
                        j += 1
                    m = self.grado(g, octava) + {"x": 0, "o": 12, "q": 7}[ritmo[i]]
                    if m > self.tonica + 12 * octava + 9:
                        m -= 12
                    self.nota(pista, inst, compas + b, i / 2, (j - i) / 2 * 0.92, m, vol, 0.0, 0.1)
                i = j

    def bateria(self, pista, compas, compases, vol=0.5, **partes):
        for golpe, dibujo in partes.items():
            x = _golpe(golpe)
            pan = {"hat": 0.3, "abierto": 0.3, "shaker": -0.4, "tom": -0.3, "fierro": 0.45}.get(golpe, 0.0)
            eco = {"caja": 0.5, "palmas": 0.6, "timbal": 0.8, "fierro": 1.0, "platillo": 0.4, "tom": 0.4, "tom_grave": 0.4}.get(golpe, 0.0)
            for b in range(compases):
                for i, c in enumerate(dibujo):
                    if c in "xX":
                        self._poner(pista, x, ((compas + b) * self.compas + i / 4) * self.negra, vol * (1.0 if c == "X" else 0.7), pan, eco)

    def grabar(self):
        ir = sala(self.sala_seg)
        salida = {}
        for k in "ab":
            x = self.pistas[k]
            if not np.any(x):
                continue
            seco = self.mojado[k]
            cola = np.stack([fftconvolve(seco[:, c], ir[:, c]) for c in (0, 1)], 1) * self.humedad
            y = np.zeros((self.largo, 2))
            for parte in (x, cola):                      # lo que pasa del final vuelve al principio: así la vuelta no se nota
                for d in range(0, len(parte), self.largo):
                    p = parte[d:d + self.largo]
                    y[:len(p)] += p
            # más aire arriba, para que el bajo no tape la melodía (dos vueltas: el filtro llega estable al principio)
            for corte, cuanto in ((420, 0.9), (2200, 0.5)):
                y = y + cuanto * np.stack([pasa(np.tile(y[:, c], 2), "high", corte, 1)[self.largo:] for c in (0, 1)], 1)
            salida[k] = y
        total = sum(salida.values())
        g = 0.13 / np.sqrt((total ** 2).mean())
        for k, y in salida.items():
            y = np.tanh(y * g / 0.8) * 0.8
            guardar("musica/%s_%s" % (self.nombre, k), y, 3)
        return self.nombre, self.largo / SR


# ---------------------------------------------------------------------------- temas
# Parte 1
def nido():
    """Tormenta y nido: la menor, lento, con el arpegio que gotea."""
    t = Tema("nido", 92, 57, MENOR, 24, 2.6, 0.32)
    pr = [1, 1, 6, 6, 4, 4, 5, 5]
    for s in range(3):
        c = s * 8
        t.acordes("a", "pad", c, pr, 0.13)
        t.bajo("a", "bajo", c, pr, "x-------..x-x---", 0.4)
        t.arpegio("a", "pluck", c, pr, [0, 2, 3, 4, 3, 2, 1, 2], 0.13, 1, 1)
        t.bateria("b", c, 8, 0.5, bombo="X.....x.X.......", caja="....X.......X..x", hat="x.x.x.x.x.x.x.xx")
        t.bajo("b", "bajo_sierra", c, pr, "x.xx..x.x.xx..x.", 0.2, -1)
    t.melodia("a", "flauta", 8, "5 - - - 3 - 1 -|2 - 3 - 1 - - -|6 - - - 5 - 3 -|4 - 3 - 1 - - -|4 - - 5 6 - 4 -|3 - 1 - - - - -|2 - - 3 5 - 7, -|2 - - - - - . .", 0.26)
    t.melodia("a", "campana", 16, "1' . 5 . . . 3 .|. . 2 . 1 . . .|1' . 6 . . . 3 .|. . 1 . . . . .|1' . 6 . . . 4 .|. . 3 . 1 . . .|7 . 5 . . . 2 .|7, . . . 2 . 5 .", 0.2)
    t.melodia("b", "lead2", 16, "1 - 1 3 5 - 3 -|2 - 1 - 7, - 1 -|6, - 1 3 4 - 3 -|3 - 1 - - - . .|4 - 4 6 1' - 6 -|5 - 4 - 3 - 1 -|2 - 2 5 7 - 5 -|4 - 2 - 7, - - -", 0.16)
    return t


def puente():
    """La jauría: persecución a mil."""
    t = Tema("puente", 148, 52, MENOR, 32, 1.2, 0.16)
    pr = [1, 1, 6, 7, 1, 1, 4, 5]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x.xxx.xxx.xxo.xx", 0.34, -1)
        t.arpegio("a", "pluck", c, pr, [0, 1, 2, 3, 2, 1], 0.1, 1, 0.5)
        t.bateria("a", c, 8, 0.4, bombo="X...X...X...X...", hat="..x...x...x...x.")
        t.bateria("b", c, 8, 0.5, caja="....X.......X...", abierto="..x...x...x...x.", tom="..............xx" if s % 2 else "................")
        t.acordes("b", "guitarra", c, pr, 0.05, -1)
    t.acordes("a", "cuerdas", 8, pr * 3, 0.08)
    a = "1' - - 7 5 - - -|3 - 4 - 5 - - -|6 - - 5 3 - 1 -|2 - 3 - 4 - 2 -|1' - - 7 5 - - -|3 - 4 - 5 - 7 -|1' - - 6 4 - 6 -|5 - - - 7 - - -"
    b = "5 5 . 5 5 . 3 4|5 5 . 5 7 - 5 -|6 6 . 6 6 . 5 3|4 - 2 - 7, - 2 -|5 5 . 5 5 . 3 4|5 - 7 - 1' - - -|4 4 . 4 6 - 4 -|5 - 7 - 2' - - -"
    t.melodia("a", "lead", 8, a, 0.2)
    t.melodia("a", "lead", 24, a, 0.2)
    t.melodia("b", "lead2", 16, b, 0.2)
    t.melodia("b", "metal", 24, "1 - - - 5 - - -|3 - - - 1 - - -|6, - - - 3 - - -|7, - - - 2 - - -|1 - - - 5 - - -|3 - - - 1 - - -|4 - - - 1 - - -|5 - - - 7 - - -", 0.18)
    return t


def fuego():
    """El trono de fuego: marcha pesada en re menor."""
    t = Tema("fuego", 104, 50, ARMONICA, 32, 2.4, 0.26)
    pr = [1, 6, 4, 5, 1, 6, 2, 5]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x---x-x-x---x-xx", 0.32, -1)
        t.acordes("a", "cuerdas", c, pr, 0.09)
        t.bateria("a", c, 8, 0.45, timbal="X.......x.....x.", tom_grave="....x.......x...")
        t.bateria("b", c, 8, 0.5, bombo="X..x..x.X..x..x.", caja="....X..x.x..X..x", platillo="X...............")
        t.acordes("b", "coro", c, pr, 0.12, 0)
    m = "1 - - 1 5 - - -|6 - 5 - 3 - 1 -|4 - - 5 6 - 4 -|5 - - - 7, - - -|1 - - 1 5 - 1' -|7 - 1' - 6 - 3 -|4 - 3 - 2 - 4 -|5 - - - - - . ."
    t.melodia("a", "metal", 8, m, 0.24)
    t.melodia("a", "metal", 24, m, 0.24)
    t.melodia("b", "lead2", 16, "5 5 5 - 3 - 5 -|1' - 7 - 6 - - -|6 6 6 - 4 - 6 -|5 - 4 - 2 - - -|5 5 5 - 3 - 5 -|1' - 2' - 3' - - -|4' - 3' - 2' - 1' -|7 - - - 5 - - -", 0.17)
    return t


# Parte 2
def nave():
    """El vuelo a Khar: arpegios de sintetizador, espacio abierto."""
    t = Tema("nave", 122, 54, DORICA, 32, 2.2, 0.26)
    pr = [1, 1, 4, 4, 6, 6, 7, 7]
    for s in range(4):
        c = s * 8
        t.acordes("a", "pad", c, pr, 0.12, 0, True)
        t.arpegio("a", "pluck", c, pr, [0, 2, 3, 4, 5, 4, 3, 2], 0.14, 1, 0.5)
        t.bajo("a", "bajo", c, pr, "x--x--x-x--x--x-", 0.36)
        t.bateria("b", c, 8, 0.46, bombo="X...X...X...X...", palmas="....X.......X...", hat="..x...x...x...x.", shaker="xxxxxxxxxxxxxxxx")
        t.bajo("b", "bajo_sierra", c, pr, "..x...x...x...x.", 0.24, -1)
    m = "5 - - - - - 3 -|4 - 5 - 7 - - -|6 - - - - - 4 -|5 - 4 - 2 - - -|3 - - - - - 1 -|3 - 5 - 1' - - -|7 - - - 5 - 4 -|2 - - - - - . ."
    t.melodia("a", "lead2", 8, m, 0.18)
    t.melodia("a", "flauta", 24, m, 0.22)
    t.melodia("b", "lead", 16, "1' . 1' 7 5 . 7 .|1' - 2' - 3' - - -|2' . 2' 1' 6 . 1' .|2' - 1' - 6 - - -|1' . 1' 7 5 . 3 .|5 - 6 - 1' - - -|7 . 7 5 4 . 5 .|7 - 2' - 1' - 7 -", 0.15)
    return t


def khar():
    """El mercado de Khar: escala árabe, palmas y bajo que camina."""
    t = Tema("khar", 108, 50, ARABE, 32, 1.4, 0.2)
    pr = [1, 1, 2, 1, 4, 4, 2, 1]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo", c, pr, "x--x..q-x..x..q.", 0.42)
        t.bateria("a", c, 8, 0.36, tom="X..x..x...x.x...", shaker="x.xxx.xxx.xxx.xx", palmas="....x.......x...")
        t.arpegio("a", "pluck", c, pr, [0, -1, 2, 1, -1, 2, 3, -1], 0.12, 1, 1)
        t.bateria("b", c, 8, 0.48, bombo="X..x....X.x.....", caja="....X..x....X.xx", hat="xxxxxxxxxxxxxxxx")
        t.acordes("b", "organo", c, pr, 0.05)
    a = "1 - 2 3 - 2 1 -|5 - 4 3 2 - 1 -|2 - 3 4 - 3 2 -|1 - - - . 5, 7, 1|4 - 5 6 - 5 4 -|6 - 5 4 5 - - -|4 - 3 2 - 3 2 -|1 - - - - - . ."
    b = "5 - 6 5 - 4 3 -|4 - 5 4 - 3 2 -|2 - 3 4 5 - 6 -|5 - - - . 5 6 7|1' - 7 6 - 5 4 -|6 - 5 4 - 3 4 -|4 5 4 3 2 3 2 7,|1 - - - - - . ."
    t.melodia("a", "flauta", 0, a, 0.28)
    t.melodia("a", "lead", 8, b, 0.16)
    t.melodia("a", "flauta", 16, a, 0.28)
    t.melodia("a", "cuerdas", 24, b, 0.17)
    t.melodia("b", "lead2", 16, b, 0.12, 0)
    return t


def sigilo():
    """Pasar sin que te vean: casi nada, un bajo en puntas de pie."""
    t = Tema("sigilo", 96, 55, MENOR, 24, 2.4, 0.34)
    pr = [1, 1, 1, 1, 6, 6, 5, 5]
    for s in range(3):
        c = s * 8
        t.bajo("a", "bajo", c, pr, "x...x.....x.o...", 0.42)
        t.bateria("a", c, 8, 0.3, shaker="..x...x...x...x.", fierro="............x..." if s else "................")
        t.acordes("a", "pad", c, pr, 0.07)
        t.bateria("b", c, 8, 0.5, bombo="X.x...x.X.x...x.", caja="....X.......X...", hat="x.xxx.xxx.xxx.xx")
        t.bajo("b", "bajo_sierra", c, pr, "x.x.x.xxx.x.x.xx", 0.24, -1)
        t.melodia("b", "metal", c, "1 - - . 1 - 3 -|. . . . 5 - 4 -|1 - - . 1 - 3 -|. . . . 2 - 7, -|1 - - . 1 - 3 -|. . . . 6 - 5 -|2 - - . 2 - 5 -|. . . . 7 - 5 -", 0.17)
    t.melodia("a", "pluck", 8, ". . 5 . 4 . 3 .|. . . . 1 . . .|. . 5 . 4 . 5 .|. . . . 7 . . .|. . 1' . 7 . 6 .|. . . . 3 . . .|. . 5 . 4 . 2 .|. . . . 7, . . .", 0.24)
    t.melodia("a", "campana", 16, "1' - - - - - - -|. . . . 7 - - -|5 - - - - - - -|. . . . . . . .|6 - - - - - - -|. . . . 5 - - -|2 - - - - - - -|. . . . . . . .", 0.15)
    return t


def base():
    """La base de Khar: industrial, hierros y alarma."""
    t = Tema("base", 126, 49, FRIGIA, 32, 1.4, 0.2)
    pr = [1, 1, 2, 1, 1, 1, 7, 2]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x.x.x.xxx.x.xxo.", 0.34, -1)
        t.bateria("a", c, 8, 0.4, bombo="X...X...X...X...", fierro="..x..x....x..x..")
        t.acordes("a", "pad", c, pr, 0.08)
        t.bateria("b", c, 8, 0.5, caja="....X.......X...", hat="xxxxxxxxxxxxxxxx", tom_grave="..x...x...x...xx")
        t.acordes("b", "guitarra", c, pr, 0.05, -1)
    t.melodia("a", "lead2", 8, "1 . 1 . 2 . 1 .|7, - - - 1 - - -|2 . 2 . 3 . 2 .|1 - - - - - . .|5 . 5 . 6 . 5 .|4 - - - 3 - - -|2 - - - 4 - 2 -|1 - - - 2 - - -", 0.19)
    t.melodia("a", "lead2", 24, "1 . 1 . 2 . 1 .|7, - - - 1 - - -|2 . 2 . 3 . 2 .|1 - - - - - . .|5 . 5 . 6 . 5 .|4 - - - 3 - - -|2 - - - 4 - 2 -|1 - - - 2 - - -", 0.19)
    t.arpegio("b", "lead", 16, pr, [0, 2, 3, 2], 0.09, 1, 0.5)
    t.melodia("b", "metal", 0, "1 - - - - - - -|2 - - - 1 - - -|2 - - - - - 4 -|1 - - - - - - -|5 - - - - - - -|6 - - - 5 - - -|7 - - - - - 5 -|2' - - - - - - -", 0.18, 0)
    return t


# Parte 3
def playa():
    """Tres años de vacaciones: bossa de consola, en do mayor."""
    t = Tema("playa", 116, 60, MAYOR, 32, 1.2, 0.16)
    pr = [1, 1, 2, 5, 3, 6, 2, 5]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo", c, pr, "x-----q-x-----q-", 0.42)
        t.arpegio("a", "pluck", c, pr, [2, -1, -1, 1, -1, -1, 2, -1, -1, -1, 1, -1, 2, -1, -1, -1], 0.2, 0, 0.5)
        t.arpegio("a", "pluck", c, pr, [1, -1, -1, 0, -1, -1, 1, -1, -1, -1, 0, -1, 1, -1, -1, -1], 0.17, 0, 0.5)
        t.bateria("a", c, 8, 0.34, bombo="X.....x.X.....x.", shaker="xxxxxxxxxxxxxxxx", tom="...x..x...x..x..")
        t.bateria("b", c, 8, 0.46, bombo="X...X...X...X...", caja="....X.......X...", hat="..x...x...x...x.")
    a = "5 - 3 - 5 - 6 5|3 - - - - - 1 2|4 - 2 - 4 - 6 4|2 - - - - - 5, 7,|3 - 5 - 7 - 5 3|1' - - 7 6 - - -|4 - 6 - 1' - 6 4|5 - - - - - . ."
    b = "1' - 7 5 - 3 5 -|1' - - - 2' - 1' -|6 - 4 2 - 4 6 -|7 - - - 5 - - -|7 - 5 3 - 5 7 -|1' - 7 - 6 - 3 -|4 - 5 - 6 - 1' -|7 - 2' - - - . ."
    t.melodia("a", "flauta", 0, a, 0.26)
    t.melodia("a", "lead", 8, b, 0.15, 0)
    t.melodia("a", "campana", 16, a, 0.2)
    t.melodia("a", "flauta", 24, b, 0.22, 0)
    t.melodia("b", "lead2", 0, a, 0.13)
    t.melodia("b", "lead2", 16, a, 0.13)
    return t


def abaddon():
    """El planeta: grave, coro y tambores lejanos. Se escuchan cuatro notas del motivo y falta una."""
    t = Tema("abaddon", 84, 50, FRIGIA, 24, 3.2, 0.36)
    pr = [1, 1, 2, 2, 1, 1, 7, 1]
    for s in range(3):
        c = s * 8
        t.acordes("a", "coro", c, pr, 0.13, 0)
        t.bajo("a", "bajo_sierra", c, pr, "x-----------x-x-", 0.3, -1)
        t.bateria("a", c, 8, 0.42, timbal="X.....x...x.....", fierro="............x...")
        t.bateria("b", c, 8, 0.5, bombo="X..xX...X..xX.x.", caja="....X.......X..x", tom_grave="x.xxx.xxx.xxx.xx")
        t.bajo("b", "bajo_sierra", c, pr, "x.xxx.xxx.xxx.xx", 0.24, -1)
        t.melodia("b", "metal", c, "1 - - 1 2 - 1 -|5 - - - 4 - 3 -|2 - - 2 4 - 2 -|6 - - - 5 - 4 -|1' - - 1' 7 - 5 -|6 - 5 - 3 - 1 -|7, - - - 2 - 4 -|1 - - - - - . .", 0.19)
    t.melodia("a", "campana", 8, "1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .|1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .", 0.22)
    t.melodia("a", "cuerdas", 16, "5 - - - - - 4 -|3 - - - 1 - - -|6 - - - - - 5 -|4 - - - 2 - - -|5 - - - - - 6 -|5 - 4 - 3 - - -|2 - - - 7, - - -|1 - - - - - - -", 0.17)
    return t


def osario():
    """La ciudad de los demonios: un vals torcido, de calesita."""
    t = Tema("osario", 138, 52, ARMONICA, 48, 1.8, 0.24, tiempos=3)
    pr = [1, 1, 4, 1, 6, 4, 5, 5]
    for s in range(6):
        c = s * 8
        t.bajo("a", "bajo", c, pr, "x---........", 0.44)
        for b, g in enumerate(pr):
            for q in (2, 4):
                for d in (0, 2, 4):
                    t.nota("a", "organo", c + b, q, 0.9, t.grado(g + d, 0), 0.06, 0.25)
        t.bateria("a", c, 8, 0.28, shaker="....x...x...", fierro="........x..." if s % 2 else "............")
        t.bateria("b", c, 8, 0.5, bombo="X.....x.....", caja="....X...X.x.", hat="x.x.x.x.x.x.")
        t.bajo("b", "bajo_sierra", c, pr, "x.x.x.x.x.x.", 0.22, -1)
    a = "5 - 4 3 2 3|1 - - 5, - -|4 - 3 4 5 6|5 - - 3 - -|6 - 5 6 1' 6|4 - - 6 - -|5 - 4 2 7, 2|5 - - - . ."
    b = "1' - 7 1' 2' 1'|7 - 6 5 - -|6 - 5 6 7 1'|5 - 4 3 - -|1' - 6 3 - 6|1' - 6 4 - 6|7 - 5 2 5 7|2' - - - . ."
    t.melodia("a", "organo", 8, a, 0.16)
    t.melodia("a", "flauta", 16, b, 0.24)
    t.melodia("a", "campana", 24, a, 0.2)
    t.melodia("a", "lead", 32, b, 0.14)
    t.melodia("a", "organo", 40, a, 0.16)
    t.melodia("b", "metal", 0, a, 0.18, 0)
    t.melodia("b", "metal", 24, a, 0.18, 0)
    return t


def boca():
    """El volcán: ascenso contra reloj."""
    t = Tema("boca", 140, 50, ARMONICA, 32, 1.8, 0.22)
    pr = [1, 1, 6, 6, 4, 4, 5, 5]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x.xxx.xxx.xxx.xx", 0.32, -1)
        t.arpegio("a", "cuerdas", c, pr, [0, 1, 2, 1], 0.1, 1, 0.5)
        t.bateria("a", c, 8, 0.42, bombo="X...X...X...X...", tom_grave="..x...x...x..xxx")
        t.bateria("b", c, 8, 0.5, caja="....X.......X.x.", abierto="..x...x...x...x.")
        t.acordes("b", "coro", c, pr, 0.13)
    m = "5 - - - 1' - - -|7 - 1' - 5 - - -|6 - - - 1' - - -|3' - 2' - 1' - - -|4 - - - 6 - - -|1' - 6 - 4 - - -|5 - - - 7 - - -|2' - 1' - 7 - - -"
    t.melodia("a", "metal", 8, m, 0.2, 0)
    t.melodia("a", "lead2", 24, m, 0.17)
    t.melodia("b", "lead", 16, "1' 7 5 7 1' - . .|1' 7 5 3 1 - . .|6 5 3 5 6 - . .|6 1' 3' 1' 6 - . .|4 6 1' 6 4 - . .|4' 3' 1' 6 4 - . .|5 7 2' 7 5 - . .|2' 1' 7 5 7 - . .", 0.16)
    return t


# Jefes: suena todo junto
def jefe_khar():
    t = Tema("jefe_khar", 152, 50, ARABE, 32, 1.2, 0.18)
    pr = [1, 1, 2, 1, 4, 4, 2, 2]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x.xxx.xxx.xxo.xx", 0.34, -1)
        t.acordes("a", "guitarra", c, pr, 0.055, -1)
        t.bateria("a", c, 8, 0.5, bombo="X..xX...X..xX...", caja="....X.......X..x", hat="x.x.x.x.x.x.x.x.", platillo="X..............." if s % 2 == 0 else "................")
    a = "1 - 2 3 - 2 1 7,|1 - - - 5 - - -|2 - 3 4 - 3 2 3|1 - - - - - 5 6|4' - 3' 2' - 1' 7 6|4 - 6 - 1' - - -|2' - 1' 7 - 6 5 6|2 - 4 - 6 - 7 -"
    t.melodia("a", "lead", 8, a, 0.22)
    t.melodia("a", "lead2", 16, "5 5 6 5 4 5 3 -|5 5 6 5 7 6 5 -|2 2 3 2 4 3 2 -|1 1 2 1 3 2 1 -|4 4 5 4 6 5 4 -|6 6 7 6 1' 7 6 -|2' 2' 1' 7 6 7 1' -|2' - - - 4' - - -", 0.18)
    t.melodia("a", "metal", 24, a, 0.2, 0)
    t.arpegio("a", "pluck", 24, pr, [0, 2, 3, 2, 4, 2, 3, 2], 0.1, 1, 0.5)
    return t


def jefe_abaddon():
    t = Tema("jefe_abaddon", 144, 48, ARMONICA, 32, 1.8, 0.22)
    pr = [1, 1, 6, 6, 2, 2, 5, 5]
    for s in range(4):
        c = s * 8
        t.bajo("a", "bajo_sierra", c, pr, "x.xxx.x.x.xxx.xx", 0.34, -1)
        t.acordes("a", "coro", c, pr, 0.13)
        t.bateria("a", c, 8, 0.5, bombo="X...X..xX...X.x.", caja="....X.......X...", tom_grave="..x...x...x...xx", platillo="X..............." if s % 2 == 0 else "................")
        if s % 2:
            t.acordes("a", "guitarra", c, pr, 0.05, -1)
    a = "1' - - 5 3 - 5 -|1' - 7 - 1' - - -|6 - - 3 1 - 3 -|6 - 5 - 6 - - -|4 - - 2 6, - 2 -|4 - 3 - 4 - 6 -|5 - - 7 2' - 7 -|5 - 4 - 2 - 7, -"
    t.melodia("a", "metal", 0, a, 0.2, 0)
    t.melodia("a", "lead", 8, a, 0.18)
    t.melodia("a", "organo", 16, "1 3 5 3 1' 5 3 5|1 3 5 3 7 5 3 5|6, 1 3 1 6 3 1 3|6, 1 3 1 5 3 1 3|2 4 6 4 2' 6 4 6|2 4 6 4 1' 6 4 6|5, 7, 2 7, 5 2 7, 2|5 7 2' 7 4' 2' 7 5", 0.15)
    t.melodia("a", "lead2", 24, a, 0.19)
    return t


def malgar():
    """El rey: órgano y coro, y después todo encima. La `b` entra desde la segunda fase."""
    t = Tema("malgar", 132, 48, ARMONICA, 40, 2.8, 0.28)
    pr = [1, 5, 1, 4, 6, 4, 5, 5]
    for s in range(5):
        c = s * 8
        t.acordes("a", "organo", c, pr, 0.1, 0)
        t.acordes("a", "coro", c, pr, 0.1, 0)
        t.bajo("a", "bajo_sierra", c, pr, "x--xx--xx--xx-xx", 0.3, -1)
        t.bateria("a", c, 8, 0.46, timbal="X.....x.X.......", caja="....x.......x.xx")
        t.bateria("b", c, 8, 0.52, bombo="X.xxX.xxX.xxX.xx", caja="....X.......X...", abierto="..x...x...x...x.", platillo="X...............")
        t.acordes("b", "guitarra", c, pr, 0.06, -1)
    a = "1' - - - 5 - 3 -|2 - - - 7, - 5 -|3 - 5 - 1' - 3' -|4' - - - 1' - 6 -|3' - 1' - 6 - 3 -|4 - 6 - 1' - 4' -|2' - - - 7 - 5 -|7 - - - 2' - - -"
    t.melodia("a", "organo", 0, a, 0.17)
    t.melodia("a", "metal", 8, a, 0.19, 0)
    t.melodia("a", "organo", 16, "1' 7 1' 5 3 5 1 3|7, 2 5 2 7 5 2' 7|1' 7 1' 5 3 5 1 3|4 6 1' 6 4' 1' 6 4|6 3 1 3 6 1' 3' 1'|4' 1' 6 1' 4 6 1' 6|5 7 2' 7 4' 2' 7 2'|5' 4' 2' 7 5 4 2 7,", 0.15)
    t.melodia("a", "metal", 24, a, 0.19, 0)
    t.melodia("a", "campana", 32, "1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .|1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .", 0.24)
    t.melodia("b", "lead", 8, a, 0.17)
    t.melodia("b", "lead2", 24, a, 0.17)
    return t


# Cinemáticas
def triste():
    """Brandt: piano y cuerdas. El motivo, siempre con el hueco del cinco."""
    t = Tema("triste", 66, 53, MAYOR, 16, 3.4, 0.38)
    pr = [6, 4, 1, 5, 6, 4, 2, 5]
    for s in range(2):
        c = s * 8
        t.arpegio("a", "piano", c, pr, [0, 2, 3, 4, 3, 2], 0.2, 0, 1, 0.2)
        t.bajo("a", "piano", c, pr, "x---------------", 0.3, -1)
        t.acordes("a", "cuerdas", c, pr, 0.05 + s * 0.035)
    m = "1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . 5, - 7, -|1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . ."
    t.melodia("a", "piano", 0, m, 0.42)
    t.melodia("a", "piano", 8, m, 0.42)
    t.melodia("a", "cuerdas", 8, ". . . . . . . .|. . . . . . . .|5 - - - 3 - - -|2 - - - - - - -|. . . . . . . .|. . . . . . . .|6 - - - 4 - - -|2 - - - 7, - - -", 0.16)
    return t


def epilogo():
    """La vuelta a casa. Acá, por fin, suenan las cinco notas."""
    t = Tema("epilogo", 88, 53, MAYOR, 32, 2.4, 0.28)
    pr = [1, 5, 6, 4, 1, 5, 4, 1]
    for s in range(4):
        c = s * 8
        t.arpegio("a", "piano" if s < 2 else "pluck", c, pr, [0, 2, 3, 4, 3, 2, 3, 2], 0.17, 0, 1, 0.25)
        t.bajo("a", "bajo", c, pr, "x-------x---x---", 0.3 if s else 0.18)
        t.acordes("a", "cuerdas" if s else "pad", c, pr, 0.07)
        if s > 1:
            t.bateria("a", c, 8, 0.32, bombo="X.......X.x.....", caja="....X.......X...", hat="x.x.x.x.x.x.x.x.")
    m = "1 - - - 2 - - -|3 - - - 5 - - -|1' - - - - - - -|6 - 5 - 4 - - -|3 - - - 4 - - -|5 - - - 2 - - -|4 - - - 3 - 2 -|1 - - - - - - -"
    t.melodia("a", "piano", 0, m, 0.4)
    t.melodia("a", "flauta", 8, m, 0.26)
    t.melodia("a", "lead2", 16, m, 0.17)
    t.melodia("a", "cuerdas", 16, "3 - - - - - - -|2 - - - - - - -|1 - - - - - 2 -|4 - - - - - - -|5 - - - - - - -|7 - - - - - - -|6 - - - - - 7 -|1' - - - - - - -", 0.13)
    t.melodia("a", "campana", 24, m, 0.24)
    t.melodia("a", "lead", 24, m, 0.12)
    return t


def misterio():
    """Cinemáticas de tensión: casi un ruido, con el motivo muy lejos."""
    t = Tema("misterio", 60, 50, FRIGIA, 16, 4.0, 0.5)
    pr = [1, 1, 2, 2, 1, 1, 7, 7]
    for s in range(2):
        c = s * 8
        t.acordes("a", "pad", c, pr, 0.13, -1)
        t.bateria("a", c, 8, 0.3, timbal="X...............")
        t.acordes("a", "coro", c + 4, pr[4:], 0.06, 1)
    t.melodia("a", "campana", 0, "1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .|. . . . . . . .|. . . . 6 - - -|5 - - - - - - -|. . . . . . . .", 0.2)
    t.melodia("a", "piano", 8, "1 - - - 2 - - -|3 - - - 5 - - -|. . . . . . . .|. . . . . . . .|. . . . 2 - - -|1 - - - - - - -|. . . . . . . .|. . . . . . . .", 0.3, 0)
    return t


TEMAS = [nido, puente, fuego, nave, khar, sigilo, base, playa, abaddon, osario, boca, jefe_khar, jefe_abaddon, malgar, triste, epilogo, misterio]


def _hacer(nombre):
    return globals()[nombre]().grabar()


if __name__ == "__main__":
    pedidos = sys.argv[1:] or [f.__name__ for f in TEMAS]
    with ProcessPoolExecutor(4) as grupo:
        for nombre, seg in grupo.map(_hacer, pedidos):
            print("%-14s %5.1f s" % (nombre, seg), flush=True)
