import sys, os, math, random
sys.path.insert(0, "/home/claude/arte")
from paleta import gradar, RAMPAS
from gerar_mapa import ler, girar_matiz, C
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

DEST = "/home/claude/rpg_projeto/assets/sprites/combate"
L, A = 1152, 648
HORIZ = 286          # linha do horizonte

def ceu(c_alto, c_baixo):
    g = np.linspace(0.0, 1.0, HORIZ)[:, None]
    a = np.array(c_alto, dtype=np.float32)[None, None, :]
    b = np.array(c_baixo, dtype=np.float32)[None, None, :]
    faixa = (a * (1 - g[..., None]) + b * g[..., None])[:, 0, :]
    return np.repeat(faixa[:, None, :], L, axis=1)

def chao_textura(tile, altura, escuro_fundo=0.45):
    """Tapete do tile com perspectiva: menor e mais escuro perto do horizonte."""
    img = Image.new("RGBA", (L, altura), (0, 0, 0, 255))
    y = 0
    faixa = 0
    while y < altura:
        t = y / float(altura)
        z = max(1, int(16 + 30 * (t ** 1.25)))        # tile cresce ao se aproximar
        linha = Image.new("RGBA", (L + z, z), (0, 0, 0, 0))
        peca = tile.resize((z, z), Image.NEAREST)
        for x in range(0, L + z, z):
            linha.paste(peca, (x, 0), peca)
        desl = (faixa * 7) % z
        img.paste(linha.crop((desl, 0, desl + L, z)), (0, y))
        y += z; faixa += 1
    a = np.array(img, dtype=np.float32)
    g = np.linspace(escuro_fundo, 1.0, altura)[:, None, None]
    a[..., :3] *= g
    return a

def arvores(dst, tile, n, y0, y1, esc0, esc1, escurecer, rnd):
    for i in range(n):
        t = rnd.random()
        y = int(y0 + (y1 - y0) * t)
        e = esc0 + (esc1 - esc0) * t
        z = max(8, int(32 * e))
        p = tile.resize((z, z), Image.NEAREST)
        a = np.array(p, dtype=np.float32)
        f = escurecer + (1.0 - escurecer) * t
        a[..., :3] *= f
        a[..., 0] *= 0.94; a[..., 2] *= 1.06        # distância esfria
        p = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
        dst.paste(p, (rnd.randint(-z, L), y - z), p)

def vinheta(arr, forca=0.34):
    yy, xx = np.mgrid[0:A, 0:L]
    cx, cy = L / 2.0, A / 2.0
    r = np.sqrt(((xx - cx) / cx) ** 2 + ((yy - cy) / cy) ** 2)
    m = np.clip(1.0 - forca * np.clip(r - 0.45, 0, None) ** 1.5 * 2.2, 0.45, 1.0)
    arr[..., :3] *= m[..., None]
    return arr

def colinas(im, topo, base_y, cor, ondas, rnd, alfa=255):
    """Faixa de morros com o topo ondulado, parando no horizonte."""
    pts = [(-10, base_y)]
    x = -10
    while x <= L + 10:
        y = topo + sum(math.sin(x / w + f) * amp for w, amp, f in ondas)
        pts.append((x, y)); x += 14
    pts.append((L + 10, base_y))
    cap = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    ImageDraw.Draw(cap).polygon(pts, fill=cor + (alfa,))
    im.alpha_composite(cap)

