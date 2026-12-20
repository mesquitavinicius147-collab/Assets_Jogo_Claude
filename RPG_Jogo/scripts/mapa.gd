extends Node2D
##============================================================================
## MAPAS  —  o mundo é desenhado em texto. Edite as letras e o jogo muda.
##============================================================================
##  SUPERFÍCIE
##   .  grama        ,  grama escura   t  terra / caminho
##   #  pedra        ~  água           A  árvore (cortável)
##   c  cobre        f  ferro          o  ouro
##   H  parede casa  h  piso de madeira  D  porta
##   C  cama (dormir à noite)          E  escada para o esgoto
##   P  início       B  baú
##   1 Bren  2 Sera  3 Lia  4 Torin
##   x fácil  y médio  z difícil  X chefe
##
##  ESGOTO
##   p  piso   g  água suja   n  cano   #  parede
##   U  escada de volta       Q  chegada       x rato   B baú
##============================================================================

const MAPAS := {
	"mundo": {
		"largura": 56, "altura": 38, "externo": true,
		"fundo_dia": "combate/fundo_campo.png",
		"fundo_noite": "combate/fundo_floresta.png",
		"ascii": """
########################################################
##################################################.##,##
##.##,#########################################....#...#
#....,###,.#####################################.......#
#.......#...#########################.#######.##.......#
#.......fo#######ft###########################.#...,...#
#.........######.#.#########X####.c###########c.,......#
#.,......########.t#..#.###ot.#......##########........#
#.........########...f###.c#.c........#########...z.,..#
#,....,..,#.####.z...A.c............,.,##.##.#.,.,..z..#
#..........#..c.....Az...A....A........y.,f,#..Az...,..#
#.,.......fz,,.....A...................y,A.#,..y.....A.#
#...,...B........AA.A..A..,.,.,z......,...c....,.......#
#A........A..,..,......A,......,...A.y,.....,........,.#
#........,,..,.,.,....HHHHHHHHHH......A.A,AAA.AAA.A...A#
#.....A...............HHWHHHHWHH......A.,A,..A..A.A...A#
#.,..................tHHHHHHHHHH..3AxA..A.A.A...A..AAAA#
#.......xAx.....,A.1..HHWHHHHWHH.t........A..A.A.A,A...#
#....,.............xt.HHHHHHHHHH.....A..AA...AAAAAAA.AA#
#..........A..........HHHHdHHHHH.txA.....ty.AA.AAAAA.A.#
#..A...AA...A,............tt.....t,.,.A.AA.,AAAAAA...AA#
#..............x....t.....Pt..tttt2....AA.AAA.AAA.AA.A.#
#,.......xttttttttttttttttttttttttttttttA.A...A,AAAA...#
#.....,..,..A..A,...t..tt.tLLLLLLLLL.x.........AAAy.t..#
#.....,.A~~,A.A,,.A,....AEtLLYLLLYLLx.AAAAA.A.y,A..AAA,#
#..,..~..~~.~~.~....,.xA..tLLLLLLLLLyx.A..A,A.A,AAAAAA.#
#.......~~~~~~~~..,.......tLLLLLLLLLx.....,..A,AA......#
#....A~~~~~~~~~~,~........tLLYLLLYLL,.A.A....AA...y...A#
#....,~~~~~~~~~~~~~~....4.tLLLLLLLLL..AA..AA..y,A...A.A#
#.A..~~~~~~~~~~~~~~..~A,..tLLLLeLLLLA.A....,.A..A.AA.,.#
#.A.,.~~~~~~~~~~~~~~~~.A..,...,ttA.......A.AA.AA.A..A..#
#..,A~~~~~~~~~~~~~~~~~.........tt.....,...AAAB...A.A.A.#
#...,.~.~~~~~.~~~~~~~~.....,...tt.....A...A,,.A.A.AA,.A#
#...,.~.~~.~~.~~~~.~.A.........tt.....AAA..A.AAAA.A.A,.#
#......~..~....~,.~..,.........tt.,.,A..A..............#
#..................A......,....tt........,..........A,.#
#,....,.......,,.A,..,.......A,........................#
########################################################
""",
	},
	"esgoto": {
		"largura": 42, "altura": 30, "externo": false,
		"fundo_dia": "combate/fundo_esgoto.png",
		"fundo_noite": "combate/fundo_esgoto.png",
		"ascii": """
##########################################
#########################n################
###n#############ppppprppppp##############
###pppppppppp####pppppprpBpp##############
###pppppppppp####pppppppppppn#npppprppp###
###pppppppppp####pppppppppppppppppppppp###
###pppUpppppppppppppppppppppppppppppppp###
###pppQpppppBppppppppppppppp###pppppppp###
###pppppppppppppppppppppppppppppppppppr###
###pppppppppppppppppppppppprppppppppppp###
##########pp###################pppppppp###
##########pp###################pppppprp###
##########pp#######ppppppppp####n#pp######
####pppppppppppp###ppppppppr######pp######
####pppppppppppp###ppppppppp######pp######
####ppggpggggggp###ppprpppppppppppppppp###
####pgpgpgpgpggpppppppppppppppppppppppp###
####pgpggggggggppppppppBpppp#pppppppppp###
####ppppprpppppp#############pppppppppp###
####ppppppppppprppppppppppppppppppppppp###
#############ppppppppppppppppppprpppppp###
#############rp##############pppppppppp###
######pppppppppppppp###pppppppppppppppp###
######pppppppppppppp###pppppprpppppp#n####
######pgppggpgggpggp###pppppprpppppp######
######pgpggpgppppggppppppppppppppppp######
######ppppppppppppprppppppprprrppppp######
######pppppppppppppp###########n##########
#######n##################################
##########################################
""",
	},
	"casa_jogador": {
		"largura": 22, "altura": 16, "externo": false, "casa": true,
		"ascii": """
wwwwwwwwwwwwwwwwwwwwww
wqqqqqqqwhhhhhhhhhhhhw
wqFqqNqqwhh________hSw
wqqqqqqqwhh________hSw
wqjqMiqqwhh________hhw
wqqqqqqqwhhhhhhhhhhhhw
wwwwhwwwhhhhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
wwhhhhwwwwwwwwhhhhwwww
whhhhhhhhhwhhhhhhhhhhw
wCaahhhhhhwhhhhhhhTvhw
whhhhhhhhhwhhhhhhhhhhw
whhhhhhhhhwhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
wwwwwwwwwwwwsswwwwwwww
""",
	},
	"casa_loja": {
		"largura": 18, "altura": 12, "externo": false, "casa": true,
		"ascii": """
wwwwwwwwwwwwwwwwww
wkSkSkkkkkkkkSkSkw
wjkkkkkkkkkkkkkkjw
wkkkkkkk5kkkkkkkkw
wkkkkkkkkkkkkkkkkw
wkkJJJJJJJJJJJJkkw
wkkkkkkkkkkkkkkkkw
wkkkkkkkkkkkkkkkkw
wkkkkkkkkkkkkkkkkw
wjkkkkkkkkkkkkkkvw
wkkkkkkkkkkkkkkkkw
wwwwwwwwsswwwwwwww
""",
	},
}

