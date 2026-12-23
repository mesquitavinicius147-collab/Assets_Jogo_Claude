extends Node2D
##  ENTRADA DE CAVERNA / MINA / MASMORRA.
##  O PONTO DESTE NÓ é a BOCA: ponha-o no bloco em que o jogador entra.
##  "destino" é o mapa de dentro; vazio = ainda não leva a lugar nenhum
##  (o jogador chega até a boca e nada acontece).
@export_enum("entrada_caverna", "entrada_mina", "entrada_masmorra", "entrada_chefe")
var modelo: String = "entrada_caverna"
@export var destino: String = ""
## Porta trancada até este feito acontecer (ex.: "selo_chefe"). Vazio = aberta.
@export var tranca: String = ""
## 0 = tamanho natural da arte, em que a porta tem a altura do personagem.
@export_range(0.0, 12.0, 0.1) var largura_tiles: float = 0.0
@export_range(1, 12) var blocos_largura: int = 3
@export_range(1, 8) var blocos_altura: int = 1


func dados_do_objeto() -> Dictionary:
	return {"tipo": "casa", "sprite": "mapa/%s.png" % modelo,
		"destino": destino, "tranca": tranca, "largura_tiles": largura_tiles,
		"bl": blocos_largura, "ba": blocos_altura}
