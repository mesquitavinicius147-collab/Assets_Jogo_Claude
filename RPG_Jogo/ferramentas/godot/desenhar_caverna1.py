# -*- coding: utf-8 -*-
"""Desenha a Caverna 1 e a sala do chefe (Camara1) e escreve os planos que o
Godot vira .tscn (montar_caverna1.gd). Só para quando se quer REFAZER os dois:
apaga o que tiver sido editado à mão.
CAVERNA 1 - PONTE - CAVERNA 2 - CORREDOR (vira para o norte) - PORTA | CÂMARA"""
import json, math, random
rnd = random.Random(2212)

def novo(l, a):
    global L, A, g, objs
    L, A = l, a
    g = [["#"] * L for _ in range(A)]
    objs = []

def po(x, y, c):
    if 0 <= x < L and 0 <= y < A:
        g[y][x] = c

def ret(x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            po(x, y, c)

def salao(cx, cy, rx, ry):
    """Salão de contorno irregular, com curvas."""
    for y in range(A):
        for x in range(L):
            a = math.atan2((y - cy) / ry, (x - cx) / rx)
            borda = 1 + 0.09 * math.sin(a * 3 + cx) + 0.06 * math.sin(a * 5 + 1.7)
            if (abs(x - cx) / rx) ** 2.6 + (abs(y - cy) / ry) ** 2.6 <= borda:
                po(x, y, "O")

def add(cena, x, y, **props):
    objs.append({"cena": cena, "x": x, "y": y, "props": props})

def enf(sprite, x, y, bloqueia=True):
    add("ObjEnfeite", x, y, sprite=sprite, bloqueia=bloqueia)

def trilho(pts):
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for x in range(min(x0, x1), max(x0, x1) + 1):
            for y in range(min(y0, y1), max(y0, y1) + 1):
                if g[y][x] == "O":
                    po(x, y, "=")

def salvar(nome, camara_x):
    plano = {"nome": nome, "largura": L, "altura": A,
             "terreno": ["".join(l) for l in g], "objetos": objs,
             "raiz": {"externo": False, "casa": False, "caverna": True,
                      "camara_x": camara_x, "chao_padrao": "#",
                      "fundo_dia": "combate/fundo_mina.png",
                      "fundo_noite": "combate/fundo_mina.png"}}
    with open("ferramentas/godot/%s_plano.json" % nome.lower(), "w", encoding="utf-8") as f:
        json.dump(plano, f, ensure_ascii=False)
    print(nome)
    for i, l in enumerate(g):
        print("%2d %s" % (i, "".join(l)))

# ================================================================ CAVERNA 1
novo(104, 30)
C = 18                                       # linha do caminho principal
ret(0, C - 1, 6, C + 1, "O")                 # boca: volta para a Vila1
salao(15, C + .5, 10.6, 7.4)                 # caverna 1: ferro e cobre
salao(44, C + .5, 9.6, 7.4)                  # caverna 2: ferro e ouro
ret(22, C - 2, 27, C + 2, "O")               # chegada na ponte
ret(35, C - 2, 39, C + 2, "O")               # saída da ponte
ret(28, C - 6, 34, A - 1, "@")               # fenda com o rio
ret(30, C - 10, 32, C - 4, "V")              # cachoeira
ret(52, C - 1, 62, C + 1, "O")               # corredor: vai para o leste...
ret(60, C - 10, 62, C + 1, "O")              # ...e vira para o norte
ret(59, C - 12, 63, C - 9, "O")              # entradinha antes da porta

trilho([(6, C), (27, C)])                    # linha principal 1
trilho([(12, C), (12, C - 5), (20, C - 5)])  # ramal norte
trilho([(10, C), (10, C + 5), (19, C + 5)])  # ramal sul
trilho([(35, C), (54, C)])                   # linha principal 2
trilho([(40, C), (40, C + 5), (48, C + 5)])
trilho([(46, C), (46, C - 5), (50, C - 5)])

add("ObjSaida", 0, C - 1, destino="Vila1", blocos_largura=2, blocos_altura=3)
add("ObjInicio", 3, C)
add("ObjEntrada", 61, C - 12, modelo="entrada_chefe", destino="tp:87,20",
    blocos_largura=5, blocos_altura=1)
enf("ponte_pedra", 31, C, False)

# caverna 1: cobre e ferro
for x, y in [(7, 14), (9, 12), (14, 12), (18, 12), (22, 14), (8, 22), (14, 25), (22, 21)]:
    add("ObjRocha", x, y, minerio="cobre")
for x, y in [(11, 12), (21, 12), (24, 20), (7, 21), (17, 24), (20, 25)]:
    add("ObjRocha", x, y, minerio="ferro")
# caverna 2: ferro e ouro
for x, y in [(37, 14), (40, 12), (51, 15), (38, 22), (44, 25), (50, 21), (43, 15)]:
    add("ObjRocha", x, y, minerio="ferro")
for x, y in [(44, 11), (48, 12), (52, 21), (41, 25), (48, 25)]:
    add("ObjRocha", x, y, minerio="ouro")

# carrinhos (nos ramais, para não fechar o caminho)
for nome, x, y in [("cobre", 17, C - 5), ("ferro", 20, C - 5), ("cobre", 15, C + 5),
                   ("ferro", 19, C + 5), ("ouro", 43, C + 5), ("ferro", 48, C + 5),
                   ("ouro", 50, C - 5)]:
    enf("carrinho_%s_cav" % nome, x, y)

# tochas na face da parede do fundo; duas na curva do corredor
def tocha(x):
    for y in range(3, A):
        if g[y][x] in "O=" and g[y - 1][x] == "#":
            enf("tocha_caverna", x, y - 1, False)
            return
for x in (3, 9, 15, 21, 25, 37, 42, 48, 54, 58):
    tocha(x)
enf("tocha_caverna", 59, C - 5, False)
enf("tocha_caverna", 63, C - 2, False)

# mais minério no meio das salas, entre os trilhos
for x, y in [(15, 16), (19, 16), (21, 15), (14, 20), (17, 21), (22, 17)]:
    add("ObjRocha", x, y, minerio="cobre" if (x + y) % 2 else "ferro")
for x, y in [(43, 16), (49, 16), (51, 20), (43, 21), (37, 20), (50, 14)]:
    add("ObjRocha", x, y, minerio="ouro" if (x + y) % 2 else "ferro")
# 10 morcegos, longe da boca
for x, y in [(13, 13), (19, 15), (15, 22), (23, 17), (38, 19), (45, 13),
             (49, 17), (42, 23), (55, C), (61, C - 6)]:
    add("ObjMonstro", x, y, forca="morcego")

# ============================================================ SALA DO CHEFE
# no mesmo mapa, longe das cavernas; a porta leva até aqui e a escada devolve
M = 87
for y in range(4, 19):
    meia = 7 if y <= 11 else 7 - (y - 10) // 2
    ret(M - meia, y, M + meia, y, "^")
ret(M - 1, 19, M + 1, 21, "^")
ret(M - 4, 4, M + 4, 8, "-")
ret(M - 2, 9, M + 2, 10, "-")
ret(M - 4, 9, M - 3, 10, "%"); ret(M + 3, 9, M + 4, 10, "%")
ret(M - 2, 11, M + 2, 11, "|")
ret(M - 5, 4, M - 5, 8, "|"); ret(M + 5, 4, M + 5, 8, "|")
add("ObjSaida", M - 1, 21, destino="tp:61,%d" % (C - 11), blocos_largura=3, blocos_altura=1)

add("ObjMonstro", M, 6, forca="chefe")
enf("altar_cav", M, 9)

# ====================================== daqui para baixo, TUDO passa na conferência
# (nada em cima das bordas e nada em cima de nada: ver conferir_objetos.py)
import conferir_objetos as conf
ROCHAS_1 = sum(o["cena"] == "ObjRocha" for o in objs)

def alcanca_tudo():
    ocupado = set((o["x"], o["y"]) for o in objs
                  if o["cena"] == "ObjRocha" or o["props"].get("bloqueia"))
    solido = set((x, y) for y in range(A) for x in range(L) if g[y][x] in "#V|") | \
        set((x, y) for y in range(A) for x in range(L) if g[y][x] == "@" and not (26 <= x <= 36 and C - 1 <= y <= C + 1))
    vis = {(3, C)}; fila = [(3, C)]
    while fila:
        x, y = fila.pop()
        for t in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= t[0] < L and 0 <= t[1] < A and t not in vis and t not in solido and t not in ocupado:
                vis.add(t); fila.append(t)
    rochas = [(o["x"], o["y"]) for o in objs if o["cena"] == "ObjRocha"]
    return (61, C - 12) in vis and all(any((x + a, y + b) in vis for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))) for x, y in rochas)

