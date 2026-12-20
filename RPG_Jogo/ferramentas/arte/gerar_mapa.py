import sys, os, math, random
sys.path.insert(0, "/home/claude/arte")
from paleta import gradar, RAMPAS
from PIL import Image, ImageDraw, ImageEnhance
import numpy as np

CT = "/tmp/ct/releases/Nov-2015"
DEST = "/home/claude/rpg_projeto/assets/sprites"
random.seed(7)

def ler(rel): return Image.open(os.path.join(CT, rel)).convert("RGBA")

def girar_matiz(im, graus, sat=1.0, luz=1.0):
    import colorsys
    a = np.array(im, dtype=np.float32)
    rgb, alfa = a[..., :3] / 255.0, a[..., 3]
    mx = rgb.max(-1); mn = rgb.min(-1); df = mx - mn
    h = np.zeros_like(mx); m = df > 1e-6
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    ir = m & (mx == r); ig = m & (mx == g) & ~ir; ib = m & ~ir & ~ig
    h[ir] = ((g - b)[ir] / df[ir]) % 6.0
    h[ig] = ((b - r)[ig] / df[ig]) + 2.0
    h[ib] = ((r - g)[ib] / df[ib]) + 4.0
    h = (h / 6.0 + graus / 360.0) % 1.0
    s = np.clip(np.where(mx > 1e-6, df / np.maximum(mx, 1e-6), 0) * sat, 0, 1)
    v = np.clip(mx * luz, 0, 1)
    i = np.floor(h * 6.0); f = h * 6.0 - i
    p = v * (1 - s); q = v * (1 - f * s); t = v * (1 - (1 - f) * s)
    i = (i % 6).astype(np.int32)
    out = np.dstack([np.choose(i, [v, q, p, p, t, v]),
                     np.choose(i, [t, v, v, q, p, p]),
                     np.choose(i, [p, p, t, v, v, q])])
    return Image.fromarray(np.dstack([(out * 255).astype(np.uint8), alfa.astype(np.uint8)]), "RGBA")

def C(rampa, i):
    r = RAMPAS[rampa]; return tuple(r[max(0, min(len(r) - 1, i))]) + (255,)

# ------------------------------------------------------------------ TILES
def tile_madeira():
    im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 31, 31], fill=C("terra", 2))
    for y in range(0, 32, 8):
        d.rectangle([0, y, 31, y + 6], fill=C("terra", 3))
        for x in range(0, 32, 2):
            if random.random() < 0.30:
                d.point((x, y + random.randint(1, 5)), fill=C("terra", 2))
        d.line([(0, y + 7), (31, y + 7)], fill=C("terra", 1))
    for x in (10, 26):
        d.line([(x, 0), (x, 31)], fill=C("terra", 1))
    return im

def tile_balcao():
    im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
    d.rectangle([0, 6, 31, 31], fill=C("terra", 2))
    d.rectangle([0, 6, 31, 12], fill=C("terra", 4))
    d.rectangle([0, 6, 31, 7], fill=C("terra", 5))
    d.rectangle([0, 13, 31, 14], fill=C("terra", 1))
    for x in range(2, 31, 9):
        d.rectangle([x, 17, x + 5, 27], fill=C("terra", 1))
        d.rectangle([x + 1, 18, x + 4, 26], fill=C("terra", 3))
    d.line([(0, 31), (31, 31)], fill=C("terra", 0))
    return im

def tile_cama():
    im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
    d.rectangle([3, 1, 28, 30], fill=C("terra", 2))
    d.rectangle([4, 2, 27, 29], fill=C("terra", 3))
    d.rectangle([5, 3, 26, 11], fill=C("osso", 4))      # travesseiro
    d.rectangle([6, 4, 25, 10], fill=C("osso", 3))
    d.rectangle([5, 12, 26, 28], fill=C("sangue", 2))   # coberta
    d.rectangle([5, 12, 26, 14], fill=C("sangue", 3))
    for y in range(16, 28, 4):
        d.line([(6, y), (25, y)], fill=C("sangue", 1))
    d.rectangle([3, 0, 28, 1], fill=C("terra", 4))
    d.rectangle([3, 29, 28, 31], fill=C("terra", 1))
    return im

def tile_cano():
    # fundo transparente: o piso de volta aparece por baixo
    im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
    d.rectangle([0, 9, 31, 23], fill=C("aco", 2))
    d.rectangle([0, 9, 31, 12], fill=C("aco", 4))
    d.rectangle([0, 21, 31, 23], fill=C("aco", 0))
    for x in (6, 22):
        d.rectangle([x, 7, x + 4, 25], fill=C("aco", 3))
        d.rectangle([x, 7, x + 4, 9], fill=C("aco", 5))
    return im

