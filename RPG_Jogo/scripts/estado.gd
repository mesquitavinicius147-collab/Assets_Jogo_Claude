extends Node
##============================================================================
## ESTADO  —  tudo que o jogador tem: níveis, vida, itens, equipe e casa.
## É um autoload: qualquer script do jogo acessa como  Estado.alguma_coisa
##============================================================================

signal habilidade_subiu(id: String, nivel: int)
signal xp_ganho(id: String, quantidade: int)
signal inventario_mudou()
signal vitais_mudaram()
signal equipe_mudou()
signal equipamento_mudou()
signal stamina_mudou()
signal mensagem(texto: String)
signal item_solto(id: String)     # o menu pediu: quem põe no chão é o principal

const SLOTS_INVENTARIO := 28
const CAMINHO_SAVE := "user://save_rpg.json"

var habilidades: Dictionary = {}      # id -> xp acumulado
var vida: int = 0
var mana: int = 0
var moedas: int = 25
var inventario: Array = []            # cada slot: {} vazio ou {"id": String, "qtd": int}
var equipe: Array = []                # NPCs recrutados
var quartos_total: int = 2            # quartos construídos na casa
var equipado: Dictionary = {}
var stamina: float = 100.0
var baus: Dictionary = {}        # chave -> [{"id", "qtd"}] ainda lá dentro
var loja_estoque: Dictionary = {}
var loja_dia: int = -1
var mortes: int = 0
var marcos: Dictionary = {}      # feitos que ficam: "selo_chefe" = porta do chefe aberta
var itens_chao: Dictionary = {}  # mapa -> [{"id", "x", "y"}] soltos no chão
var monstros_derrotados: int = 0

func _ready() -> void:
	novo_jogo()

func novo_jogo() -> void:
	habilidades.clear()
	for id in Dados.HABILIDADES:
		habilidades[id] = 0
	# Vida começa no nível 10, como no RuneScape.
	habilidades["hitpoints"] = Dados.xp_para_nivel(10)
	inventario.clear()
	inventario.resize(SLOTS_INVENTARIO)
	for i in range(SLOTS_INVENTARIO):
		inventario[i] = {}
	equipe.clear()
	moedas = 25
	quartos_total = 2
	baus.clear()
	marcos.clear()
	itens_chao.clear()
	loja_estoque.clear()
	loja_dia = -1
	mortes = 0
	monstros_derrotados = 0
	equipado = {}
	for slot in Dados.SLOTS:
		equipado[slot] = ""
	stamina = 100.0
	adicionar_item("pocao_vida", 3)
	adicionar_item("pao", 5)
	# itens de desenvolvedor, para você testar o jogo sem sofrer
	adicionar_item("espada_dev", 1)
	adicionar_item("armadura_dev", 1)
	vida = vida_max()
	mana = mana_max()

# ------------------------------------------------------------------ NÍVEIS
func nivel(id: String) -> int:
	return Dados.nivel_por_xp(int(habilidades.get(id, 0)))

func dar_xp(id: String, quantidade: int) -> void:
	if not habilidades.has(id) or quantidade <= 0:
		return
	var antes := nivel(id)
	habilidades[id] = int(habilidades[id]) + quantidade
	xp_ganho.emit(id, quantidade)
	var depois := nivel(id)
	if depois > antes:
		habilidade_subiu.emit(id, depois)
		var nome: String = Dados.HABILIDADES[id]["nome"]
		mensagem.emit("Parabéns! %s subiu para o nível %d." % [nome, depois])
		if id == "hitpoints":
			# ganhar nível de vida cura a diferença, para não punir o jogador
			vida += 9
			vitais_mudaram.emit()

# --------------------------------------------------------------- EQUIPAMENTO
## Soma de um bônus entre todas as peças equipadas.
func bonus(campo: String) -> float:
	var total := 0.0
	for slot in Dados.SLOTS:
		var id: String = str(equipado.get(slot, ""))
		if id != "" and Dados.EQUIPAMENTOS.has(id):
			total += float(Dados.EQUIPAMENTOS[id].get(campo, 0.0))
	return total