def por(cena, x, y, raio=6, **props):
    """Põe no bloco pedido ou no livre mais perto; desiste se não couber."""
    perto = sorted(((dx, dy) for dx in range(-raio, raio + 1) for dy in range(-raio, raio + 1)),
                   key=lambda d: (d[0] * d[0] + d[1] * d[1], d))
    for dx, dy in perto:
        o = {"cena": cena, "x": x + dx, "y": y + dy, "props": props}
        if conf.cabe(g, o, objs):
            objs.append(o)
            if alcanca_tudo():
                return True
            objs.pop()
    print("  não coube:", props.get("sprite", cena), x, y)
    return False

def peca(sprite, x, y, bloqueia=True, raio=4):
    return por("ObjEnfeite", x, y, raio, sprite=sprite, bloqueia=bloqueia)

# os minérios que ficaram em cima de borda ou de outra coisa mudam de lugar
rochas = [o for o in objs if o["cena"] == "ObjRocha"]
for o in rochas:
    objs.remove(o)
for o in rochas:
    assert por("ObjRocha", o["x"], o["y"], **o["props"]), o

for nome, x, y in [("caixotes", 8, 16), ("bau_cav", 16, 12), ("picareta_caixote", 12, 25),
                   ("caixote", 23, 22), ("picareta_caixote", 36, 16), ("bau_cav", 46, 25),
                   ("caixotes", 42, 12), ("caixote", 53, 20), ("bau_cav", 46, 12)]:
    peca(nome, x, y)

