import sys, os, math
sys.path.insert(0, "/home/claude/arte")
from paleta import RAMPAS
from gerar_mapa import ler, C
from PIL import Image, ImageDraw
import numpy as np

DEST = "/home/claude/rpg_projeto/assets/sprites/ui"
S = 5

def dourar(im, baixo=(58, 40, 12), alto=(255, 226, 150)):
    """Leva o sprite para a escala de ouro, mantendo a forma e o volume."""
    a = np.array(im.convert("RGBA"), dtype=np.float32)
    rgb, alfa = a[..., :3] / 255.0, a[..., 3]
    lum = (rgb * np.array([0.30, 0.59, 0.11])).sum(-1)
    lum = np.clip((lum - 0.06) / 0.80, 0.0, 1.0) ** 0.78
    b = np.array(baixo, dtype=np.float32); t = np.array(alto, dtype=np.float32)
    out = b[None, None, :] + (t - b)[None, None, :] * lum[..., None]
    return Image.fromarray(np.dstack([out.astype(np.uint8), alfa.astype(np.uint8)]), "RGBA")

def centrar(im, lado=32, margem=2):
    bb = im.getbbox()
    if bb: im = im.crop(bb)
    e = min((lado - margem * 2) / im.width, (lado - margem * 2) / im.height)
    if e < 1.0 or e > 1.6:
        im = im.resize((max(1, round(im.width * e)), max(1, round(im.height * e))), Image.LANCZOS)
    out = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    out.paste(im, ((lado - im.width) // 2, (lado - im.height) // 2), im)
    return out

def contorno(im, cor=(10, 11, 16, 235)):
    """Fio escuro em volta, para o ícone destacar sobre qualquer fundo."""
    a = np.array(im.convert("RGBA"))
    al = (a[..., 3] > 40).astype(np.uint8)
    viz = np.zeros_like(al)
    for dy, dx in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
        viz |= np.roll(np.roll(al, dy, 0), dx, 1)
    borda = (viz > 0) & (al == 0)
    a[borda] = cor
    return Image.fromarray(a, "RGBA")

def seta(d, cx, cy, cima, cor):
    s = -1 if cima else 1
    d.polygon([(cx, cy + s * 5 * S), (cx - 4 * S, cy), (cx - 1.6 * S, cy),
               (cx - 1.6 * S, cy - s * 4 * S), (cx + 1.6 * S, cy - s * 4 * S),
               (cx + 1.6 * S, cy), (cx + 4 * S, cy)], fill=cor)

# ------------------------------------------------------------ MENU
def menu():
    pares = {
        "menu_personagem": "gui/skills/armour.png",
        "menu_salvar":     "item/book/leather.png",
        "menu_carregar":   "item/book/light_blue.png",
        "menu_loja":       "item/gold/08.png",
    }
    for nome, rel in pares.items():
        im = centrar(dourar(ler(rel)), 32, 3)
        if nome in ("menu_salvar", "menu_carregar"):
            g = im.resize((32 * S, 32 * S), Image.NEAREST)
            d = ImageDraw.Draw(g)
            seta(d, 24 * S, 23 * S, nome == "menu_carregar", (255, 240, 190, 255))
            im = g.resize((32, 32), Image.LANCZOS)
        contorno(im).save("%s/%s.png" % (DEST, nome))

    # mapa: pergaminho aberto com a rota marcada
    g = Image.new("RGBA", (32 * S, 32 * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    PERG, PERG_E, PERG_C = (214, 186, 126, 255), (142, 112, 60, 255), (248, 232, 190, 255)
    d.polygon([(5*S, 7*S), (27*S, 5*S), (27*S, 26*S), (5*S, 28*S)], fill=PERG_E)
    d.polygon([(6*S, 8*S), (26*S, 6.4*S), (26*S, 24.6*S), (6*S, 26.4*S)], fill=PERG)
    d.polygon([(6*S, 8*S), (26*S, 6.4*S), (26*S, 10*S), (6*S, 11.4*S)], fill=PERG_C)
    for x in (5, 27):                                   # bastões enrolados
        d.rounded_rectangle([(x-1.6)*S, 4*S, (x+1.6)*S, 29*S], radius=1.6*S, fill=(120, 86, 40, 255))
        d.rounded_rectangle([(x-1.0)*S, 5*S, (x+0.6)*S, 28*S], radius=1.0*S, fill=(176, 134, 70, 255))
    rota = [(10*S, 21*S), (13*S, 15*S), (18*S, 18*S), (22*S, 11*S)]
    for i in range(len(rota) - 1):                      # trilha pontilhada
        x0, y0 = rota[i]; x1, y1 = rota[i + 1]
        for t in range(0, 11, 2):
            px = x0 + (x1 - x0) * t / 10.0; py = y0 + (y1 - y0) * t / 10.0
            d.ellipse([px - 0.8*S, py - 0.8*S, px + 0.8*S, py + 0.8*S], fill=PERG_E)
    d.polygon([(22*S, 8*S), (24*S, 12.5*S), (22*S, 11.5*S), (20*S, 12.5*S)],
              fill=(196, 54, 46, 255))                  # marcador do destino
    contorno(g.resize((32, 32), Image.LANCZOS)).save("%s/menu_mapa.png" % DEST)

    # equipe: três figuras da própria biblioteca, lado a lado
    base = dourar(ler("gui/skills/armour.png"))
    bb = base.getbbox(); base = base.crop(bb) if bb else base
    eq = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    for (x, y, h) in ((2, 10, 17), (18, 10, 17), (10, 4, 23)):
        p = base.resize((max(1, round(base.width * h / base.height)), h), Image.LANCZOS)
        eq.paste(p, (x, y), p)
    contorno(eq).save("%s/menu_equipe.png" % DEST)
    print("  menu: 6 icones")

# ------------------------------------------------------------ HUD
def hud():
    def novo(): return Image.new("RGBA", (32 * S, 32 * S), (0, 0, 0, 0))
    def salvar(im, n): contorno(im.resize((32, 32), Image.LANCZOS)).save("%s/%s.png" % (DEST, n))

    # vida: coração
    im = novo(); d = ImageDraw.Draw(im)
    def coracao(d, cx, cy, r, cor):
        d.ellipse([cx - r, cy - r * 0.95, cx, cy + r * 0.15], fill=cor)
        d.ellipse([cx, cy - r * 0.95, cx + r, cy + r * 0.15], fill=cor)
        d.polygon([(cx - r * 0.97, cy - r * 0.05), (cx + r * 0.97, cy - r * 0.05),
                   (cx, cy + r * 1.25)], fill=cor)
    coracao(d, 16 * S, 15 * S, 11 * S, (108, 16, 26, 255))
    coracao(d, 16 * S, 15 * S, 9.4 * S, (214, 42, 52, 255))
    coracao(d, 15.2 * S, 14 * S, 6.6 * S, (255, 104, 104, 255))
    d.ellipse([10 * S, 8 * S, 14 * S, 12 * S], fill=(255, 196, 196, 255))
    salvar(im, "ic_vida")

    # mana: gema azul lapidada — nada de gota d'água
    im = novo(); d = ImageDraw.Draw(im)
    topo, meio, baixo = 4 * S, 12 * S, 28 * S
    e, dd = 4 * S, 28 * S
    d.polygon([(16*S, topo-S), (dd+S, meio), (16*S, baixo+S), (e-S, meio)], fill=(14, 32, 76, 255))
    d.polygon([(16*S, topo), (dd, meio), (16*S, baixo), (e, meio)], fill=(38, 96, 206, 255))
    d.polygon([(16*S, topo), (dd, meio), (16*S, meio)], fill=(86, 162, 255, 255))
    d.polygon([(16*S, topo), (e, meio), (16*S, meio)], fill=(132, 198, 255, 255))
    d.polygon([(16*S, meio), (e, meio), (16*S, baixo)], fill=(28, 74, 172, 255))
    d.polygon([(11*S, 8*S), (15*S, 7*S), (14*S, 11*S)], fill=(214, 238, 255, 255))
    salvar(im, "ic_mana")

    # fôlego: raio
    im = novo(); d = ImageDraw.Draw(im)
    raio = [(19*S, 3*S), (9*S, 17*S), (15*S, 17*S), (12*S, 29*S), (24*S, 13*S),
            (17*S, 13*S), (22*S, 3*S)]
    d.polygon([(x + 0.8*S, y + 0.8*S) for x, y in raio], fill=(122, 78, 10, 255))
    d.polygon(raio, fill=(252, 204, 54, 255))
    d.polygon([(x - 1.4*S, y) for x, y in raio[:4]], fill=(255, 244, 164, 255))
    salvar(im, "ic_stamina")
    print("  hud: 3 icones")

if __name__ == "__main__":
    menu(); hud()
