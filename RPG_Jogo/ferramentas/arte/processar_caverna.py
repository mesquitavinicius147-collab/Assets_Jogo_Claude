# -*- coding: utf-8 -*-
"""Arte da Caverna 1, recortada de Assets/Tilesets/CAVERNA.jpeg (folha 6x6) e
ENTRADA_BOSS_CAVERNA1.jpeg. TODA pedra passa pela mesma rampa de cor, tirada
das pedras da montanha (mapa/monte_pedras_atlas.png).
Rodar:  python3 -I processar_caverna.py"""
import os, sys, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw
import cv2
from gemini_lib import folha, tirar_magenta, tornar_continuo_corte, SAIDA

M = os.path.join(SAIDA, "mapa")
rnd = np.random.default_rng(22)


def abrir(n):
    return Image.open(os.path.join(M, n + ".png")).convert("RGBA")


def salvar(im, n):
    im.save(os.path.join(M, n + ".png"))


# ------------------------------------------------------------------ a rampa
def _rampa():
    a = np.array(abrir("monte_pedras_atlas"))
    c = a[a[..., 3] > 200][:, :3].astype(float)
    l = c @ [.299, .587, .114]
    xs, ys = [0.0], [np.array((22, 19, 26.0))]
    for q in (3, 10, 25, 40, 50, 60, 75, 90, 98):
        v = np.percentile(l, q)
        xs.append(v)
        ys.append(c[np.abs(l - v) < 3].mean(0))
    xs.append(255.0)
    ys.append(np.array((214, 204, 180.0)))
    return np.array(xs), np.array(ys)


RX, RY = _rampa()


def cor(l):
    """Luminância -> cor da pedra do jogo."""
    return np.stack([np.interp(l, RX, RY[:, k]) for k in range(3)], -1).astype(np.uint8)


def pedra_cor(l):
    return tuple(int(v) for v in cor(float(l))) + (255,)


def recolorir(im, manter=None, ganho=1.0):
    """Passa a parte de pedra para a rampa; `manter` marca o que não muda."""
    a = np.array(im.convert("RGBA"))
    l = a[..., :3].astype(float) @ (0.299, 0.587, 0.114)
    novo = cor(l * ganho)
    if manter is not None:
        novo[manter] = a[..., :3][manter]
    a[..., :3] = novo
    return Image.fromarray(a, "RGBA")


def hsv(im):
    return np.array(im.convert("RGB").convert("HSV")).astype(int)


# ----------------------------------------------------------------- a folha
_F = None
COL = [47, 359, 672, 985, 1298, 1610]                 # medidas numa vista de 1932 px
LIN = [(47, 322), (359, 634), (671, 948), (984, 1258), (1297, 1572), (1600, 1885)]


def cela(l, c, borda=0):
    """Célula (linha, coluna) da folha, a partir de 0, já sem o magenta."""
    global _F
    if _F is None:
        _F = tirar_magenta(folha("Tilesets/CAVERNA.jpeg"))
    k = _F.shape[1] / 1932.0
    y0, y1 = LIN[l]
    a = _F[round(y0 * k) + borda:round(y1 * k) - borda,
           round(COL[c] * k) + borda:round((COL[c] + 276) * k) - borda]
    return Image.fromarray(a, "RGBA")


def justo(im):
    return im.crop(Image.fromarray((np.array(im)[..., 3] > 60).astype(np.uint8) * 255).getbbox())


def duro(im):
    a = np.array(im)
    a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    return Image.fromarray(a, "RGBA")


def tom(im, alvo):
    """Pedra na rampa do jogo, com a claridade média pedida."""
    a = np.array(im.convert("RGBA"))
    media = (a[..., :3][a[..., 3] > 200].astype(float) @ (0.299, 0.587, 0.114)).mean()
    return recolorir(im, ganho=alvo / media)


def emendado(im, lado):
    a = np.array(im.resize((lado, lado), Image.LANCZOS))
    return Image.fromarray(tornar_continuo_corte(a), "RGBA")


