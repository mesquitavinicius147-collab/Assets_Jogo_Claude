extends Node2D
##  SAÍDA — a beira do mapa que leva para outro mapa.
##  Deixe "destino" vazio enquanto o outro mapa não existe: o jogador
##  chega na saída e nada acontece, sem erro.
@export var destino: String = ""
@export_range(1, 12) var blocos_largura: int = 2
@export_range(1, 12) var blocos_altura: int = 2


func dados_do_objeto() -> Dictionary:
	return {"tipo": "saida", "destino": destino,
		"bl": blocos_largura, "ba": blocos_altura}
