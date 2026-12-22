# -*- coding: utf-8 -*-
"""Desenha a Vila 1 e escreve o plano que o Godot transforma em .tscn.
Isto roda UMA vez, para nascer o mapa. Depois disso quem edita é o Samuel,
no editor do Godot."""
import json, math, random

L, A = 56, 38
g = [["." for _ in range(L)] for _ in range(A)]
objs = []
rnd = random.Random(20261222)

def dentro(x, y):
    return 0 <= x < L and 0 <= y < A

def po(x, y, ch):
    if dentro(x, y):
        g[y][x] = ch

# ---------------------------------------------------------------- borda
for x in range(L):
    po(x, 0, "#"); po(x, A - 1, "#")
for y in range(A):
    po(0, y, "#"); po(L - 1, y, "#")

# ------------------------------------------------- maciço rochoso noroeste
# a entrada da caverna fica na face sul dele
def _larg_macico(y):
    # desce até a altura da caverna mantendo corpo, e some logo abaixo dela
    if y <= 10:
        return 16 - int((y - 1) * 0.55)
    return max(0, 11 - (y - 10) * 4)

for y in range(1, 15):
    for x in range(1, max(1, _larg_macico(y))):
        po(x, y, "#")
for i in range(90):                      # beirada irregular
    y = rnd.randint(2, 13); x = _larg_macico(y) + rnd.randint(-2, 1)
    if dentro(x, y) and rnd.random() < 0.6:
        po(x, y, "#")
# topo nordeste também é rocha, para fechar o mapa
for y in range(1, 5):
    for x in range(42, L - 1):
        if rnd.random() < 0.55 + (4 - y) * 0.12:
            po(x, y, "#")

# ---------------------------------------------------------------- floresta
def floresta(x0, y0, x1, y1, borda=2.0):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not dentro(x, y) or g[y][x] != ".":
                continue
            d = min(x - x0, x1 - x, y - y0, y1 - y)
            if d >= borda or rnd.random() < 0.45:
                g[y][x] = ","

floresta(1, 13, 16, 36)          # oeste
floresta(1, 30, 34, 36)          # sul
floresta(44, 5, 54, 14)          # nordeste, além do rio
floresta(46, 24, 54, 36)         # sudeste

# ---------------------------------------------------------------- rio
# corre de norte a sul no leste, com uma curva suave
centro = {}
for y in range(A):
    cx = 45.0 + 3.2 * math.sin(y / 7.0)
    centro[y] = cx
    meia = 2.2 + 0.6 * math.sin(y / 4.0)
    for x in range(L):
        if abs(x - cx) <= meia:
            po(x, y, "~")
# margens de areia
for y in range(1, A - 1):
    cx = centro[y]
    for x in range(L):
        if g[y][x] in (".", ",") and 0 < abs(x - cx) - 2.2 <= 1.6:
            po(x, y, "b")
for x in range(L):                        # a borda do mapa continua pedra
    po(x, 0, "#"); po(x, A - 1, "#")

# ---------------------------------------------------------------- caminhos
def caminho(pts, ch="G", larg=1):
    for i in range(len(pts) - 1):
        x0, y0 = pts[i]; x1, y1 = pts[i + 1]
        n = max(abs(x1 - x0), abs(y1 - y0)) * 2 + 1
        for k in range(n + 1):
            x = round(x0 + (x1 - x0) * k / n); y = round(y0 + (y1 - y0) * k / n)
            for dy in range(-(larg - 1), larg):
                for dx in range(-(larg - 1), larg):
                    if dentro(x + dx, y + dy) and g[y + dy][x + dx] != "~":
                        po(x + dx, y + dy, ch)

# praça da vila
for y in range(18, 25):
    for x in range(24, 32):
        if (x - 28) ** 2 * 0.6 + (y - 21) ** 2 <= 13:
            po(x, y, "m")

caminho([(28, 21), (28, 14), (24, 11)])            # praça -> igreja
caminho([(28, 21), (22, 19)])                      # praça -> casa do jogador
caminho([(28, 21), (31, 18)])                      # praça -> loja
caminho([(28, 21), (24, 29)])                      # praça -> fazenda
caminho([(28, 21), (34, 27)])                      # praça -> forja
caminho([(28, 21), (36, 20), (40, 22)])            # praça -> casa de pesca
caminho([(24, 11), (16, 13), (8, 12)])             # igreja -> caverna
caminho([(28, 21), (34, 16), (40, 13)])            # praça -> ponte