## Equipa a peça. Se ela cabe em mais de um slot (acessórios), usa o primeiro
## que estiver livre; se nenhum estiver, troca pelo primeiro.
func equipar(id: String, slot_forcado: String = "") -> bool:
	if not Dados.EQUIPAMENTOS.has(id) or contar_item(id) <= 0:
		return false
	var opcoes: Array = Dados.slots_possiveis(id)
	if slot_forcado != "" and opcoes.has(slot_forcado):
		opcoes = [slot_forcado]
	var slot: String = str(opcoes[0])
	for cand in opcoes:
		if str(equipado.get(cand, "")) == "":
			slot = str(cand)
			break
	var antigo: String = str(equipado.get(slot, ""))
	if antigo != "":
		adicionar_item(antigo, 1)
	remover_item(id, 1)
	equipado[slot] = id
	vida = clampi(vida, 1, vida_max())
	equipamento_mudou.emit()
	vitais_mudaram.emit()
	mensagem.emit("Você equipou %s." % Dados.ITENS[id]["nome"])
	return true


func desequipar(slot: String) -> bool:
	var id: String = str(equipado.get(slot, ""))
	if id == "":
		return false
	equipado[slot] = ""
	adicionar_item(id, 1)
	vida = clampi(vida, 1, vida_max())
	equipamento_mudou.emit()
	vitais_mudaram.emit()
	mensagem.emit("Você guardou %s." % Dados.ITENS[id]["nome"])
	return true


# ------------------------------------------------------------------ STATUS
# Estas fórmulas foram validadas em simulação. Mexer aqui muda o jogo inteiro.
# O equipamento entra como soma por cima do nível.
func vida_max() -> int:   return 48 + nivel("hitpoints") * 9 + int(bonus("vida"))
func mana_max() -> int:   return 20 + nivel("magic") * 4
func atq() -> float:      return 4.0 + nivel("attack") * 1.4 + bonus("atq")
func defesa() -> float:   return 2.0 + nivel("defence") * 0.9 + bonus("def")
func mag() -> float:      return 3.0 + nivel("magic") * 1.4 + bonus("mag")
func def_mag() -> float:  return 1.0 + nivel("magic") * 0.8 + bonus("def") * 0.5
func velocidade() -> float: return 10.0

func curar(q: int) -> void:
	vida = clampi(vida + q, 0, vida_max())
	vitais_mudaram.emit()

func gastar_mana(q: int) -> bool:
	if mana < q:
		return false
	mana -= q
	vitais_mudaram.emit()
	return true

const STAMINA_MAX := 100.0
const STAMINA_GASTO := 26.0      # por segundo correndo
const STAMINA_GANHO := 19.0      # por segundo parado ou andando
const STAMINA_MINIMA := 22.0     # abaixo disso precisa recuperar até aqui

var _exausto: bool = false

## Devolve true se ainda dá para correr neste quadro.
func gastar_stamina(delta: float) -> bool:
	if _exausto:
		return false
	stamina = maxf(0.0, stamina - STAMINA_GASTO * delta)
	if stamina <= 0.0:
		_exausto = true
		mensagem.emit("Você está sem fôlego.")
	stamina_mudou.emit()
	return not _exausto


func recuperar_stamina(delta: float) -> void:
	if stamina >= STAMINA_MAX:
		return
	stamina = minf(STAMINA_MAX, stamina + STAMINA_GANHO * delta)
	if _exausto and stamina >= STAMINA_MINIMA:
		_exausto = false
	stamina_mudou.emit()


func esta_exausto() -> bool:
	return _exausto