def nuvens(im, rnd, cor, n=7):
    cap = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    d = ImageDraw.Draw(cap)
    for _ in range(n):
        x = rnd.randint(-60, L); y = rnd.randint(24, HORIZ - 120)
        w = rnd.randint(130, 300); h = rnd.randint(24, 46)
        for k in range(5):
            ox = rnd.randint(0, max(1, w - 60)); oh = rnd.randint(h // 2, h)
            d.ellipse([x + ox, y + (h - oh) // 2, x + ox + 70, y + (h + oh) // 2], fill=cor)
    im.alpha_composite(cap.filter(ImageFilter.GaussianBlur(5)))

def montar(nome, c_ceu_alto, c_ceu_baixo, tile_chao, tile_arv, escuro_arv,
           noite=False, semente=3):
    rnd = random.Random(semente)
    base = np.zeros((A, L, 4), dtype=np.float32); base[..., 3] = 255
    base[:HORIZ] = np.dstack([ceu(c_ceu_alto, c_ceu_baixo),
                              np.full((HORIZ, L), 255.0)])
    chao = chao_textura(tile_chao, A - HORIZ, 0.74 if not noite else 0.52)
    chao[..., :3] *= (1.42 if not noite else 0.95)
    base[HORIZ:] = chao
    im = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGBA")

    if noite:
        d = ImageDraw.Draw(im)
        for _ in range(210):
            x, y = rnd.randint(0, L), rnd.randint(0, HORIZ - 30)
            b = rnd.randint(150, 255)
            d.point((x, y), fill=(b, b, min(255, b + 22)))
        lua = Image.new("RGBA", (190, 190), (0, 0, 0, 0))
        dl = ImageDraw.Draw(lua)
        dl.ellipse([45, 45, 145, 145], fill=(236, 240, 255, 255))
        dl.ellipse([25, 30, 125, 130], fill=(0, 0, 0, 0))
        im.alpha_composite(lua.filter(ImageFilter.GaussianBlur(17)), (892, 24))
        im.alpha_composite(lua, (892, 24))
    else:
        nuvens(im, rnd, (255, 255, 255, 96))

    # morros ao fundo, dois planos
    c1 = (46, 72, 58) if not noite else (14, 22, 32)
    c2 = (34, 58, 44) if not noite else (10, 16, 25)
    colinas(im, HORIZ - 104, HORIZ + 4, c1, [(230, 28, 0.6), (97, 11, 2.1)], rnd, 235)
    colinas(im, HORIZ - 50, HORIZ + 4, c2, [(180, 19, 2.9), (71, 8, 0.4)], rnd, 255)

    # mata ao longe, depois árvores médias na borda do campo
    arvores(im, tile_arv, 56, HORIZ - 42, HORIZ - 12, 0.85, 1.25, escuro_arv, rnd)
    arvores(im, tile_arv, 24, HORIZ - 6, HORIZ + 20, 1.45, 2.05, escuro_arv + 0.16, rnd)

    # árvores grandes emoldurando as laterais, longe dos personagens
    for lado in (0, 1):
        for k in range(3):
            z = rnd.choice([96, 128, 160])
            p = tile_arv.resize((z, z), Image.NEAREST)
            a = np.array(p, dtype=np.float32)
            a[..., :3] *= (0.80 if not noite else 0.34)
            p = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
            x = rnd.randint(-z // 2, 70) if lado == 0 else rnd.randint(L - 90, L - z // 4)
            im.paste(p, (x, rnd.randint(HORIZ - 40, A - z + 60)), p)

    # clareira mais clara onde o combate acontece
    luz = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    ImageDraw.Draw(luz).ellipse([120, HORIZ + 40, L - 120, A + 120],
        fill=(255, 246, 206, 34) if not noite else (120, 150, 220, 26))
    im.alpha_composite(luz.filter(ImageFilter.GaussianBlur(60)))

    d = ImageDraw.Draw(im)
    for _ in range(520):
        t = rnd.random() ** 1.5
        y = int(HORIZ + 22 + (A - HORIZ - 26) * t); x = rnd.randint(0, L)
        tam = 1 + int(4 * t)
        d.line([(x, y), (x + rnd.randint(-1, 1), y - tam * 2)],
               fill=C("verde", 1 if noite else (2 + int(rnd.random() * 2))))
    for _ in range(30):
        t = rnd.random() ** 1.4
        y = int(HORIZ + 44 + (A - HORIZ - 54) * t); x = rnd.randint(0, L)
        r = 2 + int(5 * t)
        d.ellipse([x, y, x + r * 2, y + r], fill=C("pedra", 2 if noite else 3))
    if noite:
        for _ in range(40):
            x = rnd.randint(0, L); y = rnd.randint(HORIZ, A - 20)
            d.ellipse([x, y, x + 2, y + 2], fill=(190, 240, 130, 255))

    a = vinheta(np.array(im, dtype=np.float32))
    saida = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    saida = gradar(saida, forca=0.30, sat=1.04, contraste=1.03)
    saida.convert("RGB").save("%s/%s.png" % (DEST, nome))
    print("  fundo", nome)

def esgoto():
    rnd = random.Random(9)
    parede = gradar(ler("dngn/wall/catacombs0.png"))
    piso = gradar(ler("dngn/floor/rect_gray0.png"))
    agua = gradar(girar_matiz(ler("dngn/water/deep_water.png"), -72, 0.80, 1.02))
    MURO = HORIZ + 26

    im = Image.new("RGBA", (L, A))
    for y in range(0, MURO + 34, 32):
        for x in range(0, L, 32):
            im.paste(parede, (x, y), parede)
    a_ = np.array(im, dtype=np.float32)
    a_[:MURO, :, :3] *= np.linspace(0.58, 1.32, MURO)[:, None, None]
    im = Image.fromarray(np.clip(a_, 0, 255).astype(np.uint8), "RGBA")

    # três arcos no muro do fundo, com escuridão e cano escorrendo
    for k, cx in enumerate((206, 576, 946)):
        larg, alt = 168, 150
        x0, y0 = cx - larg // 2, MURO - alt
        arco = Image.new("RGBA", (L, A), (0, 0, 0, 0))
        da = ImageDraw.Draw(arco)
        da.pieslice([x0, y0, x0 + larg, y0 + larg], 180, 360, fill=(8, 10, 14, 255))
        da.rectangle([x0, y0 + larg // 2, x0 + larg, MURO], fill=(8, 10, 14, 255))
        im.alpha_composite(arco)
        d = ImageDraw.Draw(im)
        for i, c in enumerate((C("pedra", 3), C("pedra", 4), C("pedra", 2))):
            da2 = ImageDraw.Draw(im)
            da2.arc([x0 - 6 + i, y0 - 6 + i, x0 + larg + 6 - i, y0 + larg + 6 - i],
                    180, 360, fill=c, width=3)
        d.rectangle([x0 - 7, y0 + larg // 2, x0 - 1, MURO], fill=C("pedra", 3))
        d.rectangle([x0 + larg + 1, y0 + larg // 2, x0 + larg + 7, MURO], fill=C("pedra", 2))
        # boca de cano pingando dentro do arco
        d.ellipse([cx - 26, y0 + 54, cx + 26, y0 + 86], fill=C("aco", 1))
        d.ellipse([cx - 20, y0 + 58, cx + 20, y0 + 82], fill=(6, 8, 11, 255))
        d.rectangle([cx - 2, y0 + 80, cx + 2, MURO - 2], fill=C("verde_sec", 3))
        d.ellipse([cx - 30, y0 + 50, cx + 30, y0 + 88], fill=C("aco", 2))
        d.ellipse([cx - 23, y0 + 56, cx + 23, y0 + 84], fill=(6, 8, 11, 255))

    d = ImageDraw.Draw(im)
    d.rectangle([0, MURO, L, MURO + 16], fill=C("pedra", 3))      # beirada do muro
    d.rectangle([0, MURO, L, MURO + 4], fill=C("pedra", 5))
    d.rectangle([0, MURO + 14, L, MURO + 18], fill=C("pedra", 1))

    # chão da passarela
    chao = chao_textura(piso, A - MURO - 18, 0.86)
    chao[..., :3] *= 2.45
    im.paste(Image.fromarray(np.clip(chao, 0, 255).astype(np.uint8), "RGBA"), (0, MURO + 18))

    # canal de água à frente, com a borda de pedra
    topo_canal = A - 96
    d = ImageDraw.Draw(im)
    d.rectangle([0, topo_canal - 10, L, topo_canal], fill=C("pedra", 2))
    d.rectangle([0, topo_canal - 10, L, topo_canal - 7], fill=C("pedra", 4))
    canal = Image.new("RGBA", (L, 96), (0, 0, 0, 0))
    for y in range(0, 96, 32):
        for x in range(0, L, 32):
            canal.paste(agua, (x, y), agua)
    ca = np.array(canal, dtype=np.float32)
    ca[..., :3] *= np.linspace(1.10, 1.70, 96)[:, None, None]
    im.paste(Image.fromarray(np.clip(ca, 0, 255).astype(np.uint8), "RGBA"), (0, topo_canal))
    for _ in range(70):                                    # limo e reflexos
        x = rnd.randint(0, L); y = rnd.randint(topo_canal + 4, A - 4)
        d.ellipse([x, y, x + rnd.randint(3, 9), y + 2], fill=C("verde_sec", 2))
    for _ in range(40):
        x = rnd.randint(0, L); y = rnd.randint(MURO + 24, topo_canal - 16)
        d.ellipse([x, y, x + rnd.randint(2, 7), y + 2], fill=C("verde_sec", 1))

    tocha = Image.new("RGBA", (L, A), (0, 0, 0, 0))
    dt = ImageDraw.Draw(tocha)
    for cx in (96, 392, 760, 1070):
        dt.ellipse([cx - 86, MURO - 230, cx + 86, MURO - 56], fill=(255, 186, 86, 92))
    im.alpha_composite(tocha.filter(ImageFilter.GaussianBlur(34)))

    arr = vinheta(np.array(im, dtype=np.float32), 0.46)
    saida = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    saida = gradar(saida, forca=0.30, sat=1.06, contraste=1.08)
    saida.convert("RGB").save("%s/fundo_esgoto.png" % DEST)
    print("  fundo esgoto")

if __name__ == "__main__":
    grama = gradar(ler("dngn/floor/grass/grass0.png"))
    arv = gradar(girar_matiz(ler("dngn/trees/tree2_red.png"), 95, 0.95))
    montar("fundo_campo", (118, 174, 226), (206, 226, 240), grama, arv, 0.58, False, 3)
    montar("fundo_floresta", (10, 14, 40), (26, 36, 76), grama, arv, 0.20, True, 8)
    esgoto()
