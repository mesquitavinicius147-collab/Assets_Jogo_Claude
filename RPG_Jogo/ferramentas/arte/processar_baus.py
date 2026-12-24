"""Recorta as folhas INT_BAUS_* (8 x 8) em mapa/bau_<nome>[_aberto].png (arte 2x).
Os nomes e a ordem são os mesmos do editor de mapas."""
import os
import re
import numpy as np
from gemini_lib import RAIZ, folha, tirar_magenta, celulas, limpar, escalar, colar, salvar

editor = open(os.path.join(RAIZ, "ferramentas/editor/Editor_de_Mapas.html"), encoding="utf-8").read()
NOMES = re.search(r'"INT_BAUS_FECHADOS1":"([^"]+)"', editor).group(1).split()


def recortar(arquivo):
    cels = celulas(tirar_magenta(folha("Props/" + arquivo)), 8, 8)
    return [limpar(c) for linha in cels for c in linha]


fechados, abertos = recortar("INT_BAUS_FECHADOS1.jpeg"), recortar("INT_BAUS_ABERTOS1.jpeg")
fator = 0.9 * 64 / np.median([c.shape[0] for c in fechados if c is not None])
for nome, f, a in zip(NOMES, fechados, abertos):
    for desenho, fim in ((f, ""), (a, "_aberto")):
        if desenho is None:
            continue
        img = escalar(desenho, fator)
        h, w = img.shape[:2]
        # o pé fica 28 px abaixo do centro, que é o centro do bloco
        H, W = max(64, 2 * (h - 28)), max(64, w)
        tela = np.zeros((H, W, 4), np.uint8)
        colar(tela, img, (W - w) // 2, H // 2 + 28 - h)
        salvar(tela, "mapa/bau_%s%s.png" % (nome, fim))
print(len(NOMES), "baús")
