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
    # sem os dois tocos de viga na ponta esquerda e sem a corda solta da direita
    src[:, :225, 3] = 0
    src[612:1002, 2004:2042] = src[612:1002, 1950:1988]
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
    """Corda do pilar do cais até o barquinho (centrada no bloco do barco)."""
    im = Image.new("RGBA", (192, 192))
    d = ImageDraw.Draw(im)
    a, b, c = np.array((180, 6.0)), np.array((174, 86.0)), np.array((126, 88.0))
    pts = [tuple((1 - t) ** 2 * a + 2 * (1 - t) * t * b + t * t * c) for t in np.linspace(0, 1, 40)]
    d.line(pts, fill=(62, 42, 30, 255), width=6, joint="curve")
    d.line(pts, fill=(182, 144, 96, 255), width=2, joint="curve")
    d.rectangle([173, 4, 187, 11], fill=(62, 42, 30, 255))   # volta no pilar
    d.rectangle([175, 6, 185, 9], fill=(182, 144, 96, 255))
    im.save(os.path.join(SAIDA, "mapa", "corda_barco.png"))


def barco():
    """O barquinho repintado com os tons da madeira do cais."""
    a = np.array(Image.open(os.path.join(SAIDA, "mapa", "barco.png")).convert("RGBA"))
    lum = a[..., :3].astype(float) @ (0.299, 0.587, 0.114)
    tons = np.array([(34, 24, 22), (80, 58, 48), (100, 77, 62), (124, 98, 72),
                     (146, 118, 86), (180, 150, 110)], float)
    alto = np.percentile(lum[a[..., 3] > 0], 98)
    onde = np.clip(lum / alto, 0, 1)
    passos = np.linspace(0, 1, len(tons))
    novo = a.copy()
    for k in range(3):
        novo[..., k] = np.interp(onde, passos, tons[:, k]).astype(np.uint8)
    Image.fromarray(novo, "RGBA").save(os.path.join(SAIDA, "mapa", "barco_cais.png"))


def barris():
    """Barris do cais, deslocados dentro da tela para encostar na borda."""
    for origem, nome, dy in (("barril_peixe", "barril_peixe_cais", -16), ("barril", "barril_cais", -32)):
        im = Image.open(os.path.join(SAIDA, "mapa", origem + ".png")).convert("RGBA")
        tela = Image.new("RGBA", (128, 128))
        tela.alpha_composite(im, (64 - im.width // 2 + 10, 64 - im.height // 2 + dy))
        tela.save(os.path.join(SAIDA, "mapa", nome + ".png"))


if __name__ == "__main__":
    ponte_madeira()
    cais()
    corda()
    barco()
    barris()
