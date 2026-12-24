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
import cv2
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


def _pes(pose, frac, perto=None):
    """Separa os pés/patas: pedaços SOLTOS na faixa de baixo do desenho.
    Devolve máscaras ordenadas da esquerda para a direita."""
    h = pose.shape[0]
    # centro do corpo = centro da cabeça (a arma não engana)
    xs_cabeca = np.where(pose[:int(h * 0.3), :, 3] > 60)[1]
    eixo = float(np.median(xs_cabeca)) if len(xs_cabeca) else pose.shape[1] / 2.0
    topo = h - max(6, int(round(h * frac)))
    m = (pose[topo:, :, 3] > 60).astype(np.uint8)
    n, rot, est, cen = cv2.connectedComponentsWithStats(m, 8)
    achados = []
    for i in range(1, n):
        x, y, w, hh, area = est[i]
        if w < 5 or hh < 4 or area < 24 or y + hh < m.shape[0] - 8:
            continue          # rabo, capa: não é pé
        if perto is not None and abs(cen[i][0] - eixo) > h * perto:
            continue          # longe do corpo: é ponta de espada ou de arco
        mascara = np.zeros(pose.shape[:2], bool)
        mascara[topo:] = rot == i
        # leva junto o contorno esmaecido, para não sobrar risco no chão
        borda = cv2.dilate(mascara.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
        borda &= (pose[..., 3] > 0) & ((pose[..., 3] <= 60) | mascara)
        borda[:topo] = False
        achados.append((cen[i][0], borda, area))
    maior = max((a[2] for a in achados), default=0)
    achados = [a for a in achados if a[2] >= maior * 0.4]
    return [a[1] for a in sorted(achados, key=lambda a: a[0])]


def _levanta(pose, mascaras, altura):
    """Sobe os pés marcados. O pé sobe POR CIMA da canela, então nunca
    abre vão nem parte a perna no meio."""
    out = pose.copy()
    for m in mascaras:
        out[m, 3] = 0
    for m in mascaras:
        pe = np.zeros_like(pose)
        pe[m] = pose[m]
        colar(out, pe, 0, -altura)
    return out


def _inclina(img, px):
    """Inclina o corpo inteiro para a frente, linha a linha e sem cortes:
    o topo anda `px` e a sola fica onde está."""
    h, w = img.shape[:2]
    m = abs(px)
    out = np.zeros((h, w + 2 * m, 4), np.uint8)
    for y in range(h):
        d = int(round(px * (1 - y / max(1, h - 1))))
        out[y, m + d:m + d + w] = img[y]
    return out


def quadro_bipede(pose, d, fase, corre):
    """pose = recorte com o pé na última linha. fase 0..3:
    pé esquerdo no ar, corpo no alto, pé direito no ar, corpo no alto."""
    img, ar = pose, 0
    if fase in (0, 2):
        pes = _pes(pose, 0.14, perto=0.22)
        if len(pes) >= 2:
            img = _levanta(pose, [pes[0] if fase == 0 else pes[-1]], 6 if corre else 4)
        else:                       # túnica comprida: só o balanço do corpo
            ar = 1
    else:
        ar = 4 if corre else 2
    if corre and d in (1, 2):
        img = _inclina(img, -4 if d == 1 else 4)
    return img, ar


def quadro_quad(pose, d, fase, corre):
    """Quatro patas: as patas alternam (1ª e 3ª, depois 2ª e 4ª)."""
    if fase in (0, 2):
        patas = _pes(pose, 0.14)
        if len(patas) >= 2:
            return _levanta(pose, patas[fase // 2::2], 6 if corre else 4), 0
        return pose, 1
    return pose, 4 if corre else 2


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
    """Mago sombrio: flutua para cima e para baixo, o corpo inteiro."""
    bal = {0: 0, 1: 3, 2: 5, 3: 3}[fase]
    img = pose
    if corre and d in (1, 2):
        img = _inclina(pose, -4 if d == 1 else 4)
    return img, 6 + bal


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
    poses = recortar("Sprites/NPCs/SPRITES PERSONAGENS.jpeg", 4, 8)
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
    poses = recortar("Sprites/Monstros/SPRITES MONSTROS.jpeg", 4, 10)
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