## Um baú é identificado pelo mapa e pelo tile. Assim ele continua vazio
## quando você sai e volta do esgoto.
## Conteúdo de um baú. Na primeira vez sorteia, e guarda: voltar depois
## mostra exatamente o que ficou lá dentro.
func conteudo_bau(chave: String, teste: bool = false, simples: bool = false) -> Array:
	if baus.has(chave):
		return baus[chave]
	var lista: Array = []
	if teste:
		for id in Dados.EQUIPAMENTOS.keys():
			if Dados.ITENS.has(id):
				lista.append({"id": str(id), "qtd": 1})
		lista.append({"id": "pocao_vida", "qtd": 5})
		lista.append({"id": "pocao_mana", "qtd": 5})
		# para testar a porta do chefe (até o jogo ter como conseguir e juntar)
		for id in ["selo_frag_vento", "selo_frag_agua", "selo_frag_fogo", "selo_dragao"]:
			lista.append({"id": id, "qtd": 1})
	else:
		# a chave vira semente: o mesmo baú rende sempre o mesmo achado
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(chave)
		for entrada in Dados.LOOT_BAU:
			var q := rng.randi_range(int(entrada[1]), int(entrada[2]))
			if q > 0:
				lista.append({"id": str(entrada[0]), "qtd": q})
		# baú "simples" só dá poção, comida, moeda e material
		if not simples and rng.randf() < 0.35:
			var pecas: Array = Dados.EQUIPAMENTOS.keys()
			lista.append({"id": str(pecas[rng.randi() % pecas.size()]), "qtd": 1})
	baus[chave] = lista
	return lista


## Tira uma pilha do baú e põe na mochila. Devolve o id, ou "" se não deu.
func retirar_do_bau(chave: String, indice: int) -> String:
	var lista: Array = baus.get(chave, [])
	if indice < 0 or indice >= lista.size():
		return ""
	var item: Dictionary = lista[indice]
	if not adicionar_item(str(item["id"]), int(item["qtd"])):
		mensagem.emit("Mochila cheia.")
		return ""
	lista.remove_at(indice)
	baus[chave] = lista
	return str(item["id"])


## Esvazia o baú de uma vez. Devolve quantas pilhas saíram.
func esvaziar_bau(chave: String) -> int:
	var lista: Array = baus.get(chave, [])
	var n := 0
	var sobra: Array = []
	for item in lista:
		if adicionar_item(str(item["id"]), int(item["qtd"])):
			n += 1
		else:
			sobra.append(item)
	baus[chave] = sobra
	if not sobra.is_empty():
		mensagem.emit("Mochila cheia: sobrou coisa no baú.")
	return n


## Já foi aberto e não restou nada lá dentro.
func bau_vazio(chave: String) -> bool:
	return baus.has(chave) and (baus[chave] as Array).is_empty()


func chave_bau(mapa_nome: String, tile: Vector2i) -> String:
	return "%s:%d,%d" % [mapa_nome, tile.x, tile.y]


# ------------------------------------------------------------------- LOJA
## Repõe o que é diário quando vira o dia. Peça única, uma vez comprada,
## some do estoque para sempre.
func preparar_loja() -> void:
	if loja_dia == Relogio.dias:
		return
	loja_dia = Relogio.dias
	for linha in Dados.LOJA:
		var id: String = str(linha["id"])
		if bool(linha.get("diario", false)):
			loja_estoque[id] = int(linha["estoque"])
		elif not loja_estoque.has(id):
			loja_estoque[id] = int(linha["estoque"])


func estoque_de(id: String) -> int:
	return int(loja_estoque.get(id, 0))


func estoque_maximo(id: String) -> int:
	for linha in Dados.LOJA:
		if str(linha["id"]) == id:
			return int(linha["estoque"])
	return 0


func preco_de(id: String) -> int:
	for linha in Dados.LOJA:
		if str(linha["id"]) == id:
			return int(linha["preco"])
	return 0


func preco_venda(id: String) -> int:
	return maxi(1, int(round(float(Dados.ITENS.get(id, {}).get("valor", 1)) * Dados.FATOR_VENDA)))


## Compra uma unidade. Devolve [deu_certo, motivo].
func comprar(id: String) -> Array:
	if estoque_de(id) <= 0:
		return [false, "Acabou o estoque disso."]
	var preco := preco_de(id)
	if moedas < preco:
		return [false, "Faltam %d moedas." % (preco - moedas)]
	if not adicionar_item(id, 1):
		return [false, "Sua mochila está cheia."]
	moedas -= preco
	loja_estoque[id] = estoque_de(id) - 1
	inventario_mudou.emit()
	mensagem.emit("Comprou %s por %d moedas." % [str(Dados.ITENS[id]["nome"]), preco])
	return [true, ""]


