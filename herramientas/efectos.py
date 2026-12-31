"""Fabrica voces, bestias, armas, pasos y ambientes. python herramientas/efectos.py

Las voces salen de un zumbido (la garganta) que pasa por tres resonancias (la boca), que es lo que distingue una A de una O.
Los personajes no dicen palabras: en los diálogos balbucean sílabas, como en los juegos de 16 bits.
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from sintesis import *

BOCA = {"a": (800, 1250, 2600), "e": (480, 1900, 2600), "i": (300, 2300, 3000), "o": (480, 850, 2500), "u": (320, 700, 2300)}


def curva(puntos, n):
    """Curva que pasa por esos valores, repartidos parejo."""
    return np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(puntos)), puntos)


def garganta(tono, vocales, seg, tam=1.0, ronco=0.0, aire=0.1, temblor=0.0, gruñe=0.0, metal=0.0, ataque=0.012, suelta=0.08, semilla=0):
    """tono: Hz, uno o varios. tam: menor que 1 = cuerpo grande. gruñe: Hz del ronquido."""
    r = np.random.default_rng(semilla)
    n = int(seg * SR)
    t = np.arange(n) / SR
    f = curva(tono if isinstance(tono, (list, tuple)) else [tono, tono], n)
    f = f * (1 + temblor * np.sin(2 * np.pi * 6.5 * t))
    if ronco:                                          # la cuerda no vibra pareja
        f = f * (1 + ronco * 0.25 * pasa(r.normal(size=n), "low", 60) * 6)
    p = fase(np.maximum(f, 25), n) % 1
    x = pasa(np.where(p < 0.6, np.sin(np.pi * p / 0.6) ** 2, 0) - 0.3, "high", 60)
    x = np.diff(x, prepend=0) * 12 + x * 0.4
    x += r.normal(size=n) * aire * (0.4 + 0.6 * (p < 0.6))
    if gruñe:
        x *= 0.45 + 0.55 * np.clip(np.sin(2 * np.pi * gruñe * t + 2 * np.sin(2 * np.pi * 3 * t)) + 0.4, 0, 1)
    y = np.zeros(n)
    m = len(vocales)
    for k, v in enumerate(vocales):
        parte = sum(pasa(x, "band", [c * tam * 0.9, c * tam * 1.11], 1) * g for c, g in zip(BOCA[v], (1.0, 0.75, 0.4)))
        if m == 1:
            y = parte
        else:
            y += parte * np.clip(1 - np.abs(np.linspace(0, m - 1, n) - k), 0, 1)
    y += pasa(x, "low", 300 * tam) * 0.25
    if metal:
        y = y * (1 - 0.6) + 0.6 * y * np.sign(np.sin(2 * np.pi * metal * t))
    if ronco:
        y = np.tanh(y / (np.std(y) + 1e-9) * (0.6 + ronco * 1.6))
    a, s = int(ataque * SR), int(suelta * SR)
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a)
    e[-s:] *= np.linspace(1, 0, s) ** 1.5
    return y * e


def ruido(seg, tipo, corte, cae=0.0, semilla=0):
    x = pasa(np.random.default_rng(semilla).normal(size=int(seg * SR)), tipo, corte)
    return x * np.exp(-tiempo(seg) * cae) / (np.std(x) + 1e-9) * 0.3


def barrido(f0, f1, seg, onda="seno", cae=4.0, k=6.0):
    t = tiempo(seg)
    f = f1 + (f0 - f1) * np.exp(-t * k)
    return {"seno": seno, "pulso": lambda f_, n: pulso(f_, n, 0.5, 12), "sierra": lambda f_, n: sierra(f_, n, 14)}[onda](f, len(t)) * np.exp(-t * cae)


def sumar(*partes):
    """Cada parte: sonido, o (sonido, segundo en que entra, volumen)."""
    partes = [p if isinstance(p, tuple) else (p, 0.0, 1.0) for p in partes]
    n = max(int(d * SR) + len(x) for x, d, _ in partes)
    y = np.zeros(n)
    for x, d, v in partes:
        y[int(d * SR):int(d * SR) + len(x)] += x * v
    return y


def suelta(x, seg=0.03):
    n = min(len(x), int(seg * SR))
    x = x.copy()
    x[-n:] *= np.linspace(1, 0, n)
    return x


def g(nombre, x, rms=0.16, frec=22050, q=2):
    guardar(nombre, suelta(nivelar(pixel(x, frec, 10) if frec else x, 0.9, rms)), q)


# ---------------------------------------------------------------------------- personas
## tono de base, tamaño de la boca, ronquera, aire
GENTE = {
    "hombre": (128, 1.0, 0.25, 0.10), "joven": (158, 1.06, 0.12, 0.10), "duro": (112, 0.95, 0.5, 0.12), "mujer": (222, 1.17, 0.08, 0.13),
    "grave": (92, 0.9, 0.45, 0.14), "vieja": (188, 1.12, 0.6, 0.25), "nene": (330, 1.35, 0.1, 0.12), "khar": (140, 1.22, 0.2, 0.08),
    "demonio": (84, 0.8, 0.8, 0.16), "bestia": (58, 0.68, 0.9, 0.2), "robot": (150, 1.05, 0.0, 0.03), "susurro": (110, 1.0, 0.1, 1.2), "vendedor": (146, 1.02, 0.15, 0.1),
}


def silabas(tipo):
    f, tam, ronco, aire = GENTE[tipo]
    metal = {"khar": 62, "robot": 90}.get(tipo, 0)
    for i, (v, sube) in enumerate([("a", 1.05), ("ea", 0.93), ("o", 1.0), ("i", 1.12), ("ue", 0.96), ("ao", 0.9), ("e", 1.08), ("oa", 1.02)]):
        s = 0.1 + 0.012 * (i % 3)
        x = garganta([f * sube, f * sube * 0.94], v, s, tam, ronco, aire, metal=metal, ataque=0.008, suelta=0.045, semilla=i)
        golpe = ruido(0.018, "band", [[1200, 5000], [2500, 7000], [300, 1500], [3500, 8000]][i % 4], 120, i)
        g("voces/habla_%s_%d" % (tipo, i + 1), sumar(x / (np.std(x) + 1e-9) * 0.2, (golpe, 0, 0.5)), 0.15, 16000)


def persona(quien, tipo, grito):
    f, tam, ronco, aire = GENTE[tipo]
    for i, (v, a, b, s) in enumerate([("ae", 1.6, 1.0, 0.24), ("uo", 1.4, 0.95, 0.2), ("a", 1.8, 1.05, 0.3)]):
        g("voces/%s_dolor_%d" % (quien, i + 1), garganta([f * a, f * a * 1.06, f * b], v, s, tam, ronco + 0.25, aire + 0.1, suelta=0.1, semilla=i + 3))
    for i, (v, a, s) in enumerate([("u", 1.25, 0.14), ("ea", 1.4, 0.17)]):
        g("voces/%s_esfuerzo_%d" % (quien, i + 1), garganta([f * a, f * a * 0.85], v, s, tam, ronco + 0.1, aire + 0.35, suelta=0.08, semilla=i + 9), 0.13)
    v, a, b, s = grito
    g("voces/%s_especial" % quien, con_sala(garganta([f * a, f * b, f * b * 1.02, f * b * 0.86], v, s, tam, ronco + 0.4, aire + 0.1, 0.012, suelta=0.18, semilla=21), 0.5, 0.3), 0.19)
    g("voces/%s_muerte" % quien, con_sala(garganta([f * 1.7, f * 1.5, f * 0.8, f * 0.55], "aou", 0.95, tam, ronco + 0.4, aire + 0.25, 0.02, suelta=0.45, semilla=31), 0.8, 0.3), 0.17)


# ---------------------------------------------------------------------------- bestias
def bestia(tipo, aviso, ataque, dolor, muerte, gruñido):
    """Cada una es una función que recibe una semilla y devuelve el sonido."""
    g("bestias/%s_aviso" % tipo, aviso(1), 0.17)
    for i in (1, 2):
        g("bestias/%s_ataque_%d" % (tipo, i), ataque(i), 0.17)
        g("bestias/%s_dolor_%d" % (tipo, i), dolor(i + 4), 0.15)
        g("bestias/%s_grunido_%d" % (tipo, i), gruñido(i + 8), 0.12)
    g("bestias/%s_muerte" % tipo, muerte(3), 0.17)


def garg(tonos, vocales, seg, **k):
    """Fábrica: la misma voz con una variación por semilla."""
    def f(s):
        v = 1 + 0.07 * ((s * 7) % 5 - 2) / 2
        return garganta([x * v for x in tonos], vocales, seg, semilla=s, **k)
    return f


def mas(*fs):
    return lambda s: sumar(*[(f[0](s) / (np.std(f[0](s)) + 1e-9) * 0.2, f[1], f[2]) for f in fs])


def risa(tono, seg_ja, cuantas, tam, **k):
    def f(s):
        return sumar(*[(garganta([tono * (1.15 - 0.05 * i), tono * (0.95 - 0.05 * i)], "ia"[(i + s) % 2] + "a", seg_ja, tam, semilla=s + i, suelta=0.04, **k), i * seg_ja * 1.25, 1.0 - 0.08 * i) for i in range(cuantas)])
    return f


def pitidos(notas, seg=0.07, onda="pulso"):
    def f(s):
        return sumar(*[(suelta(barrido(a, b, seg, onda, 5, 20), 0.01), i * seg * 1.15, 0.6) for i, (a, b) in enumerate(notas)])
    return f


def eco(f, seg=1.0, cuanto=0.35):
    return lambda s: con_sala(f(s), seg, cuanto)


def todas_las_bestias():
    c = {}
    # Zyraks: chillan como un bicho
    k = dict(tam=1.35, ronco=0.7, aire=0.25)
    c["raptor"] = (garg([480, 760, 620, 380], "ia", 0.5, gruñe=34, **k), garg([620, 900, 500], "ie", 0.26, **k), garg([800, 420], "ie", 0.16, **k), garg([760, 900, 400, 160], "iao", 0.65, gruñe=26, **k), garg([260, 310, 220], "eo", 0.4, gruñe=30, **k))
    k = dict(tam=0.95, ronco=0.8, aire=0.35)
    c["crawler"] = (garg([110, 150, 120, 80], "uou", 0.9, gruñe=17, **k), garg([150, 210, 90], "oa", 0.45, gruñe=24, **k), garg([210, 120], "ou", 0.2, gruñe=30, **k), garg([180, 140, 70, 45], "aou", 1.0, gruñe=13, **k), garg([85, 100, 75], "uo", 0.7, gruñe=12, **k))
    k = dict(tam=0.9, ronco=0.85, aire=0.2)
    c["zyrak"] = (garg([150, 290, 240, 130], "oae", 0.6, gruñe=28, **k), garg([210, 340, 260], "ae", 0.38, gruñe=38, **k), garg([420, 260], "ie", 0.16, **k), garg([380, 300, 160, 90], "eao", 0.6, gruñe=22, **k), garg([110, 130, 100], "ou", 0.55, gruñe=24, **k))
    c["igneo"] = tuple(mas((f, 0, 1.0), (lambda s, d=d: ruido(d, "band", [300, 2600], 3.5, s) * (1 + 0.6 * np.sin(2 * np.pi * 19 * tiempo(d))), 0, 0.8)) for f, d in zip(c["zyrak"], (0.7, 0.5, 0.2, 0.9, 0.6)))
    # Khar: hablan por el casco
    for t, f, tam in (("guardia", 150, 1.15), ("escudo", 112, 1.0), ("elite", 176, 1.2)):
        k = dict(tam=tam, ronco=0.35, aire=0.12, metal=70)
        rad = lambda s: ruido(0.05, "band", [900, 3500], 0, s)
        c[t] = (mas((rad, 0, 0.5), (garg([f * 1.3, f * 1.5, f], "eao", 0.34, **k), 0.05, 1), (rad, 0.4, 0.5)), garg([f * 1.6, f * 1.2], "ea", 0.22, **k), garg([f * 1.8, f], "ae", 0.18, **k), mas((garg([f * 1.8, f * 1.4, f * 0.6], "aou", 0.6, **k), 0, 1), (lambda s: ruido(0.3, "band", [900, 3500], 6, s), 0.5, 0.7)), mas((rad, 0, 0.4), (garg([f, f * 1.1, f * 0.9], "oei", 0.3, **k), 0.06, 1)))
    c["dron"] = (pitidos([(700, 900), (900, 1300), (1300, 1800)]), pitidos([(1800, 1500)] * 4, 0.05), pitidos([(1500, 500)], 0.12), pitidos([(1400, 900), (900, 500), (600, 200), (300, 60)], 0.12, "sierra"), pitidos([(1000, 1100), (1250, 1200)], 0.06))
    # Abaddon
    k = dict(tam=1.3, ronco=0.6, aire=0.2)
    c["diablillo"] = (risa(520, 0.09, 5, **k), garg([520, 820, 700], "ia", 0.24, **k), garg([880, 520], "ie", 0.14, **k), garg([900, 980, 520, 240], "iaou"[:3], 0.5, **k), risa(430, 0.08, 3, **k))
    k = dict(tam=0.7, ronco=0.85, aire=0.3)
    c["cornudo"] = (garg([75, 130, 115, 65], "uoau", 1.1, gruñe=21, **k), garg([95, 180, 150], "oa", 0.6, gruñe=30, **k), garg([160, 95], "ao", 0.24, gruñe=26, **k), garg([170, 130, 70, 38], "aou", 1.2, gruñe=16, **k), mas((lambda s: ruido(0.35, "band", [250, 1400], 5, s), 0, 1), (garg([62, 70, 55], "u", 0.5, gruñe=18, **k), 0.1, 0.7)))
    k = dict(tam=0.95, ronco=0.9, aire=0.7)
    piedra = lambda s: ruido(0.45, "band", [180, 900], 5, s) * (np.random.default_rng(s).random(int(0.45 * SR) // 900 + 1).repeat(900)[:int(0.45 * SR)] > 0.4)
    c["gargola"] = (mas((piedra, 0, 1.2), (garg([240, 420, 330, 200], "eai", 0.7, gruñe=32, **k), 0.25, 1)), garg([360, 560, 300], "ia", 0.4, gruñe=40, **k), mas((piedra, 0, 0.7), (garg([420, 260], "ea", 0.18, **k), 0, 1)), mas((garg([420, 340, 150], "aeo", 0.6, gruñe=28, **k), 0, 1), (piedra, 0.35, 1.5), (piedra, 0.6, 1.0)), garg([140, 170, 130], "eo", 0.5, gruñe=26, **k))
    k = dict(tam=0.85, ronco=0.35, aire=0.25, temblor=0.03)
    c["brujo"] = tuple(eco(f) for f in (garg([98, 98, 131, 117], "ouao", 1.1, **k), garg([117, 147, 196], "oai", 0.6, **k), garg([200, 130], "ae", 0.2, **k), garg([196, 175, 98, 62], "aou", 1.1, **k), garg([98, 110, 98, 87], "ueou", 0.9, **k)))
    k = dict(tam=0.72, ronco=0.7, aire=0.9)
    chas = lambda s: sumar(*[(ruido(0.012, "band", [1500, 5000], 200, s + i), 0.07 * i + 0.013 * ((s * i) % 3), 1.5) for i in range(6)])
    c["oyente"] = tuple(eco(f, 1.6, 0.4) for f in (mas((garg([70, 210, 180, 60], "oaeu", 1.3, gruñe=27, **k), 0, 1), (chas, 0, 0.5)), garg([120, 300, 90], "aeo", 0.6, gruñe=34, **k), garg([210, 110], "eo", 0.25, **k), garg([240, 160, 60, 35], "aou", 1.4, gruñe=15, **k), mas((chas, 0, 1), (garg([50, 56, 48], "u", 0.8, gruñe=11, **k), 0.1, 0.8))))
    # Jefes
    def jefe(f, tam, ronco, grunie, v="oau", aire=0.2, metal=0, sala_=1.4):
        k = dict(tam=tam, ronco=ronco, aire=aire, metal=metal)
        return tuple(eco(x, sala_, 0.35) for x in (garg([f * 0.8, f * 1.7, f * 1.5, f * 0.7], v, 1.5, gruñe=grunie, **k), garg([f * 1.2, f * 1.9, f * 1.2], v[1:] or v, 0.55, gruñe=grunie * 1.4, **k), garg([f * 1.8, f], "ao", 0.26, **k), garg([f * 2, f * 1.8, f, f * 0.4], "aeou", 2.2, gruñe=grunie * 0.8, suelta=0.8, **k), garg([f, f * 1.15, f * 0.85], "ou", 0.7, gruñe=grunie, **k)))
    c["vorr"] = jefe(230, 1.15, 0.7, 31, "iao")
    c["madre"] = jefe(64, 0.62, 0.9, 15, "oau", 0.4)
    c["alfa"] = jefe(120, 0.72, 0.9, 26, "oae")
    c["kratos"] = jefe(92, 0.78, 0.75, 24, "oau")
    c["sombra"] = tuple((lambda s, f=f: con_sala(f(s)[::-1], 1.6, 0.4)) for f in jefe(80, 0.74, 0.8, 22, "uoa", 0.6))
    c["drax"] = jefe(118, 0.95, 0.4, 0, "eao", 0.12, 58)
    c["sarn"] = jefe(150, 1.1, 0.3, 0, "eia", 0.5, 44)
    c["skarn"] = jefe(138, 0.98, 0.5, 19, "aei", 0.45, 0, 2.2)
    c["malgar"] = jefe(56, 0.6, 0.85, 17, "oau", 0.25, 0, 2.6)
    sirena = lambda s: con_sala(barrido(90, 160, 1.4, "sierra", 0.8, -1.2) * 0.3 + barrido(134, 240, 1.4, "sierra", 0.8, -1.2) * 0.2, 1.8, 0.4)
    c["cazadora"] = (sirena, pitidos([(400, 700)] * 3, 0.12, "sierra"), pitidos([(500, 180)], 0.18, "sierra"), lambda s: con_sala(barrido(260, 30, 2.0, "sierra", 1.2, 1.5) + ruido(2.0, "low", 700, 1.5, s), 1.5, 0.4), pitidos([(300, 320), (360, 340)], 0.12, "sierra"))
    return c


# ---------------------------------------------------------------------------- armas y cosas
def armas():
    for i in (1, 2, 3):
        v = 1 + 0.06 * (i - 2)
        g("armas/pistola_%d" % i, sumar(barrido(1900 * v, 320, 0.16, "pulso", 22, 30) * 0.7, (ruido(0.05, "high", 2500, 70, i), 0, 0.9)), 0.15)
        g("armas/escopeta_%d" % i, con_sala(sumar(ruido(0.4, "low", 1900 * v, 13, i) * 1.6, (barrido(190 * v, 42, 0.3, "seno", 11, 22), 0, 1.0), (ruido(0.03, "high", 3000, 90, i), 0, 1.2)), 0.5, 0.3), 0.21)
        t = tiempo(0.36)
        g("armas/disco_%d" % i, seno(620 * v + 260 * np.sin(2 * np.pi * 21 * t), len(t)) * np.exp(-t * 7) * 0.6 + ruido(0.36, "band", [1800, 6000], 9, i)[:len(t)] * (0.5 + 0.5 * np.sin(2 * np.pi * 21 * t)), 0.13)
        g("armas/bola_%d" % i, sumar(ruido(0.5, "band", [140, 1700 * v], 7, i) * 1.4, (barrido(260 * v, 60, 0.4, "seno", 7, 9), 0, 0.9)), 0.18)
        g("armas/plasma_%d" % i, sumar(barrido(980 * v, 210, 0.24, "sierra", 13, 16) * 0.6, (barrido(1480 * v, 260, 0.2, "seno", 14, 18), 0, 0.5)), 0.14)
        g("armas/recarga_%d" % i, sumar((ruido(0.03, "band", [1500, 5000], 110, i), 0, 1), (ruido(0.04, "band", [700, 3000], 90, i + 5), 0.09 * v, 1.2)), 0.08)
    t = tiempo(0.55)
    g("armas/laser", con_sala(sierra(140 + 30 * np.sin(2 * np.pi * 30 * t), len(t), 30) * np.exp(-t * 4) * 0.5 + barrido(2400, 500, 0.55, "seno", 6, 9) * 0.4, 0.5, 0.3), 0.18)
    g("armas/esp_byte", con_sala(sumar(barrido(180, 1500, 0.22, "sierra", 0.5, 9) * 0.35, (barrido(1700, 70, 0.8, "sierra", 4, 7) * 0.6, 0.2, 1), (ruido(0.7, "low", 2600, 6, 1), 0.2, 1.2), (barrido(120, 34, 0.7, "seno", 4, 9), 0.2, 1.2)), 1.0, 0.35), 0.22)
    t = tiempo(1.0)
    g("armas/esp_jade", con_sala(seno(220 + 900 * t, len(t)) * np.exp(-t * 3) * (0.6 + 0.4 * np.sin(2 * np.pi * 14 * t)) * 0.6 + barrido(1320, 330, 1.0, "seno", 4, 3) * 0.5, 1.4, 0.45), 0.2)
    g("armas/esp_bellum", con_sala(sumar(barrido(70, 45, 0.7, "seno", 5, 5) * 1.3, (sum(np.sin(2 * np.pi * f * tiempo(1.1)) for f in (196, 293, 441, 662)) * np.exp(-tiempo(1.1) * 4) * 0.25, 0.03, 1), (ruido(0.3, "low", 900, 12, 2), 0, 1.4)), 1.4, 0.4), 0.21)
    g("armas/esp_ferox", sumar(*[(ruido(0.22, "band", [500 + 260 * i, 2600 + 500 * i], 11, i), 0.13 * i, 1.1) for i in range(5)], (barrido(300, 1300, 0.75, "seno", 1.5, 2) * 0.4, 0, 1)), 0.18)
    g("armas/esp_kratos", con_sala(sumar(ruido(0.35, "band", [400, 3800], 5, 3) * np.linspace(0.2, 1.4, int(0.35 * SR)), (sum(np.sin(2 * np.pi * f * tiempo(0.9)) for f in (740, 1187, 1973, 2811)) * np.exp(-tiempo(0.9) * 6) * 0.22, 0.28, 1), (ruido(0.8, "low", 1200, 6, 5) * 1.6, 0.28, 1)), 1.0, 0.35), 0.22)


def cosas():
    for i in range(1, 5):
        v = 1 + 0.08 * (i - 2.5)
        g("pasos/paso_%d" % i, sumar(ruido(0.07, "band", [250 * v, 1700 * v], 55, i), (barrido(130 * v, 60, 0.07, "seno", 40, 40), 0, 0.5)), 0.09, 16000)
        g("pasos/arena_%d" % i, ruido(0.13, "band", [900 * v, 4200 * v], 26, i) * np.minimum(1, tiempo(0.13) * 60), 0.07, 16000)
        g("pasos/metal_%d" % i, sumar(ruido(0.05, "band", [500, 2600], 70, i), (sum(np.sin(2 * np.pi * f * v * tiempo(0.16)) for f in (410, 663, 1130)) * np.exp(-tiempo(0.16) * 34) * 0.16, 0, 1)), 0.08, 16000)
        g("pasos/pesado_%d" % i, sumar(barrido(95 * v, 38, 0.2, "seno", 17, 20) * 1.2, (ruido(0.14, "low", 700, 26, i), 0, 1.0)), 0.16, 16000)
    g("cosas/gancho", sumar(ruido(0.06, "band", [900, 5000], 60, 1), (barrido(500, 1700, 0.3, "sierra", 3, 5) * 0.25, 0.03, 1), (ruido(0.3, "band", [2500, 7000], 3, 2) * (np.sin(2 * np.pi * 38 * tiempo(0.3)) > 0), 0.03, 0.5)), 0.14)
    g("cosas/engancha", con_sala(sum(np.sin(2 * np.pi * f * tiempo(0.35)) for f in (880, 1397, 2217)) * np.exp(-tiempo(0.35) * 16) * 0.3, 0.4, 0.3), 0.15)
    t = tiempo(1.1)
    g("cosas/persiana", (ruido(1.1, "band", [300, 2600], 0.6, 4)[:len(t)] * (0.35 + 0.65 * (np.sin(2 * np.pi * 13 * t) > 0.2)) + sierra(48.0, len(t), 14) * 0.18) * np.minimum(1, (1.1 - t) * 8), 0.16)
    g("cosas/caja_abre", sumar((ruido(0.05, "band", [500, 2500], 60, 1), 0, 1), (ruido(0.08, "band", [300, 1500], 40, 2), 0.1, 1.3)), 0.14)
    for n, notas in {"cristal": (1319, 1760, 2637), "corazon": (523, 784, 1047), "chapa": (784, 988, 1175, 1568), "objetivo": (659, 880), "control": (523, 659, 784, 1047), "desbloqueo": (523, 659, 784, 1047, 1319, 1568)}.items():
        paso = 0.06 if n != "desbloqueo" else 0.11
        g("cosas/" + n, con_sala(sumar(*[(pulso(f, int(0.22 * SR), 0.25) * np.exp(-tiempo(0.22) * 12)[:int(0.22 * SR)] * 0.4, i * paso, 1.0) for i, f in enumerate(notas)]), 0.6, 0.25), 0.12)
    g("cosas/bien", pitidos([(880, 880), (1320, 1320)], 0.06)(0), 0.1)
    g("cosas/mal", pitidos([(220, 200), (160, 140)], 0.12, "sierra")(0), 0.13)
    g("cosas/mover", pitidos([(700, 720)], 0.035)(0), 0.07)
    g("cosas/orden", pitidos([(988, 988), (740, 740), (988, 988)], 0.05)(0), 0.1)
    g("cosas/relevo", sumar(ruido(0.2, "band", [600, 4000], 12, 1), (pitidos([(587, 587), (880, 880)], 0.07)(0), 0.03, 1)), 0.13)
    t = tiempo(0.9)
    g("cosas/portal", con_sala(seno(140 + 420 * t ** 2 + 40 * np.sin(2 * np.pi * 9 * t), len(t)) * np.minimum(1, t * 3) * 0.6 + ruido(0.9, "band", [600, 3000], 0, 3)[:len(t)] * t * 0.7, 0.9, 0.4), 0.14)
    for i in (1, 2, 3):
        g("cosas/golpe_%d" % i, sumar(ruido(0.12, "band", [200, 1500 + 300 * i], 30, i) * 1.3, (barrido(170 - 15 * i, 60, 0.12, "seno", 24, 26), 0, 0.9)), 0.17)
        g("cosas/escudo_%d" % i, con_sala(sum(np.sin(2 * np.pi * f * (1 + 0.05 * i) * tiempo(0.3)) for f in (1040, 1567, 2490)) * np.exp(-tiempo(0.3) * 15) * 0.3, 0.3, 0.25), 0.12)
    g("cosas/escudo_roto", sumar(*[(sum(np.sin(2 * np.pi * f * tiempo(0.2)) for f in (1300 + 370 * i, 2100 + 510 * i)) * np.exp(-tiempo(0.2) * 22) * 0.3, 0.035 * i, 1) for i in range(7)], (ruido(0.3, "high", 3000, 13, 1), 0, 0.8)), 0.16)
    t = tiempo(1.5)
    g("cosas/temblor", (pasa(np.random.default_rng(3).normal(size=len(t)), "low", 110) * 5 * (0.6 + 0.4 * np.sin(2 * np.pi * 7 * t))) * np.sin(np.pi * t / 1.5), 0.2)
    g("cosas/cadena", sumar(*[(sum(np.sin(2 * np.pi * f * (1 + 0.13 * (i % 3)) * tiempo(0.14)) for f in (1210, 1903, 3120)) * np.exp(-tiempo(0.14) * 36) * 0.3, 0.075 * i + 0.02 * (i % 2), 0.7 + 0.3 * (i % 2)) for i in range(9)]), 0.12)
    t = tiempo(0.7)
    g("cosas/rayo", con_sala(ruido(0.7, "band", [1200, 8000], 5, 2)[:len(t)] * (np.random.default_rng(1).random(len(t) // 400 + 1).repeat(400)[:len(t)] > 0.45) + sierra(100.0, len(t), 30) * np.exp(-t * 6) * 0.3, 0.6, 0.3), 0.16)


# ---------------------------------------------------------------------------- ambientes
def vuelta(x, cruce=2.0):
    """Funde el final con el principio para que se pueda repetir sin salto."""
    n = int(cruce * SR)
    k = np.linspace(0, 1, n)[:, None] if x.ndim == 2 else np.linspace(0, 1, n)
    y = x[:-n].copy()
    y[:n] = x[:n] * np.sqrt(k) + x[-n:] * np.sqrt(1 - k)
    return y


def ambiente(nombre):
    s = 22.0
    n = int(s * SR)
    t = np.arange(n) / SR
    r = np.random.default_rng(sum(map(ord, nombre)))
    def capa(tipo, corte, vaiven=0.0, per=7.0):
        """Ruido estéreo con olas lentas."""
        y = np.stack([pasa(r.normal(size=n), tipo, corte) for _ in (0, 1)], 1)
        y /= y.std()
        return y * (1 - vaiven + vaiven * np.sin(2 * np.pi * (t / per + 0.13 * np.sin(2 * np.pi * t / 11)))[:, None] ** 2)
    def soltar(y, x, en, vol, pan):
        i = int(en * SR)
        x = x[:n - i] / (np.std(x) + 1e-9)
        y[i:i + len(x)] += np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)], 1) * vol
    if nombre == "ciudad":
        y = capa("low", 260, 0.3) * 0.8 + capa("band", [400, 1400], 0.5, 9) * 0.12
        soltar(y, con_sala(seno(620 + 180 * np.sin(2 * np.pi * 0.45 * tiempo(7)), int(7 * SR)) * np.sin(np.pi * tiempo(7) / 7), 2.5, 0.8, 1500), 4, 0.13, -0.6)
        for e, p in ((13.5, 0.7), (17.2, -0.4)):
            soltar(y, con_sala(ruido(0.8, "low", 320, 4, 2), 3, 0.9, 500), e, 0.9, p)
    elif nombre == "lluvia":
        y = capa("band", [900, 7000], 0.12) * 0.7 + capa("low", 300, 0.3) * 0.5
        for i in range(160):
            soltar(y, barrido(r.uniform(900, 2600), 500, 0.03, "seno", 90, 60), r.uniform(0, 21), r.uniform(0.2, 0.7), r.uniform(-1, 1))
    elif nombre == "nave":
        y = capa("low", 120, 0.1) * 0.9 + capa("band", [250, 700], 0.2) * 0.12
        h = sum(np.sin(2 * np.pi * f * t + 0.6 * np.sin(2 * np.pi * t / 5.5)) * v for f, v in ((55, 0.5), (110, 0.3), (165, 0.12), (221, 0.07)))
        y += h[:, None] * 0.7
        for i in range(5):
            soltar(y, pitidos([(1200, 1200), (1500, 1500)][: 1 + i % 2], 0.05)(0), 2.5 + i * 3.7, 0.16, (-1) ** i * 0.6)
    elif nombre == "mercado":
        y = capa("low", 200, 0.3) * 0.3 + capa("band", [350, 1500], 0.2) * 0.1
        tipos = ["hombre", "mujer", "khar", "vieja", "duro", "demonio"]
        for i in range(150):
            f, tam, ronco, aire = GENTE[tipos[i % 6]]
            v = r.uniform(0.9, 1.2)
            soltar(y, con_sala(garganta([f * v, f * v * r.uniform(0.85, 1.1)], r.choice(["ao", "ea", "oi", "ue", "a"]), r.uniform(0.1, 0.25), tam, ronco, aire, semilla=i), 0.7, 0.8, 2500), r.uniform(0, 21), r.uniform(0.05, 0.2), r.uniform(-1, 1))
    elif nombre == "mar":
        ola = np.clip(np.sin(2 * np.pi * t / 7.3), 0, 1) ** 1.5
        y = capa("low", 420, 0.2) * 0.45 + capa("band", [700, 5000]) * (0.08 + 0.5 * ola)[:, None]
        for i in range(5):
            f = r.uniform(1300, 1700)
            soltar(y, con_sala(sumar(*[(garganta([f * 0.8, f, f * 0.75], "ie", 0.2, 1.7, 0.2, 0.05, semilla=i + j), 0.27 * j, 1 - 0.2 * j) for j in range(3)]), 1.5, 0.7), 2 + i * 3.9, 0.1, r.uniform(-1, 1))
    elif nombre == "abaddon":
        y = capa("low", 170, 0.5, 8) * 0.9 + capa("band", [300, 900], 0.8, 6) * 0.22
        for i in range(3):
            soltar(y, con_sala(garganta([60, 95, 80, 50], "oau", 1.6, 0.6, 0.8, 0.3, gruñe=15, suelta=0.6, semilla=i), 3.5, 1.2, 900), 3 + i * 6.2, 0.13, [-0.8, 0.7, 0.0][i])
    elif nombre == "lava":
        y = capa("low", 220, 0.4, 5) * 0.9 + capa("band", [500, 2500], 0.4, 4) * 0.1
        for i in range(60):
            soltar(y, barrido(r.uniform(70, 130), r.uniform(180, 330), r.uniform(0.08, 0.2), "seno", 8, 14), r.uniform(0, 21), r.uniform(0.25, 0.8), r.uniform(-1, 1))
        for i in range(80):
            soltar(y, ruido(0.02, "high", 2000, 160, i), r.uniform(0, 21), r.uniform(0.1, 0.4), r.uniform(-1, 1))
    elif nombre == "bosque":
        y = capa("band", [180, 600], 0.7, 9) * 0.45 + capa("low", 120, 0.5) * 0.5
        for i in range(9):
            f = r.uniform(85, 130)
            soltar(y, con_sala(garganta(f, r.choice(["oa", "ei", "uo"]), r.uniform(0.3, 0.7), 1, 0.05, 1.6, semilla=i), 2.5, 1.0, 3000), 1 + i * 2.2, 0.09, r.uniform(-1, 1))
        for i in range(7):
            soltar(y, con_sala(barrido(r.uniform(300, 420), 250, 0.25, "sierra", 9, 8), 1.6, 0.7, 1200), 0.8 + i * 3.0, 0.1, r.uniform(-1, 1))
    elif nombre == "viento":
        y = capa("band", [220, 800], 0.8, 8) * 0.6 + capa("low", 160, 0.5) * 0.6
    elif nombre == "fabrica":
        y = capa("low", 170, 0.1) * 0.7 + (sierra(50.0, n, 20) * 0.25)[:, None]
        for i in range(10):
            soltar(y, con_sala(sum(np.sin(2 * np.pi * f * tiempo(0.3)) for f in (310, 487, 911)) * np.exp(-tiempo(0.3) * 15), 1.8, 0.7, 1800), 1 + i * 2.0, 0.28 if i % 2 else 0.16, (-1) ** i * 0.6)
    guardar("ambiente/" + nombre, nivelar(vuelta(y), 0.85, 0.1), 2)


AMBIENTES = ["ciudad", "lluvia", "nave", "mercado", "mar", "abaddon", "lava", "bosque", "viento", "fabrica"]


def _hacer(tarea):
    que, *a = tarea
    if que == "bestia":
        bestia(a[0], *todas_las_bestias()[a[0]])
    else:
        globals()[que](*a)
    return tarea


if __name__ == "__main__":
    tareas = [("armas",), ("cosas",)] + [("ambiente", a) for a in AMBIENTES] + [("silabas", t) for t in GENTE] + [("bestia", b) for b in todas_las_bestias()]
    tareas += [("persona", *p) for p in (("byte", "joven", ("ea", 1.2, 1.7, 0.45)), ("jade", "mujer", ("ia", 1.2, 1.6, 0.4)), ("bellum", "duro", ("oa", 1.1, 1.8, 0.55)), ("ferox", "vendedor", ("ie", 1.4, 2.3, 0.6)), ("kratos", "demonio", ("oa", 1.0, 1.9, 0.7)))]
    if len(sys.argv) > 1:
        tareas = [t for t in tareas if t[0] in sys.argv[1:] or t[-1] in sys.argv[1:]]
    with ProcessPoolExecutor(4) as grupo:
        for t in grupo.map(_hacer, tareas):
            pass
    print(len(tareas), "tareas")