# --------------------------------------------------------------------- chãos
def grande(celas, alvo, lado, nome):
    """Textura 512 x 512 (8 x 8 blocos). A primeira célula é a base; as outras
    entram só no miolo de alguns quadrados, então não aparece emenda."""
    base = emendado(cela(0, celas[0], 6), lado)
    n = 512 // lado
    tela = Image.new("RGBA", (512, 512))
    yy, xx = np.mgrid[0:lado, 0:lado]
    d = np.hypot(xx - lado / 2, yy - lado / 2)
    mascara = Image.fromarray((np.clip((lado * 0.40 - d) / (lado * 0.08), 0, 1) * 255).astype(np.uint8))
    for j in range(n):
        for i in range(n):
            t = base.copy()
            if len(celas) > 1 and rnd.random() < 0.3:
                v = cela(0, celas[1 + int(rnd.integers(len(celas) - 1))], 6).resize((lado, lado), Image.LANCZOS)
                t.paste(v, (0, 0), mascara)
            tela.paste(t, (i * lado, j * lado))
    tela = tom(tela, alvo)
    salvar(tela, nome + "_grande")
    salvar(tela.crop((0, 0, 64, 64)), nome)


def chaos():
    grande([0, 1, 2], 80, 128, "cav_chao")
    grande([3], 92, 128, "cav_camara")
    # plataforma: só o miolo da célula, sem a moldura
    miolo = cela(0, 4).crop((34, 34, 256, 256))
    a = emendado(miolo, 128)
    tela = Image.new("RGBA", (512, 512))
    for j in range(4):
        for i in range(4):
            tela.paste(a, (i * 128, j * 128))
    tela = tom(tela, 100)
    salvar(tela, "cav_plataforma_grande")
    salvar(tela.crop((0, 0, 64, 64)), "cav_plataforma")


def escada():
    """Degraus de pedra que sobem para o norte, no tom da sala."""
    im = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(im)
    for i, y in enumerate((0, 16, 32, 48)):
        d.rectangle([0, y, 63, y + 9], fill=pedra_cor(116))
        d.line([0, y, 63, y], fill=pedra_cor(146), width=2)
        d.rectangle([0, y + 10, 63, y + 15], fill=pedra_cor(74))
        x = 20 if i % 2 else 44
        d.line([x, y + 2, x, y + 9], fill=pedra_cor(82), width=2)
    salvar(im, "cav_escada")


def camara():
    # alvenaria: repete na horizontal
    a = cela(4, 0, 6).resize((192, 192), Image.LANCZOS)
    a = Image.fromarray(tornar_continuo_corte(np.array(a)), "RGBA")
    tela = Image.new("RGBA", (384, 192))
    tela.paste(a, (0, 0)); tela.paste(a, (192, 0))
    a = np.array(tom(tela.resize((256, 192), Image.LANCZOS), 90)).astype(float)
    a[..., :3] *= np.linspace(1.08, 0.66, 192)[:, None, None]      # sombra no pé
    salvar(Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA"), "cav_alvenaria")
    # moldura: uma pedra do coroamento
    c = justo(cela(4, 1))
    salvar(tom(c.crop((54, 0, 108, 50)).resize((36, 34), Image.LANCZOS), 124), "cav_moldura")
    borda = justo(cela(4, 2))
    salvar(duro(tom(borda.resize((128, 80), Image.LANCZOS), 108).crop((0, 16, 64, 80))), "cav_degrau_borda")
    pilar = justo(cela(4, 3))
    salvar(duro(tom(pilar.resize((round(pilar.width * 112 / pilar.height), 112), Image.LANCZOS), 104)), "cav_bloco")


# ------------------------------------------------------------------ trilhos
def _alargar(a, tipo, k=1.4):
    """O trilho da folha é estreito: alarga sem mexer onde ele toca a beirada."""
    n = 64
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32) + 0.5

    def eixo(v):        # piecewise: o miolo cresce k vezes, as pontas encolhem
        h = 14.0
        dv = v - 32
        fora = h + (np.abs(dv) - h * k) * (32 - h) / (32 - h * k)
        return 32 + np.sign(dv) * np.where(np.abs(dv) <= h * k, np.abs(dv) / k, fora)
    if tipo == "h":
        mx, my = xx, eixo(yy)
    elif tipo == "v":
        mx, my = eixo(xx), yy
    elif tipo == "x":
        mx, my = eixo(xx), eixo(yy)
    else:               # curva em volta de um canto
        cx, cy = tipo
        r = np.hypot(xx - cx, yy - cy)
        novo = eixo(r) / np.maximum(r, 1e-3)
        mx, my = cx + (xx - cx) * novo, cy + (yy - cy) * novo
    return cv2.remap(a, mx - 0.5, my - 0.5, cv2.INTER_NEAREST, borderMode=cv2.BORDER_CONSTANT)


