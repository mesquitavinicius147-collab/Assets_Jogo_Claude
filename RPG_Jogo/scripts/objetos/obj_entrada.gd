extends Node2D
##  ENTRADA DE CAVERNA / MINA / MASMORRA.
##  O PONTO DESTE NÓ é a BOCA: ponha-o no bloco em que o jogador entra.
##  "destino" é o mapa de dentro; vazio = ainda não leva a lugar nenhum
##  (o jogador chega até a boca e nada acontece).
@export_enum("entrada_caverna", "entrada_mina", "entrada_masmorra")
var modelo: String = "entrada_caverna"
@export var destino: String = ""
@export_range(4.0, 12.0, 0.1) var largura_tiles: float = 6.0
@export_range(2, 12) var blocos_largura: int = 5
@export_range(2, 8) var blocos_altura: int = 3


func dados_do_objeto() -> Dictionary:
	return {"tipo": "casa", "sprite": "mapa/%s.png" % modelo,
		"destino": destino, "largura_tiles": largura_tiles,
		"bl": blocos_largura, "ba": blocos_altura}
