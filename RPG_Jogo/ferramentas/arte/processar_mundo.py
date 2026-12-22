"""Todo o resto da arte do Gemini: chão, bordas, objetos, casas, itens,
ícones, kit de interface, efeitos, fundos de batalha e retratos.

Convenção de tamanho (ver CLAUDE.md):
  - mapa/, itens/, efeitos/ e ui/ic_* saem em 2x; o Godot mostra pela
    metade (size_override). Tile = 64 px no arquivo = 32 unidades no jogo.
  - ui/kit/, combate/ e retratos/ saem no tamanho de tela.
  - objeto mais alto que o tile: o desenho fica com o pé na base do tile
    e a imagem ganha espaço vazio embaixo, para o centro da imagem cair
    no centro do tile (o Sprite2D centrado já fica no lugar).
"""
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import cv2
from PIL import Image
from gemini_lib import (folha, tirar_magenta, tirar_preto, celulas, limpar, escalar,
                        caber, colar, salvar, sombra, tornar_continuo, tornar_continuo_corte, mascara_magenta)

T = 64
rng = np.random.default_rng(23)


# ================================================================ TILES
TILES = [
    ["grama", "grama_flores", "grama_pedrinhas", "grama_escura", "grama_escura_folhas", "terra_batida"],
    ["terra_pedrinhas", "terra", "calcamento_musgo", "areia", "agua", "agua2"],
    ["pedra", "penhasco", "escada_pedra", "ponte", "lama", "cascalho"],
    ["piso_esgoto", "piso_esgoto_musgo", "agua_esgoto", "parede_esgoto", "escada_desce", "grade_esgoto"],
    ["piso_madeira", "piso_madeira2", "piso_pedra_casa", "piso_loja", "parede_interna", "tapete"],
    ["escada_madeira", "escada_sobe", "chao_caverna", "parede_caverna", "piso_masmorra", "parede_masmorra"],
]
# texturas orgânicas: ficam sem emenda misturando com a própria cópia
CONTINUO = {"grama", "grama_flores", "grama_pedrinhas", "grama_escura", "grama_escura_folhas",
            "terra_batida", "terra_pedrinhas", "areia", "agua", "agua2", "pedra", "lama",
            "cascalho", "agua_esgoto", "chao_caverna", "piso_esgoto_musgo", "tapete"}
# pedrinhas e torrões: a emenda é cortada por entre eles
PEDRINHAS = {"calcamento_musgo", "terra", "terra_batida", "pedra"}


def tiles():
    rgb = folha("Tilesets/TILESET MAPA.jpeg")
    ocupado = ~mascara_magenta(rgb)
    h, w = ocupado.shape

    def faixas(perfil):
        on = perfil > 0.5
        fx, ini = [], None
        for i, v in enumerate(on):
            if v and ini is None:
                ini = i
            if not v and ini is not None:
                if i - ini > 40:
                    fx.append((ini, i))
                ini = None
        if ini is not None:
            fx.append((ini, len(on)))
        return fx
    fc = faixas(ocupado.mean(0))
    fl = faixas(ocupado.mean(1))
    assert len(fc) == 6 and len(fl) == 6, (len(fc), len(fl))
    saida = {}
    for i, (y0, y1) in enumerate(fl):
        for j, (x0, x1) in enumerate(fc):
            nome = TILES[i][j]
            m = int((x1 - x0) * 0.05)        # tira a beirada borrada
            t = rgb[y0 + m:y1 - m, x0 + m:x1 - m]
            t = np.dstack([t, np.full(t.shape[:2], 255, np.uint8)])
            t = escalar(t, tam=(T, T))
            t[..., 3] = 255
            if nome in PEDRINHAS:
                t = tornar_continuo_corte(t)
            elif nome in CONTINUO:
                t = tornar_continuo(t)
            saida[nome] = t
            if nome == "grama_escura" or nome == "grama_escura_folhas":
                # mais perto da grama comum: mancha escura isolada não vira buraco
                g = saida["grama"].astype(np.float32)
                t = (t.astype(np.float32) * 0.16 + g * 0.95 * 0.84).astype(np.uint8)
                saida[nome] = t
            salvar(t, "mapa/%s.png" % nome)
    # porta de saída da casa: o piso com a luz de fora entrando
    luz = saida["piso_madeira"].astype(np.float32).copy()
    g = np.linspace(0, 1, T)[:, None] ** 1.6
    luz[..., :3] = luz[..., :3] * (1 - 0.55 * g[..., None]) + np.array([255, 236, 170]) * 0.55 * g[..., None]
    salvar(luz.astype(np.uint8), "mapa/porta_aberta.png")
    salvar(luz.astype(np.uint8), "mapa/porta.png")
    # topo das paredes (visto de cima): escuro, com um filete claro na
    # beirada de baixo. A face da frente fica só na fileira que dá para o chão.
    def topo(base, fator, nome):
        t = base.astype(np.float32).copy()
        t[..., :3] *= fator
        t[-5:-2, :, :3] = np.clip(t[-5:-2, :, :3] * 1.9 + 18, 0, 255)
        t[-2:, :, :3] *= 0.5
        salvar(t.astype(np.uint8), "mapa/%s.png" % nome)
    topo(saida["piso_madeira"], 0.42, "parede_topo")
    topo(saida["pedra"], 0.40, "esgoto_topo")
    return saida


# ================================================================ BORDAS
PROF = 17       # quanto a borda avança no bloco vizinho (em px do arquivo)


def _perfil(sorteio):
    """Profundidade da borda ao longo do lado. Começa e termina em PROF,
    para um bloco emendar no outro sem degrau."""
    x = np.linspace(0, 1, T)
    d = np.zeros(T)
    for freq, amp in ((2, 4.0), (3, 2.5), (7, 1.5)):
        d += amp * np.sin(np.pi * freq * x) * sorteio.uniform(-1, 1)
    return PROF + d + sorteio.uniform(-0.8, 0.8, T) * np.sin(np.pi * x)


def _mascara_lado(sorteio):
    y = np.arange(T)[:, None]
    return (y < _perfil(sorteio)[None, :]).astype(np.float32)


def _mascara_quina():
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    return (np.sqrt((xx + 0.5) ** 2 + (yy + 0.5) ** 2) < PROF).astype(np.float32)


def _peca(tile, m):
    """A textura que invade, só o preenchimento."""
    a = tile.copy()
    a[..., 3] = (cv2.GaussianBlur(m * 255, (3, 3), 0.6)).astype(np.uint8)
    return a