## Vende uma unidade do que você tem.
func vender(id: String) -> Array:
	if contar_item(id) <= 0:
		return [false, "Você não tem esse item."]
	if id == "moeda":
		return [false, "Moeda não se vende."]
	if bool(Dados.ITENS.get(id, {}).get("chave", false)):
		return [false, "Isso não se vende."]
	var ganho := preco_venda(id)
	remover_item(id, 1)
	moedas += ganho
	inventario_mudou.emit()
	mensagem.emit("Vendeu %s por %d moedas." % [str(Dados.ITENS[id]["nome"]), ganho])
	return [true, ""]


func restaurar_tudo() -> void:
	stamina = STAMINA_MAX
	_exausto = false
	vida = vida_max()
	mana = mana_max()
	for n in equipe:
		n["vida"] = vida_max_npc(n)
	vitais_mudaram.emit()

# -------------------------------------------------------------- INVENTÁRIO
func adicionar_item(id: String, qtd: int = 1) -> bool:
	if not Dados.ITENS.has(id):
		return false
	if id == "moeda":
		moedas += qtd
		inventario_mudou.emit()
		return true
	var empilha: bool = Dados.ITENS[id].get("empilha", false)
	if empilha:
		for slot in inventario:
			if slot.get("id", "") == id:
				slot["qtd"] = int(slot["qtd"]) + qtd
				inventario_mudou.emit()
				return true
	for i in range(SLOTS_INVENTARIO):
		if inventario[i].is_empty():
			inventario[i] = {"id": id, "qtd": qtd if empilha else 1}
			inventario_mudou.emit()
			return true
	mensagem.emit("Seu inventário está cheio.")
	return false

func contar_item(id: String) -> int:
	if id == "moeda":
		return moedas
	var total := 0
	for slot in inventario:
		if slot.get("id", "") == id:
			total += int(slot["qtd"])
	return total

func remover_item(id: String, qtd: int = 1) -> bool:
	if id == "moeda":
		if moedas < qtd: return false
		moedas -= qtd
		inventario_mudou.emit()
		return true
	if contar_item(id) < qtd:
		return false
	var falta := qtd
	for i in range(SLOTS_INVENTARIO):
		if falta <= 0: break
		if inventario[i].get("id", "") == id:
			var tem := int(inventario[i]["qtd"])
			var tira: int = mini(tem, falta)
			falta -= tira
			if tem - tira <= 0:
				inventario[i] = {}
			else:
				inventario[i]["qtd"] = tem - tira
	inventario_mudou.emit()
	return true

## Usa um item consumível. Devolve true se algo aconteceu.
func usar_item(id: String) -> bool:
	if not Dados.ITENS.has(id) or contar_item(id) <= 0:
		return false
	var dados: Dictionary = Dados.ITENS[id]
	var usou := false
	if dados.has("cura"):
		# com a vida cheia o clique simplesmente não faz nada:
		# melhor isso do que torrar a poção
		if vida >= vida_max():
			return false
		curar(int(dados["cura"]))
		mensagem.emit("Você usou %s e recuperou vida." % dados["nome"])
		usou = true
	elif dados.has("mana"):
		if mana >= mana_max():
			return false
		mana = clampi(mana + int(dados["mana"]), 0, mana_max())
		vitais_mudaram.emit()
		mensagem.emit("Você usou %s e recuperou mana." % dados["nome"])
		usou = true
	if usou:
		remover_item(id, 1)
	return usou

# --------------------------------------------------------------- MAGIAS
func magias_disponiveis() -> Array:
	var lista := []
	for id in Dados.MAGIAS:
		if nivel("magic") >= int(Dados.MAGIAS[id]["nivel"]):
			lista.append(id)
	return lista

# ----------------------------------------------------------------- EQUIPE
func vida_max_npc(n: Dictionary) -> int:
	var base: Dictionary = Dados.NPCS[n["id"]]["base"]
	var mult: float = Dados.RANK_MULT[n["rank"]]
	return int(round(float(base["hp"]) * mult))

