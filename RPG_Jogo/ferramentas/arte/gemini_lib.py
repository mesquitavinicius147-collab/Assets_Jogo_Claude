"""Biblioteca de recorte das folhas do Gemini.

Todas as folhas ficam em ../../../Assets (repositório Assets_Jogo_Claude).
As folhas vieram em JPEG: o recorte do magenta precisa tolerar a
compressão e limpar a franja rosada da borda.
"""
import os
import numpy as np
import cv2
from PIL import Image

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
ASSETS = os.path.join(RAIZ, "Assets")
SAIDA = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                     "assets", "sprites"))


def folha(rel):
    """Abre uma folha de Assets/ como RGB uint8."""
    return np.array(Image.open(os.path.join(ASSETS, rel)).convert("RGB"))


# ------------------------------------------------------------------ fundo
def mascara_magenta(rgb):
    r, g, b = [rgb[..., i].astype(np.int16) for i in range(3)]
    return (r > 140) & (b > 140) & (g < 125) & (np.abs(r - b) < 100) & \
           (np.minimum(r, b) - g > 70)


def tirar_magenta(rgb):
    """Devolve RGBA: magenta vira transparente; a franja que o JPEG deixa
    na borda some (1º anel) ou escurece até virar contorno (2º anel)."""
    fundo = mascara_magenta(rgb)
    fundo = cv2.morphologyEx(fundo.astype(np.uint8), cv2.MORPH_OPEN,
                             np.ones((2, 2), np.uint8)).astype(bool) | fundo
    k = np.ones((3, 3), np.uint8)
    anel1 = cv2.dilate(fundo.astype(np.uint8), k).astype(bool) & ~fundo
    anel2 = cv2.dilate(fundo.astype(np.uint8), k, iterations=3).astype(bool) & ~fundo & ~anel1
    r, g, b = [rgb[..., i].astype(np.int16) for i in range(3)]
    arroxeado = (np.minimum(r, b) - g > 45) & (np.abs(r - b) < 0.45 * np.maximum(r, b))
    out = np.dstack([rgb, np.full(rgb.shape[:2], 255, np.uint8)]).copy()
    out[fundo, 3] = 0
    out[anel1 & arroxeado, 3] = 0
    esc = anel2 & arroxeado
    out[esc, :3] = (out[esc, :3].astype(np.float32) * 0.35).astype(np.uint8)
    return out


def tirar_preto(rgb, corte=10):
    """VFX: fundo preto vira transparência. O brilho vira alfa e a cor é
    'despré-multiplicada', então misturar por cima dá o mesmo resultado
    que somar luz."""
    f = rgb.astype(np.float32)
    a = f.max(axis=2)
    a = np.clip((a - corte) / (255.0 - corte), 0, 1)
    cor = np.where(a[..., None] > 0.004, f / np.maximum(a[..., None], 1e-3), 0)
    cor = np.clip(cor, 0, 255)
    return np.dstack([cor, a * 255]).astype(np.uint8)


# ------------------------------------------------------------------ grade
def _faixas(perfil, n, minimo):
    """Acha exatamente n faixas ocupadas no perfil. Se não der, None."""
    for lim in (0.004, 0.008, 0.015, 0.03, 0.06, 0.1):
        on = perfil > lim
        fx = []
        ini = None
        for i, v in enumerate(on):
            if v and ini is None:
                ini = i
            if not v and ini is not None:
                if i - ini >= minimo:
                    fx.append((ini, i))
                ini = None
        if ini is not None and len(on) - ini >= minimo:
            fx.append((ini, len(on)))
        if len(fx) == n:
            return fx
    return None