def _filete(tile, m):
    """A sombrinha da beirada, em peça separada: o jogo desenha todas as
    sombras ANTES de todos os preenchimentos, então elas só aparecem no
    contorno de fora e nunca riscam por cima de outra borda."""
    larga = cv2.copyMakeBorder(m, 2, 2, 2, 2, cv2.BORDER_REPLICATE)
    fora = cv2.dilate(larga, np.ones((5, 5), np.uint8))[2:-2, 2:-2]
    a = tile.copy()
    a[..., :3] = (a[..., :3] * 0.62).astype(np.uint8)
    a[..., 3] = (np.clip(fora, 0, 1) * 150).astype(np.uint8)
    return a


def bordas(tl):
    sorteio = np.random.default_rng(7)
    l = _mascara_lado(sorteio)
    mq = _mascara_quina()
    pecas = {"cima": l, "baixo": l[::-1], "esq": l.T, "dir": l.T[:, ::-1],
             "qce": mq, "qcd": mq[:, ::-1], "qbe": mq[::-1], "qbd": mq[::-1, ::-1]}
    n = 0
    for nome, arq in (("grama", "grama"), ("grama_escura", "grama_escura"),
                      ("terra", "terra"), ("pedra", "pedra"),
                      ("calcamento", "calcamento_musgo"),
                      ("piso_loja", "piso_loja"), ("piso_esgoto", "piso_esgoto"),
                      ("areia", "areia")):
        for lado, m in pecas.items():
            salvar(_peca(tl[arq], m), "mapa/borda_%s_%s.png" % (nome, lado))
            n += 1
            # a areia não tem sombrinha: ela se desmancha na água sem risco
            if nome != "areia":
                salvar(_filete(tl[arq], m), "mapa/filete_%s_%s.png" % (nome, lado))
                n += 1
    return n


# ================================================================ MONTANHA
# O ARCO da entrada, sem o morro em volta (coordenadas do desenho recortado)
ARCO = [(202, 590), (202, 345), (212, 345), (212, 283), (240, 235), (285, 198),
        (345, 177), (435, 177), (495, 198), (543, 235), (570, 283), (575, 345),
        (580, 345), (580, 590)]
CONTORNO = (36, 33, 44)


def _entrada_recortada():
    rgba = tirar_magenta(folha("Tilesets/ENTRADA CAVERNA.jpeg"))
    n, _, est, _ = cv2.connectedComponentsWithStats((rgba[..., 3] > 60).astype(np.uint8), 8)
    alto = [i for i in range(1, n) if est[i, cv2.CC_STAT_AREA] >= 25000
            and est[i, cv2.CC_STAT_TOP] < rgba.shape[0] * 0.55]
    i = min(alto, key=lambda i: est[i, cv2.CC_STAT_LEFT])
    x, y, w, h = est[i, :4]
    return limpar(rgba[y:y + h, x:x + w].copy(), 0.02)


def _cor_do_arco(rgba):
    """Leva o tom das pedras da folha para o mesmo tom das pedras do arco
    (média e contraste em Lab). Magenta já deve ter saído."""
    ent = _entrada_recortada()

    def lab(img):
        return cv2.cvtColor(img[..., :3], cv2.COLOR_RGB2LAB).astype(np.float32)

    def pedra(img):          # só pedra: sem contorno escuro e sem o brilho da tocha
        r, g, b = [img[..., i].astype(np.int16) for i in range(3)]
        return (img[..., 3] > 200) & (r + g + b > 170) & (r - b < 30) & (g - r < 15)

    de, para = lab(rgba), lab(ent)
    md, mp = de[pedra(rgba)], para[pedra(ent)]
    novo = (de - md.mean(0)) * np.clip(mp.std(0) / (md.std(0) + 1e-3), 0.8, 1.2) + mp.mean(0)
    out = rgba.copy()
    out[..., :3] = cv2.cvtColor(np.clip(novo, 0, 255).astype(np.uint8), cv2.COLOR_LAB2RGB)
    return out