# ponte sobre o rio, e a estrada que sai do mapa pelo leste
yb = 13
cx = centro[yb]
for x in range(int(cx - 4), int(cx + 5)):
    for y in (yb, yb + 1):
        if dentro(x, y) and g[y][x] in ("~", "b"):
            po(x, y, "l")
caminho([(int(cx + 4), yb), (50, 13), (54, 12)])
for y in range(11, 15):                            # abre a saída na borda
    po(54, y, "G"); po(55, y, "G")

# cais da casa de pesca, entrando na água
for x in range(43, 47):
    po(x, 22, "l")
po(42, 22, "l")

# ---------------------------------------------------------------- objetos
def add(cena, x, y, **props):
    objs.append({"cena": cena, "x": x, "y": y, "props": props})

# --- casas (o nó fica na PORTA)
add("ObjCasa", 24, 11, modelo="casa_igreja",  largura_tiles=9.7, blocos_largura=8, blocos_altura=6)
add("ObjCasa", 22, 19, modelo="casa_jogador", largura_tiles=7.3, blocos_largura=6, blocos_altura=4, destino="casa_jogador")
add("ObjCasa", 31, 18, modelo="casa_loja",    largura_tiles=8.1, blocos_largura=7, blocos_altura=4, destino="casa_loja")
add("ObjCasa", 24, 29, modelo="casa_fazenda", largura_tiles=10.2, blocos_largura=9, blocos_altura=4)
add("ObjCasa", 34, 27, modelo="casa_forja",   largura_tiles=9.0, blocos_largura=8, blocos_altura=4)
add("ObjCasa", 40, 22, modelo="casa_pesca",   largura_tiles=7.2, blocos_largura=6, blocos_altura=4)

# --- entrada da caverna, na face sul do maciço
add("ObjEntrada", 8, 12, modelo="entrada_caverna", largura_tiles=6.0,
    blocos_largura=6, blocos_altura=5)

# --- início e saída para o próximo mapa
add("ObjInicio", 28, 22)
add("ObjSaida", 54, 11, blocos_largura=2, blocos_altura=4)

# --- NPCs
for nome, x, y in [("bren", 26, 19), ("sera", 30, 21), ("lia", 25, 13),
                   ("torin", 20, 23), ("mercador", 32, 20)]:
    add("ObjNPC", x, y, quem=nome)

# --- baús
add("ObjBau", 6, 32, simples=True)
add("ObjBau", 15, 16, simples=True)

# --- ocupação, para nada nascer em cima de nada
ocupado = set()
for o in objs:
    ocupado.add((o["x"], o["y"]))