for nome, x, y in [("estalagmites_cav", 6, 20), ("pedregulho_cav", 24, 15),
                   ("estalagmites_cav", 16, 25), ("pedrinhas_cav", 13, 15),
                   ("pedregulho_cav", 36, 24), ("estalagmites_cav", 53, 15),
                   ("pedrinhas_cav", 43, 22), ("pedrinhas_cav", 18, 21),
                   ("pedrinhas_cav", 61, C - 5)]:
    if g[y][x] != "#":
        peca(nome, x, y, not nome.startswith("pedrinhas"))

# ---------------------------------------------------------------- a sala
for x, y in [(M - 5, 2), (M + 5, 2)]:
    enf("bandeira_dragao", x, y, False)
for x, y in [(M - 2, 2), (M + 2, 2)]:
    enf("bandeira_rasgada", x, y, False)
enf("teia_e", M - 7, 1, False); enf("teia_d", M + 7, 1, False)
for x, y in [(M - 6, 6), (M + 6, 6), (M - 4, 15), (M + 4, 15)]:
    peca("pilar_grande_cav", x, y)
for x, y in [(M - 3, 5), (M + 3, 5), (M - 6, 10), (M + 6, 10), (M - 2, 17), (M + 2, 17)]:
    peca("braseiro_cav", x, y)
for x, y in [(M - 2, 6), (M + 2, 6), (M - 2, 8), (M + 2, 8)]:
    peca("argola_cav", x, y, False, 2)
