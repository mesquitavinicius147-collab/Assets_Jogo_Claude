"""Mobília medieval para os interiores. Fundo transparente: o piso de
baixo aparece, então o mesmo móvel serve em qualquer cômodo."""
import sys, os
sys.path.insert(0, "/home/claude/arte")
from paleta import gradar, RAMPAS
from gerar_mapa import ler, girar_matiz, C
from PIL import Image, ImageDraw
import numpy as np

DEST = "/home/claude/rpg_projeto/assets/sprites/mapa"
S = 4

def novo(): return Image.new("RGBA", (32 * S, 32 * S), (0, 0, 0, 0))
def salvar(im, nome): im.resize((32, 32), Image.LANCZOS).save("%s/%s.png" % (DEST, nome))
def R(d, x0, y0, x1, y1, c): d.rectangle([x0 * S, y0 * S, x1 * S - 1, y1 * S - 1], fill=c)

MAD_E, MAD, MAD_C = C("terra", 1), C("terra", 3), C("terra", 5)
PED_E, PED, PED_C = C("pedra", 1), C("pedra", 3), C("pedra", 5)
FER = C("aco", 2)

# ------------------------------------------------------------------ MÓVEIS
def mesa():
    im = novo(); d = ImageDraw.Draw(im)
    R(d, 4, 20, 8, 29, MAD_E); R(d, 24, 20, 28, 29, MAD_E)      # pernas
    R(d, 2, 10, 30, 21, MAD_E)
    R(d, 3, 11, 29, 19, MAD)
    R(d, 3, 11, 29, 13, MAD_C)
    for x in (9, 16, 23):
        d.line([(x * S, 13 * S), (x * S, 19 * S)], fill=MAD_E, width=S)
    return im

def cadeira():
    im = novo(); d = ImageDraw.Draw(im)
    R(d, 9, 6, 23, 20, MAD_E)                                    # encosto
    R(d, 10, 7, 22, 18, MAD)
    for y in (9, 12, 15):
        R(d, 11, y, 21, y + 1, MAD_E)
    R(d, 7, 18, 25, 23, MAD_E); R(d, 8, 19, 24, 22, MAD_C)       # assento
    R(d, 8, 23, 11, 29, MAD_E); R(d, 21, 23, 24, 29, MAD_E)
    return im

def lareira():
    im = novo(); d = ImageDraw.Draw(im)
    R(d, 1, 3, 31, 30, PED_E)
    R(d, 2, 4, 30, 29, PED)
    for y in range(5, 29, 5):                                    # fiadas
        d.line([(2 * S, y * S), (30 * S, y * S)], fill=PED_E, width=S)
    d.pieslice([6 * S, 10 * S, 26 * S, 34 * S], 180, 360, fill=(14, 10, 8, 255))
    R(d, 6, 22, 26, 29, (14, 10, 8, 255))
    for (x, w, c) in ((9, 5, MAD_E), (15, 5, MAD), (20, 4, MAD_E)):  # lenha
        R(d, x, 25, x + w, 28, c)
    d.polygon([(16*S, 15*S), (12*S, 27*S), (20*S, 27*S)], fill=(228, 92, 22, 255))
    d.polygon([(16*S, 18*S), (13.5*S, 27*S), (18.5*S, 27*S)], fill=(255, 162, 40, 255))
    d.polygon([(16*S, 21*S), (14.6*S, 27*S), (17.4*S, 27*S)], fill=(255, 232, 150, 255))
    R(d, 0, 1, 32, 4, PED_C)                                     # cornija
    return im

def estante():
    im = novo(); d = ImageDraw.Draw(im)
    R(d, 2, 2, 30, 30, MAD_E); R(d, 3, 3, 29, 29, MAD)
    cores = [(132, 36, 36), (44, 70, 128), (46, 104, 54), (126, 92, 30), (92, 44, 110)]
    for i, y in enumerate((5, 13, 21)):
        R(d, 4, y + 6, 28, y + 7, MAD_E)                         # prateleira
        x = 5
        k = i
        while x < 27:
            w = 2 + ((x + i) % 3)
            h = 4 + ((x + i * 2) % 3)
            c = cores[k % len(cores)]
            R(d, x, y + 6 - h, x + w, y + 6, c + (255,))
            R(d, x, y + 6 - h, x + w, y + 6 - h + 1, tuple(min(255, v + 50) for v in c) + (255,))
            x += w + 1; k += 1
    return im

def barril():
    im = novo(); d = ImageDraw.Draw(im)
    d.ellipse([5 * S, 6 * S, 27 * S, 30 * S], fill=MAD_E)
    d.ellipse([6 * S, 7 * S, 26 * S, 29 * S], fill=MAD)
    d.ellipse([8 * S, 8 * S, 18 * S, 28 * S], fill=MAD_C)
    d.ellipse([10 * S, 9 * S, 24 * S, 27 * S], fill=MAD)
    for y in (11, 18, 25):                                       # arcos de ferro
        d.arc([5 * S, 6 * S, 27 * S, 30 * S], 0, 360, fill=FER, width=0)
        R(d, 5, y, 27, y + 2, FER)
    d.ellipse([7 * S, 4 * S, 25 * S, 11 * S], fill=MAD_E)        # tampa
    d.ellipse([8 * S, 5 * S, 24 * S, 10 * S], fill=MAD_C)
    return im

