"""Personagens e monstros: 4 direções x 9 quadros.

Folha final (o Godot lê com hframes=9, vframes=4):
  linha 0 = frente (baixo), 1 = esquerda, 2 = direita, 3 = costas
  coluna 0 = parado, 1-4 = andar, 5-8 = correr

As texturas saem em 2x: o jogo mostra cada uma com metade do tamanho
(size_override), então 1 pixel da arte = 1 pixel da tela com zoom 2.
O pé fica sempre 16 unidades (32 px) abaixo do centro do quadro, que é o
centro do tile: assim o Sprite2D centrado já pisa no lugar certo.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from gemini_lib import folha, tirar_magenta, celulas, limpar, escalar, colar, salvar, sombra

PE = 32            # px, do centro do quadro até a sola (16 unidades x 2)

PERSONAGENS = ["jogador", "npc_soldado", "npc_maga", "npc_curandeira",
               "npc_arqueiro", "npc_mercador", "npc_ferreiro", "npc_aldeao"]
MONSTROS = [("rato", "quad"), ("slime_verde", "slime"), ("slime_azul", "slime"),
            ("morcego", "voa"), ("goblin", "bip"), ("aranha", "quad"),
            ("lobo", "quad"), ("esqueleto", "bip"), ("mago_sombrio", "flutua"),
            ("dragao_filhote", "quad")]


def _desloca(img, dx, dy):
    out = np.zeros_like(img)
    colar(out, img, dx, dy)
    return out


def _cisalha(reg, s, frente):
    """Abre as pernas: a metade da direita vai para um lado e a da
    esquerda para o outro, mais forte quanto mais perto do pé."""
    h, w = reg.shape[:2]
    cx = w // 2
    a = reg.copy(); a[:, cx:] = 0
    b = reg - a
    out = np.zeros_like(reg)
    for parte, sinal in ((a, -1), (b, 1)):
        for y in range(h):
            t = (y + 1) / h
            d = int(round(sinal * s * t * frente))
            colar(out, parte[y:y + 1], d, y)
    return out


def quadro_bipede(pose, d, fase, corre):
    """pose = recorte com o pé na última linha. fase 0..3."""
    h, w = pose.shape[:2]
    corte = int(h * 0.70)
    corpo = pose.copy(); corpo[corte:] = 0
    pernas = pose.copy(); pernas[:corte] = 0
    lev = 6 if corre else 3
    s = 7 if corre else 4
    sobe = (4 if corre else 2) if fase in (1, 3) else 0
    inclina = 0
    if d in (1, 2) and corre:
        inclina = -2 if d == 1 else 2
    out = np.zeros_like(pose)
    if fase in (0, 2):
        lado = 1 if fase == 0 else -1
        if d in (0, 3):
            # frente/costas: uma perna sobe
            cx = w // 2
            esq = pernas.copy(); esq[:, cx:] = 0
            dirr = pernas - esq
            if lado > 0:
                pernas_q = _desloca(esq, 0, -lev); colar(pernas_q, dirr, 0, 0)
            else:
                pernas_q = _desloca(dirr, 0, -lev); colar(pernas_q, esq, 0, 0)
        else:
            frente = -1 if d == 1 else 1
            pernas_q = _cisalha(pernas, s, frente * lado)
        colar(out, pernas_q, 0, 0)
        colar(out, corpo, inclina, 0)
    else:
        # no meio do passo o corpo todo sobe: sem vão entre tronco e perna
        colar(out, pernas, 0, -sobe)
        colar(out, corpo, inclina, -sobe)
    return out, 0


def quadro_quad(pose, d, fase, corre):
    """Quatro patas: de lado as patas da frente e de trás abrem e fecham;
    de frente/costas o corpo balança."""
    h, w = pose.shape[:2]
    corte = int(h * 0.62)
    corpo = pose.copy(); corpo[corte:] = 0
    pernas = pose.copy(); pernas[:corte] = 0
    s = 7 if corre else 4
    sobe = (3 if corre else 2) if fase in (1, 3) else 0
    out = np.zeros_like(pose)
    if fase in (0, 2):
        lado = 1 if fase == 0 else -1
        if d in (1, 2):
            frente = -1 if d == 1 else 1
            colar(out, _cisalha(pernas, s, frente * lado), 0, 0)
        else:
            colar(out, _desloca(pernas, lado * (2 if corre else 1), 0), 0, 0)
        colar(out, corpo, 0, 0)
    else:
        colar(out, pernas, 0, -sobe)
        colar(out, corpo, 0, -sobe)
    return out, 0


def quadro_slime(pose, d, fase, corre):
    """Slime pula: achata no chão, estica no ar."""
    h, w = pose.shape[:2]
    k = 1.5 if corre else 1.0
    esc = {0: (1.10, 0.86), 1: (0.94, 1.08), 2: (1.06, 0.92), 3: (0.96, 1.05)}[fase]
    ex = 1 + (esc[0] - 1) * k
    ey = 1 + (esc[1] - 1) * k
    nova = escalar(pose, tam=(max(1, round(w * ex)), max(1, round(h * ey))))
    sobe = int((6 if corre else 3) * (1 if fase == 1 else 0))
    out = np.zeros((h + 20, w + 20, 4), np.uint8)
    colar(out, nova, (w + 20 - nova.shape[1]) // 2, h + 20 - nova.shape[0] - sobe)
    return out, 0


def quadro_voa(pose, d, fase, corre):
    """Morcego: bate as asas (achata e abre) e fica no ar."""
    h, w = pose.shape[:2]
    ex, ey = {0: (1.0, 1.0), 1: (0.82, 1.06), 2: (1.0, 1.0), 3: (1.08, 0.9)}[fase]
    nova = escalar(pose, tam=(max(1, round(w * ex)), max(1, round(h * ey))))
    out = np.zeros((h + 8, w + 16, 4), np.uint8)
    sobe = {0: 0, 1: 3, 2: 0, 3: -2}[fase] * (2 if corre else 1)
    colar(out, nova, (out.shape[1] - nova.shape[1]) // 2, out.shape[0] - nova.shape[0] - 4 - sobe)
    return out, 26          # 26 px acima do chão


def quadro_flutua(pose, d, fase, corre):
    """Mago sombrio: a túnica balança e ele flutua."""
    h, w = pose.shape[:2]
    corte = int(h * 0.65)
    corpo = pose.copy(); corpo[corte:] = 0
    barra = pose.copy(); barra[:corte] = 0
    bal = {0: 2, 1: 0, 2: -2, 3: 0}[fase] * (2 if corre else 1)
    out = np.zeros_like(pose)
    colar(out, _desloca(barra, bal, 0), 0, 0)
    colar(out, corpo, 0, 0)
    return out, 6


ESTILOS = {"bip": quadro_bipede, "quad": quadro_quad, "slime": quadro_slime,
           "voa": quadro_voa, "flutua": quadro_flutua}


def montar(poses, estilo, nome, pasta):
    """poses: 4 recortes (já na escala final). Gera a folha 9x4."""
    quadros = []
    for d, p in enumerate(poses):
        linha = [(p, 6 if estilo == "voa" else (2 if estilo == "flutua" else 0))]
        for corre in (False, True):
            for fase in range(4):
                linha.append(ESTILOS[estilo](p, d, fase, corre))
        # parado do voador e do mago também fica no ar
        if estilo == "voa":
            linha[0] = (linha[0][0], 26)
        elif estilo == "flutua":
            linha[0] = (linha[0][0], 6)
        quadros.append(linha)
    alt = max(q.shape[0] + ar for l in quadros for q, ar in l) + 6
    larg = max(q.shape[1] for l in quadros for q, _ in l) + 8
    larg += larg % 2
    fh = 2 * (alt - PE)
    fh = max(fh, 64)
    fh += fh % 2
    fw = max(larg, 64)
    folha_f = np.zeros((fh * 4, fw * 9, 4), np.uint8)
    for d, linha in enumerate(quadros):
        for c, (q, ar) in enumerate(linha):
            base = np.zeros((fh, fw, 4), np.uint8)
            pe_y = fh // 2 + PE
            larg_s = q.shape[1]
            rx = max(8, int(min(larg_s, fw) * (0.34 if estilo != "quad" or d in (0, 3) else 0.42)))
            if estilo == "voa":
                rx = int(rx * 0.6)
            colar(base, sombra(fw, fh, fw / 2, pe_y - 3, rx, max(3, rx * 0.30)), 0, 0)
            colar(base, q, (fw - q.shape[1]) // 2, pe_y - q.shape[0] - ar)
            folha_f[d * fh:(d + 1) * fh, c * fw:(c + 1) * fw] = base
    salvar(folha_f, "%s/%s.png" % (pasta, nome))
    return fw, fh


def recortar(caminho, cols, linhas):
    rgba = tirar_magenta(folha(caminho))
    cel = celulas(rgba, cols, linhas)
    return [[limpar(c) for c in l] for l in cel]


def personagens():
    poses = recortar("Sprites/SPRITES PERSONAGENS.jpeg", 4, 8)
    alt_heroi = np.median([p.shape[0] for p in poses[0]])
    fator = 92.0 / alt_heroi           # herói = 46 unidades de altura
    tam = {}
    for i, nome in enumerate(PERSONAGENS):
        ps = [escalar(p, fator) for p in poses[i]]
        tam[nome] = montar(ps, "bip", nome, "personagens")
    return tam, fator


# altura de cada monstro em unidades do jogo (herói = 46)
ALTURA_MONSTRO = {"rato": 22, "slime_verde": 24, "slime_azul": 26, "morcego": 24,
                  "goblin": 36, "aranha": 30, "lobo": 40, "esqueleto": 48,
                  "mago_sombrio": 50, "dragao_filhote": 60}


def monstros():
    poses = recortar("Sprites/SPRITES MONSTROS.jpeg", 4, 10)
    tam = {}
    for i, (nome, estilo) in enumerate(MONSTROS):
        alt = np.median([p.shape[0] for p in poses[i]])
        fator = ALTURA_MONSTRO[nome] * 2.0 / alt
        ps = [escalar(p, fator) for p in poses[i]]
        tam[nome] = montar(ps, estilo, nome, "monstros")
    return tam


if __name__ == "__main__":
    t, f = personagens()
    print("personagens (fator %.3f):" % f, t)
    print("monstros:", monstros())