for x, y in [(M - 3, 8), (M + 3, 8)]:
    peca("tigela_cav", x, y, False, 2)
for nome, x, y in [("ouro_pilha", M - 4, 4), ("ouro_pilha", M + 4, 4), ("ouro_solto", M + 4, 7),
                   ("ouro_pilha", M - 6, 12), ("ouro_solto", M + 6, 12), ("ouro_solto", M - 4, 13),
                   ("guerreiro_cav", M - 2, 13), ("guerreiro_cav", M + 5, 9), ("ossos_pilha_cav", M - 6, 8),
                   ("ossos_cav", M + 2, 15), ("ossos_cav", M - 4, 8), ("elmo_lanca_cav", M + 3, 13),
                   ("corrente_cav", M - 1, 16), ("ossos_cav", M + 5, 12), ("pilar_quebrado_cav", M - 6, 4),
                   ("pilar_quebrado_cav", M + 6, 4)]:
    peca(nome, x, y, nome.startswith("pilar"), 3)

# ---------------------------------------------------------------- a entradinha
for nome, x, y in [("guerreiro_cav", 60, C - 10), ("ossos_cav", 63, C - 10), ("ossos_cav", 59, C - 9),
                   ("elmo_lanca_cav", 62, C - 8), ("ossos_pilha_cav", 59, C - 12), ("ossos_cav", 63, C - 12)]:
    peca(nome, x, y, False, 2)

# ------------------------------------------- restos espalhados pelas cavernas
for nome, x, y in [("guerreiro_cav", 9, 21), ("guerreiro_cav", 50, 23), ("guerreiro_cav", 61, C - 3),
                   ("elmo_lanca_cav", 16, 15), ("elmo_lanca_cav", 39, 20), ("elmo_lanca_cav", 56, C),
                   ("corrente_cav", 21, 22), ("corrente_cav", 47, 14), ("corrente_cav", 25, C + 2),
                   ("ossos_cav", 12, 15), ("ossos_cav", 23, 14), ("ossos_cav", 45, 21), ("ossos_cav", 37, C - 2),
                   ("ossos_pilha_cav", 7, 23), ("ossos_pilha_cav", 52, 13), ("pilar_quebrado_cav", 25, 13),
                   ("pilar_quebrado_cav", 36, 22)]:
    peca(nome, x, y, False)

# ================================================ enfeites espalhados no chão
def espalhar(x0, x1, nomes, quantos, bloqueia, na_parede):
    livres = [(x, y) for y in range(3, A - 1) for x in range(x0, x1 + 1)
              if g[y][x] == "O" and abs(y - C) > 1]
    rnd.shuffle(livres)
    if na_parede:      # primeiro os blocos mais perto da parede
        livres.sort(key=lambda p: not any(g[p[1] + b][p[0] + a] == "#"
                                          for a in (-2, 0, 2) for b in (-2, 0, 2)))
    postos = 0
    for x, y in livres:
        if postos >= quantos:
            break
        if any(abs(o["x"] - x) + abs(o["y"] - y) < 2 for o in objs):
            continue
        if por("ObjEnfeite", x, y, 0, sprite=nomes[postos % len(nomes)], bloqueia=bloqueia) if conf.cabe(
                g, {"cena": "ObjEnfeite", "x": x, "y": y, "props": {"sprite": nomes[postos % len(nomes)]}}, objs) else False:
            postos += 1

for x0, x1 in ((5, 27), (35, 53)):
    espalhar(x0, x1, ["caixotes", "estalagmites_cav", "pedregulho_cav", "caixote",
                      "estalagmites_cav", "picareta_caixote"], 12, True, True)
    espalhar(x0, x1, ["pedrinhas_cav"], 26, False, False)
espalhar(53, 63, ["pedrinhas_cav"], 8, False, False)
assert alcanca_tudo(), "algo ficou sem caminho"
erros = conf.conferir(g, objs)
assert not erros, erros

salvar("Caverna1", 72)