const LEGENDA := {
	".": {"sprite": "mapa/grama.png",        "solido": false},
	",": {"sprite": "mapa/grama_escura.png", "solido": false},
	"t": {"sprite": "mapa/terra.png",        "solido": false},
	"#": {"sprite": "mapa/pedra.png",        "solido": true},
	"~": {"sprite": "mapa/agua.png",         "solido": true},
	"A": {"sprite": "mapa/arvore.png",       "solido": true,  "chao": "mapa/grama.png"},
	"c": {"sprite": "mapa/rocha_cobre.png",  "solido": true,  "chao": "mapa/terra.png"},
	"f": {"sprite": "mapa/rocha_ferro.png",  "solido": true,  "chao": "mapa/terra.png"},
	"o": {"sprite": "mapa/rocha_ouro.png",   "solido": true,  "chao": "mapa/terra.png"},
	"H": {"sprite": "mapa/parede_casa.png",  "solido": true},
	"h": {"sprite": "mapa/piso_madeira.png", "solido": false},
	"D": {"sprite": "mapa/piso_madeira.png", "solido": false},
	"C": {"sprite": "mapa/cama.png",         "solido": true,  "chao": "mapa/piso_madeira.png"},
	"E": {"sprite": "mapa/escada_desce.png", "solido": false},
	"B": {"sprite": "mapa/bau.png",          "solido": true,  "chao": "mapa/grama.png"},
	"T": {"sprite": "mapa/bau.png",          "solido": true,  "chao": "mapa/piso_madeira.png"},
	"L": {"sprite": "mapa/parede_loja.png",  "solido": true},
	"k": {"sprite": "mapa/piso_loja.png",    "solido": false},
	"J": {"sprite": "mapa/balcao.png",       "solido": true,  "chao": "mapa/piso_loja.png"},
	"p": {"sprite": "mapa/piso_esgoto.png",  "solido": false},
	"g": {"sprite": "mapa/agua_esgoto.png",  "solido": true},
	"n": {"sprite": "mapa/cano_esgoto.png",  "solido": true},
	"U": {"sprite": "mapa/escada_sobe.png",  "solido": false},
	"Q": {"sprite": "mapa/piso_esgoto.png",  "solido": false},

	# ---- interiores de casa
	"w": {"sprite": "mapa/parede_interna.png",  "solido": true},
	"W": {"sprite": "mapa/janela.png",          "solido": true},
	"Y": {"sprite": "mapa/janela_loja.png",     "solido": true},
	"q": {"sprite": "mapa/piso_pedra_casa.png", "solido": false},
	"_": {"sprite": "mapa/tapete.png",          "solido": false},
	"M": {"sprite": "mapa/movel_mesa.png",      "solido": true},
	"i": {"sprite": "mapa/movel_cadeira.png",   "solido": true},
	"F": {"sprite": "mapa/movel_lareira.png",   "solido": true},
	"S": {"sprite": "mapa/movel_estante.png",   "solido": true},
	"j": {"sprite": "mapa/movel_barril.png",    "solido": true},
	"a": {"sprite": "mapa/movel_armario.png",   "solido": true},
	"v": {"sprite": "mapa/movel_vaso.png",      "solido": true},
	"N": {"sprite": "mapa/movel_pia.png",       "solido": true},
	# ---- portas que levam de um mapa a outro
	"d": {"sprite": "mapa/porta.png",           "solido": false},
	"e": {"sprite": "mapa/porta.png",           "solido": false},
	"s": {"sprite": "mapa/porta_aberta.png",    "solido": false},
}
const CHAO_PADRAO := "mapa/grama.png"
const CHAO_ESGOTO := "mapa/piso_esgoto.png"

