extends Node2D
##  ENFEITE — qualquer peça solta do jogo (barril, rede, cerca, lampião,
##  junco, varal de peixes, ponte, placa...). Escreva o nome do arquivo
##  sem a pasta e sem .png, por exemplo: barril, juncos, poste_lampiao.
##  Marque "bloqueia" se o jogador não puder passar por cima.
@export var sprite: String = "barril"
@export var bloqueia: bool = false


func dados_do_objeto() -> Dictionary:
	return {"tipo": "enfeite", "sprite": "mapa/%s.png" % sprite,
		"bloqueia": bloqueia}