def trilhos():
    """16 peças, pela máscara dos vizinhos: N=1 L=2 S=4 O=8."""
    def p(l, c, tipo):
        a = np.array(duro(cela(l, c).resize((64, 64), Image.LANCZOS)))
        return Image.fromarray(_alargar(a, tipo), "RGBA")
    pecas = {10: p(1, 0, "h"), 5: p(1, 1, "v"),
             3: p(1, 2, (64, 0)), 12: p(1, 3, (0, 64)), 6: p(1, 4, (64, 64)), 9: p(1, 5, (0, 0)),
             15: p(2, 0, "x")}
    giro = Image.Transpose
    desvio = pecas[5].copy()                             # o ramal que desce...
    desvio.paste((0, 0, 0, 0), (0, 0, 64, 46))
    desvio.alpha_composite(pecas[10])                    # ...encosta na linha
    pecas[14] = desvio
    pecas[13] = desvio.transpose(giro.ROTATE_270)        # sem a direita
    pecas[11] = desvio.transpose(giro.ROTATE_180)        # sem baixo
    pecas[7] = desvio.transpose(giro.ROTATE_90)          # sem a esquerda
    pecas[8] = pecas[2] = pecas[0] = pecas[10]           # sem batente
    pecas[4] = pecas[1] = pecas[5]
    for m, im in pecas.items():
        salvar(im, "cav_trilho_%d" % m)
    salvar(pecas[10], "cav_trilho")


# ------------------------------------------------------- água e a cachoeira
def agua():
    a = emendado(cela(3, 1, 6), 128).crop((0, 0, 64, 64))
    salvar(a, "cav_agua")
    salvar(Image.fromarray(np.roll(np.array(a), (6, 11), (0, 1)), "RGBA"), "cav_agua2")


def cascata():
    """Só a água (3 blocos x 8,5): as paredes são as da própria caverna."""
    W, H = 192, 544
    def agua_de(c):
        return cela(3, c, 4).resize((320, 320), Image.LANCZOS).crop((64, 0, 256, 320))
    meio, pe = agua_de(3), agua_de(4)
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    borda = 7 + 5 * np.sin(yy / 23.0) + 3 * np.sin(yy / 9.0 + 2)
    for q in range(2):
        tela = meio.resize((W, H - 96), Image.LANCZOS)
        a = np.array(tela)
        if q:
            a = np.roll(a, 14, 0)
        fundo = Image.new("RGBA", (W, H))
        fundo.paste(Image.fromarray(a, "RGBA"), (0, 0))
        espuma = pe.crop((0, 140, 192, 320))
        m = np.hypot((np.mgrid[0:180, 0:192][1] - 96) / 96.0, (np.mgrid[0:180, 0:192][0] - 110) / 80.0)
        e = np.array(espuma)
        e[..., 3] = (np.clip((1.1 - m) / 0.35, 0, 1) * 255).astype(np.uint8)
        fundo.alpha_composite(Image.fromarray(e, "RGBA"), (0, H - 180))
        a = np.array(fundo)
        lados = ((xx < borda) | (xx > W - borda[::-1, :])) & (yy < H - 100)
        a[lados, 3] = 0
        # embaixo a água some no rio: nada de recorte quadrado
        claro = np.clip((a[..., :3] @ np.array([0.299, 0.587, 0.114]) - 80) / 50.0, 0, 1)
        some = np.clip((yy - (H - 175)) / 60.0, 0, 1)
        redondo = np.clip((1.0 - np.hypot((xx - W / 2) / (W * .52), (yy - (H - 75)) / 80.0)) / 0.3, 0, 1)
        k = (1 - some) + some * claro * redondo
        a[..., 3] = (a[..., 3] * k).astype(np.uint8)
        salvar(Image.fromarray(a, "RGBA"), "cav_cascata%d" % q)
    salvar(abrir("cav_cascata0").crop((64, 128, 128, 192)), "cav_cascata")