# Letras que viram nó próprio (recurso, baú, cama, escada): o mapa só
# desenha o chão embaixo delas.
## Para onde cada porta leva. "s" é a saída: volta de onde você veio.
const PORTAS := {"d": "casa_jogador", "e": "casa_loja", "s": ""}

## Quem invade quem na borda. Prioridade maior cobre a menor: a grama
## avança sobre a terra, a terra sobre a pedra, e tudo sobre a água.
## Só entram aqui os terrenos que têm peça de borda desenhada.
const TERRENO := {
	"mapa/agua.png":            ["", 0],
	"mapa/agua_esgoto.png":     ["", 0],
	"mapa/pedra.png":           ["pedra", 1],
	"mapa/piso_esgoto.png":     ["piso_esgoto", 2],
	"mapa/piso_loja.png":       ["piso_loja", 2],
	"mapa/piso_madeira.png":    ["", 2],
	"mapa/piso_pedra_casa.png": ["", 2],
	"mapa/tapete.png":          ["", 2],
	"mapa/terra.png":           ["terra", 3],
	"mapa/grama_escura.png":    ["grama_escura", 4],
	"mapa/grama.png":           ["grama", 5],
}

## Letras que são terreno por si (a água não é piso, mas é terreno).
const TERRENO_LETRA := {"~": "mapa/agua.png", "g": "mapa/agua_esgoto.png",
	"#": "mapa/pedra.png"}

const LADOS := [[0, -1, "cima"], [0, 1, "baixo"], [-1, 0, "esq"], [1, 0, "dir"]]
const QUINAS := [[-1, -1, "qce"], [1, -1, "qcd"], [-1, 1, "qbe"], [1, 1, "qbd"]]

