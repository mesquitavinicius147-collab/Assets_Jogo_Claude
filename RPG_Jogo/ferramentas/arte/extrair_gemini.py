"""Fatia uma folha gerada pelo Gemini: tira o magenta, acha as células,
realinha cada quadro pelo pé e monta as tiras que o Godot espera."""
import sys, os
from PIL import Image
import numpy as np

MAGENTA = np.array([255, 0, 255], dtype=np.int16)

def tirar_fundo(im, tol=110):
    """Magenta vira transparente. Tolerância alta porque JPEG espalha.
    Também mata o magenta MISTURADO: quando o Gemini desenha a sombra
    semitransparente, ela vira roxo na hora do recorte."""
    a = np.array(im.convert("RGB")).astype(np.int16)
    dist = np.abs(a - MAGENTA).sum(-1)
    alfa = np.where(dist <= tol, 0, 255).astype(np.uint8)
    # qualquer pixel "arroxeado" (R e B altos, G muito abaixo) é mistura
    # com o fundo, não desenho: a sombra de verdade eu redesenho depois
    r, g, b2 = a[..., 0], a[..., 1], a[..., 2]
    mistura = (r > 100) & (b2 > 100) & (g < r - 40) & (g < b2 - 40)
    alfa[mistura] = 0
    # come 1px da borda, onde o JPEG deixa auréola rosa
    m = alfa > 0
    viz = np.ones_like(m)
    for dy, dx in ((1,0),(-1,0),(0,1),(0,-1)):
        viz &= np.roll(np.roll(m, dy, 0), dx, 1)
    borda = m & ~viz
    rosa = (a[..., 0] > 150) & (a[..., 1] < 140) & (a[..., 2] > 150)
    alfa[borda & rosa] = 0
    return Image.fromarray(np.dstack([a.astype(np.uint8), alfa]), "RGBA")

def faixas(v, lim=0.012, minimo=12):
    on = v > lim; out = []; ini = None
    for i, x in enumerate(on):
        if x and ini is None: ini = i
        if not x and ini is not None:
            if i - ini > minimo: out.append((ini, i))
            ini = None
    if ini is not None: out.append((ini, len(on)))
    return out

def celulas(rgba, cols, linhas):
    """Divide em grade regular usando os limites detectados."""
    al = np.array(rgba)[..., 3] > 40
    fc = faixas(al.mean(0)); fl = faixas(al.mean(1))
    if len(fc) != cols or len(fl) != linhas:
        # cai para divisão uniforme se a detecção não bater
        h, w = al.shape
        fc = [(round(i*w/cols), round((i+1)*w/cols)) for i in range(cols)]
        fl = [(round(i*h/linhas), round((i+1)*h/linhas)) for i in range(linhas)]
        print("   (grade uniforme: detecção deu %d x %d)" % (len(fc), len(fl)))
    saida = []
    for (y0, y1) in fl:
        linha = []
        for (x0, x1) in fc:
            linha.append(rgba.crop((x0, y0, x1, y1)))
        saida.append(linha)
    return saida

