extends Node2D
##  BAÚ — o conteúdo é sorteado uma vez e fica guardado no save.
##  "simples" tira a chance de sair peça de equipamento: só poção,
##  comida, moeda e material.
##  "teste" enche de tudo que existe — serve só para você testar.
@export var simples: bool = true
@export var teste: bool = false


## Desenho do baú (ex.: "bau_bronze"). Vazio = o baú simples antigo.
@export var modelo: String = ""
## Conteúdo fixo, "item:quantidade". Vazio = sorteado.
@export var conteudo: PackedStringArray = []


func dados_do_objeto() -> Dictionary:
	return {"tipo": "bau", "simples": simples, "teste": teste,
		"modelo": modelo, "conteudo": conteudo}