def grade(alfa, cols, linhas, uniforme=False):
    """Limites das células. Usa os vãos reais entre os desenhos quando a
    contagem bate; senão, divisão uniforme."""
    h, w = alfa.shape
    occ = alfa > 0
    fc = None if uniforme else _faixas(occ.mean(0), cols, w // (cols * 4))
    fl = None if uniforme else _faixas(occ.mean(1), linhas, h // (linhas * 4))

    def unif(n, tam):
        return [(round(i * tam / n), round((i + 1) * tam / n)) for i in range(n)]

    def meio(fx, tam):
        # do centro de um vão ao centro do próximo: a célula inteira
        cortes = [0] + [(fx[i][1] + fx[i + 1][0]) // 2 for i in range(len(fx) - 1)] + [tam]
        return [(cortes[i], cortes[i + 1]) for i in range(len(fx))]

    cx = meio(fc, w) if fc else unif(cols, w)
    cy = meio(fl, h) if fl else unif(linhas, h)
    return cx, cy


def celulas(rgba, cols, linhas, uniforme=False):
    cx, cy = grade(rgba[..., 3], cols, linhas, uniforme)
    return [[rgba[y0:y1, x0:x1] for (x0, x1) in cx] for (y0, y1) in cy]


def limpar(cel, frac=0.04):
    """Recorta o desenho da célula: fica só o maior pedaço e os que têm
    tamanho de verdade (tira lasquinha do vizinho)."""
    a = (cel[..., 3] > 60).astype(np.uint8)
    n, rot, est, _ = cv2.connectedComponentsWithStats(a, 8)
    if n <= 1:
        return None
    areas = est[1:, cv2.CC_STAT_AREA]
    maior = areas.max()
    ok = np.zeros(n, bool)
    for i, ar in enumerate(areas, start=1):
        if ar >= maior * frac:
            # descarta pedaço grudado na borda da célula que é pequeno
            x, y, ww, hh = est[i, :4]
            encosta = x == 0 or y == 0 or x + ww >= cel.shape[1] or y + hh >= cel.shape[0]
            if encosta and ar < maior * 0.25:
                continue
            ok[i] = True
    m = ok[rot]
    out = cel.copy()
    out[~m, 3] = 0
    ys, xs = np.where(out[..., 3] > 0)
    if len(xs) == 0:
        return None
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


# ------------------------------------------------------------- escala
def escalar(rgba, fator=None, tam=None):
    """Redimensiona com alfa pré-multiplicado (sem halo escuro)."""
    im = Image.fromarray(rgba, "RGBA").convert("RGBa")
    if tam is None:
        tam = (max(1, round(rgba.shape[1] * fator)), max(1, round(rgba.shape[0] * fator)))
    im = im.resize(tam, Image.LANCZOS).convert("RGBA")
    out = np.array(im)
    out[out[..., 3] < 24, 3] = 0
    return out


def caber(rgba, w, h):
    """Cabe dentro de w x h mantendo a proporção."""
    f = min(w / rgba.shape[1], h / rgba.shape[0])
    return escalar(rgba, f)


def colar(base, img, x, y):
    """Cola img (RGBA) em base (RGBA) com alfa, aceitando sair da borda."""
    h, w = img.shape[:2]
    H, W = base.shape[:2]
    x0, y0 = max(0, x), max(0, y)
    x1, y1 = min(W, x + w), min(H, y + h)
    if x1 <= x0 or y1 <= y0:
        return
    sub = img[y0 - y:y1 - y, x0 - x:x1 - x].astype(np.float32)
    dst = base[y0:y1, x0:x1].astype(np.float32)
    a = sub[..., 3:4] / 255.0
    da = dst[..., 3:4] / 255.0
    oa = a + da * (1 - a)
    cor = (sub[..., :3] * a + dst[..., :3] * da * (1 - a)) / np.maximum(oa, 1e-4)
    base[y0:y1, x0:x1] = np.dstack([cor, oa * 255]).astype(np.uint8)


def salvar(rgba, rel):
    caminho = os.path.join(SAIDA, rel)
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    Image.fromarray(rgba, "RGBA").save(caminho)
    return caminho


def sombra(w, h, cx, cy, rx, ry, alfa=95):
    s = np.zeros((h, w, 4), np.uint8)
    m = np.zeros((h, w), np.uint8)
    cv2.ellipse(m, (int(cx), int(cy)), (int(rx), int(ry)), 0, 0, 360, 255, -1, cv2.LINE_AA)
    m = cv2.GaussianBlur(m, (0, 0), 1.2)
    s[..., 0] = 14; s[..., 1] = 10; s[..., 2] = 20
    s[..., 3] = (m.astype(np.float32) * alfa / 255).astype(np.uint8)
    return s


def _caminho(erro):
    """Caminho de menor diferença, de cima a baixo (programação dinâmica)."""
    h, w = erro.shape
    acc = erro.copy()
    for y in range(1, h):
        ant = acc[y - 1]
        esq = np.r_[np.inf, ant[:-1]]
        dire = np.r_[ant[1:], np.inf]
        acc[y] += np.minimum(np.minimum(esq, ant), dire)
    cam = np.zeros(h, int)
    cam[-1] = int(np.argmin(acc[-1]))
    for y in range(h - 2, -1, -1):
        a = max(0, cam[y + 1] - 1)
        cam[y] = a + int(np.argmin(acc[y, a:cam[y + 1] + 2]))
    return cam


def tornar_continuo_corte(rgba, faixa=0.34):
    """Tile sem emenda para pedrinhas: em vez de misturar (que borra e
    deixa "fantasma"), corta por entre as pedras. Um eixo por vez."""
    out = rgba.astype(np.float32)
    for eixo in (1, 0):
        img = out if eixo == 1 else out.swapaxes(0, 1)
        h, w = img.shape[:2]
        rol = np.roll(img, w // 2, 1)          # bordas contínuas, emenda no meio
        erro = ((img - rol)[..., :3] ** 2).sum(-1)
        n = int(w * faixa)
        e = _caminho(erro[:, :n])              # entra o original
        d = w - n + _caminho(erro[:, w - n:])  # volta para o deslocado
        x = np.arange(w)[None, :]
        m = ((x >= e[:, None]) & (x < d[:, None])).astype(np.float32)[..., None]
        res = img * m + rol * (1 - m)
        out = res if eixo == 1 else res.swapaxes(0, 1)
    return out.astype(np.uint8)


def tornar_continuo(rgba, borda=0.30):
    """Tile sem emenda: mistura a imagem com ela mesma deslocada meia
    volta. O centro fica o original; as bordas vêm do centro do deslocado,
    que é contínuo dos dois lados."""
    h, w = rgba.shape[:2]
    rol = np.roll(np.roll(rgba, h // 2, 0), w // 2, 1).astype(np.float32)
    y = np.abs(np.linspace(-1, 1, h))[:, None]
    x = np.abs(np.linspace(-1, 1, w))[None, :]
    d = np.maximum(x, y)
    m = np.clip((1.0 - d) / borda, 0, 1)[..., None]
    out = rgba.astype(np.float32) * m + rol * (1 - m)
    return out.astype(np.uint8)
