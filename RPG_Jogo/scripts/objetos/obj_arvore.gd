extends Node2D
##  ÁRVORE — dá madeira quando o jogador bate nela. Vira toco e renasce.
##  Escolha a espécie no Inspetor; o toco combina sozinho com a espécie.
@export_enum("arvore", "arvore_pinheiro", "arvore_macieira", "arvore_betula",
	"arvore_outono", "arvore_salgueiro", "arvore_seca") var especie: String = "arvore"


func dados_do_objeto() -> Dictionary:
	return {"tipo": "recurso", "letra": "A", "especie": especie}
