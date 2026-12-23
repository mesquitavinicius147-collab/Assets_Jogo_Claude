# -*- coding: utf-8 -*-
"""Estátua do dragão (porta do chefe) e os fragmentos do Selo, da folha
Assets/Tilesets/ESTATUA_DRAGAO.jpeg (gerada no Gemini pelo Samuel).
Rodar:  python3 -I processar_estatua.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cv2
import numpy as np
from gemini_lib import folha, tirar_magenta, escalar, salvar, colar

# altura da estátua em unidades do jogo (o herói tem ~50); arquivo 2x
ALTURA = 68


def pecas():
    """Os 6 desenhos da folha, de cima para baixo e da esquerda para a direita."""
    a = tirar_magenta(folha("Tilesets/ESTATUA_DRAGAO.jpeg"))
    n, rot, est, _ = cv2.connectedComponentsWithStats((a[..., 3] > 60).astype(np.uint8), 8)
    maiores = sorted(range(1, n), key=lambda i: -est[i, cv2.CC_STAT_AREA])[:6]
    maiores.sort(key=lambda i: (est[i, 1] > a.shape[0] * 0.6, est[i, 0]))
    out = []
    for i in maiores:
        x, y, w, h = est[i, :4]
        p = a[y:y + h, x:x + w].copy()
        p[rot[y:y + h, x:x + w] != i, 3] = 0
        out.append(p)
    return out


def estatua(img, tam, nome):
    img = escalar(img, tam=tam)
    img[..., 3] = np.where(img[..., 3] > 110, 255, 0)
    # tela alta com o pé da estátua 16 unidades (32 px) abaixo do centro
    W, H = tam[0] + 4, 2 * (tam[1] - 32)
    tela = np.zeros((H, W, 4), np.uint8)
    colar(tela, img, 2, H // 2 + 32 - tam[1])
    salvar(tela, "mapa/%s.png" % nome)


def item(img, nome):
    f = 56.0 / max(img.shape[:2])
    img = escalar(img, f)
    tela = np.zeros((64, 64, 4), np.uint8)
    colar(tela, img, (64 - img.shape[1]) // 2, (64 - img.shape[0]) // 2)
    salvar(tela, "itens/%s.png" % nome)


def tudo():
    vazia, cheia, verde, azul, vermelho, selo = pecas()
    # as duas estátuas saem no mesmo tamanho, para não "pular" na troca
    alt = ALTURA * 2
    tam = (round(vazia.shape[1] * alt / vazia.shape[0]), alt)
    estatua(vazia, tam, "estatua_dragao_vazia")
    estatua(cheia, tam, "estatua_dragao_selo")
    item(verde, "selo_frag_vento")
    item(azul, "selo_frag_agua")
    item(vermelho, "selo_frag_fogo")
    item(selo, "selo_dragao")


if __name__ == "__main__":
    tudo()
