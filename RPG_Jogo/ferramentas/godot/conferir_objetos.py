# -*- coding: utf-8 -*-
"""REGRAS DO MAPA.md: (1) nada em cima das bordas; (2) nada em cima de nada.
Mede o desenho de cada peça (só a parte não transparente) e confere num plano:
    python3 conferir_objetos.py caverna1_plano.json
Usa caverna1_bordas.png (mascara_bordas.gd): onde há pedra de borda ou breu."""
import json, os, sys
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
SPRITES = os.path.join(AQUI, "../../assets/sprites")
T = 32
FOLGA = 3                       # respiro mínimo entre duas peças, em pixels
NA_PAREDE = ("tocha_caverna", "bandeira_", "teia_")   # moram na face da parede
_medidas = {}
_mascara = None


def _caixa(rel):
    """Caixa do desenho, relativa ao centro, em px do jogo (arte 2x)."""
    if rel not in _medidas:
        im = Image.open(os.path.join(SPRITES, rel)).convert("RGBA")
        if rel.startswith("monstros/"):
            im = im.crop((0, 0, im.width // 9, im.height // 4))
        b = im.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox()
        _medidas[rel] = ((b[0] - im.width / 2) / 2, (b[1] - im.height / 2) / 2,
                         (b[2] - im.width / 2) / 2, (b[3] - im.height / 2) / 2)
    return _medidas[rel]


def retangulo(o):
    cx, cy = o["x"] * T + T / 2, o["y"] * T + T / 2
    c = o["cena"]
    if c == "ObjRocha":
        nomes = ["mapa/rocha_%s_cav.png" % o["props"]["minerio"]]
    elif c == "ObjEnfeite":
        nomes = ["mapa/%s.png" % o["props"]["sprite"]]
    elif c == "ObjMonstro" and o["props"]["forca"] == "chefe":
        nomes = ["monstros/dragao_acorrentado.png", "monstros/dragao_dormindo.png"]
    elif c == "ObjEntrada":
        return (cx - 80, cy - 80, cx + 80, cy + 16)
    elif c in ("ObjSaida", "ObjInicio"):
        return (cx - 16, cy - 16, cx + 16, cy + 16)
    else:
        return None             # morcegos voam
    if nomes[0] == "mapa/ponte_pedra.png":
        return (cx - 176, cy - 48, cx + 176, cy + 48)
    cs = [_caixa(n) for n in nomes]
    return (cx + min(q[0] for q in cs), cy + min(q[1] for q in cs),
            cx + max(q[2] for q in cs), cy + max(q[3] for q in cs))


def _nome(o):
    return o["props"].get("sprite", o["cena"])


def na_borda(g, o):
    """O desenho sai do piso em que a peça está, ou pisa em pedra de borda?"""
    global _mascara
    if o["cena"] not in ("ObjRocha", "ObjEnfeite") or _nome(o).startswith(NA_PAREDE) \
            or _nome(o) == "ponte_pedra":
        return False
    A, L = len(g), len(g[0])
    if not (0 <= o["x"] < L and 0 <= o["y"] < A):
        return True
    piso = g[o["y"]][o["x"]]
    carrinho = _nome(o).startswith("carrinho")
    if carrinho:
        return False            # fica em cima do trilho
    if piso not in "O^-":
        return True
    x0, y0, x1, y1 = retangulo(o)
    for y in range(int(y0 // T), int((y1 - 1) // T) + 1):
        for x in range(int(x0 // T), int((x1 - 1) // T) + 1):
            if not (0 <= x < L and 0 <= y < A) or g[y][x] != piso:
                return True
    # os muros das escadas invadem 14 px do bloco vizinho: também é borda
    for y in range(int(y0 // T), int((y1 - 1) // T) + 1):
        for x in range(L):
            if g[y][x] != "%":
                continue
            if x > 0 and g[y][x - 1] != "%" and x0 < x * T + 2 and x1 > x * T - 14:
                return True
            if x + 1 < L and g[y][x + 1] != "%" and x0 < (x + 1) * T + 14 and x1 > (x + 1) * T - 2:
                return True
    # a subida e a descida de uma escada ficam livres
    for y in range(int(y0 // T), int((y1 - 1) // T) + 1):
        for x in range(int(x0 // T), int((x1 - 1) // T) + 1):
            if any(0 <= y + d < A and g[y + d][x] == "%" for d in (-1, 1)):
                return True
    if piso == "O":
        if _mascara is None:
            _mascara = Image.open(os.path.join(AQUI, "caverna1_bordas.png")).getchannel("A")
        if _mascara.crop((int(x0), int(y0), int(x1), int(y1))).getextrema()[1] > 60:
            return True
    return False


def sobrepoe(a, b):
    p, q = retangulo(a), retangulo(b)
    if p is None or q is None:
        return False
    return p[0] < q[2] + FOLGA and q[0] < p[2] + FOLGA and p[1] < q[3] + FOLGA and q[1] < p[3] + FOLGA


def cabe(g, o, outros):
    return not na_borda(g, o) and not any(sobrepoe(o, q) for q in outros)


def conferir(g, objs):
    erros = [("borda", _nome(o), o["x"], o["y"]) for o in objs if na_borda(g, o)]
    for i, a in enumerate(objs):
        for b in objs[i + 1:]:
            if "ponte_pedra" not in (_nome(a), _nome(b)) and sobrepoe(a, b):
                erros.append(("sobreposto", _nome(a), a["x"], a["y"], _nome(b), b["x"], b["y"]))
    return erros


if __name__ == "__main__":
    p = json.load(open(os.path.join(AQUI, sys.argv[1]), encoding="utf-8"))
    for e in conferir(p["terreno"], p["objetos"]):
        print(*e)
