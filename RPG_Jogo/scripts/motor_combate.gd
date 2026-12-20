extends RefCounted
##============================================================================
## MOTOR DE COMBATE  —  LÓGICA PURA, SEM NADA DE TELA
##============================================================================
## Este arquivo não conhece sprites, botões nem animação. Ele só sabe fazer
## a conta do combate e dizer o que aconteceu.
##
## É de propósito: se um dia você quiser trocar a tela de batalha por combate
## em tempo real no mapa, este arquivo continua igual. Só a apresentação muda.
##============================================================================

var aliados: Array = []
var inimigos: Array = []
var ordem: Array = []        # fila do turno atual
var indice: int = 0
var turno: int = 1

## Cria um combatente a partir dos dados do jogador.
func do_jogador() -> Dictionary:
	return {
		"nome": "Você", "sprite": "personagens/jogador.png",
		"vida": Estado.vida, "vida_max": Estado.vida_max(),
		"atq": Estado.atq(), "def": Estado.defesa(),
		"mag": Estado.mag(), "defm": Estado.def_mag(),
		"vel": Estado.velocidade(), "linha": "frente",
		"aliado": true, "jogador": true, "ref": null, "chave": "",
	}

## Cria um combatente a partir de um NPC da equipe.
func do_npc(n: Dictionary) -> Dictionary:
	var d: Dictionary = Dados.NPCS[n["id"]]
	var s: Dictionary = Estado.status_npc(n)
	return {
		"nome": d["nome"], "sprite": d["sprite"],
		"vida": clampi(int(n.get("vida", s["hp"])), 0, int(s["hp"])),
		"vida_max": int(s["hp"]),
		"atq": s["atq"], "def": s["def"], "mag": s["mag"], "defm": s["defm"],
		"vel": s["vel"], "linha": str(n.get("linha", "frente")),
		"aliado": true, "jogador": false, "ref": n, "chave": str(n["id"]),
		"cura_aliados": d.get("cura_aliados", false),
		"arquetipo": d["arquetipo"],
	}

## Cria um combatente a partir de um monstro do catálogo.
func do_monstro(id: String) -> Dictionary:
	var d: Dictionary = Dados.MONSTROS[id]
	return {
		"nome": d["nome"], "sprite": d["sprite"],
		"vida": int(d["hp"]), "vida_max": int(d["hp"]),
		"atq": float(d["atq"]), "def": float(d["def"]),
		"mag": float(d["mag"]), "defm": float(d["defm"]),
		"vel": float(d["vel"]), "linha": "frente",
		"aliado": false, "jogador": false, "ref": null, "chave": id,
		"xp": int(d["xp"]),
	}

func iniciar(lista_aliados: Array, lista_inimigos: Array) -> void:
	aliados = lista_aliados
	inimigos = lista_inimigos
	turno = 1
	_nova_rodada()

func _nova_rodada() -> void:
	ordem = []
	for c in aliados + inimigos:
		c["defendendo"] = false
		if c["vida"] > 0:
			# A iniciativa é sorteada UMA vez por rodada e guardada.
			# Sortear dentro do comparador daria uma ordem inconsistente.
			c["iniciativa"] = float(c["vel"]) + randf() * 3.0
			ordem.append(c)
	ordem.sort_custom(_comparar_iniciativa)
	indice = 0

## Quem age agora. Devolve null se a rodada acabou.
func atual():
	while indice < ordem.size():
		var c = ordem[indice]
		if c["vida"] > 0:
			return c
		indice += 1
	return null

## Passa para o próximo combatente. Devolve true se começou uma rodada nova.
func avancar() -> bool:
	indice += 1
	if atual() == null:
		turno += 1
		_nova_rodada()
		return true
	return false

func _comparar_iniciativa(a: Dictionary, b: Dictionary) -> bool:
	return float(a["iniciativa"]) > float(b["iniciativa"])


func vivos(lista: Array) -> Array:
	var r: Array = []
	for c in lista:
		if int(c["vida"]) > 0:
			r.append(c)
	return r

func situacao() -> String:
	if vivos(inimigos).is_empty(): return "vitoria"
	if vivos(aliados).is_empty():  return "derrota"
	return "andamento"

# --------------------------------------------------------------------- DANO
## Fórmula única do jogo. Validada em simulação de 800 batalhas por confronto.
func calcular_dano(atacante: Dictionary, alvo: Dictionary, mult: float, fisico: bool) -> int:
	var poder: float = float(atacante["atq"]) if fisico else float(atacante["mag"])
	var resist: float = float(alvo["def"]) if fisico else float(alvo["defm"])
	var base: float = poder * mult - resist * 0.7
	if fisico:
		# A linha de trás troca dano por segurança, nos dois sentidos.
		if atacante["linha"] == "tras": base *= 0.70
		if alvo["linha"] == "tras":     base *= 0.70
	if alvo.get("defendendo", false):
		base *= 0.5
	return maxi(1, int(round(base * randf_range(0.85, 1.15))))