def tile_bau(aberto=False):
    im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
    topo = 4 if not aberto else 10
    if aberto:                                   # tampa levantada atrás
        d.rectangle([5, 1, 26, 9], fill=C("terra", 1))
        d.rectangle([6, 2, 25, 8], fill=C("terra", 3))
        d.rectangle([5, 1, 26, 2], fill=C("ouro", 3))
    d.rectangle([4, topo, 27, 28], fill=C("terra", 1))
    d.rectangle([5, topo + 1, 26, 27], fill=C("terra", 3))
    if aberto:
        d.rectangle([7, 12, 24, 20], fill=C("ouro", 1))
        for i in range(7):
            x = 8 + i * 2; y = 13 + (i % 3)
            d.ellipse([x, y, x + 3, y + 3], fill=C("ouro", 4))
    else:
        d.rectangle([4, topo, 27, topo + 7], fill=C("terra", 4))
        d.rectangle([4, topo + 7, 27, topo + 8], fill=C("terra", 0))
    for x in (8, 23):                            # cintas de ferro
        d.rectangle([x, topo, x + 2, 28], fill=C("ouro", 2))
        d.rectangle([x, topo, x, 28], fill=C("ouro", 4))
    d.rectangle([14, 16, 17, 21], fill=C("ouro", 4))   # fechadura
    d.rectangle([15, 17, 16, 19], fill=C("terra", 0))
    d.rectangle([4, 28, 27, 29], fill=C("terra", 0))
    return im

def tile_minerio(base, rampa, topo):
    im = base.copy(); d = ImageDraw.Draw(im)
    pontos = [(7, 8), (20, 6), (13, 16), (24, 18), (6, 22), (17, 26)]
    for (x, y) in pontos:
        for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1), (2, 1)):
            d.point((x + dx, y + dy), fill=C(rampa, topo - 1))
        d.point((x, y), fill=C(rampa, topo))
        d.point((x + 1, y + 1), fill=C(rampa, topo))
        d.point((x + 2, y + 2), fill=C(rampa, max(0, topo - 3)))
    return im

# ------------------------------------------------------------------ MAPA
def construir():
    os.makedirs(DEST + "/mapa", exist_ok=True)
    pedra_base = gradar(girar_matiz(ler("dngn/wall/lab-rock0.png"), 0, 0.55, 0.92))
    simples = {
        "grama":          ("dngn/floor/grass/grass0.png", {}),
        "grama_escura":   ("dngn/floor/grass/grass0.png", {"luz": 0.58, "sat": 0.86}),
        "terra":          ("dngn/floor/dirt0.png", {"sat": 0.80, "luz": 0.94}),
        "pedra":          ("dngn/wall/lab-rock0.png", {"sat": 0.26, "luz": 1.08}),
        "agua":           ("dngn/water/deep_water.png", {"luz": 1.30, "sat": 1.10}),
        "agua_esgoto":    ("dngn/water/deep_water.png", {"giro": -72, "sat": 0.80, "luz": 0.92}),
        "arvore":         ("dngn/trees/tree2_red.png", {"giro": 95, "sat": 0.95}),
        "parede_casa":    ("dngn/wall/brick_brown0.png", {}),
        "parede_loja":    ("dngn/wall/brick_gray0.png", {}),
        "parede_esgoto":  ("dngn/wall/catacombs0.png", {}),
        "piso_esgoto":    ("dngn/floor/rect_gray0.png", {}),
        "piso_loja":      ("dngn/floor/cobble_blood1.png", {"luz": 2.05, "sat": 0.90}),
        "escada_sobe":    ("UNUSED/features/rock_stairs_up.png", {"giro": 20, "sat": 0.38, "luz": 1.05}),
        "escada_desce":   ("UNUSED/features/rock_stairs_down.png", {"giro": 20, "sat": 0.38, "luz": 1.05}),
    }
    for nome, (rel, op) in simples.items():
        im = ler(rel)
        if "giro" in op or "sat" in op or "luz" in op:
            im = girar_matiz(im, op.get("giro", 0), op.get("sat", 1.0), op.get("luz", 1.0))
        im = gradar(im)
        if im.size != (32, 32):
            im = im.resize((32, 32), Image.LANCZOS)
        im.save("%s/mapa/%s.png" % (DEST, nome))

    desenhados = {"piso_madeira": tile_madeira(), "balcao": tile_balcao(),
                  "cama": tile_cama(), "cano_esgoto": tile_cano(),
                  "bau": tile_bau(False), "bau_aberto": tile_bau(True)}
    for nome, im in desenhados.items():
        im.save("%s/mapa/%s.png" % (DEST, nome))

    for nome, rampa, topo in (("rocha_cobre", "sangue", 4), ("rocha_ferro", "aco", 4),
                              ("rocha_ouro", "ouro", 5)):
        tile_minerio(pedra_base, rampa, topo).save("%s/mapa/%s.png" % (DEST, nome))
    print("mapa: %d tiles" % (len(simples) + len(desenhados) + 3))

if __name__ == "__main__":
    construir()