def penhascos(tl=None):
    """Recorta da folha PENHASCO cada PEDRA solta, no tom do arco, e monta o
    atlas que o scripts/montanha.gd usa para assentar a montanha pedra a pedra."""
    rgba = _cor_do_arco(tirar_magenta(folha("Tilesets/PENHASCO.jpeg")))
    lado = rgba.shape[1]
    passo, tam = lado * 324.6 / 1932, lado * 309 / 1932

    def pedras(lin, col, de=0.0, ate=1.0):
        c = rgba[int(lin * passo + de * tam):int(lin * passo + ate * tam),
                 int(col * passo):int(col * passo + tam)]
        g = cv2.cvtColor(c[..., :3], cv2.COLOR_RGB2GRAY)
        mk = ((g > 80) & (c[..., 3] > 200)).astype(np.uint8)
        mk = cv2.morphologyEx(mk, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
        n, lab, st, _ = cv2.connectedComponentsWithStats(mk, connectivity=4)
        out = []
        for i in range(1, n):
            x, y, w, h, area = st[i]
            if area < 1200 or w < 38 or w > tam * .45 or h > tam * .4 or h > w * 1.9 \
                    or area / (w * h) < .65:
                continue
            if x < 2 or y < 2 or x + w > c.shape[1] - 2 or y + h > c.shape[0] - 2:
                continue
            f = cv2.dilate((lab == i).astype(np.uint8), np.ones((9, 9), np.uint8))
            q = c.copy()
            q[..., 3] = np.where(f > 0, c[..., 3], 0)
            ys, xs = np.where(q[..., 3] > 0)
            q = q[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            out.append(cv2.resize(q, None, fx=0.5, fy=0.5, interpolation=cv2.INTER_NEAREST))
        return out

    grupos = {
        "topo": pedras(2, 0, 0, .55) + pedras(2, 1, 0, .55) + pedras(0, 0, 0, .6) + pedras(0, 1, 0, .6),
        "face": pedras(3, 0) + pedras(3, 1),
        "solta": pedras(5, 5) + pedras(4, 0, .6, 1) + pedras(4, 2, .7, 1) + pedras(4, 3, .7, 1),
    }
    # UMA cor só para todas: iguala o tom médio de cada pedra (o sombreado
    # dentro dela fica como está)
    def media(img):
        lab = cv2.cvtColor(img[..., :3], cv2.COLOR_RGB2LAB).astype(np.float32)
        corpo = (img[..., 3] > 200) & (lab[..., 0] > 80)     # sem o contorno
        return lab, lab[corpo].mean(0)

    alvo = np.median([media(i)[1] for l in grupos.values() for i in l], axis=0)
    for lista in grupos.values():
        for img in lista:
            lab, m = media(img)
            corpo = lab[..., 0] > 80
            lab[corpo] += alvo - m
            img[..., :3] = cv2.cvtColor(np.clip(lab, 0, 255).astype(np.uint8), cv2.COLOR_LAB2RGB)
    atlas = Image.new("RGBA", (512, 512))
    x = y = alto = 0
    regioes = {}
    for nome, lista in grupos.items():
        regioes[nome] = []
        for img in lista:
            h, w = img.shape[:2]
            if x + w > 512:
                x, y, alto = 0, y + alto + 2, 0
            atlas.alpha_composite(Image.fromarray(img), (x, y))
            regioes[nome].append((x, y, w, h))
            x, alto = x + w + 2, max(alto, h)
    salvar(np.array(atlas.crop((0, 0, 512, y + alto))), "mapa/monte_pedras_atlas.png")
    with open(os.path.join(os.path.dirname(__file__), "../../scripts/montanha_pedras.gd"), "w") as f:
        f.write("extends RefCounted\n## GERADO por processar_mundo.py (penhascos). Não editar.\n")
        for nome, lista in regioes.items():
            f.write("const %s := [%s]\n" % (nome.upper(),
                    ", ".join("Rect2(%d, %d, %d, %d)" % r for r in lista)))
    print({k: len(v) for k, v in regioes.items()})


def chama():
    """Folha da chama animada: 8 quadros de 14 x 22 (arte 2x), em laço."""
    W, H, N = 14, 22, 8
    cores = [(214, 58, 40), (255, 128, 24), (255, 204, 56), (255, 244, 170)]
    folha_ = np.zeros((H, W * N, 4), np.uint8)
    for f in range(N):
        fase = 2 * np.pi * f / N
        # camadas de fora para dentro: (largura, altura, cor)
        for (larg, alto), cor in zip(((6.4, 21), (5.0, 16), (3.4, 11), (1.8, 6)), cores):
            topo = alto + 1.6 * np.sin(fase * 2 + larg)
            for y in range(H):
                t = (H - 1 - y) / topo                # 0 na base, 1 na ponta
                if t > 1:
                    continue
                meia = larg * (np.sin(np.pi * (0.18 + 0.82 * t)) ** 0.9) * (1 - 0.25 * t)
                meio = W / 2 - 0.5 + 2.4 * t * t * np.sin(fase + t * 4.0)
                for x in range(W):
                    if abs(x - meio) <= meia:
                        folha_[y, f * W + x] = (*cor, 255)
        # faísca que sobe e some
        fx, fy = int(W / 2 + 4 * np.sin(fase * 3)), int(7 - f * 0.9)
        if 0 <= fy < H and f % 3 != 2:
            folha_[fy, f * W + fx] = (*cores[2], 255)
    salvar(folha_, "mapa/chama.png")


def arco():
    """A entrada da caverna: só o arco de pedra, do tamanho do personagem,
    para embutir no paredão. Duas tochas pequenas do lado."""
    ent = _entrada_recortada()
    m = np.zeros(ent.shape[:2], np.uint8)
    cv2.fillPoly(m, [np.array(ARCO, np.int32)], 255)
    a = ent.copy()
    a[..., 3] = np.minimum(a[..., 3], m)
    ys, xs = np.where(a[..., 3] > 0)
    a = escalar(a[ys.min():ys.max() + 1, xs.min():xs.max() + 1], ESCALA_PORTA)
    tocha = np.array(Image.open(os.path.join(os.path.dirname(__file__),
                     "../../assets/sprites/mapa/tocha_parede.png")).convert("RGBA"))
    ys, xs = np.where(tocha[..., 3] > 60)
    tocha = tocha[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    tocha = escalar(tocha, 46 / tocha.shape[0])
    # a chama parada sai da arte: o jogo põe uma animada (scripts/luz_fogo.gd)
    tocha = tocha.copy()
    tocha[:19] = 0
    r, g, b = [tocha[19:23, :, i].astype(np.int16) for i in range(3)]
    tocha[19:23][(r > 170) & (g > 70) & (r - b > 60)] = 0
    th, tw = tocha.shape[:2]
    tela = np.zeros((a.shape[0], a.shape[1] + 2 * (tw + 4), 4), np.uint8)
    colar(tela, a, tw + 4, 0)
    for x in (0, tela.shape[1] - tw):
        colar(tela, tocha, x, int(a.shape[0] * 0.35))
    salvar(tela, "mapa/entrada_caverna.png")
    print("   arco %dx%d" % (tela.shape[1], tela.shape[0]))


# ================================================================ OBJETOS
def objeto(img, alt_u, larg_max_u=None, chao_u=16, nome=None, sombra_rx=0.0):
    """Coloca um objeto em pé num tile: alt_u = altura em unidades.
    O pé fica chao_u unidades abaixo do centro da imagem."""
    f = alt_u * 2.0 / img.shape[0]
    if larg_max_u and img.shape[1] * f > larg_max_u * 2:
        f = larg_max_u * 2.0 / img.shape[1]
    o = escalar(img, f)
    h, w = o.shape[:2]
    pe = chao_u * 2
    H = max(T, 2 * (h - pe) + 4)
    H += H % 2
    W = max(T, w + 4)
    W += W % 2
    base = np.zeros((H, W, 4), np.uint8)
    yb = H // 2 + pe
    if sombra_rx > 0:
        rx = w * sombra_rx
        colar(base, sombra(W, H, W / 2, yb - 4, rx, rx * 0.32, 85), 0, 0)
    colar(base, o, (W - w) // 2, yb - h)
    if nome:
        salvar(base, "mapa/%s.png" % nome)
    return base


EXTERNOS = [
    ["arvore", "arvore_pinheiro", "arvore_betula", "arvore_macieira", "arvore_seca", "arvore_salgueiro", "muda", "arvore_outono"],
    ["arvore_toco", "arvore_pinheiro_toco", "arvore_betula_toco", "arvore_macieira_toco", "arvore_seca_toco", "arvore_salgueiro_toco", "muda_toco", "arvore_outono_toco"],
    ["rocha_cobre", "rocha_cobre_vazia", "rocha_ferro", "rocha_ferro_vazia", "rocha_ouro", "rocha_ouro_vazia", "rocha_cristal", "rocha_cristal_vazia"],
    ["pedregulho", "pedrinhas", "pedra_musgo", "rocha_vazia", "laje", "menir", "monte_cascalho", "pedra_enterrada"],
    ["cogumelos_vermelhos", "cogumelos", "juncos", "vitoria_regia", "samambaia", "girassol", "arbusto_frutas", "abobora"],
    ["trigo", "cenouras", "repolho", "palheiro", "espantalho", "cocho", "colmeia", "carrinho"],
    ["barraca_feira", "carroca", "tenda", "mural", "chafariz", "estatua", "bandeira", "fogueira"],
    ["lapide", "cruz", "ossos", "pilar_quebrado", "pilar", "tocha_pe", "cano_esgoto", "teia"],
    ["barco", "pier", "poste_amarra", "redes", "barril_peixe", "toras", "toco_machado", "tronco_oco"],
    ["escada", "saco_dormir", "caldeirao", "alvo", "boneco_treino", "roda", "lanterna", "varal_couro"],
]
INTERNOS = [
    ["cama", "cama_casal", "criado_mudo", "movel_armario", "comoda", "espelho", "bau_roupas", "tapete_oval"],
    ["movel_mesa", "movel_cadeira", "poltrona", "movel_estante", "movel_lareira", "relogio", "planta", "mesinha"],
    ["bancada", "fogao", "armario_louca", "movel_pia", "prateleira", "saco_farinha", "cesto_legumes", "mesa_pao"],
    ["banheira", "privada", "lavatorio", "toalheiro", "balde", "vassoura", "cesto_roupa", "biombo"],
    ["balcao_inteiro", "prateleira_pocoes", "suporte_armas", "suporte_armadura", "expositor", "balanca", "cofre", "barril_flechas"],
    ["bigorna", "forja", "bancada_carpinteiro", "amolador", "tear", "roca", "mesa_alquimia", "cavalete"],
    ["candelabro", "tocha_parede", "estandarte", "tapecaria", "movel_vaso", "quadro", "mesa_mapa", "trofeu"],
    ["bau", "bau_aberto", "bau_tesouro", "bau_tesouro_aberto", "saco", "caixotes", "barris", "lenha"],
]
# altura em unidades (tile = 32) de cada objeto usado no jogo
ALTURA = {
    "arvore": 78, "arvore_pinheiro": 84, "arvore_betula": 78, "arvore_macieira": 74,
    "arvore_outono": 76, "arvore_seca": 70, "arvore_salgueiro": 78, "muda": 30,
    "rocha_cobre": 28, "rocha_ferro": 28, "rocha_ouro": 28, "rocha_vazia": 24, "rocha_cristal": 30,
    "rocha_cobre_vazia": 28, "rocha_ferro_vazia": 28, "rocha_ouro_vazia": 28, "rocha_cristal_vazia": 24,
    "pedregulho": 26, "pedrinhas": 12, "pedra_musgo": 18, "cogumelos_vermelhos": 12,
    "cogumelos": 12, "juncos": 26, "samambaia": 20, "girassol": 34, "arbusto_frutas": 24,
    "abobora": 14, "cano_esgoto": 30,
    "cama": 52, "movel_armario": 56, "movel_mesa": 30, "movel_cadeira": 30,
    "movel_estante": 56, "movel_lareira": 50, "movel_pia": 32, "movel_vaso": 30,
    "prateleira_pocoes": 54, "bau": 26, "bau_aberto": 30, "planta": 36, "relogio": 58,
}


def _corte_de_madeira(toco):
    """Só o miolo claro (os anéis) do topo do toco que o Gemini desenhou."""
    r, g, b, a = [toco[..., i].astype(np.int16) for i in range(4)]
    claro = ((a > 200) & (r > 165) & (g > 115) & (r - b > 40)).astype(np.uint8)
    claro[int(toco.shape[0] * 0.55):] = 0
    n, rot, est, _ = cv2.connectedComponentsWithStats(claro, 8)
    if n <= 1:
        return None
    i = 1 + int(np.argmax(est[1:, cv2.CC_STAT_AREA]))
    x, y, w, h = est[i, :4]
    return toco[y:y + h, x:x + w].copy()


ALTURA_CORTE = 18      # px do arquivo, do chão até o corte (9 unidades)


def tocos(brutos):
    """O toco é o PRÓPRIO pé da árvore, cortado, com o miolo de madeira do
    toco do Gemini por cima. Assim o tronco que sobra tem exatamente a
    largura e as raízes da árvore que estava ali."""
    for arv, toco in zip(EXTERNOS[0], EXTERNOS[1]):
        if arv not in brutos or toco not in brutos:
            continue
        a = brutos[arv]
        inteira = escalar(a, ALTURA.get(arv, 32) * 2.0 / a.shape[0])
        corte = min(ALTURA_CORTE, inteira.shape[0] // 3)
        base = inteira[inteira.shape[0] - corte:].copy()
        xs = np.where(base[0, :, 3] > 160)[0]
        if len(xs) == 0:
            continue
        # o maior trecho contínuo da linha do corte é o tronco
        trechos = np.split(xs, np.where(np.diff(xs) > 1)[0] + 1)
        tr = max(trechos, key=len)
        cx, larg = (tr[0] + tr[-1] + 1) / 2.0, len(tr)
        alt = max(5, int(round(larg * 0.46)))
        miolo = _corte_de_madeira(brutos[toco])
        if miolo is None:          # toco cinza (árvore seca): miolo do carvalho
            miolo = _corte_de_madeira(brutos["arvore_toco"])
        topo = escalar(miolo, tam=(larg, alt))
        sobra = alt // 2 + 1
        img = np.zeros((corte + sobra, inteira.shape[1], 4), np.uint8)
        colar(img, base, 0, sobra)
        x0 = int(round(cx - larg / 2.0))
        aro = np.zeros(img.shape[:2], np.uint8)
        cv2.ellipse(aro, (int(cx), sobra), (larg // 2 + 1, alt // 2 + 1), 0, 0, 360, 255, -1)
        img[aro > 0] = (52, 30, 26, 255)           # contorno do corte
        colar(img, topo, x0, sobra - alt // 2)
        raizes = max(np.ptp(np.where(row > 160)[0]) for row in base[..., 3] if (row > 160).any())
        objeto(img, img.shape[0] / 2.0, nome=toco,
               sombra_rx=0.55 * (raizes + 1) / img.shape[1])
        print("   %-22s tronco %2d px de largura" % (toco, larg))


def props(arquivo, nomes, padrao=32, linhas=8):
    rgba = tirar_magenta(folha(arquivo))
    cel = celulas(rgba, 8, linhas)
    brutos = {}
    for i, linha in enumerate(nomes):
        for j, nome in enumerate(linha):
            c = limpar(cel[i][j])
            if c is None:
                print("   vazio:", nome)
                continue
            brutos[nome] = c
            alt = ALTURA.get(nome, padrao)
            larg = 44 if nome.startswith("rocha") else None
            sb = 0.34 if nome.startswith(("arvore", "rocha", "bau", "pedregulho")) else 0.0
            objeto(c, alt, larg, nome=nome, sombra_rx=sb)
    return brutos


def balcao(brutos):
    """O balcão da loja é uma fileira de tiles: corta o móvel em ponta
    esquerda, meio repetível e ponta direita."""
    c = brutos["balcao_inteiro"]
    f = 40 * 2.0 / c.shape[0]
    o = escalar(c, f)
    h, w = o.shape[:2]
    terco = w // 3
    meio = o[:, terco:terco + T] if w - 2 * terco >= T else escalar(o[:, terco:w - terco], tam=(T, h))
    for nome, parte in (("balcao_esq", o[:, :T]), ("balcao", meio), ("balcao_dir", o[:, w - T:])):
        img = np.zeros((max(T, 2 * (h - 32)), T, 4), np.uint8)
        colar(img, parte, 0, img.shape[0] // 2 + 32 - h)
        salvar(img, "mapa/%s.png" % nome)


# ================================================================ CASAS
DECOR = [["cerca_h", "cerca_v", "cerca_quina", "portao", "poste_lampiao", "banco", "poco", "placa"],
         ["barril", "caixote", "pote_barro", "pote_azul", "arbusto", "arbusto_flores", "toco", "tufo"]]


ALT_DECOR = {
    # folha 1
    "poste_lampiao": 64, "poco": 50, "placa": 36, "banco": 26, "barril": 26,
    "caixote": 24, "pote_barro": 22, "pote_azul": 22, "arbusto": 22,
    "arbusto_flores": 18, "toco": 22, "tufo": 14, "cerca_h": 26, "cerca_v": 34,
    "cerca_quina": 28, "portao": 28,
    # folha 2 — horta
    "batatas": 24, "milho": 46, "alface": 22, "tomates": 42, "cebolas": 22,
    "beterrabas": 22, "ervilhas": 44,
    # folha 2 — fazenda e forja
    "fardo_feno": 30, "saco_graos": 28, "ferramentas_horta": 40, "carvao_monte": 20,
    "lingotes": 20, "fole": 24, "tempera": 24, "suporte_martelos": 34,
    # folha 3 — pesca
    "ancora": 30, "boia": 22, "remos": 34, "suporte_varas": 40, "covo": 26,
    "varal_peixes": 38, "caixote_peixes": 26, "cesto_peixes": 26,
    # folha 3 — igreja
    "banco_igreja": 34, "altar": 36, "pulpito": 46, "pia_batismal": 34,
    "castical": 52, "sino": 44, "orgao": 56,
    # prédio solto da folha 3
    "barco_remo": 60,
}
COM_SOMBRA = {"barril", "caixote", "poco", "toco", "fardo_feno", "saco_graos",
              "carvao_monte", "lingotes", "tempera", "covo", "caixote_peixes",
              "cesto_peixes", "altar", "pia_batismal", "orgao", "barco_remo",
              "banco_igreja", "sino", "pulpito"}
# peças que não são objeto em pé, e sim ladrilho de 64x64
LADRILHOS = {"canteiro": True, "vitral": False}   # valor = costura sem emenda


# As folhas 2 e 3 vieram desenhadas maior que a folha 1: a porta sai com
# quase o dobro da altura do personagem. Estes fatores põem as seis casas
# na mesma escala — porta de uma casa comum = altura do jogador.
ESCALA_FACHADA = {"casa_fazenda_fachada": 0.55, "casa_forja_fachada": 0.55,
                  "casa_pesca_fachada": 0.55, "casa_igreja_fachada": 0.62}


def _predios(rgba, nomes, area_min=25000):
    """Recorta os desenhos grandes da METADE DE CIMA da folha, da esquerda
    para a direita, e devolve onde eles terminam (início das decorações)."""
    h = rgba.shape[0]
    a = (rgba[..., 3] > 60).astype(np.uint8)
    n, _, est, _ = cv2.connectedComponentsWithStats(a, 8)
    alto = [i for i in range(1, n)
            if est[i, cv2.CC_STAT_AREA] >= area_min and est[i, cv2.CC_STAT_TOP] < h * 0.55]
    alto.sort(key=lambda i: est[i, cv2.CC_STAT_LEFT])
    if len(alto) != len(nomes):
        print("   ATENÇÃO: achei %d desenhos no topo, esperava %d" % (len(alto), len(nomes)))
    fundo = 0
    for nome, i in zip(nomes, alto):
        x, y, ww, hh = est[i, :4]
        lim = limpar(rgba[y:y + hh, x:x + ww].copy(), 0.02)
        if nome in ALT_DECOR:                     # objeto do mapa, não fachada
            objeto(lim, ALT_DECOR[nome], nome=nome,
                   sombra_rx=0.3 if nome in COM_SOMBRA else 0.0)
        else:
            f = ESCALA_FACHADA.get(nome)
            salvar(escalar(lim, f) if f else lim, "mapa/%s.png" % nome)
        fundo = max(fundo, y + hh)
    return fundo


def _ladrilho(cel, nome):
    """Peça de chão ou de parede: quadrado de 64x64."""
    a = cel[..., 3] > 60
    ys, xs = np.where(a)
    c = cel[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    t = escalar(c, tam=(T, T))
    t[..., 3] = 255
    if LADRILHOS.get(nome):
        t = tornar_continuo(t)
    salvar(t, "mapa/%s.png" % nome)


def _decoracoes(rgba, topo, nomes):
    """Grade 8 x N abaixo dos prédios."""
    cel = celulas(rgba[topo + 4:], 8, len(nomes))
    feitos = 0
    for i, linha in enumerate(nomes):
        for j, nome in enumerate(linha):
            if nome is None:
                continue
            if nome in LADRILHOS:
                _ladrilho(cel[i][j], nome)
                feitos += 1
                continue
            c = limpar(cel[i][j])
            if c is None:
                print("   vazio:", nome)
                continue
            objeto(c, ALT_DECOR[nome], nome=nome if nome != "toco" else "tronco",
                   sombra_rx=0.3 if nome in COM_SOMBRA else 0.0)
            if nome == "toco":
                objeto(c, ALT_DECOR[nome], nome="toco")
            feitos += 1
    return feitos


def casas_folha(arquivo, predios, decor):
    rgba = tirar_magenta(folha(arquivo))
    topo = _predios(rgba, predios)
    return _decoracoes(rgba, topo, decor)


def casas():
    """Folha 1: casa do jogador e loja."""
    return casas_folha("Tilesets/TILESETS CASAS 1.jpeg",
                       ("casa_jogador_fachada", "casa_loja_fachada"), DECOR)


def casas2():
    """Folha 2: fazenda e ferreiro, mais a horta e os props de forja."""
    return casas_folha("Tilesets/TILESETS CASAS 2.jpeg",
                       ("casa_fazenda_fachada", "casa_forja_fachada"), DECOR2)


def casas3():
    """Folha 3: cabana de pesca (com o barco solto no meio) e igreja."""
    return casas_folha("Tilesets/TILESETS CASAS 3.jpeg",
                       ("casa_pesca_fachada", "barco_remo", "casa_igreja_fachada"), DECOR3)


DECOR2 = [["canteiro", "batatas", "milho", "alface", "tomates", "cebolas", "beterrabas", "ervilhas"],
          ["fardo_feno", "saco_graos", "ferramentas_horta", "carvao_monte", "lingotes", "fole", "tempera", "suporte_martelos"]]
DECOR3 = [["ancora", "boia", "remos", "suporte_varas", "covo", "varal_peixes", "caixote_peixes", "cesto_peixes"],
          ["banco_igreja", "altar", "pulpito", "pia_batismal", "castical", "sino", "vitral", "orgao"]]


# ================================================================ CAVERNA
# Folha ENTRADA CAVERNA: 3 entradas no topo + 16 peças (8 colunas x 2 linhas).
# As entradas funcionam como as fachadas de casa: a imagem inteira vai por
# cima do bloco, com a boca alinhada à passagem do mapa.
ENTRADAS = ("entrada_caverna", "entrada_mina", "entrada_masmorra")
# vão da porta = altura do personagem (~100 px no arquivo 2x). Ver CLAUDE.md.
ESCALA_PORTA = 0.34

DECOR_CAVERNA = [
    ["pedregulho_grande", "monte_pedras", "placa_vazia", "tocha_poste",
     "braseiro", "carrinho_minerio", "picareta_caixote", "escada_mao"],
    ["parede_penhasco_tocha", "parede_caverna_tocha", "escuridao",
     "parede_veio_ouro", "parede_veio_ferro", "estalagmites",
     "estalactites", "cristais_azuis"],
]
ALT_CAVERNA = {
    "pedregulho_grande": 36, "monte_pedras": 20, "placa_vazia": 38,
    "tocha_poste": 48, "braseiro": 42, "carrinho_minerio": 36,
    "picareta_caixote": 32, "escada_mao": 58,
    "estalagmites": 34, "cristais_azuis": 28,
}
SOMBRA_CAVERNA = {"pedregulho_grande", "monte_pedras", "braseiro",
                  "carrinho_minerio", "picareta_caixote", "estalagmites",
                  "cristais_azuis"}
# peças que são ladrilho de 64x64; valor = costurar sem emenda
LADRILHO_CAVERNA = {"parede_penhasco_tocha": False, "parede_caverna_tocha": False,
                    "escuridao": True, "parede_veio_ouro": False,
                    "parede_veio_ferro": False, "estalactites": False}


def caverna():
    rgba = tirar_magenta(folha("Tilesets/ENTRADA CAVERNA.jpeg"))
    h = rgba.shape[0]
    a = (rgba[..., 3] > 60).astype(np.uint8)
    n, _, est, _ = cv2.connectedComponentsWithStats(a, 8)
    alto = [i for i in range(1, n)
            if est[i, cv2.CC_STAT_AREA] >= 25000 and est[i, cv2.CC_STAT_TOP] < h * 0.55]
    alto.sort(key=lambda i: est[i, cv2.CC_STAT_LEFT])
    if len(alto) != 3:
        print("   ATENÇÃO: achei %d entradas no topo, esperava 3" % len(alto))
    fundo = 0
    for nome, i in zip(ENTRADAS, alto):
        x, y, ww, hh = est[i, :4]
        lim = limpar(rgba[y:y + hh, x:x + ww].copy(), 0.02)
        salvar(escalar(lim, ESCALA_PORTA), "mapa/%s.png" % nome)
        fundo = max(fundo, y + hh)

    cel = celulas(rgba[fundo + 4:], 8, 2)
    feitos = 0
    for i, linha in enumerate(DECOR_CAVERNA):
        for j, nome in enumerate(linha):
            if nome in LADRILHO_CAVERNA:
                c = cel[i][j]
                al = c[..., 3] > 60
                ys, xs = np.where(al)
                if len(ys) == 0:
                    print("   vazio:", nome)
                    continue
                q = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
                tile = escalar(q, tam=(T, T))
                if nome != "estalactites":
                    tile[..., 3] = 255
                if LADRILHO_CAVERNA[nome]:
                    tile = tornar_continuo(tile)
                salvar(tile, "mapa/%s.png" % nome)
                feitos += 1
                continue
            c = limpar(cel[i][j])
            if c is None:
                print("   vazio:", nome)
                continue
            objeto(c, ALT_CAVERNA[nome], nome=nome,
                   sombra_rx=0.3 if nome in SOMBRA_CAVERNA else 0.0)
            feitos += 1
    arco()          # a entrada da caverna vira só o arco, sem o morro
    return feitos


# ================================================================ ITENS
ITENS = [
    ["adaga_cobre", "espada", "espada_aco", "espada_prata", "cimitarra", "montante", "lamina_runica", "espada_dragao"],
    ["machado_lenhador", "machado_guerra", "maca_ferro", "martelo_guerra", "lanca", "alabarda", "mangual", "picareta"],
    ["arco_curto", "arco_longo", "besta", "flechas", "cajado_madeira", "cajado_cristal", "varinha", "grimorio"],
    ["capacete_couro", "capacete_ferro", "capacete_coroa", "chapeu_mago", "capuz_arqueiro", "elmo_aco", "elmo_cavaleiro", "coroa_real"],
    ["armadura_couro", "armadura_ferro", "manto_viajante", "cota_malha", "couraca_aco", "tunica_mago", "veste_sacerdote", "armadura_dragao"],
    ["escudo_madeira", "escudo_ferro", "escudo_pipa", "escudo_runico", "luvas_couro", "manoplas_ferro", "luvas_mago", "manoplas_aco"],
    ["botas_couro", "botas_ferro", "botas_vento", "botas_aco", "botas_elficas", "capa_viagem", "cinto_couro", "mochila"],
    ["anel_safira", "anel_rubi", "anel_mestre", "anel_esmeralda", "anel_ferro", "amuleto_vida", "amuleto_mana", "colar_presa"],
    ["pocao_vida", "pocao_mana", "pocao_vida_grande", "pocao_mana_grande", "pocao_stamina", "antidoto", "elixir", "pergaminho"],
    ["pao", "peixe_cru", "peixe", "carne_crua", "carne_assada", "maca", "queijo", "ensopado"],
    ["minerio_cobre", "minerio_ferro", "minerio_ouro", "carvao", "madeira", "tabuas", "couro", "tecido"],
    ["barra_cobre", "barra_ferro", "barra_ouro", "cristal", "moeda", "gosma_slime", "seda_aranha", "escama_dragao"],
]


def icone(c, lado=48, margem=3):
    """Cabe no quadrado, centralizado."""
    o = caber(c, lado - 2 * margem, lado - 2 * margem)
    base = np.zeros((lado, lado, 4), np.uint8)
    colar(base, o, (lado - o.shape[1]) // 2, (lado - o.shape[0]) // 2)
    return base


def _dourar(img):
    """Versão 'do Criador': puxa para ouro claro."""
    f = img.astype(np.float32)
    lum = f[..., :3].mean(axis=2, keepdims=True)
    ouro = np.array([255, 214, 120], np.float32)
    f[..., :3] = np.clip(lum / 255.0 * ouro * 1.15, 0, 255)
    return f.astype(np.uint8)


def itens():
    rgba = tirar_magenta(folha("Items/SPRITES ITENS.jpeg"))
    # o Gemini desenhou 13 linhas: a de espadas saiu repetida (2ª linha
    # é uma variação). Ela vira espada_*_2 e as outras seguem a ordem.
    cel = celulas(rgba, 8, 13)
    linhas = [cel[0]] + cel[2:]
    extra = cel[1]
    for j, nome in enumerate(ITENS[0]):
        c = limpar(extra[j], 0.08)
        if c is not None:
            salvar(icone(c), "itens/%s_2.png" % nome)
    n = 0
    for i, linha in enumerate(ITENS):
        for j, nome in enumerate(linha):
            c = limpar(linhas[i][j], 0.08)
            if c is None:
                print("   vazio:", nome)
                continue
            ic = icone(c)
            salvar(ic, "itens/%s.png" % nome)
            if nome == "lamina_runica":
                salvar(_dourar(ic), "itens/espada_dev.png")
            if nome == "couraca_aco":
                salvar(_dourar(ic), "itens/armadura_dev.png")
            n += 1
    return n


# ================================================================ ÍCONES
ICONES = [
    ["menu_mochila", "menu_personagem", "menu_equipamento", "menu_habilidades", "menu_equipe", "menu_mapa", "menu_salvar", "menu_config"],
    ["ic_vida", "ic_mana", "ic_stamina", "at_ataque", "at_defesa", "at_magia", "at_defesa_magica", "at_velocidade"],
    ["hab_attack", "hab_defence", "hab_hitpoints", "hab_magic", "hab_mining", "hab_woodcutting", "hab_cooking", "hab_construction"],
    ["cmd_atacar", "cmd_magia", "cmd_item", "cmd_defender", "cmd_fugir", "cmd_alvo", "trofeu", "caveira"],
    ["cat_tudo", "cat_equipamento", "cat_consumivel", "cat_material", "cat_valioso", "ic_ouro", "ic_moedas", "menu_carregar"],
    ["st_veneno", "st_fogo", "st_gelo", "st_sono", "st_tonto", "st_ataque_mais", "st_defesa_mais", "st_regen"],
    ["ic_amanhecer", "ic_sol", "ic_sol_tarde", "ic_lua", "pin_vermelho", "pin_missao", "pin_casa", "pin_loja"],
    ["exclamacao", "interrogacao", "coracao", "suor", "raiva", "nota", "ic_xp", "estrela_vazia"],
]


def icones():
    rgba = tirar_magenta(folha("UI - HUD/UI ICONES.jpeg"))
    cel = celulas(rgba, 8, 8)
    for i, linha in enumerate(ICONES):
        for j, nome in enumerate(linha):
            c = limpar(cel[i][j], 0.05)
            if c is None:
                print("   vazio:", nome)
                continue
            ic = icone(c, 64, 3)
            salvar(ic, "ui/%s.png" % nome)
            if nome == "caveira":
                salvar(ic, "ui/caveira_branca.png")
                salvar(_dourar(ic), "ui/caveira_dourada.png")


# ================================================================ KIT UI
KIT = [
    ["painel_claro", "painel_escuro", "painel_pequeno", "caixa_dialogo", "balao"],
    ["faixa_creme", "faixa_verde", "faixa_azul", "faixa_vermelha", "placa_nome", "placa_nivel"],
    ["slot", "slot_sel", "slot_tranca", "slot_redondo", "slot_redondo_sel", "slot_mini"],
    ["botao", "botao_hover", "botao_press", "bt_mais", "bt_x", "aba_sel", "aba"],
    ["barra_moldura", "barra_vermelha", "barra_azul", "barra_verde", "barra_dourada", "medalhao"],
    ["moldura_retrato", "moldura_minimapa", "zoom_mais", "zoom_menos", "mostrador_dia", "capsula", "seta", "triangulo"],
]


def kit():
    rgba = tirar_magenta(folha("UI - HUD/UI KIT.jpeg"))
    a = (rgba[..., 3] > 60).astype(np.uint8)
    # faixas horizontais = linhas do kit
    perfil = a.mean(1)
    on = perfil > 0.004
    fx, ini = [], None
    for i, v in enumerate(on):
        if v and ini is None:
            ini = i
        if not v and ini is not None:
            if i - ini > 6:
                fx.append((ini, i))
            ini = None
    # a linha de barras tem várias faixas finas: junta faixas próximas
    juntas = []
    for f in fx:
        if juntas and f[0] - juntas[-1][1] < 14:
            juntas[-1] = (juntas[-1][0], f[1])
        else:
            juntas.append(f)
    info = {}
    print("   kit: %d linhas" % len(juntas))
    for li, (y0, y1) in enumerate(juntas[:len(KIT)]):
        sub = rgba[y0:y1]
        aa = (sub[..., 3] > 60).astype(np.uint8)
        aa = cv2.dilate(aa, np.ones((3, 9), np.uint8))
        n, rot, est, _ = cv2.connectedComponentsWithStats(aa, 8)
        comps = [i for i in range(1, n) if est[i, cv2.CC_STAT_AREA] > 120]
        # linha de barras: peças empilhadas; ordena por linha e depois coluna
        comps.sort(key=lambda i: (est[i, cv2.CC_STAT_TOP] // 40, est[i, cv2.CC_STAT_LEFT])
                   if li == 4 else est[i, cv2.CC_STAT_LEFT])
        nomes = KIT[li]
        if len(comps) != len(nomes):
            print("   kit linha %d: %d peças, esperava %d" % (li, len(comps), len(nomes)))
        for nome, i in zip(nomes, comps):
            x, y, ww, hh = est[i, :4]
            p = sub[y:y + hh, x:x + ww].copy()
            p = limpar(p, 0.02)
            salvar(p, "ui/kit/%s.png" % nome)
            info[nome] = [int(p.shape[1]), int(p.shape[0])]
    if "aba" not in info and "aba_sel" in info:
        # as duas abas vieram grudadas: a da esquerda é a ativa
        from PIL import Image as _I
        cam = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "sprites", "ui", "kit", "aba_sel.png")
        dupla = np.array(_I.open(cam))
        a = dupla[..., 3] > 60
        col = a.mean(0)
        meio = dupla.shape[1] // 2
        vao = int(np.argmin(col[meio - 30:meio + 30]) + meio - 30)
        for nome, parte in (("aba_sel", dupla[:, :vao]), ("aba", dupla[:, vao:])):
            parte = limpar(np.ascontiguousarray(parte), 0.02)
            salvar(parte, "ui/kit/%s.png" % nome)
            info[nome] = [int(parte.shape[1]), int(parte.shape[0])]
    with open(os.path.join(os.path.dirname(__file__), "kit_tamanhos.json"), "w") as f:
        json.dump(info, f, indent=1)
    return info


# ================================================================ VFX
VFX = {
    "VFX/VFX MAGIA.jpeg": ["bola_fogo", "explosao_fogo", "estilhaco_gelo", "congelar",
                           "raio", "esfera_eletrica", "espinhos_terra", "tornado"],
    "VFX/VFX COMBATE.jpeg": ["corte", "garras", "impacto", "critico",
                             "explosao", "fumaca", "poeira", "veneno"],
    "VFX/VFX SUPORTE.jpeg": ["cura", "luz_sagrada", "escudo", "poder",
                             "subir_nivel", "sombra", "circulo_arcano", "teleporte"],
}


def vfx():
    for arq, nomes in VFX.items():
        rgb = folha(arq)
        h, w = rgb.shape[:2]
        cw, ch = w / 6.0, h / 8.0
        for i, nome in enumerate(nomes):
            quadros = []
            for j in range(6):
                x0, y0 = int(j * cw), int(i * ch)
                m = int(cw * 0.04)            # fora a linha da grade
                cel = rgb[y0 + m:int(y0 + ch) - m, x0 + m:int(x0 + cw) - m]
                q = tirar_preto(cel)
                q = escalar(q, tam=(128, 128))
                quadros.append(q)
            tira = np.zeros((128, 128 * 6, 4), np.uint8)
            for j, q in enumerate(quadros):
                tira[:, j * 128:(j + 1) * 128] = q
            salvar(tira, "efeitos/%s.png" % nome)


# ================================================================ FUNDOS
FUNDOS = {
    "Backgrounds e Environment/FUNDO DE BATALHA 1.jpeg": ["fundo_campo", "fundo_campo_noite", "fundo_floresta", "fundo_esgoto"],
    "Backgrounds e Environment/FUNDO DE BATALHA 2.jpeg": ["fundo_mina", "fundo_montanha", "fundo_masmorra", "fundo_covil"],
    "Backgrounds e Environment/FUNDO DE BATALHA 3.jpeg": ["fundo_lago", "fundo_cemiterio", "fundo_neve", "fundo_ruinas"],
}


def fundos():
    for arq, nomes in FUNDOS.items():
        rgb = folha(arq)
        h, w = rgb.shape[:2]
        # acha a linha preta que divide as quatro cenas
        escuro = rgb.max(axis=2) < 40
        col = escuro.mean(0)
        lin = escuro.mean(1)
        cx = int(np.argmax(col[w // 2 - 60:w // 2 + 60]) + w // 2 - 60)
        cy = int(np.argmax(lin[h // 2 - 60:h // 2 + 60]) + h // 2 - 60)
        m = 8
        quad = [(0, 0, cx - m, cy - m), (cx + m, 0, w, cy - m),
                (0, cy + m, cx - m, h), (cx + m, cy + m, w, h)]
        for nome, (x0, y0, x1, y1) in zip(nomes, quad):
            c = rgb[y0 + 4:y1 - 4, x0 + 4:x1 - 4]
            im = Image.fromarray(c).resize((1152, 648), Image.LANCZOS)
            im.save(os.path.join(os.path.dirname(salvar(np.zeros((1, 1, 4), np.uint8), "combate/_t.png")), nome + ".png"))
    os.remove(salvar(np.zeros((1, 1, 4), np.uint8), "combate/_t.png"))
    # tela de título e mapa do reino, para uso futuro
    for arq, nome in (("Backgrounds e Environment/TIRULO.jpeg", "titulo"),
                      ("Backgrounds e Environment/MAPA MUNDI.jpeg", "mapa_reino")):
        im = Image.fromarray(folha(arq)).resize((1152, 648), Image.LANCZOS)
        p = salvar(np.zeros((1, 1, 4), np.uint8), "combate/%s.png" % nome)
        im.save(p)


# ================================================================ RETRATOS
RETRATOS = ["jogador", "npc_soldado", "npc_maga", "npc_curandeira", "npc_arqueiro",
            "npc_mercador", "npc_ferreiro", "npc_aldeao"]
EXPRESSOES = ["neutro", "feliz", "bravo", "ferido"]


def retratos():
    rgba = tirar_magenta(folha("Portraits/RETRATO.jpeg"))
    cel = celulas(rgba, 4, 8)
    for i, nome in enumerate(RETRATOS):
        for j, ex in enumerate(EXPRESSOES):
            c = limpar(cel[i][j], 0.05)
            if c is None:
                print("   vazio:", nome, ex)
                continue
            o = caber(c, 236, 236)
            base = np.zeros((240, 240, 4), np.uint8)
            colar(base, o, (240 - o.shape[1]) // 2, 240 - o.shape[0])
            salvar(base, "retratos/%s_%s.png" % (nome, ex))


if __name__ == "__main__":
    tl = tiles(); print("tiles:", len(tl))
    # as letras da fachada ficam debaixo da imagem da casa: grama
    for n in ("parede_casa", "parede_loja", "janela", "janela_loja"):
        salvar(tl["grama"], "mapa/%s.png" % n)
    print("bordas:", bordas(tl))
    b1 = props("Props/PROPS EXTERNOS.jpeg", EXTERNOS, linhas=10); print("externos:", len(b1))
    tocos(b1)
    b2 = props("Props/PROPS INTERNOS.jpeg", INTERNOS); print("internos:", len(b2))
    balcao(b2)
    print("casas 1:", casas())
    print("casas 2:", casas2())
    print("casas 3:", casas3())
    print("caverna:", caverna())
    print("itens:", itens())
    icones(); print("icones ok")
    print("kit:", len(kit()))
    vfx(); print("vfx ok")
    fundos(); print("fundos ok")
    retratos(); print("retratos ok")