# ------------------------------------------------------------------- AÇÕES
## Executa uma ação e devolve uma lista de EVENTOS, não de texto.
## Cada evento é {"tipo": ..., "alvo": combatente, "valor": int}.
## A tela usa isso para saber onde colocar o número e qual animação tocar.
## Tipos: "dano", "cura", "morte", "aviso".
func executar(ator: Dictionary, acao: Dictionary) -> Array:
	var ev: Array = []
	match str(acao.get("tipo", "atacar")):
		"atacar":
			var alvo: Dictionary = acao["alvo"]
			var d := calcular_dano(ator, alvo, 1.0, true)
			alvo["vida"] = maxi(0, int(alvo["vida"]) - d)
			ev.append({"tipo": "dano", "alvo": alvo, "valor": d})
			if int(alvo["vida"]) == 0:
				ev.append({"tipo": "morte", "alvo": alvo, "valor": 0})

		"magia":
			var id: String = str(acao["id"])
			var m: Dictionary = Dados.MAGIAS[id]
			ev.append({"tipo": "aviso", "alvo": ator, "valor": 0, "texto": str(m["nome"])})
			if m.has("cura"):
				var alvo_c: Dictionary = acao["alvo"]
				var q: int = int(m["cura"]) + int(round(float(ator["mag"]) * 0.5))
				var antes: int = int(alvo_c["vida"])
				alvo_c["vida"] = mini(int(alvo_c["vida_max"]), antes + q)
				ev.append({"tipo": "cura", "alvo": alvo_c, "valor": int(alvo_c["vida"]) - antes})
			elif str(m["alvos"]) == "todos":
				var lado: Array = inimigos if ator["aliado"] else aliados
				for alvo_t in vivos(lado):
					var dt := calcular_dano(ator, alvo_t, float(m["mult"]), false)
					alvo_t["vida"] = maxi(0, int(alvo_t["vida"]) - dt)
					ev.append({"tipo": "dano", "alvo": alvo_t, "valor": dt})
					if int(alvo_t["vida"]) == 0:
						ev.append({"tipo": "morte", "alvo": alvo_t, "valor": 0})
			else:
				var alvo_m: Dictionary = acao["alvo"]
				var dm := calcular_dano(ator, alvo_m, float(m["mult"]), false)
				alvo_m["vida"] = maxi(0, int(alvo_m["vida"]) - dm)
				ev.append({"tipo": "dano", "alvo": alvo_m, "valor": dm})
				if int(alvo_m["vida"]) == 0:
					ev.append({"tipo": "morte", "alvo": alvo_m, "valor": 0})

		"item":
			var item: String = str(acao["id"])
			var dados_item: Dictionary = Dados.ITENS[item]
			if dados_item.has("cura"):
				var antes_i: int = int(ator["vida"])
				ator["vida"] = mini(int(ator["vida_max"]), antes_i + int(dados_item["cura"]))
				ev.append({"tipo": "cura", "alvo": ator, "valor": int(ator["vida"]) - antes_i})
			Estado.remover_item(item, 1)

		"defender":
			ator["defendendo"] = true
			ev.append({"tipo": "aviso", "alvo": ator, "valor": 0, "texto": "Defendendo"})

	return ev


# ------------------------------------------------------------------ IA
## Decide o que um combatente controlado pela máquina vai fazer.
func ia_escolher(ator: Dictionary) -> Dictionary:
	var lado_inimigo: Array = vivos(inimigos) if ator["aliado"] else vivos(aliados)
	var lado_proprio: Array = vivos(aliados) if ator["aliado"] else vivos(inimigos)
	if lado_inimigo.is_empty():
		return {"tipo": "defender"}

	# Curandeira: se alguém do time estiver abaixo de 45% de vida, cura.
	if ator.get("cura_aliados", false):
		var pior: Dictionary = {}
		var menor := 1.0
		for c in lado_proprio:
			var frac := float(c["vida"]) / float(c["vida_max"])
			if frac < menor:
				menor = frac
				pior = c
		if not pior.is_empty() and menor < 0.45:
			return {"tipo": "magia", "id": "cura", "alvo": pior}

	# Prefere atacar quem está na linha de frente. Só alcança a de trás
	# quando não sobrou ninguém na frente — é isso que torna a formação útil.
	var frente: Array = []
	for c in lado_inimigo:
		if str(c["linha"]) == "frente":
			frente.append(c)
	var candidatos: Array = frente if not frente.is_empty() else lado_inimigo
	var alvo: Dictionary = candidatos[randi() % candidatos.size()]

	# Quem tem magia forte usa magia; os outros batem.
	if float(ator["mag"]) > float(ator["atq"]):
		return {"tipo": "magia", "id": "faisca", "alvo": alvo}
	return {"tipo": "atacar", "alvo": alvo}
