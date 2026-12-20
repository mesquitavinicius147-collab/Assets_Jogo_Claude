"""A paleta da casa: rampas autorais, sombra puxando para o frio e luz
para o quente. Tudo que entra no jogo passa por aqui, e é isso que faz
peças de origens diferentes parecerem o mesmo jogo."""
import colorsys
import numpy as np

def rampa(h, s, v0, v1, n, frio=0.035, quente=0.030):
    saida = []
    for i in range(n):
        t = i / (n - 1)
        vv = v0 + (v1 - v0) * (t ** 0.88)
        ss = s * (1.0 - 0.30 * t) * (1.0 + 0.10 * (1 - t))
        hh = (h - frio * (1 - t) + quente * t) % 1.0
        r, g, b = colorsys.hsv_to_rgb(hh, min(1.0, ss), vv)
        saida.append((int(r * 255), int(g * 255), int(b * 255)))
    return saida

RAMPAS = {
    "verde":    rampa(0.278, 0.72, 0.13, 0.80, 7),   # grama, folhagem
    "verde_sec":rampa(0.215, 0.55, 0.16, 0.74, 6),   # musgo, limo
    "terra":    rampa(0.075, 0.68, 0.14, 0.78, 7),   # terra, madeira, couro
    "pedra":    rampa(0.095, 0.13, 0.11, 0.84, 7),   # rocha, muro
    "aco":      rampa(0.585, 0.12, 0.14, 0.88, 6),   # metal, armadura
    "agua":     rampa(0.555, 0.70, 0.14, 0.78, 6),   # água, gelo
    "arcano":   rampa(0.745, 0.62, 0.14, 0.82, 6),   # magia, cristal
    "sangue":   rampa(0.995, 0.74, 0.16, 0.80, 6),   # fogo, vida, perigo
    "ouro":     rampa(0.125, 0.78, 0.22, 0.95, 6),   # ouro, luz, chefes
    "pele":     rampa(0.065, 0.42, 0.26, 0.93, 6),   # pele
    "osso":     rampa(0.115, 0.17, 0.30, 0.96, 5),   # osso, panos claros
}
NEUTROS = [(10, 11, 16), (24, 26, 34), (248, 250, 255)]

def tabela():
    cores = list(NEUTROS)
    for r in RAMPAS.values():
        cores += r
    vistos, saida = set(), []
    for c in cores:
        if c not in vistos:
            vistos.add(c); saida.append(c)
    return np.array(saida, dtype=np.int16)

TABELA = tabela()
# peso perceptual: o olho enxerga mais verde que azul
PESO = np.array([0.30, 0.59, 0.11], dtype=np.float32)

def aplicar(im, forca=1.0):
    """Leva a imagem para a paleta da casa, preservando a transparência."""
    from PIL import Image
    a = np.array(im.convert("RGBA"), dtype=np.int16)
    rgb = a[..., :3].astype(np.float32)
    alfa = a[..., 3]
    d = rgb[..., None, :] - TABELA[None, None, :, :].astype(np.float32)
    dist = ((d * d) * PESO).sum(axis=-1)
    idx = dist.argmin(axis=-1)
    novo = TABELA[idx].astype(np.float32)
    if forca < 1.0:
        novo = rgb * (1.0 - forca) + novo * forca
    out = np.dstack([novo.astype(np.uint8), alfa.astype(np.uint8)])
    return Image.fromarray(out, "RGBA")


# ---------------------------------------------------------------------------
# GRADAÇÃO — em vez de encaixar a cor na força, puxa o matiz para as rampas
# da casa e mantém o sombreado original. Sombra esfria, luz esquenta.
# ---------------------------------------------------------------------------
import colorsys as _cs