func status_npc(n: Dictionary) -> Dictionary:
	var base: Dictionary = Dados.NPCS[n["id"]]["base"]
	var mult: float = Dados.RANK_MULT[n["rank"]]
	# Lealdade alta dá um bônus pequeno: cuidar deles compensa de verdade.
	var bonus := 1.0 + (float(n.get("lealdade", 50)) - 50.0) / 250.0
	return {
		"hp":   int(round(float(base["hp"]) * mult)),
		"atq":  float(base["atq"]) * mult * bonus,
		"def":  float(base["def"]) * mult,
		"mag":  float(base["mag"]) * mult * bonus,
		"defm": float(base["defm"]) * mult,
		"vel":  float(base["vel"]),
	}

func tem_quarto_livre() -> bool:
	return equipe.size() < quartos_total

func recrutar(id_npc: String) -> void:
	var d: Dictionary = Dados.NPCS[id_npc]
	var n := {
		"id": id_npc,
		"rank": "E",
		"xp_rank": 0,
		"lealdade": 50,
		"linha": d.get("linha", "frente"),
		"quarto": equipe.size(),
		"vida": 0,
	}
	n["vida"] = vida_max_npc(n)
	equipe.append(n)
	equipe_mudou.emit()
	mensagem.emit("%s entrou para a sua equipe." % d["nome"])

func esta_na_equipe(id_npc: String) -> bool:
	for n in equipe:
		if n["id"] == id_npc:
			return true
	return false

## XP de batalha para os NPCs. Sobe o rank quando atinge o limite.
func dar_xp_equipe(quantidade: int) -> void:
	for n in equipe:
		n["xp_rank"] = int(n["xp_rank"]) + quantidade
		var rank: String = n["rank"]
		var limite: int = Dados.RANK_XP[rank]
		while limite > 0 and int(n["xp_rank"]) >= limite:
			n["xp_rank"] = int(n["xp_rank"]) - limite
			var i: int = Dados.RANKS.find(rank)
			if i < Dados.RANKS.size() - 1:
				rank = Dados.RANKS[i + 1]
				n["rank"] = rank
				n["vida"] = vida_max_npc(n)
				mensagem.emit("%s evoluiu para o rank %s!" % [Dados.NPCS[n["id"]]["nome"], rank])
			limite = Dados.RANK_XP[rank]
			if i >= Dados.RANKS.size() - 1:
				break
	equipe_mudou.emit()

func mudar_lealdade(n: Dictionary, delta: int) -> void:
	n["lealdade"] = clampi(int(n.get("lealdade", 50)) + delta, 0, 100)
	equipe_mudou.emit()

# ------------------------------------------------------------- SALVAR/CARREGAR
func salvar() -> void:
	var d := {
		"habilidades": habilidades, "vida": vida, "mana": mana, "moedas": moedas,
		"inventario": inventario, "equipe": equipe, "quartos_total": quartos_total,
		"mortes": mortes, "monstros_derrotados": monstros_derrotados,
		"equipado": equipado, "hora": Relogio.hora, "dias": Relogio.dias,
		"marcos": marcos, "itens_chao": itens_chao,
		"baus": baus, "loja_estoque": loja_estoque, "loja_dia": loja_dia,
	}
	var f := FileAccess.open(CAMINHO_SAVE, FileAccess.WRITE)
	if f == null:
		mensagem.emit("Não consegui salvar.")
		return
	f.store_string(JSON.stringify(d))
	f.close()
	mensagem.emit("Jogo salvo.")