def pedras_do_monte():
    """As mesmas pedras das paredes (atlas da montanha)."""
    texto = open(os.path.join(os.path.dirname(__file__), "..", "..", "scripts", "montanha_pedras.gd")).read()
    a = abrir("monte_pedras_atlas")
    saida = []
    for linha in texto.splitlines():
        if linha.startswith("const FACE"):
            for v in re.findall(r"Rect2\((\d+), (\d+), (\d+), (\d+)\)", linha):
                x, y, w, h = map(int, v)
                saida.append(a.crop((x, y, x + w, y + h)))
    return saida


def boca_da_cascata():
    """Monte de pedras por cima do começo da queda."""
    pedras = pedras_do_monte()
    tela = Image.new("RGBA", (320, 200))
    r = np.random.default_rng(7)
    pontos = [(x, y) for y in (10, 40, 70) for x in range(20, 290, 26)]
    pontos += [(x, 100) for x in (20, 46, 72, 238, 264, 290)] + [(x, 126) for x in (30, 62, 262, 286)]
    pontos += [(x, 92) for x in (110, 150, 196)]
    for x, y in sorted(pontos, key=lambda p: p[1]):
        p = pedras[int(r.integers(len(pedras)))]
        k = 1.0 + r.random() * 0.5
        p = p.resize((round(p.width * k), round(p.height * k)), Image.NEAREST)
        tela.alpha_composite(p, (max(0, int(x + r.integers(-6, 7) - p.width // 2 + 8)), int(y + r.integers(-5, 6))))
    salvar(tela, "cav_cascata_pedras")


# ------------------------------------------------------------ peças soltas
def peca(l, c, alt, nome, W=None, H=None, pe=None, pedra=0):
    """Objeto em pé: `alt` = altura do desenho em px do arquivo 2x."""
    im = justo(cela(l, c))
    im = duro(im.resize((round(im.width * alt / im.height), alt), Image.LANCZOS))
    if pedra:
        im = tom(im, pedra)
    W = W or max(64, im.width + 4)
    H = H or max(64, alt + 8)
    tela = Image.new("RGBA", (W + W % 2, H + H % 2))
    y = (tela.height // 2 + 30 if pe is None else pe) - alt
    tela.alpha_composite(im, ((tela.width - im.width) // 2, max(0, y)))
    salvar(tela, nome)


def soltas():
    for i, m in enumerate(("cobre", "ferro", "ouro")):
        peca(2, 3 + i, 72, "carrinho_%s_cav" % m, H=112, pe=56 + 17)
    peca(5, 0, 54, "tocha_caverna", H=160, pe=68)
    peca(4, 4, 62, "braseiro_cav", H=96, pe=78)
    peca(4, 5, 46, "ossos_cav")
    peca(5, 1, 78, "caixotes_cav")
    peca(5, 2, 52, "bau_cav")
    peca(5, 3, 70, "picareta_caixote_cav")
    peca(5, 4, 74, "estalagmites_cav", pedra=108)
    peca(5, 5, 58, "pedregulho_cav", pedra=106)


def rochas():
    """Pedra no tom da caverna e o veio bem visível. As três rochas têm o
    mesmo desenho: o veio do ouro serve de molde para o cobre e o ferro."""
    ouro = np.array(abrir("rocha_ouro"))
    h = hsv(Image.fromarray(ouro, "RGBA"))
    veio = (h[..., 0] > 14) & (h[..., 0] < 45) & (h[..., 1] > 130) & (ouro[..., 3] > 0)
    brilho = (ouro[..., :3] @ np.array([0.299, 0.587, 0.114]))[veio] / 255.0
    base = np.array(recolorir(abrir("rocha_ferro"), ganho=0.98))
    for nome, escuro, claro in (("cobre", (130, 48, 28), (255, 160, 96)),
                                ("ferro", (44, 82, 128), (150, 208, 250)),
                                ("ouro", None, None)):
        a = base.copy()
        if escuro is None:
            a[veio] = ouro[veio]
        else:
            k = np.clip((brilho - 0.35) / 0.5, 0, 1)[:, None]
            a[..., :3][veio] = (np.array(escuro) * (1 - k) + np.array(claro) * k).astype(np.uint8)
        salvar(Image.fromarray(a, "RGBA"), "rocha_%s_cav" % nome)
    for nome in ("rocha_vazia", "rocha_ferro_vazia", "pedrinhas"):
        salvar(recolorir(abrir(nome), None, 0.98), nome + "_cav")


# ------------------------------------------------- a porta da sala do chefe
PORTA = [(845, 618), (1033, 618), (1033, 655), (1165, 680), (1245, 750), (1305, 850),
         (1325, 985), (1350, 990), (1350, 1085), (1340, 1095), (1340, 1385), (1368, 1395),
         (1368, 1495), (1270, 1505), (1270, 1532), (610, 1532), (610, 1505), (530, 1495),
         (530, 1395), (550, 1385), (545, 1085), (530, 1075), (530, 990), (555, 985),
         (562, 880), (600, 810), (690, 715), (775, 665), (845, 655)]


def porta_chefe():
    """Só o arco com a porta (as pedras em volta são as da própria parede),
    como o arco da Vila1. Uma tocha de cada lado."""
    a = tirar_magenta(folha("Tilesets/ENTRADA_BOSS_CAVERNA1.jpeg"))
    k = a.shape[1] / 1932.0
    m = np.zeros(a.shape[:2], np.uint8)
    cv2.fillPoly(m, [(np.array(PORTA) * k).astype(np.int32)], 255)
    a[..., 3] = np.minimum(a[..., 3], m)
    im = justo(Image.fromarray(a, "RGBA"))
    im = duro(im.resize((round(im.width * 150 / im.height), 150), Image.LANCZOS))
    h = hsv(im)
    pedra = (h[..., 1] < 95) | ((h[..., 0] > 30) & (h[..., 0] < 100))    # cinzas e o musgo
    b = np.array(im)
    novo = np.array(recolorir(im, ganho=1.0))
    b[pedra] = novo[pedra]
    arco = Image.fromarray(b, "RGBA")

    tocha = justo(abrir("tocha_caverna"))
    tw, th = tocha.size
    W, H = arco.width + 2 * (tw + 26), 186
    tela = Image.new("RGBA", (W, H))
    pedras = pedras_do_monte()
    r = np.random.default_rng(3)
    cx, raio = W / 2, arco.width / 2
    pontos = [(cx - raio - 2, y) for y in range(170, 96, -18)] + [(cx + raio + 2, y) for y in range(170, 96, -18)]
    pontos += [(cx + (raio + 4) * np.cos(t), 110 - (raio + 10) * np.sin(t)) for t in np.linspace(0, np.pi, 11)]
    for x, y in pontos:
        p = pedras[int(r.integers(len(pedras)))]
        tela.alpha_composite(p, (int(x - p.width / 2), int(max(0, y - p.height / 2))))
    tela.alpha_composite(arco, ((W - arco.width) // 2, H - arco.height))
    ytocha = H - th - 58
    for x in (4, W - tw - 4):
        tela.alpha_composite(tocha, (x, ytocha))
    salvar(tela, "entrada_chefe")
    print("tochas da porta: x=+-%.1f y=%.1f" % ((W / 2 - 4 - tw / 2) / 2, (ytocha - H / 2) / 2 + 4))


# --------------------------------------------------------- a ponte de pedra
def ponte():
    """Ponte de pedra cinza (Assets/Tilesets/pontes_horizontais.png), no tom
    da caverna, com o trilho por cima. 11 blocos de comprimento."""
    src = tirar_magenta(folha("Tilesets/pontes_horizontais.png"))[720:1300]
    im = Image.fromarray(src, "RGBA")
    im = im.crop(im.getbbox())
    im = tom(im, 92)
    w, h = im.size
    meio = im.crop((int(w * .08), 0, int(w * .92), h))
    W = 704                                  # 11 blocos
    esc = 0.30
    faixas = {"tras": (0, .245), "piso": (.245, .665), "frente": (.665, 1.0)}
    alt = {"tras": 40, "piso": 96, "frente": 62}
    fundo = Image.new("RGBA", (W, 280))
    frente = Image.new("RGBA", (W, 280))
    y = 140 - 48 - alt["tras"]
    for nome, (a, b) in faixas.items():
        def tira(src_):
            return src_.crop((0, int(h * a), src_.width, int(h * b)))
        compr = int(w * esc)
        cheio = tira(im).resize((compr, alt[nome]), Image.LANCZOS)
        miolo = tira(meio).resize((int(meio.width * esc), alt[nome]), Image.LANCZOS)
        linha = Image.new("RGBA", (W, alt[nome]))
        x = 40
        while x < W - 40:
            linha.paste(miolo, (x, 0))
            x += miolo.width
        linha.paste((0, 0, 0, 0), (W - 48, 0, W, alt[nome]))
        linha.paste((0, 0, 0, 0), (0, 0, 48, alt[nome]))
        ponta = 48
        linha.paste(cheio.crop((0, 0, ponta, alt[nome])), (0, 0))
        linha.paste(cheio.crop((compr - ponta, 0, compr, alt[nome])), (W - ponta, 0))
        (frente if nome == "frente" else fundo).paste(linha, (0, y))
        y += alt[nome]
    # o tabuleiro é o próprio chão da caverna
    piso = np.array(abrir("cav_chao_grande")).astype(float)
    piso[..., :3] *= 1.08
    piso = Image.fromarray(piso.clip(0, 255).astype(np.uint8), "RGBA")
    ytab = 140 - 48
    for x in range(48, W - 48, 512):
        larg = min(512, W - 48 - x)
        fundo.paste(piso.crop((0, 40, larg, 40 + alt["piso"])), (x, ytab))
    tr = abrir("cav_trilho_10")
    for x in range(0, W, 64):
        fundo.alpha_composite(tr, (x, 140 - 32))
    for im_ in (fundo, frente):
        a = np.array(im_)
        a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
        im_.paste(Image.fromarray(a, "RGBA"))
    salvar(fundo, "ponte_pedra_fundo")
    salvar(frente, "ponte_pedra_frente")
    inteiro = fundo.copy()
    inteiro.alpha_composite(frente)
    salvar(inteiro, "ponte_pedra")


def decoracao():
    # pilar maior
    pilar = justo(cela(4, 3))
    salvar(duro(tom(pilar.resize((round(pilar.width * 150 / pilar.height), 150), Image.LANCZOS), 106)), "pilar_grande_cav")
    # bandeira com o dragão da porta
    a = folha("Tilesets/ENTRADA_BOSS_CAVERNA1.jpeg")
    k = a.shape[1] / 1932.0
    rec = a[int(935 * k):int(1290 * k), int(815 * k):int(1095 * k)]
    h = hsv(Image.fromarray(rec))
    simbolo = (h[..., 2] > 140) & ((h[..., 0] < 30) | (h[..., 0] > 240))
    s = np.dstack([rec, np.where(simbolo, 255, 0).astype(np.uint8)])
    s = duro(Image.fromarray(s, "RGBA").resize((40, 50), Image.LANCZOS))
    b = Image.new("RGBA", (56, 112))
    d = ImageDraw.Draw(b)
    d.polygon([(6, 8), (49, 8), (49, 98), (38, 88), (28, 108), (17, 88), (6, 98)], fill=(112, 30, 34, 255), outline=(46, 14, 20, 255))
    d.line([10, 12, 10, 90], fill=(196, 150, 70, 255), width=2)
    d.line([45, 12, 45, 90], fill=(196, 150, 70, 255), width=2)
    b.alpha_composite(s, (8, 24))
    d.rectangle([1, 3, 54, 9], fill=(92, 60, 38, 255), outline=(40, 24, 18, 255))
    salvar(b, "bandeira_dragao")
    # teia de aranha (canto de cima, esquerda e direita)
    t = Image.new("RGBA", (96, 96))
    d = ImageDraw.Draw(t)
    fio = (206, 204, 196, 130)
    angs = np.linspace(0, np.pi / 2, 6)
    for g in angs:
        d.line([2, 2, 2 + 90 * np.cos(g), 2 + 90 * np.sin(g)], fill=fio)
    for r_ in (20, 36, 52, 70):
        pts = [(2 + r_ * np.cos(g), 2 + r_ * np.sin(g)) for g in angs]
        for p0, p1 in zip(pts, pts[1:]):
            m = ((p0[0] + p1[0]) / 2 * 0.93, (p0[1] + p1[1]) / 2 * 0.93)
            d.line([p0, m, p1], fill=fio)
    salvar(t, "teia_e")
    salvar(t.transpose(Image.Transpose.FLIP_LEFT_RIGHT), "teia_d")
    # montinho de minério de ouro: o topo do carrinho
    ouro = justo(cela(2, 5))
    topo = np.array(ouro.crop((0, 0, ouro.width, int(ouro.height * 0.42))).resize((60, 34), Image.LANCZOS))
    hh = hsv(Image.fromarray(topo, "RGBA"))
    topo[~((hh[..., 0] > 12) & (hh[..., 0] < 50) & (hh[..., 1] > 110)), 3] = 0
    p = Image.new("RGBA", (64, 64))
    p.alpha_composite(duro(Image.fromarray(topo, "RGBA")), (2, 24))
    salvar(p, "ouro_pilha")
    # altar antigo: laje de pedra sobre dois apoios, com marcas de sacrifício
    alv = abrir("cav_alvenaria")
    al = Image.new("RGBA", (176, 112))
    d = ImageDraw.Draw(al)
    d.ellipse([4, 88, 172, 110], fill=(20, 18, 26, 110))
    al.alpha_composite(tom(alv.crop((0, 0, 132, 40)), 92), (22, 58))
    for x in (14, 130):
        al.alpha_composite(tom(alv.crop((0, 40, 32, 92)), 100), (x, 50))
    d.rectangle([4, 24, 171, 60], fill=pedra_cor(128), outline=pedra_cor(40), width=2)
    d.rectangle([4, 60, 171, 70], fill=pedra_cor(88), outline=pedra_cor(40), width=2)
    for x in (46, 92, 134):
        d.line([x, 26, x, 58], fill=pedra_cor(96))
    d.ellipse([66, 30, 112, 52], fill=(92, 34, 34, 210))
    d.line([108, 44, 116, 68], fill=(92, 34, 34, 220), width=3)
    for x in range(12, 170, 14):
        d.line([x, 63, x + 5, 67, x + 10, 63], fill=pedra_cor(150))
    cranio = justo(cela(4, 5))
    cranio = duro(cranio.crop((cranio.width // 2, 0, cranio.width, int(cranio.height * .75))).resize((30, 30), Image.LANCZOS))
    al.alpha_composite(cranio, (24, 14))
    al.alpha_composite(cranio.transpose(Image.Transpose.FLIP_LEFT_RIGHT), (124, 14))
    salvar(al, "altar_cav")
    # correntes provisórias do dragão: argolas no chão e elos até o corpo
    c = Image.new("RGBA", (256, 128))
    d = ImageDraw.Draw(c)
    for ax, ay, bx, by in ((16, 30, 100, 76), (240, 30, 156, 76), (30, 110, 104, 96), (226, 110, 152, 96)):
        d.ellipse([ax - 9, ay - 9, ax + 9, ay + 9], outline=(52, 50, 58, 255), width=5)
        n = int(np.hypot(bx - ax, by - ay) // 9)
        for i in range(1, n + 1):
            x, y = ax + (bx - ax) * i / n, ay + (by - ay) * i / n
            d.ellipse([x - 6, y - 4, x + 6, y + 4] if i % 2 else [x - 3, y - 3, x + 3, y + 3],
                      outline=(150, 150, 158, 255), width=2)
    salvar(c, "correntes_cav")


if __name__ == "__main__":
    chaos(); escada(); camara(); trilhos(); agua(); cascata(); boca_da_cascata()
    soltas(); rochas(); ponte(); porta_chefe(); decoracao()
    print("caverna: ok")
    import processar_sala
    processar_sala.tudo()      # sala do chefe e dragão (folhas novas do Gemini)
