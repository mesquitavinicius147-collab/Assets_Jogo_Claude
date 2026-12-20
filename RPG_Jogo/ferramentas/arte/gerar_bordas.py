"""Transições de terreno: cada terreno ganha 8 peças de borda (4 lados e
4 quinas) feitas da própria textura, recortadas com um limite irregular.
Assim grama invade terra, terra invade pedra e grama invade a água, em vez
de dois tiles se encostarem com um corte reto."""
import sys, os
sys.path.insert(0, "/home/claude/arte")
from PIL import Image
import numpy as np

DEST = "/home/claude/rpg_projeto/assets/sprites/mapa"
T = 32
rng = np.random.default_rng(17)

def ruido(n=T, oitavas=(4, 8, 16)):
    """Ruído suave, para o limite não sair reto nem serrilhado igual."""
    acc = np.zeros((n, n), dtype=np.float32)
    peso = 0.0
    for o in oitavas:
        g = rng.random((o + 1, o + 1)).astype(np.float32)
        img = Image.fromarray((g * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)
        acc += np.asarray(img, dtype=np.float32) / 255.0 * (1.0 / o)
        peso += 1.0 / o
    acc /= peso
    return (acc - acc.min()) / max(1e-6, float(acc.max() - acc.min()))

def mascara_lado(prof=13.0):
    """Opaca na beirada de cima, some perto do meio, com limite irregular."""
    y = np.arange(T, dtype=np.float32)[:, None].repeat(T, 1)
    base = np.clip(1.0 - y / prof, 0.0, 1.0)
    n = ruido()
    m = np.clip(base * 1.25 + (n - 0.5) * 0.55, 0.0, 1.0)
    m = np.where(m > 0.46, 1.0, 0.0)          # corte duro: é pixel art
    m[0:2, :] = 1.0                            # a primeira fileira sempre fecha
    return m

def mascara_quina(prof=13.0):
    """Só a quina superior esquerda, para vizinho na diagonal."""
    yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
    dist = np.sqrt(xx * xx + yy * yy)
    base = np.clip(1.0 - dist / prof, 0.0, 1.0)
    n = ruido()
    m = np.clip(base * 1.3 + (n - 0.5) * 0.5, 0.0, 1.0)
    m = np.where(m > 0.48, 1.0, 0.0)
    m[0, 0] = 1.0
    return m

def aplicar(tile, m):
    a = np.array(tile.convert("RGBA"))
    a[..., 3] = (a[..., 3].astype(np.float32) * m).astype(np.uint8)
    return Image.fromarray(a, "RGBA")

LADOS = ["cima", "baixo", "esq", "dir"]
QUINAS = ["qce", "qcd", "qbe", "qbd"]          # quina cima-esq, cima-dir, ...

def gerar(nome_terreno, arquivo):
    tile = Image.open(os.path.join(DEST, arquivo)).convert("RGBA")
    ml = mascara_lado()
    mq = mascara_quina()
    peças = {
        "cima": ml,
        "baixo": ml[::-1, :],
        "esq": ml.T,
        "dir": ml.T[:, ::-1],
        "qce": mq,
        "qcd": mq[:, ::-1],
        "qbe": mq[::-1, :],
        "qbd": mq[::-1, ::-1],
    }
    for lado, m in peças.items():
        aplicar(tile, m).save("%s/borda_%s_%s.png" % (DEST, nome_terreno, lado))
    return len(peças)

if __name__ == "__main__":
    total = 0
    for nome, arq in (("grama", "grama.png"), ("grama_escura", "grama_escura.png"),
                      ("terra", "terra.png"), ("pedra", "pedra.png"),
                      ("piso_loja", "piso_loja.png"), ("piso_esgoto", "piso_esgoto.png")):
        total += gerar(nome, arq)
    print("%d peças de borda" % total)