func carregar() -> bool:
	if not FileAccess.file_exists(CAMINHO_SAVE):
		mensagem.emit("Nenhum save encontrado.")
		return false
	var f := FileAccess.open(CAMINHO_SAVE, FileAccess.READ)
	if f == null:
		return false
	var txt := f.get_as_text()
	f.close()
	var d = JSON.parse_string(txt)
	if typeof(d) != TYPE_DICTIONARY:
		mensagem.emit("Save corrompido.")
		return false
	for id in Dados.HABILIDADES:
		habilidades[id] = int(d.get("habilidades", {}).get(id, 0))
	moedas = int(d.get("moedas", 0))
	quartos_total = int(d.get("quartos_total", 2))
	mortes = int(d.get("mortes", 0))
	monstros_derrotados = int(d.get("monstros_derrotados", 0))
	inventario.clear()
	inventario.resize(SLOTS_INVENTARIO)
	var inv_salvo: Array = d.get("inventario", [])
	for i in range(SLOTS_INVENTARIO):
		if i < inv_salvo.size() and typeof(inv_salvo[i]) == TYPE_DICTIONARY and inv_salvo[i].has("id"):
			inventario[i] = {"id": str(inv_salvo[i]["id"]), "qtd": int(inv_salvo[i]["qtd"])}
		else:
			inventario[i] = {}
	equipe.clear()
	for n in d.get("equipe", []):
		if typeof(n) == TYPE_DICTIONARY and Dados.NPCS.has(str(n.get("id", ""))):
			equipe.append({
				"id": str(n["id"]), "rank": str(n.get("rank", "E")),
				"xp_rank": int(n.get("xp_rank", 0)), "lealdade": int(n.get("lealdade", 50)),
				"linha": str(n.get("linha", "frente")), "quarto": int(n.get("quarto", 0)),
				"vida": int(n.get("vida", 1)),
			})
	baus.clear()
	# formato novo: a chave guarda o que ainda está dentro
	var bs = d.get("baus", {})
	if typeof(bs) == TYPE_DICTIONARY:
		for k in bs.keys():
			var lista: Array = []
			for item in bs[k]:
				if typeof(item) == TYPE_DICTIONARY and item.has("id"):
					lista.append({"id": str(item["id"]), "qtd": int(item.get("qtd", 1))})
			baus[str(k)] = lista
	# save antigo: só sabia que o baú tinha sido aberto, então fica vazio
	var antigo = d.get("baus_abertos", {})
	if typeof(antigo) == TYPE_DICTIONARY:
		for k in antigo.keys():
			if not baus.has(str(k)):
				baus[str(k)] = []
	marcos.clear()
	var mc = d.get("marcos", {})
	if typeof(mc) == TYPE_DICTIONARY:
		for k in mc.keys():
			marcos[str(k)] = bool(mc[k])
	itens_chao.clear()
	var ic = d.get("itens_chao", {})
	if typeof(ic) == TYPE_DICTIONARY:
		for k in ic.keys():
			var soltos: Array = []
			for item in ic[k]:
				if typeof(item) == TYPE_DICTIONARY and Dados.ITENS.has(str(item.get("id", ""))):
					soltos.append({"id": str(item["id"]), "x": float(item.get("x", 0)), "y": float(item.get("y", 0))})
			itens_chao[str(k)] = soltos
	loja_estoque.clear()
	var le = d.get("loja_estoque", {})
	if typeof(le) == TYPE_DICTIONARY:
		for k in le.keys():
			loja_estoque[str(k)] = int(le[k])
	loja_dia = int(d.get("loja_dia", -1))
	var eq_salvo = d.get("equipado", {})
	equipado = {}
	for slot in Dados.SLOTS:
		equipado[slot] = ""
	stamina = 100.0
	if typeof(eq_salvo) == TYPE_DICTIONARY:
		for slot in Dados.SLOTS:
			var id_eq: String = str(eq_salvo.get(slot, ""))
			if Dados.EQUIPAMENTOS.has(id_eq):
				equipado[slot] = id_eq
	Relogio.hora = clampf(float(d.get("hora", 8.0)), 0.0, 24.0)
	Relogio.dias = maxi(1, int(d.get("dias", 1)))
	vida = clampi(int(d.get("vida", vida_max())), 1, vida_max())
	mana = clampi(int(d.get("mana", mana_max())), 0, mana_max())
	inventario_mudou.emit()
	vitais_mudaram.emit()
	equipe_mudou.emit()
	equipamento_mudou.emit()
	mensagem.emit("Jogo carregado.")
	return true