MATIZES = np.array([_cs.rgb_to_hsv(*(np.array(r[len(r)//2]) / 255.0))[0]
                    for r in RAMPAS.values()], dtype=np.float32)

def _rgb_hsv(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mx = np.max(a, axis=-1); mn = np.min(a, axis=-1)
    df = mx - mn
    h = np.zeros_like(mx)
    m = (df > 1e-6)
    ir = m & (mx == r); ig = m & (mx == g) & ~ir; ib = m & ~ir & ~ig
    h[ir] = ((g - b)[ir] / df[ir]) % 6.0
    h[ig] = ((b - r)[ig] / df[ig]) + 2.0
    h[ib] = ((r - g)[ib] / df[ib]) + 4.0
    h = h / 6.0
    s = np.where(mx > 1e-6, df / np.maximum(mx, 1e-6), 0.0)
    return h, s, mx

def _hsv_rgb(h, s, v):
    i = np.floor(h * 6.0)
    f = h * 6.0 - i
    p = v * (1 - s); q = v * (1 - f * s); t = v * (1 - (1 - f) * s)
    i = (i % 6).astype(np.int32)
    r = np.choose(i, [v, q, p, p, t, v])
    g = np.choose(i, [t, v, v, q, p, p])
    b = np.choose(i, [p, p, t, v, v, q])
    return np.dstack([r, g, b])

def gradar(im, forca=0.5, sat=1.06, contraste=1.05, frio=0.030, quente=0.034):
    from PIL import Image
    a = np.array(im.convert("RGBA"), dtype=np.float32)
    rgb = a[..., :3] / 255.0
    alfa = a[..., 3]
    h, s, v = _rgb_hsv(rgb)

    # puxa o matiz para a rampa mais próxima (distância circular)
    d = np.abs(h[..., None] - MATIZES[None, None, :])
    d = np.minimum(d, 1.0 - d)
    alvo = MATIZES[d.argmin(axis=-1)]
    delta = ((alvo - h + 0.5) % 1.0) - 0.5
    h = (h + delta * forca) % 1.0

    s = np.clip(s ** 0.94 * sat, 0.0, 1.0)
    v = np.clip((v - 0.5) * contraste + 0.5, 0.0, 1.0)

    out = _hsv_rgb(h, s, v)
    # tonalização dividida: grave frio, agudo quente
    lum = (out * PESO[None, None, :]).sum(axis=-1, keepdims=True)
    out = out + (1.0 - lum) * np.array([-frio * 0.5, 0.0, frio]) \
              + lum * np.array([quente, quente * 0.45, -quente * 0.6])
    out = np.clip(out, 0.0, 1.0)
    return Image.fromarray(np.dstack([(out * 255).astype(np.uint8),
                                      alfa.astype(np.uint8)]), "RGBA")


# ---------------------------------------------------------------------------
# CASAR COM UMA REFERÊNCIA — leva o matiz e a saturação médios de um sprite
# para os de outro. É assim que a árvore passa a pertencer àquela grama.
# ---------------------------------------------------------------------------
def _medias(im):
    a = np.array(im.convert("RGBA"), dtype=np.float32)
    rgb, al = a[..., :3] / 255.0, a[..., 3]
    m = al > 100
    if m.sum() == 0:
        return 0.0, 0.0, 0.0
    h, s, v = _rgb_hsv(rgb)
    ang = h[m] * 2.0 * np.pi
    hm = (np.arctan2(np.sin(ang).mean(), np.cos(ang).mean()) / (2.0 * np.pi)) % 1.0
    return float(hm), float(s[m].mean()), float(v[m].mean())

def casar_com(im, ref, fator_valor=1.0, forca_h=1.0, forca_s=1.0):
    from PIL import Image
    h0, s0, v0 = _medias(im)
    h1, s1, _ = _medias(ref)
    d = (((h1 - h0) + 0.5) % 1.0) - 0.5
    a = np.array(im.convert("RGBA"), dtype=np.float32)
    rgb, al = a[..., :3] / 255.0, a[..., 3]
    h, s, v = _rgb_hsv(rgb)
    h = (h + d * forca_h) % 1.0
    if s0 > 1e-4:
        s = np.clip(s * (1.0 + (s1 / s0 - 1.0) * forca_s), 0.0, 1.0)
    v = np.clip(v * fator_valor, 0.0, 1.0)
    out = _hsv_rgb(h, s, v)
    return Image.fromarray(np.dstack([(out * 255).astype(np.uint8),
                                      al.astype(np.uint8)]), "RGBA")