const COM_NO_PROPRIO := ["c", "f", "o", "A", "B", "C", "T"]

## Letras que SÃO piso. Tudo que fica em cima — baú, NPC, cano, árvore,
## escada — herda o piso de quem está à volta, em vez de um chão fixo.
## É isso que evita mercador em cima de grama dentro da loja.
const PISO := {
	".": "mapa/grama.png", ",": "mapa/grama_escura.png",
	"t": "mapa/terra.png", "h": "mapa/piso_madeira.png",
	"D": "mapa/piso_madeira.png", "k": "mapa/piso_loja.png",
	"p": "mapa/piso_esgoto.png", "Q": "mapa/piso_esgoto.png",
	"q": "mapa/piso_pedra_casa.png",
}

## `golpes` = quantas vezes dá para bater antes de esgotar; cada golpe
## rende 1 item. `falha` é a chance de sair com a mão vazia naquele golpe.
## `gasto` é o que fica no lugar até renascer.
const RECURSOS := {
	"c": {"skill": "mining",      "nivel": 1,  "xp": 18, "item": "minerio_cobre",
		"tempo": 1.3, "respawn": 32.0, "golpes": 4, "falha": 0.10,
		"gasto": "mapa/rocha_vazia.png"},
	"f": {"skill": "mining",      "nivel": 10, "xp": 35, "item": "minerio_ferro",
		"tempo": 1.7, "respawn": 38.0, "golpes": 5, "falha": 0.10,
		"gasto": "mapa/rocha_vazia.png"},
	"o": {"skill": "mining",      "nivel": 25, "xp": 85, "item": "minerio_ouro",
		"tempo": 2.2, "respawn": 46.0, "golpes": 5, "falha": 0.10,
		"gasto": "mapa/rocha_vazia.png"},
	"A": {"skill": "woodcutting", "nivel": 1,  "xp": 20, "item": "madeira",
		"tempo": 1.4, "respawn": 34.0, "golpes": 4, "falha": 0.0,
		"gasto": "mapa/tronco.png"},
}

# Que monstros nascem em cada ponto, conforme a hora do dia.
# "manha" e "tarde" de dia, "noite" depois das 18h.
const GRUPOS_MONSTRO := {
	"x": {"manha": ["slime_verde", "slime_azul"],
		"tarde": ["slime_verde", "slime_azul"], "noite": ["morcego", "aranha"]},
	"y": {"manha": [], "tarde": [], "noite": ["morcego", "goblin", "aranha"]},
	"z": {"manha": [], "tarde": [], "noite": ["lobo", "esqueleto", "mago_sombrio"]},
	"X": {"manha": ["dragao"], "tarde": ["dragao"], "noite": ["dragao"]},
	"r": {"manha": ["rato"], "tarde": ["rato"], "noite": ["rato"]},
}
const NPCS_MAPA := {"1": "bren", "2": "sera", "3": "lia", "4": "torin", "5": "mercador"}

var nome_mapa: String = "mundo"
var largura: int = 1
var altura: int = 1
var externo: bool = true
var casa: bool = false          # interior de casa: a luz entra pelas janelas
var grade: Array = []
var spawn_jogador := Vector2.ZERO
var pontos_monstro: Array = []
var pontos_npc: Array = []
var pontos_bau: Array = []
var chao_grade: Array = []      # piso já resolvido, um por tile
var portas: Array = []         # [{"pos", "tile", "letra"}]
var bordas_grade: Array = []   # peças de transição já escolhidas, por tile
var pontos_recurso: Array = []
var pontos_cama: Array = []
var pontos_balcao: Array = []
var escadas: Array = []          # {"pos": Vector2, "tipo": "desce"/"sobe"}
var _texturas: Dictionary = {}
var _corpo: StaticBody2D = null


func _ready() -> void:
	z_index = -100


