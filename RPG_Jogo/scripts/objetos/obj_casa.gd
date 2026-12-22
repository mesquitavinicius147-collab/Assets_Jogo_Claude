extends Node2D
##  CASA — a imagem inteira da casa, por cima do mapa.
##  O PONTO DESTE NÓ é a PORTA: ponha-o no bloco onde o jogador entra.
##  A imagem sobe a partir daí, centrada na porta.
##  "destino" é o mapa de dentro; deixe vazio se a casa ainda não abre.
@export_enum("casa_jogador", "casa_loja", "casa_fazenda", "casa_forja",
	"casa_pesca", "casa_igreja") var modelo: String = "casa_jogador"
@export var destino: String = ""
## Quantos blocos de largura a casa ocupa na tela.
@export_range(4.0, 14.0, 0.1) var largura_tiles: float = 7.3
## Blocos sólidos atrás da casa (largura x altura), para o jogador não
## atravessar a parede. A porta fica livre.
@export_range(2, 14) var blocos_largura: int = 6
@export_range(2, 10) var blocos_altura: int = 4


func dados_do_objeto() -> Dictionary:
	return {"tipo": "casa", "sprite": "mapa/%s_fachada.png" % modelo,
		"destino": destino, "largura_tiles": largura_tiles,
		"bl": blocos_largura, "ba": blocos_altura}
