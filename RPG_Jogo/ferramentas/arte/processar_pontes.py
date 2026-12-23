"""Ponte de madeira e cais da casa de pesca (folhas do Gemini em Assets/Tilesets).

Cada um sai em 3 arquivos com a mesma tela, centrada no bloco onde fica o nó:
  <nome>.png        inteiro (prévia no editor)
  <nome>_fundo.png  chão e mureta de trás: sempre debaixo do personagem
  <nome>_frente.png mureta da frente: passa na frente do personagem
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw
from gemini_lib import folha, tirar_magenta, SAIDA


def peca(rgba, x0, x1, y0, y1, w, h):
    return Image.fromarray(rgba[y0:y1, x0:x1], "RGBA").resize((w, h), Image.LANCZOS)


def emendar(rgba, faixas):
    """Junta trechos de colunas: encurta a ponte sem espremer o desenho."""
    return np.concatenate([rgba[:, a:b] for a, b in faixas], axis=1)


def duro(im):
    a = np.array(im)
    a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    return Image.fromarray(a, "RGBA")


def salvar(nome, fundo, frente):
    inteiro = fundo.copy()
    inteiro.alpha_composite(frente)
    for suf, im in (("", inteiro), ("_fundo", fundo), ("_frente", frente)):
        duro(im).save(os.path.join(SAIDA, "mapa", nome + suf + ".png"))


def ponte_madeira():
    src = tirar_magenta(folha("Tilesets/pontes_horizontais.png"))
    src = emendar(src[:700], [(210, 638), (1294, 1840)])
    w = 330
    # deslocamento do meio da ponte em relação ao centro do bloco do nó (em 2x)
    cx, cy = 172, 140 - 32
    fundo, frente = Image.new("RGBA", (344, 280)), Image.new("RGBA", (344, 280))
    x = cx - w // 2
    fundo.alpha_composite(peca(src, 0, src.shape[1], 129, 260, w, 45), (x, cy - 48 - 45))
    fundo.alpha_composite(peca(src, 0, src.shape[1], 260, 472, w, 96), (x, cy - 48))
    frente.alpha_composite(peca(src, 0, src.shape[1], 472, 642, w, 58), (x, cy + 48))
    # o topo dos postes da frente sobe um pouco sobre o piso
    for a, b in ((0, 70), (src.shape[1] - 70, src.shape[1])):
        px = x + round(a * w / src.shape[1])
        frente.alpha_composite(peca(src, a, b, 447, 472, round(70 * w / src.shape[1]), 11), (px, cy + 48 - 11))
    salvar("ponte_madeira", fundo, frente)


def cais():
    src = tirar_magenta(folha("Tilesets/cais_pesca.png"))
    src = emendar(src, [(170, 805), (1500, 2085)])
    k = 128 / 599.0                       # piso de 2 blocos
    w, h = round(src.shape[1] * k), round((1308 - 458) * k)
    topo = round((578 - 458) * k)
    # tela centrada no nó; o meio do piso fica meio bloco à direita e acima
    W, H = 344, 280
    x, y = W // 2 + 32 - w // 2, H // 2 - 32 - 64 - topo
    inteiro = Image.new("RGBA", (W, H))
    inteiro.alpha_composite(peca(src, 0, src.shape[1], 458, 1308, w, h), (x, y))
    mascara = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(mascara)
    px = lambda sx: x + sx * k
    py = lambda sy: y + (sy - 458) * k
    postes = [115, 461, 809, 1154]   # já nas colunas emendadas
    for sx in postes:
        d.rectangle([px(sx - 46), py(1002), px(sx + 46), py(1148)], fill=255)
    d.rectangle([px(postes[0]), py(1047), px(postes[-1]), py(1104)], fill=255)
    frente = Image.new("RGBA", (W, H))
    frente.paste(inteiro, (0, 0), mascara)
    salvar("cais_pesca", inteiro, frente)


def corda():
    """Corda do toco até o barquinho (centrada no bloco do toco)."""
    im = Image.new("RGBA", (128, 128))
    d = ImageDraw.Draw(im)
    a, b, c = np.array((70, 62.0)), np.array((84, 96.0)), np.array((108, 116.0))
    pts = [tuple((1 - t) ** 2 * a + 2 * (1 - t) * t * b + t * t * c) for t in np.linspace(0, 1, 40)]
    d.line(pts, fill=(62, 42, 30, 255), width=6, joint="curve")
    d.line(pts, fill=(182, 144, 96, 255), width=2, joint="curve")
    im.save(os.path.join(SAIDA, "mapa", "corda_barco.png"))


if __name__ == "__main__":
    ponte_madeira()
    cais()
    corda()