func carregar(nome: String) -> void:
	nome_mapa = nome
	var cfg: Dictionary = MAPAS[nome]
	largura = int(cfg["largura"])
	altura = int(cfg["altura"])
	externo = bool(cfg["externo"])
	casa = bool(cfg.get("casa", false))
	pontos_monstro.clear(); pontos_npc.clear(); pontos_bau.clear()
	pontos_recurso.clear(); pontos_cama.clear(); pontos_balcao.clear(); escadas.clear()
	portas.clear()
	grade.clear()
	var linhas := str(cfg["ascii"]).strip_edges().split("\n")
	for y in range(linhas.size()):
		var linha: String = linhas[y]
		var fila: Array = []
		for x in range(largura):
			fila.append(linha[x] if x < linha.length() else ("p" if not externo else "."))
		grade.append(fila)
		for x in range(largura):
			var ch: String = fila[x]
			var pos := centro_do_tile(Vector2i(x, y))
			if ch == "P" or ch == "Q":
				spawn_jogador = pos
			elif GRUPOS_MONSTRO.has(ch):
				pontos_monstro.append({"pos": pos, "grupo": ch})
			elif NPCS_MAPA.has(ch):
				pontos_npc.append({"pos": pos, "id": NPCS_MAPA[ch]})
			elif ch == "B":
				pontos_bau.append({"pos": pos, "teste": false})
			elif ch == "T":
				pontos_bau.append({"pos": pos, "teste": true})
			elif ch == "C":
				pontos_cama.append(pos)
			elif ch == "J":
				pontos_balcao.append(pos)
			elif ch == "E":
				escadas.append({"pos": pos, "tipo": "desce"})
			elif ch == "U":
				escadas.append({"pos": pos, "tipo": "sobe"})
			elif PORTAS.has(ch):
				portas.append({"pos": pos, "tile": Vector2i(x, y), "letra": ch})
			if RECURSOS.has(ch):
				pontos_recurso.append({"pos": pos, "tile": Vector2i(x, y), "letra": ch})
	_montar_chao()
	_montar_bordas()
	_montar_colisao()
	queue_redraw()


func letra(x: int, y: int) -> String:
	if y < 0 or y >= grade.size() or x < 0 or x >= largura:
		return "#"
	return grade[y][x]


func solido(x: int, y: int) -> bool:
	return bool(LEGENDA.get(letra(x, y), {}).get("solido", false))


## Colisão que PERTENCE ao mapa. Árvore, rocha, baú e cama ficam de fora:
## cada um tem corpo próprio, que pode sumir junto com o sprite quando
## o recurso é colhido.
func solido_do_mapa(x: int, y: int) -> bool:
	var ch := letra(x, y)
	if COM_NO_PROPRIO.has(ch):
		return false
	return bool(LEGENDA.get(ch, {}).get("solido", false))


func tile_em(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / Dados.TAM_TILE)), int(floor(pos.y / Dados.TAM_TILE)))


func centro_do_tile(t: Vector2i) -> Vector2:
	return Vector2(t.x * Dados.TAM_TILE + Dados.TAM_TILE * 0.5,
			t.y * Dados.TAM_TILE + Dados.TAM_TILE * 0.5)


func tamanho_px() -> Vector2:
	return Vector2(largura * Dados.TAM_TILE, altura * Dados.TAM_TILE)


func fundo_batalha() -> String:
	var cfg: Dictionary = MAPAS[nome_mapa]
	if externo and Relogio.e_noite():
		return str(cfg["fundo_noite"])
	return str(cfg["fundo_dia"])


## Junta tiles sólidos em faixas horizontais para criar poucas formas grandes.
func _montar_colisao() -> void:
	if _corpo != null and is_instance_valid(_corpo):
		_corpo.queue_free()
	_corpo = StaticBody2D.new()
	_corpo.name = "ColisaoMundo"
	_corpo.collision_layer = 1
	_corpo.collision_mask = 0
	add_child(_corpo)
	var formas := 0
	for y in range(grade.size()):
		var x := 0
		while x < largura:
			if not solido_do_mapa(x, y):
				x += 1
				continue
			var inicio := x
			while x < largura and solido_do_mapa(x, y):
				x += 1
			var larg := x - inicio
			var forma := RectangleShape2D.new()
			forma.size = Vector2(larg * Dados.TAM_TILE, Dados.TAM_TILE)
			var cs := CollisionShape2D.new()
			cs.shape = forma
			cs.position = Vector2((inicio + larg * 0.5) * Dados.TAM_TILE, (y + 0.5) * Dados.TAM_TILE)
			_corpo.add_child(cs)
			formas += 1
	print("[mapa] %s: %d formas de colisão" % [nome_mapa, formas])


