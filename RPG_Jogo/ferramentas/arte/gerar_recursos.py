"""Árvore, tronco, rochas com minério e rocha vazia — um conjunto só."""
import sys, os, math
sys.path.insert(0, "/home/claude/arte")
from paleta import gradar, casar_com, RAMPAS
from gerar_mapa import ler, girar_matiz, C
from PIL import Image, ImageDraw
import numpy as np

DEST = "/home/claude/rpg_projeto/assets/sprites/mapa"
GRAMA = Image.open(DEST + "/grama.png").convert("RGBA")
TERRA = Image.open(DEST + "/terra.png").convert("RGBA")

def recortar(im):
    bb = im.getbbox()
    return im.crop(bb) if bb else im

def no_tile(im, larg_alvo, base_y=31):
    """Encaixa o desenho no tile de 32, apoiado pelo pé."""
    im = recortar(im)
    e = larg_alvo / im.width
    im = im.resize((max(1, round(im.width * e)), max(1, round(im.height * e))), Image.NEAREST)
    out = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    out.paste(im, ((32 - im.width) // 2, base_y - im.height + 1), im)
    return out

def sombra(im, raio=9, achata=0.34, alfa=78):
    s = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    ImageDraw.Draw(s).ellipse([16 - raio, 30 - raio * achata, 16 + raio, 30 + raio * achata],
                              fill=(8, 14, 8, alfa))
    s.alpha_composite(im)
    return s

# ------------------------------------------------------------------ ÁRVORE
def arvore():
    base = gradar(casar_com(ler("dngn/trees/tree2_red.png"), GRAMA, 0.68))
    return sombra(no_tile(base, 30))

def tronco():
    """O que fica depois da machadada: toco cortado, mesma madeira da árvore."""
    base = gradar(casar_com(ler("dngn/trees/tree2_red.png"), GRAMA, 0.68))
    a = np.array(base)
    # fica só com o terço de baixo, que é o tronco
    a[: int(base.height * 0.62)] = 0
    toco = no_tile(Image.fromarray(a, "RGBA"), 17, 30)
    d = ImageDraw.Draw(toco)
    # topo serrado, com os anéis do corte
    d.ellipse([8, 15, 24, 23], fill=C("terra", 2))
    d.ellipse([9, 16, 23, 22], fill=C("terra", 4))
    d.ellipse([12, 18, 20, 21], fill=C("terra", 3))
    d.ellipse([14, 19, 18, 21], fill=C("terra", 5))
    d.point((16, 20), fill=C("terra", 2))
    # lascas em volta
    for (x, y) in ((7, 25), (24, 24), (10, 28), (22, 27)):
        d.rectangle([x, y, x + 2, y + 1], fill=C("terra", 3))
    return sombra(toco, 8, 0.32, 64)

# ------------------------------------------------------------------ ROCHAS
# cores das pepitas: escura, media e clara
VEIOS = {
    "cobre": ((126, 58, 22), (206, 108, 38), (248, 166, 86)),
    "ferro": ((96, 104, 118), (168, 178, 192), (226, 234, 246)),
    "ouro":  ((150, 104, 16), (236, 182, 36), (255, 234, 142)),
}

def _pedra_base():
    p = gradar(girar_matiz(ler("item/misc/misc_stone.png"), 0, 0.50, 1.00))
    return no_tile(p, 28)

def rocha(minerio=""):
    im = _pedra_base()
    if minerio != "":
        esc, mei, cla = VEIOS[minerio]
        d = ImageDraw.Draw(im)
        # pepitas grandes e claras: tem que dar para ver de longe
        for (x, y, r) in ((10, 15, 3), (18, 12, 3), (14, 21, 3), (21, 19, 2), (7, 20, 2)):
            d.ellipse([x - r, y - r, x + r, y + r], fill=esc + (255,))
            d.ellipse([x - r + 1, y - r, x + r - 1, y + r - 1], fill=mei + (255,))
            d.ellipse([x - r + 1, y - r, x + r - 2, y + r - 2], fill=cla + (255,))
            d.point((x - r + 1, y - r + 1), fill=(255, 255, 255, 230))
    return sombra(im, 10, 0.30, 70)

if __name__ == "__main__":
    arvore().save(DEST + "/arvore.png")
    tronco().save(DEST + "/tronco.png")
    rocha("").save(DEST + "/rocha_vazia.png")
    for m in VEIOS:
        rocha(m).save(DEST + "/rocha_%s.png" % m)
    print("arvore, tronco, rocha_vazia e 3 rochas com minerio")