def alinhar(quadros, alt_alvo):
    """Cada quadro centrado na horizontal e com o pé na base. É isso que
    tira o tremor da animação."""
    cortes = []
    for q in quadros:
        bb = q.getbbox()
        cortes.append(q.crop(bb) if bb else q)
    alt = max(c.height for c in cortes)
    esc = alt_alvo / float(alt)
    larg = max(1, int(round(max(c.width for c in cortes) * esc))) + 2
    saida = []
    for c in cortes:
        nw = max(1, int(round(c.width * esc)))
        nh = max(1, int(round(c.height * esc)))
        p = c.resize((nw, nh), Image.LANCZOS)
        cel = Image.new("RGBA", (larg, alt_alvo + 1), (0, 0, 0, 0))
        cel.paste(p, ((larg - nw) // 2, alt_alvo + 1 - nh), p)
        saida.append(sombra(cel))
    return saida

def sombra(im, alfa=92):
    """Sombra própria, igual em todo sprite: elipse escura sob os pés."""
    from PIL import ImageDraw
    w, h = im.size
    base = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rx = max(3, int(w * 0.30))
    ry = max(2, int(rx * 0.34))
    cx, cy = w // 2, h - ry - 1
    ImageDraw.Draw(base).ellipse([cx - rx, cy - ry, cx + rx, cy + ry],
                                 fill=(12, 10, 20, alfa))
    base.alpha_composite(im)
    return base


def tira(quadros):
    w, h = quadros[0].size
    out = Image.new("RGBA", (w * len(quadros), h), (0, 0, 0, 0))
    for i, q in enumerate(quadros):
        out.paste(q, (i * w, 0), q)
    return out

def personagem(caminho, destino, alt=44, cols=3, linhas=4):
    rgba = tirar_fundo(Image.open(caminho))
    grade = celulas(rgba, cols, linhas)
    todos = [q for linha in grade for q in linha]
    alinhados = alinhar(todos, alt)
    n = len(grade[0])
    direcoes = ["baixo", "esq", "dir", "cima"]
    os.makedirs(destino, exist_ok=True)
    for i, nome in enumerate(direcoes):
        passo = alinhados[i*n:(i+1)*n]
        # ciclo de 4: parado -> esquerdo -> parado -> direito
        ciclo = [passo[0], passo[1], passo[0], passo[2]] if len(passo) >= 3 else passo
        tira(ciclo).save("%s/%s.png" % (destino, nome))
    return alinhados, direcoes

def elenco(caminho, destino, nomes, alt=88, cols=3):
    """Modo B: cada LINHA da grade é um personagem diferente, de frente.
    `nomes` em ordem, de cima para baixo."""
    rgba = tirar_fundo(Image.open(caminho))
    grade = celulas(rgba, cols, len(nomes))
    os.makedirs(destino, exist_ok=True)
    for i, nome in enumerate(nomes):
        q = alinhar(grade[i], alt)
        ciclo = [q[0], q[1], q[0], q[2]] if len(q) >= 3 else q
        tira(ciclo).save("%s/%s.png" % (destino, nome))
    return len(nomes)


def _passo(pose):
    """Caminhada feita a partir de UMA pose: o corpo sobe e o tronco
    inclina para um lado e para o outro. É o que dá vida a um sprite que
    só tem a pose parada."""
    quadros = [pose]
    corte = int(pose.height * 0.60)
    for s in (1, -1):
        q = Image.new("RGBA", pose.size, (0, 0, 0, 0))
        topo = pose.crop((0, 0, pose.width, corte))
        base = pose.crop((0, corte, pose.width, pose.height))
        q.paste(base, (0, corte - 1), base)
        q.paste(topo, (s, -1), topo)
        quadros.append(q)
    return quadros


def elenco_direcoes(caminho, destino, nomes, alt=88, cols=4):
    """Modo C: LINHA = personagem, COLUNA = direção, uma pose por célula.
    A animação de cada direção é gerada aqui."""
    rgba = tirar_fundo(Image.open(caminho))
    grade = celulas(rgba, cols, len(nomes))
    direcoes = ["baixo", "esq", "dir", "cima"][:cols]
    for i, nome in enumerate(nomes):
        pasta = os.path.join(destino, nome)
        os.makedirs(pasta, exist_ok=True)
        for j, d in enumerate(direcoes):
            pose = grade[i][j]
            q = alinhar(_passo(pose), alt)
            tira([q[0], q[1], q[0], q[2]]).save("%s/%s.png" % (pasta, d))
    return len(nomes) * len(direcoes)


if __name__ == "__main__":
    # uso:  extrair_gemini.py A folha.png destino/ [altura]
    #       extrair_gemini.py B folha.png destino/ nome1,nome2,... [altura]
    modo = sys.argv[1].upper()
    if modo == "A":
        alt = int(sys.argv[4]) if len(sys.argv) > 4 else 88
        al, _ = personagem(sys.argv[2], sys.argv[3], alt=alt)
        print("modo A: %d quadros -> 4 tiras de 4" % len(al))
    elif modo == "C":
        nomes = sys.argv[4].split(",")
        alt = int(sys.argv[5]) if len(sys.argv) > 5 else 88
        n = elenco_direcoes(sys.argv[2], sys.argv[3], nomes, alt=alt)
        print("modo C: %d tiras (personagem x direcao)" % n)
    else:
        nomes = sys.argv[4].split(",")
        alt = int(sys.argv[5]) if len(sys.argv) > 5 else 88
        n = elenco(sys.argv[2], sys.argv[3], nomes, alt=alt)
        print("modo B: %d personagens -> %d tiras de 4" % (n, n))