## Resolve o piso de cada tile uma vez só, para o desenho ficar barato.
func _montar_chao() -> void:
	chao_grade.clear()
	var padrao := CHAO_PADRAO if externo else CHAO_ESGOTO
	for y in range(grade.size()):
		var linha: Array = []
		for x in range(largura):
			linha.append(_resolver_chao(x, y, padrao))
		chao_grade.append(linha)


## O piso de um tile: o seu próprio, se ele for piso. Senão, o que manda
## na vizinhança, procurando em anéis cada vez maiores.
func _resolver_chao(x: int, y: int, padrao: String) -> String:
	var ch: String = grade[y][x]
	if PISO.has(ch):
		return str(PISO[ch])
	for raio in [1, 2, 3]:
		var contagem: Dictionary = {}
		for dy in range(-raio, raio + 1):
			for dx in range(-raio, raio + 1):
				if maxi(absi(dx), absi(dy)) != raio:
					continue
				var nx: int = x + dx
				var ny: int = y + dy
				if nx < 0 or ny < 0 or ny >= grade.size() or nx >= largura:
					continue
				var viz: String = grade[ny][nx]
				if not PISO.has(viz):
					continue
				# os vizinhos de lado pesam mais que os das quinas
				var peso: int = 3 if (dx == 0 or dy == 0) else 1
				var nome: String = str(PISO[viz])
				contagem[nome] = int(contagem.get(nome, 0)) + peso
		if not contagem.is_empty():
			var melhor := ""
			var qt := -1
			for k in contagem.keys():
				if int(contagem[k]) > qt:
					qt = int(contagem[k])
					melhor = str(k)
			return melhor
	var info: Dictionary = LEGENDA.get(ch, {})
	var fixo := str(info.get("chao", ""))
	return fixo if fixo != "" else padrao


## Terreno de um tile, para efeito de transição.
func _terreno_em(x: int, y: int) -> Array:
	var ch: String = grade[y][x]
	var piso: String = str(TERRENO_LETRA.get(ch, chao_grade[y][x]))
	return TERRENO.get(piso, ["", 2])


## Decide, uma vez só, quais peças de borda cada tile recebe.
func _montar_bordas() -> void:
	bordas_grade.clear()
	for y in range(grade.size()):
		var linha: Array = []
		for x in range(largura):
			linha.append(_bordas_de(x, y))
		bordas_grade.append(linha)


func _bordas_de(x: int, y: int) -> Array:
	var ch: String = grade[y][x]
	# borda só em chão e água; em cima de móvel ou parede não faz sentido
	if not (PISO.has(ch) or TERRENO_LETRA.has(ch)):
		return []
	var meu: Array = _terreno_em(x, y)
	var saida: Array = []
	for lista in [LADOS, QUINAS]:
		for d in lista:
			var nx: int = x + int(d[0])
			var ny: int = y + int(d[1])
			if nx < 0 or ny < 0 or ny >= grade.size() or nx >= largura:
				continue
			var viz: Array = _terreno_em(nx, ny)
			if str(viz[0]) == "" or int(viz[1]) <= int(meu[1]):
				continue
			saida.append("mapa/borda_%s_%s.png" % [str(viz[0]), str(d[2])])
	return saida


func _tex(caminho: String) -> Texture2D:
	if not _texturas.has(caminho):
		_texturas[caminho] = Dados.carregar_textura(caminho)
	return _texturas[caminho]


func _draw() -> void:
	var t := float(Dados.TAM_TILE)
	for y in range(grade.size()):
		for x in range(largura):
			var ch: String = grade[y][x]
			var info: Dictionary = LEGENDA.get(ch, {})
			var p := Vector2(x * t, y * t)
			var chao: String = str(chao_grade[y][x])
			if chao != "":
				draw_texture(_tex(chao), p)
			if info.has("sprite") and not COM_NO_PROPRIO.has(ch) and not PISO.has(ch):
				draw_texture(_tex(info["sprite"]), p)
			for b in bordas_grade[y][x]:
				draw_texture(_tex(str(b)), p)
