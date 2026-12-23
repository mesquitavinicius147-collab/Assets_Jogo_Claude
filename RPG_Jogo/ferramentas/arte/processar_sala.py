# -*- coding: utf-8 -*-
"""Sala do chefe e dragão acorrentado, das folhas do Gemini
Assets/Tilesets/SALA_CHEFE.jpeg (6x6) e DRAGAO_ACORRENTADO.jpeg (2x2).
Rodar:  python3 -I processar_sala.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from gemini_lib import folha, tirar_magenta, SAIDA

M = os.path.join(SAIDA, "mapa")
MONSTROS = os.path.join(SAIDA, "monstros")
COL = [(48, 323), (360, 635), (672, 947), (985, 1260), (1297, 1572), (1609, 1884)]
LIN = [(48, 323), (360, 635), (673, 945), (985, 1260), (1297, 1572), (1609, 1884)]
_F = None


def sheet():
    global _F
    if _F is None:
        _F = Image.fromarray(tirar_magenta(folha("Tilesets/SALA_CHEFE.jpeg")), "RGBA")
    return _F


def recorte(x0, y0, x1, y1):
    f = sheet()
    k = f.width / 1932.0
    return f.crop((round(x0 * k), round(y0 * k), round(x1 * k), round(y1 * k)))


def cela(l, c):
    return recorte(COL[c][0], LIN[l][0], COL[c][1], LIN[l][1])


def duro(im):
    a = np.array(im)
    a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    return Image.fromarray(a, "RGBA")


def tom(im, k):
    a = np.array(im).astype(float)
    a[..., :3] *= k
    return Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA")


def peca(im, nome, alt=None, larg=None):
    im = im.crop(duro(im).getbbox())
    k = alt / im.height if alt else larg / im.width
    im = duro(im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS))
    w, h = max(64, im.width + 4), max(64, im.height + 4)
    tela = Image.new("RGBA", (w + w % 2, h + h % 2))
    tela.alpha_composite(im, ((tela.width - im.width) // 2, (tela.height - im.height) // 2))
    tela.save(os.path.join(M, nome + ".png"))


def salvar(im, nome):
    im.save(os.path.join(M, nome + ".png"))


def paredes():
    # face da parede do fundo: 6 x 3 blocos, mais escura no pé
    a = Image.new("RGBA", (384, 192))
    for i in range(2):
        a.paste(cela(0, i).resize((192, 192), Image.LANCZOS), (i * 192, 0))
    p = np.array(a).astype(float)
    p[..., :3] *= np.linspace(1.02, 0.68, 192)[:, None, None]
    p[..., 3] = 255
    salvar(Image.fromarray(p.clip(0, 255).astype(np.uint8), "RGBA"), "cav_parede_sala")
    # pedra da moldura: o bloco quadrado do poste
    salvar(recorte(1013, 129, 1077, 189).resize((64, 64), Image.LANCZOS).convert("RGB").convert("RGBA"), "cav_moldura")
    # frente da plataforma: coroamento em cima e tijolos embaixo, 4 variações
    f = Image.new("RGBA", (256, 64))
    for i in range(4):
        x = 678 + (i % 2) * 100
        f.paste(recorte(x, 151, x + 160, 311).resize((64, 64), Image.LANCZOS), (i * 64, 0))
    salvar(f.convert("RGB").convert("RGBA"), "cav_muro_frente")
    salvar(tom(recorte(120, 742, 251, 942).resize((64, 64), Image.LANCZOS), 0.97).convert("RGB").convert("RGBA"), "cav_escada")


def teias():
    a = np.array(cela(4, 2).resize((64, 64), Image.LANCZOS).convert("RGBA")).astype(float)
    g = a[..., 1]           # o fio é claro; o magenta misturado quase não tem verde
    alfa = np.clip((g - 70) / 90.0, 0, 1) * 190
    out = np.dstack([np.full((64, 64), 208), np.full((64, 64), 206), np.full((64, 64), 198), alfa]).astype(np.uint8)
    t = Image.fromarray(out, "RGBA")
    salvar(t, "teia_e")
    salvar(t.transpose(Image.Transpose.FLIP_LEFT_RIGHT), "teia_d")


def decoracoes():
    peca(cela(3, 0), "pilar_cav", alt=136)
    peca(cela(3, 1), "pilar_grande_cav", alt=150)
    peca(cela(3, 2), "pilar_quebrado_cav", alt=92)
    e, d = cela(3, 3), cela(3, 4)
    e, d = e.crop(duro(e).getbbox()), d.crop(duro(d).getbbox())
    altar = Image.new("RGBA", (e.width + d.width, max(e.height, d.height)))
    altar.alpha_composite(e, (0, 0)); altar.alpha_composite(d, (e.width, 0))
    peca(altar, "altar_cav", larg=168)
    peca(cela(3, 5), "tigela_cav", alt=56)
    peca(cela(4, 0), "bandeira_dragao", alt=108)
    peca(cela(4, 1), "bandeira_rasgada", alt=108)
    peca(cela(4, 4), "guerreiro_cav", alt=68)
    peca(cela(4, 5), "ossos_pilha_cav", alt=48)
    peca(cela(5, 0), "ouro_pilha", alt=42)
    peca(cela(5, 1), "ouro_solto", alt=34)
    peca(cela(5, 2), "elmo_lanca_cav", alt=56)
    peca(cela(5, 3), "corrente_cav", alt=42)
    peca(cela(5, 4), "argola_cav", alt=38)


def dragao():
    f = Image.fromarray(tirar_magenta(folha("Tilesets/DRAGAO_ACORRENTADO.jpeg")), "RGBA")
    m = f.width // 2
    q = []
    for y in (0, m):
        for x in (0, m):
            im = f.crop((x, y, x + m, y + m))
            q.append(im.crop(duro(im).getbbox()))
    k = 170.0 / q[2].height          # a mesma escala para as quatro poses
    q = [duro(i.resize((round(i.width * k), round(i.height * k)), Image.LANCZOS)) for i in q]
    LW, LH = 200, 256               # quadro; o pé da arte fica 44 px abaixo do meio

    def quadro(i):
        t = Image.new("RGBA", (LW, LH))
        t.alpha_composite(i, ((LW - i.width) // 2, LH // 2 + 44 - i.height))
        return t

    def folha4d(nome, linhas):
        t = Image.new("RGBA", (LW * 9, LH * 4))
        for l, quadros in enumerate(linhas):
            for c in range(9):
                t.paste(quadros[c % len(quadros)], (c * LW, l * LH))
        t.save(os.path.join(MONSTROS, nome + ".png"))

    dorme1, dorme2, frente, lado = [quadro(i) for i in q]
    esq = lado.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    folha4d("dragao_acorrentado", [[frente], [esq], [lado], [frente]])
    folha4d("dragao_dormindo", [[dorme1, dorme2]] * 4)


def tudo():
    paredes(); teias(); decoracoes(); dragao()


if __name__ == "__main__":
    tudo()