def armario():
    im = novo(); d = ImageDraw.Draw(im)
    R(d, 3, 2, 29, 30, MAD_E); R(d, 4, 3, 28, 29, MAD)
    R(d, 5, 4, 15, 28, MAD_C); R(d, 17, 4, 27, 28, MAD_C)
    R(d, 6, 5, 14, 27, MAD); R(d, 18, 5, 26, 27, MAD)
    d.ellipse([14 * S, 15 * S, 16 * S, 17 * S], fill=FER)
    d.ellipse([16 * S, 15 * S, 18 * S, 17 * S], fill=FER)
    R(d, 2, 0, 30, 3, MAD_C)
    return im

def vaso():
    im = novo(); d = ImageDraw.Draw(im)
    for (x, y, r, c) in ((16, 10, 7, (36, 86, 40)), (11, 13, 5, (48, 110, 52)),
                         (21, 13, 5, (30, 74, 34)), (16, 15, 6, (56, 126, 58))):
        d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=c + (255,))
    d.polygon([(9*S, 19*S), (23*S, 19*S), (21*S, 29*S), (11*S, 29*S)], fill=(120, 62, 40, 255))
    d.polygon([(10*S, 20*S), (22*S, 20*S), (20*S, 28*S), (12*S, 28*S)], fill=(158, 86, 54, 255))
    R(d, 8, 17, 24, 20, (96, 50, 32, 255))
    return im

def tapete():
    """Padrão contínuo: vários tiles lado a lado viram UM tapete, sem
    repetir moldura em cada quadrado."""
    im = Image.new("RGBA", (32 * S, 32 * S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    VIN_E, VIN, VIN_C = (88, 24, 32, 255), (140, 42, 46, 255), (198, 92, 80, 255)
    OURO = (206, 166, 76, 255)
    R(d, 0, 0, 32, 32, VIN)
    # trama diagonal, desenhada em volta para fechar nas bordas
    for ox in (-32, 0, 32):
        for oy in (-32, 0, 32):
            for (cx, cy) in ((8, 8), (24, 24)):
                x = cx + ox; y = cy + oy
                d.polygon([((x)*S, (y-6)*S), ((x+6)*S, y*S),
                           ((x)*S, (y+6)*S), ((x-6)*S, y*S)], fill=VIN_E)
                d.polygon([((x)*S, (y-3)*S), ((x+3)*S, y*S),
                           ((x)*S, (y+3)*S), ((x-3)*S, y*S)], fill=VIN_C)
                d.point((x*S, y*S), fill=OURO)
    for ox in (-32, 0, 32):
        for oy in (-32, 0, 32):
            for (cx, cy) in ((24, 8), (8, 24)):
                x = cx + ox; y = cy + oy
                d.polygon([((x)*S, (y-4)*S), ((x+4)*S, y*S),
                           ((x)*S, (y+4)*S), ((x-4)*S, y*S)], fill=OURO)
                d.polygon([((x)*S, (y-2)*S), ((x+2)*S, y*S),
                           ((x)*S, (y+2)*S), ((x-2)*S, y*S)], fill=VIN_E)
    return im

def janela():
    im = novo(); d = ImageDraw.Draw(im)
    tij = Image.open("%s/parede_casa.png" % DEST).convert("RGBA").resize((32*S, 32*S), Image.NEAREST)
    im.alpha_composite(tij)
    R(d, 4, 6, 28, 26, MAD_E)
    R(d, 6, 8, 26, 24, (92, 142, 186, 255))
    R(d, 6, 8, 26, 14, (138, 186, 224, 255))
    d.line([(16*S, 8*S), (16*S, 24*S)], fill=MAD_E, width=S)
    d.line([(6*S, 16*S), (26*S, 16*S)], fill=MAD_E, width=S)
    R(d, 3, 25, 29, 28, MAD)                                     # peitoril
    return im

def piso_pedra():
    # pedra que encaixa sem emenda: nada de grade marcada no chão
    base = gradar(girar_matiz(ler("dngn/floor/cobble_blood1.png"), 14, 0.85, 1.0))
    a = np.array(base, dtype=np.float32); a[..., :3] *= 1.72
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA") \
        .resize((32 * S, 32 * S), Image.NEAREST)

def parede_interna():
    base = gradar(girar_matiz(ler("dngn/wall/brick_brown0.png"), 6, 0.55, 0.78))
    return base.resize((32 * S, 32 * S), Image.NEAREST)

def porta(aberta=False):
    base = gradar(ler("dngn/doors/open_door.png" if aberta else "dngn/doors/closed_door.png"))
    return base.resize((32 * S, 32 * S), Image.NEAREST)

def pia():
    base = gradar(ler("dngn/blue_fountain.png"))
    return base.resize((32 * S, 32 * S), Image.NEAREST)

if __name__ == "__main__":
    for nome, fn in (("movel_mesa", mesa), ("movel_cadeira", cadeira),
                     ("movel_lareira", lareira), ("movel_estante", estante),
                     ("movel_barril", barril), ("movel_armario", armario),
                     ("movel_vaso", vaso), ("tapete", tapete), ("janela", janela),
                     ("piso_pedra_casa", piso_pedra), ("parede_interna", parede_interna),
                     ("movel_pia", pia)):
        salvar(fn(), nome)
    salvar(porta(False), "porta")
    salvar(porta(True), "porta_aberta")
    print("14 pecas de casa")