for o in objs:
    if o["cena"] in ("ObjCasa", "ObjEntrada"):
        bl = o["props"]["blocos_largura"]; ba = o["props"]["blocos_altura"]
        for dy in range(ba):
            for dx in range(bl):
                ocupado.add((o["x"] - bl // 2 + dx, o["y"] - ba + 1 + dy))

LIVRE = (".", ",")
def livre(x, y, margem=0):
    if not dentro(x, y) or g[y][x] not in LIVRE:
        return False
    for dy in range(-margem, margem + 1):
        for dx in range(-margem, margem + 1):
            if (x + dx, y + dy) in ocupado:
                return False
    return True

def marcar(x, y):
    ocupado.add((x, y))

# --- rochas de minério, encostadas no maciço e espalhadas na mata
def por_rocha(minerio, quantos, zona):
    n = 0; t = 0
    while n < quantos and t < 4000:
        t += 1
        x, y = zona()
        if livre(x, y, 1):
            add("ObjRocha", x, y, minerio=minerio)
            marcar(x, y); n += 1
    return n

perto_caverna = lambda: (rnd.randint(2, 18), rnd.randint(10, 20))
mata = lambda: (rnd.randint(1, 16), rnd.randint(14, 35))
por_rocha("cobre", 4, perto_caverna); por_rocha("cobre", 3, mata)
por_rocha("ferro", 3, perto_caverna); por_rocha("ferro", 2, mata)

# --- monstros: mesma distribuição do mapa antigo
def por_monstro(forca, quantos, zona):
    """Põe os pontos que couberem; devolve o que faltou, para tentar de novo
    num lugar mais largo. A conta tem de bater com a do mapa antigo."""
    n = 0; t = 0
    while n < quantos and t < 6000:
        t += 1
        x, y = zona()
        if livre(x, y, 1):
            add("ObjMonstro", x, y, forca=forca)
            marcar(x, y); n += 1
    return [] if n == quantos else [(forca, quantos - n)]

arredores  = lambda: (rnd.randint(14, 40), rnd.randint(8, 33))
fundo_mata = lambda: (rnd.randint(1, 15), rnd.randint(15, 36))
longe      = lambda: (rnd.randint(47, 54), rnd.randint(26, 36))
qualquer   = lambda: (rnd.randint(1, L - 2), rnd.randint(1, A - 2))
# a conta tem de fechar igual à do mapa antigo: 12 / 10 / 7 / 1
faltou = []
faltou += por_monstro("facil", 12, arredores)
faltou += por_monstro("medio", 6, fundo_mata) + por_monstro("medio", 4, longe)
faltou += por_monstro("dificil", 4, fundo_mata) + por_monstro("dificil", 3, longe)
faltou += por_monstro("chefe", 1, lambda: (rnd.randint(48, 53), rnd.randint(29, 35)))
assert not any(f == "chefe" for f, _ in faltou), "o dragão não achou lugar longe da vila"
for forca, n in faltou:
    por_monstro(forca, n, qualquer)

# --- árvores: a floresta é densa, a vila tem só algumas
ESPECIES = ["arvore"] * 9 + ["arvore_pinheiro"] * 8 + ["arvore_macieira"] * 2 + ["arvore_betula"] * 2
postas = 0
tentativas = 0
while postas < 201 and tentativas < 20000:
    tentativas += 1
    x = rnd.randint(1, L - 2); y = rnd.randint(1, A - 2)
    if not livre(x, y, 0):
        continue
    dens = 0.85 if g[y][x] == "," else 0.10
    if rnd.random() > dens:
        continue
    add("ObjArvore", x, y, especie=rnd.choice(ESPECIES))
    marcar(x, y); postas += 1

# --- enfeites da beira do rio, como na referência da casa de pesca
for nome, x, y, bloq in [
        ("barco", 44, 23, False), ("poste_amarra", 42, 23, True),
        ("redes", 38, 22, True), ("varal_peixes", 38, 20, True),
        ("caixote_peixes", 37, 23, True), ("barril_peixe", 37, 21, True),
        ("lanterna", 42, 21, True), ("toras", 36, 23, True),
        ("pier", 43, 20, True)]:
    if dentro(x, y):
        add("ObjEnfeite", x, y, sprite=nome, bloqueia=bloq)
        marcar(x, y)
# juncos na margem
n = 0; t = 0
while n < 14 and t < 3000:
    t += 1
    y = rnd.randint(2, A - 3); x = int(round(centro[y])) + rnd.choice([-3, 3])
    if dentro(x, y) and g[y][x] == "b" and (x, y) not in ocupado:
        add("ObjEnfeite", x, y, sprite="juncos", bloqueia=False); marcar(x, y); n += 1
# a vila ganha poço, cercas e lampiões
for nome, x, y, bloq in [("poco", 29, 23, True), ("poste_lampiao", 26, 21, True),
                         ("poste_lampiao", 31, 22, True), ("banco", 27, 19, True),
                         ("carroca", 33, 21, True), ("chafariz", 24, 22, True)]:
    if dentro(x, y) and (x, y) not in ocupado:
        add("ObjEnfeite", x, y, sprite=nome, bloqueia=bloq); marcar(x, y)

plano = {"largura": L, "altura": A, "terreno": ["".join(l) for l in g], "objetos": objs}
with open("ferramentas/godot/vila1_plano.json", "w", encoding="utf-8") as f:
    json.dump(plano, f, ensure_ascii=False)

from collections import Counter
c = Counter(o["cena"] for o in objs)
print("terreno:", dict(Counter("".join("".join(l) for l in g))))
print("objetos:", dict(c), " total", len(objs))
