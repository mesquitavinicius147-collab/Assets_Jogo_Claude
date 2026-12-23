extends Node
##============================================================================
## DADOS DO JOGO  —  ESTE É O ARQUIVO QUE VOCÊ MAIS VAI MEXER
##============================================================================
## Tudo que define o conteúdo do jogo está aqui em forma de lista.
## Para criar um monstro novo, copie uma linha de MONSTROS e mude os valores.
## Para criar um NPC novo, copie uma entrada de NPCS.
## Você não precisa mexer em nenhum outro arquivo para adicionar conteúdo.
##============================================================================

const TAM_TILE := 32

# ---------------------------------------------------------------- HABILIDADES
# "combate" = true faz a habilidade aparecer na aba de combate do painel.
const HABILIDADES := {
	"attack":       {"nome": "Ataque",      "combate": true},
	"defence":      {"nome": "Defesa",      "combate": true},
	"hitpoints":    {"nome": "Vida",        "combate": true},
	"magic":        {"nome": "Magia",       "combate": true},
	"mining":       {"nome": "Mineração",   "combate": false},
	"woodcutting":  {"nome": "Lenhador",    "combate": false},
	"cooking":      {"nome": "Culinária",   "combate": false},
	"construction": {"nome": "Construção",  "combate": false},
}

# ---------------------------------------------------------------------- ITENS
# empilha = pode juntar vários no mesmo slot do inventário.
const ITENS := {
	"minerio_cobre": {"nome": "Minério de cobre", "sprite": "itens/minerio_cobre.png", "empilha": true,  "valor": 4},
	"minerio_ferro": {"nome": "Minério de ferro", "sprite": "itens/minerio_ferro.png", "empilha": true,  "valor": 12},
	"minerio_ouro":  {"nome": "Minério de ouro",  "sprite": "itens/minerio_ouro.png",  "empilha": true,  "valor": 40},
	"madeira":       {"nome": "Madeira",          "sprite": "itens/madeira.png",       "empilha": true,  "valor": 3},
	"pocao_vida":    {"nome": "Poção de vida",    "sprite": "itens/pocao_vida.png",    "empilha": true,  "valor": 25, "cura": 45},
	"pocao_mana":    {"nome": "Poção de mana",    "sprite": "itens/pocao_mana.png",    "empilha": true,  "valor": 25, "mana": 30},
	"maca":          {"nome": "Maçã",             "sprite": "itens/maca.png",          "empilha": true,  "valor": 4,  "cura": 10},
	"pao":           {"nome": "Pão",              "sprite": "itens/pao.png",           "empilha": true,  "valor": 8,  "cura": 15},
	"peixe":         {"nome": "Peixe assado",     "sprite": "itens/peixe.png",         "empilha": true,  "valor": 14, "cura": 25},
	"espada":        {"nome": "Espada de ferro",  "sprite": "itens/espada.png",        "empilha": false, "equipa": "arma", "valor": 120},
	"cristal":       {"nome": "Cristal arcano",   "sprite": "itens/cristal.png",       "empilha": true,  "valor": 80},
	"moeda":         {"nome": "Moeda",            "sprite": "itens/moeda.png",         "empilha": true,  "valor": 1},
	"capacete_couro": {"nome": "Elmo de couro", "sprite": "itens/capacete_couro.png", "empilha": false, "valor": 60, "equipa": "capacete"},
	"capacete_ferro": {"nome": "Elmo de ferro", "sprite": "itens/capacete_ferro.png", "empilha": false, "valor": 60, "equipa": "capacete"},
	"escudo_madeira": {"nome": "Escudo de madeira", "sprite": "itens/escudo_madeira.png", "empilha": false, "valor": 60, "equipa": "escudo"},
	"escudo_ferro": {"nome": "Escudo de ferro", "sprite": "itens/escudo_ferro.png", "empilha": false, "valor": 60, "equipa": "escudo"},
	"armadura_couro": {"nome": "Peitoral de couro", "sprite": "itens/armadura_couro.png", "empilha": false, "valor": 60, "equipa": "armadura"},
	"armadura_ferro": {"nome": "Peitoral de ferro", "sprite": "itens/armadura_ferro.png", "empilha": false, "valor": 60, "equipa": "armadura"},
	"botas_couro": {"nome": "Botas de couro", "sprite": "itens/botas_couro.png", "empilha": false, "valor": 60, "equipa": "botas"},
	"botas_ferro": {"nome": "Botas de ferro", "sprite": "itens/botas_ferro.png", "empilha": false, "valor": 60, "equipa": "botas"},
	"luvas_couro": {"nome": "Luvas de couro", "sprite": "itens/luvas_couro.png", "empilha": false, "valor": 60, "equipa": "luvas"},
	"manoplas_ferro": {"nome": "Manoplas de ferro", "sprite": "itens/manoplas_ferro.png", "empilha": false, "valor": 60, "equipa": "luvas"},
	"anel_safira": {"nome": "Anel de safira", "sprite": "itens/anel_safira.png", "empilha": false, "valor": 60, "equipa": "acessorio"},
	"anel_rubi": {"nome": "Anel de rubi", "sprite": "itens/anel_rubi.png", "empilha": false, "valor": 60, "equipa": "acessorio"},
	"amuleto_vida": {"nome": "Amuleto da vida", "sprite": "itens/amuleto_vida.png", "empilha": false, "valor": 60, "equipa": "acessorio"},
	"amuleto_mana": {"nome": "Amuleto arcano", "sprite": "itens/amuleto_mana.png", "empilha": false, "valor": 60, "equipa": "acessorio"},
	"espada_prata": {"nome": "Lâmina de prata", "sprite": "itens/espada_prata.png", "empilha": false, "valor": 260, "equipa": "arma"},
	"capacete_coroa": {"nome": "Diadema do viajante", "sprite": "itens/capacete_coroa.png", "empilha": false, "valor": 190, "equipa": "capacete"},
	"manto_viajante": {"nome": "Manto azul do viajante", "sprite": "itens/manto_viajante.png", "empilha": false, "valor": 150, "equipa": "armadura"},
	"botas_vento": {"nome": "Botas do vento", "sprite": "itens/botas_vento.png", "empilha": false, "valor": 130, "equipa": "botas"},
	"anel_mestre": {"nome": "Anel do mestre", "sprite": "itens/anel_mestre.png", "empilha": false, "valor": 350, "equipa": "acessorio"},
	# --- Selo do dragão: abre a porta do chefe. "chave" = não vende nem joga fora;
	#     dá para soltar no chão e pegar de volta.
	"selo_frag_vento": {"nome": "Fragmento do Selo (Vento)", "sprite": "itens/selo_frag_vento.png", "empilha": false, "valor": 0, "chave": true},
	"selo_frag_agua":  {"nome": "Fragmento do Selo (Água)",  "sprite": "itens/selo_frag_agua.png",  "empilha": false, "valor": 0, "chave": true},
	"selo_frag_fogo":  {"nome": "Fragmento do Selo (Fogo)",  "sprite": "itens/selo_frag_fogo.png",  "empilha": false, "valor": 0, "chave": true},
	"selo_dragao":     {"nome": "Selo do Dragão",            "sprite": "itens/selo_dragao.png",     "empilha": false, "valor": 0, "chave": true},
	# --- itens de desenvolvedor: quebram o jogo de propósito, para testar ---
	"espada_dev":    {"nome": "Lâmina do Criador", "sprite": "itens/espada_dev.png",    "empilha": false, "valor": 0,
		"equipa": "arma", "desc": "Forjada fora das regras. Dano absurdo."},
	"armadura_dev":  {"nome": "Égide do Criador",  "sprite": "itens/armadura_dev.png",  "empilha": false, "valor": 0,
		"equipa": "armadura", "desc": "Nada aqui te machuca de verdade."},
}

# ------------------------------------------------------------ EQUIPAMENTOS
# Cada peça soma direto nos seus status. Para criar uma peça nova, adicione
# o item acima com "equipa" e descreva os bônus aqui.
const SLOTS := ["capacete", "arma", "escudo", "armadura", "botas", "luvas", "acessorio1", "acessorio2"]
const NOMES_SLOT := {
	"capacete": "Capacete", "arma": "Arma", "escudo": "Escudo", "armadura": "Armadura",
	"botas": "Botas", "luvas": "Luvas", "acessorio1": "Acessório", "acessorio2": "Acessório",
}
# De que lado do personagem cada slot aparece no menu.
const SLOTS_ESQUERDA := ["capacete", "armadura", "luvas", "botas"]
const SLOTS_DIREITA := ["arma", "escudo", "acessorio1", "acessorio2"]
# Um acessório cabe em qualquer um dos dois slots de acessório.
const SLOT_EQUIVALENTE := {"acessorio": ["acessorio1", "acessorio2"]}
const EQUIPAMENTOS := {
	"espada_dev":       {"slot": "arma",       "atq": 9000.0, "mag": 9000.0, "def": 0.0,   "vida": 0},
	"armadura_dev":     {"slot": "armadura",   "atq": 0.0,    "mag": 0.0,    "def": 9000.0,"vida": 90000},
	"espada":           {"slot": "arma",       "atq": 6.0,    "mag": 0.0,    "def": 0.0,   "vida": 0},
	"capacete_couro":   {"slot": "capacete",   "atq": 0.0,    "mag": 0.0,    "def": 3.0,   "vida": 8},
	"capacete_ferro":   {"slot": "capacete",   "atq": 0.0,    "mag": 0.0,    "def": 7.0,   "vida": 18},
	"escudo_madeira":   {"slot": "escudo",     "atq": 0.0,    "mag": 0.0,    "def": 4.0,   "vida": 6},
	"escudo_ferro":     {"slot": "escudo",     "atq": 0.0,    "mag": 0.0,    "def": 9.0,   "vida": 14},
	"armadura_couro":   {"slot": "armadura",   "atq": 0.0,    "mag": 0.0,    "def": 6.0,   "vida": 20},
	"armadura_ferro":   {"slot": "armadura",   "atq": 0.0,    "mag": 0.0,    "def": 13.0,  "vida": 45},
	"botas_couro":      {"slot": "botas",      "atq": 0.0,    "mag": 0.0,    "def": 2.0,   "vida": 5},
	"botas_ferro":      {"slot": "botas",      "atq": 0.0,    "mag": 0.0,    "def": 5.0,   "vida": 12},
	"luvas_couro":      {"slot": "luvas",      "atq": 1.0,    "mag": 0.0,    "def": 2.0,   "vida": 4},
	"manoplas_ferro":   {"slot": "luvas",      "atq": 3.0,    "mag": 0.0,    "def": 4.0,   "vida": 9},
	"anel_safira":      {"slot": "acessorio",  "atq": 0.0,    "mag": 6.0,    "def": 0.0,   "vida": 0},
	"anel_rubi":        {"slot": "acessorio",  "atq": 5.0,    "mag": 0.0,    "def": 0.0,   "vida": 0},
	"amuleto_vida":     {"slot": "acessorio",  "atq": 0.0,    "mag": 0.0,    "def": 2.0,   "vida": 40},
	"amuleto_mana":     {"slot": "acessorio",  "atq": 0.0,    "mag": 4.0,    "def": 1.0,   "vida": 0},
	"espada_prata":     {"slot": "arma",       "atq": 16.0,   "mag": 4.0,    "def": 0.0,   "vida": 0},
	"capacete_coroa":   {"slot": "capacete",   "atq": 0.0,    "mag": 7.0,    "def": 8.0,   "vida": 22},
	"manto_viajante":   {"slot": "armadura",   "atq": 0.0,    "mag": 9.0,    "def": 10.0,  "vida": 32},
	"botas_vento":      {"slot": "botas",      "atq": 2.0,    "mag": 0.0,    "def": 6.0,   "vida": 14},
	"anel_mestre":      {"slot": "acessorio",  "atq": 7.0,    "mag": 9.0,    "def": 3.0,   "vida": 25},
}

# ------------------------------------------------------------------- LORE
# Uma linha ou duas sobre cada item: o que é, para que serve, do que é feito.
const LORE := {
	"minerio_cobre": "Veio avermelhado, macio de trabalhar. O primeiro metal que qualquer ferreiro aprende a domar.",
	"minerio_ferro": "Pesado e teimoso. Precisa de fogo alto, mas vira equipamento que aguenta pancada.",
	"minerio_ouro": "Raro nas pedras da montanha. Vale mais na bolsa do mercador do que na ponta de uma espada.",
	"selo_frag_vento": "Um terço de um círculo de pedra. A asa verde ainda parece bater.",
	"selo_frag_agua": "Um terço de um círculo de pedra. O dragão azul é frio ao toque.",
	"selo_frag_fogo": "Um terço de um círculo de pedra. A marca vermelha é morna.",
	"selo_dragao": "O círculo de pedra inteiro. Há um encaixe desse tamanho numa estátua de dragão.",
	"madeira": "Tora cortada das árvores do campo. Serve para quase tudo: móveis, paredes, um quarto novo.",
	"pocao_vida": "Água de ervas vermelhas fervidas devagar. Fecha corte, não cura tolice.",
	"pocao_mana": "Destilado azul de flores de brejo. Devolve a concentração que o feitiço levou.",
	"maca": "Colhida das macieiras da mata. Doce e crocante, dá um fôlego.",
	"pao": "Assado na vila de manhã cedo. Não é grande coisa, mas segura a fome e o tranco.",
	"peixe": "Pescado no lago e assado na brasa. Comida de verdade, dessas que fazem diferença.",
	"espada": "Lâmina de ferro de ferreiro de interior. Sem enfeite, sem defeito.",
	"cristal": "Pedra que guarda luz por dentro. Magos pagam caro; ninguém sabe bem de onde vêm.",
	"moeda": "Moeda do reino. Todo mundo aceita, ninguém pergunta de onde veio.",
	"capacete_couro": "Couro curtido sobre forro de lã. Não para uma espada, mas para uma pedrada sim.",
	"capacete_ferro": "Elmo batido em ferro, com nasal reforçado. Abafa o som, mas segura o golpe.",
	"escudo_madeira": "Tábuas de carvalho com um aro de metal. Dura três batalhas, se você tiver sorte.",
	"escudo_ferro": "Pesado de carregar o dia inteiro, leve de agradecer na hora do golpe.",
	"armadura_couro": "Peitoral de couro cozido. O que o caçador veste quando a floresta fica séria.",
	"armadura_ferro": "Placa de ferro sobre malha. Quem usa anda devagar e volta para casa.",
	"botas_couro": "Solado grosso, costura dupla. Feitas para andar longe, não para correr bonito.",
	"botas_ferro": "Grevas de ferro batido. Protegem a canela de quem luta na linha de frente.",
	"luvas_couro": "Luvas de trabalho reforçadas. Boas para empunhar e boas para minerar.",
	"manoplas_ferro": "Manoplas articuladas. O soco pesa mais, e a mão volta inteira.",
	"anel_safira": "Safira presa em ouro. Sussurra para a mana e a deixa fluir melhor.",
	"anel_rubi": "O rubi esquenta quando há briga por perto. Dizem que gosta de sangue.",
	"amuleto_vida": "Pedra verde de templo antigo. Quem usa demora mais para cair.",
	"amuleto_mana": "Cristal lapidado em sete faces. Guarda feitiço como um jarro guarda água.",
	"espada_dev": "Não foi forjada: foi escrita. Existe fora das regras deste mundo.",
	"armadura_dev": "Placa de luz sólida. Nada daqui foi feito para atravessá-la.",
	"espada_prata": "Prata trabalhada por mãos que não são daqui. Corta o que o ferro só empurra.",
	"capacete_coroa": "Diadema leve de ouro e pedra fria. Clareia o pensamento de quem conjura.",
	"manto_viajante": "Tecido azul de viagem longa, bordado com fio dourado. Aquece e protege.",
	"botas_vento": "Dizem que quem as calça pisa um dedo acima do chão. Dizem.",
	"anel_mestre": "Ametista grande num aro de ouro. Pertenceu a alguém que não precisava mais dela.",
}

# ------------------------------------------------------- ABAS DO INVENTÁRIO
const CATEGORIAS := ["tudo", "equipamento", "consumivel", "material", "valioso"]
const NOMES_CATEGORIA := {
	"tudo": "Tudo", "equipamento": "Equipar", "consumivel": "Usar",
	"material": "Material", "valioso": "Valor",
}
const ICONES_CATEGORIA := {
	"tudo": "ui/cat_tudo.png", "equipamento": "ui/cat_equipamento.png",
	"consumivel": "ui/cat_consumivel.png", "material": "ui/cat_material.png",
	"valioso": "ui/cat_valioso.png",
}

# Quanto sai de cada coleta. Pesos: 2 é o resultado mais comum.
const COLETA_QUANTIDADES := [1, 2, 3]
const COLETA_PESOS := [25, 50, 25]

# ------------------------------------------------------------------- LOJA
# "diario" repõe todo dia. "unico" é peça exclusiva: comprou, acabou.
# "preco" é quanto custa comprar; vender devolve o "valor" do item.
const LOJA := [
	{"id": "pocao_vida",     "preco": 40,  "estoque": 8,  "diario": true},
	{"id": "pocao_mana",     "preco": 45,  "estoque": 8,  "diario": true},
	{"id": "pao",            "preco": 14,  "estoque": 12, "diario": true},
	{"id": "peixe",          "preco": 26,  "estoque": 6,  "diario": true},
	{"id": "madeira",        "preco": 9,   "estoque": 20, "diario": true},
	{"id": "espada_prata",   "preco": 520, "estoque": 1,  "unico": true},
	{"id": "capacete_coroa", "preco": 380, "estoque": 1,  "unico": true},
	{"id": "manto_viajante", "preco": 300, "estoque": 1,  "unico": true},
	{"id": "botas_vento",    "preco": 260, "estoque": 1,  "unico": true},
	{"id": "anel_mestre",    "preco": 700, "estoque": 1,  "unico": true},
]

# Quanto o mercador paga por um item seu (fração do valor).
const FATOR_VENDA := 0.6

# Monstros que ganham barra de vida de chefe no combate.
const CHEFES := ["dragao"]

# ------------------------------------------------------------- MAGIAS / AÇÕES
# custo_mana, mult = multiplicador do poder, alvos = "um" ou "todos"
const MAGIAS := {
	"faisca":    {"nome": "Faísca",       "nivel": 1,  "custo": 4,  "mult": 1.0, "alvos": "um",    "cor": "#ffcc55"},
	"gelo":      {"nome": "Lança de gelo","nivel": 8,  "custo": 7,  "mult": 1.4, "alvos": "um",    "cor": "#88ccff"},
	"explosao":  {"nome": "Explosão",     "nivel": 15, "custo": 14, "mult": 0.9, "alvos": "todos", "cor": "#ff7744"},
	"cura":      {"nome": "Cura",         "nivel": 5,  "custo": 8,  "mult": 0.0, "alvos": "aliado","cor": "#88ee99", "cura": 40},
}

# ------------------------------------------------------------------- MONSTROS
# Estes números saíram de uma simulação de 800 batalhas por confronto:
# slime e rato são tutorial, goblin é a primeira parede, o dragão só cai
# com uma equipe de NPCs treinada. Mexa com cuidado — eles estão calibrados.
const MONSTROS := {
	"rato":         {"nome": "Rato gigante", "sprite": "monstros/rato.png",      "hp": 24,  "atq": 6,  "def": 1,  "mag": 0,  "defm": 1,  "vel": 13, "xp": 10,  "nivel": 1,
		"loot": [["moeda", 1, 4]]},
	"slime_verde":  {"nome": "Slime verde",  "sprite": "monstros/slime_verde.png","hp": 30, "atq": 5,  "def": 2,  "mag": 0,  "defm": 1,  "vel": 6,  "xp": 12,  "nivel": 1,
		"loot": [["moeda", 1, 5], ["pocao_vida", 0, 1]]},
	"slime_azul":   {"nome": "Slime azul",   "sprite": "monstros/slime_azul.png", "hp": 36, "atq": 6,  "def": 3,  "mag": 4,  "defm": 5,  "vel": 7,  "xp": 18,  "nivel": 3,
		"loot": [["moeda", 2, 7], ["pocao_mana", 0, 1]]},
	"morcego":      {"nome": "Morcego",      "sprite": "monstros/morcego.png",   "hp": 38,  "atq": 8,  "def": 2,  "mag": 4,  "defm": 4,  "vel": 15, "xp": 20,  "nivel": 3,
		"loot": [["moeda", 2, 8]]},
	"goblin":       {"nome": "Goblin",       "sprite": "monstros/goblin.png",    "hp": 60,  "atq": 11, "def": 4,  "mag": 0,  "defm": 2,  "vel": 9,  "xp": 34,  "nivel": 6,
		"loot": [["moeda", 5, 18], ["minerio_cobre", 0, 2]]},
	"aranha":       {"nome": "Aranha gigante","sprite": "monstros/aranha.png",   "hp": 78,  "atq": 13, "def": 5,  "mag": 3,  "defm": 4,  "vel": 12, "xp": 46,  "nivel": 8,
		"loot": [["moeda", 8, 22]]},
	"lobo":         {"nome": "Lobo das sombras","sprite": "monstros/lobo.png",   "hp": 88,  "atq": 16, "def": 6,  "mag": 0,  "defm": 3,  "vel": 14, "xp": 58,  "nivel": 11,
		"loot": [["moeda", 10, 30], ["peixe", 0, 2]]},
	"esqueleto":    {"nome": "Esqueleto",    "sprite": "monstros/esqueleto.png", "hp": 125, "atq": 19, "def": 10, "mag": 0,  "defm": 4,  "vel": 8,  "xp": 90,  "nivel": 15,
		"loot": [["moeda", 15, 45], ["minerio_ferro", 1, 3]]},
	"mago_sombrio": {"nome": "Mago sombrio", "sprite": "monstros/mago_sombrio.png","hp": 110,"atq": 7, "def": 6,  "mag": 22, "defm": 11, "vel": 11, "xp": 120, "nivel": 18,
		"loot": [["moeda", 20, 60], ["cristal", 1, 2]]},
	"dragao":       {"nome": "Dragão filhote","sprite": "monstros/dragao_acorrentado.png","hp": 480,"atq": 28,"def": 14,"mag": 20,"defm": 13,"vel": 12,"xp": 400,"nivel": 25,
		"loot": [["moeda", 150, 300], ["minerio_ouro", 2, 5], ["cristal", 2, 4]]},
}

# ----------------------------------------------------------------- RANKS DE NPC
# Inspirado em Solo Leveling. Cada rank multiplica os status base do NPC.
const RANKS := ["E", "D", "C", "B", "A", "S"]
const RANK_MULT := {"E": 1.0, "D": 1.35, "C": 1.8, "B": 2.4, "A": 3.2, "S": 4.2}
# XP de batalha necessário para o NPC subir de rank.
const RANK_XP := {"E": 150, "D": 450, "C": 1100, "B": 2600, "A": 6000, "S": -1}

# ---------------------------------------------------------------------- NPCS
# arquetipo define a personalidade e o banco de falas.
# condicoes: o que você precisa ter para ele aceitar entrar na sua equipe.
#   moradia = precisa de um quarto livre na sua casa
#   moedas  = custo de contratação
#   nivel   = nível mínimo da habilidade indicada
const NPCS := {
	"bren": {
		"nome": "Bren", "titulo": "soldado veterano", "arquetipo": "soldado",
		"sprite": "personagens/npc_soldado.png",
		"base": {"hp": 70, "atq": 9, "def": 5, "mag": 0, "defm": 2, "vel": 9},
		"linha": "frente",
		"condicoes": {"moradia": true, "moedas": 40, "nivel": {"attack": 3}},
	},
	"sera": {
		"nome": "Sera", "titulo": "maga de batalha", "arquetipo": "maga",
		"sprite": "personagens/npc_maga.png",
		"base": {"hp": 48, "atq": 4, "def": 3, "mag": 10, "defm": 5, "vel": 10},
		"linha": "tras",
		"condicoes": {"moradia": true, "moedas": 80, "nivel": {"magic": 5}},
	},
	"lia": {
		"nome": "Lia", "titulo": "curandeira", "arquetipo": "curandeira",
		"sprite": "personagens/npc_curandeira.png",
		"base": {"hp": 54, "atq": 3, "def": 4, "mag": 8, "defm": 7, "vel": 8},
		"linha": "tras",
		"condicoes": {"moradia": true, "moedas": 120, "nivel": {"magic": 8}},
		"cura_aliados": true,
	},
	"mercador": {
		"nome": "Oren", "titulo": "mercador", "arquetipo": "mercador",
		"sprite": "personagens/npc_mercador.png",
		"base": {"hp": 40, "atq": 2, "def": 2, "mag": 0, "defm": 1, "vel": 7},
		"linha": "tras", "condicoes": {}, "loja": true,
	},
	"torin": {
		"nome": "Torin", "titulo": "arqueira silenciosa", "arquetipo": "arqueiro",
		"sprite": "personagens/npc_arqueiro.png",
		"base": {"hp": 58, "atq": 11, "def": 3, "mag": 0, "defm": 3, "vel": 13},
		"linha": "tras",
		"condicoes": {"moradia": true, "moedas": 100, "nivel": {"attack": 8}},
	},
}

# ------------------------------------------------------------- BANCO DE FALAS
# Sorteado por (arquétipo, situação). Nunca repete a última fala usada.
const FALAS := {
	"soldado": {
		"saudacao": [
			"Hmpf. Você tem cara de quem ainda não levou pancada de verdade.",
			"Eu já servi a três senhores. Nenhum deles durou muito.",
			"Fale logo. Minha lâmina enferruja de tédio.",
		],
		"aceita": [
			"Pois então. Me dê um teto e eu te dou a minha espada.",
			"Fechado. Mas se você fugir de uma luta, eu vou embora.",
		],
		"recusa_moradia": [
			"Dormir no chão? Já fiz isso por anos. Não faço mais. Arrume um quarto.",
		],
		"recusa_moedas": [
			"Eu luto por dinheiro, não por promessa. Volte quando tiver o pagamento.",
		],
		"recusa_nivel": [
			"Você mal segura uma espada. Treine, e aí conversamos.",
		],
		"vitoria": ["Foi rápido demais.", "Nada mau. Para você."],
		"ferido": ["Isso... doeu mais do que eu esperava.", "Ainda estou de pé."],
	},
	"maga": {
		"saudacao": [
			"Interessante. Você tem um fluxo de mana bem desorganizado.",
			"Não toque em nada. Metade das minhas coisas explode.",
			"Se veio pedir truque de festa, já pode ir embora.",
		],
		"aceita": [
			"Aceito. Mas quero um quarto com janela. Preciso ver as estrelas.",
			"Muito bem. Tente não morrer antes de eu terminar meus estudos.",
		],
		"recusa_moradia": ["Eu não durmo em acampamento. Preciso de um lugar para meus livros."],
		"recusa_moedas": ["Componentes custam caro. Traga o pagamento."],
		"recusa_nivel": ["Você nem sabe conjurar uma faísca. Seria constrangedor para nós dois."],
		"vitoria": ["Elementar.", "Eu calculei isso três turnos atrás."],
		"ferido": ["Minha concentração...", "Eu não previ essa."],
	},
	"curandeira": {
		"saudacao": [
			"Você está ferido? Não? Ah. Desculpe, é hábito.",
			"Eu curo quem precisa. Não escolho lado, escolho pessoa.",
			"Tem comido direito? Você está pálido.",
		],
		"aceita": [
			"Vou com você. Mas prometa que vai deixar eu cuidar de todos, inimigos inclusive.",
			"Está bem. Só não me faça assistir você morrer por teimosia.",
		],
		"recusa_moradia": ["Preciso de um lugar limpo para guardar os remédios. Um quarto, por favor."],
		"recusa_moedas": ["Ervas não nascem do nada, infelizmente."],
		"recusa_nivel": ["Você ainda não entende o fluxo de energia. Eu só atrapalharia."],
		"vitoria": ["Ninguém morreu. É o que importa.", "Deixa eu ver esses machucados."],
		"ferido": ["Eu fico bem. Cuide dos outros.", "Não é nada, continue."],
	},
	"mercador": {
		"saudacao": ["Entra, entra. Olha sem compromisso — mas olha direito.",
			"Chegou cedo. O estoque de hoje ainda está inteiro.",
			"Dinheiro na mão e a gente se entende rápido."],
		"aceita": ["Bom negócio."], "recusa_moradia": ["Eu já tenho onde morar, obrigado."],
		"recusa_moedas": ["Sem moeda não tem conversa."], "recusa_nivel": ["Fica para a próxima."],
		"vitoria": ["Volta sempre."], "ferido": ["Ei! Cuidado com a mercadoria!"],
	},
	"arqueiro": {
		"saudacao": [
			"...",
			"Você faz barulho demais andando. Já reparou?",
			"Eu vi você chegar de bem longe.",
		],
		"aceita": ["Tudo bem. Eu fico atrás. Sempre atrás.", "Aceito. Não espere conversa."],
		"recusa_moradia": ["Preciso de um canto só meu. Sem isso, não."],
		"recusa_moedas": ["Flecha custa. Traga o pagamento."],
		"recusa_nivel": ["Você não aguentaria o ritmo. Ainda."],
		"vitoria": ["Alvo abatido.", "Limpo."],
		"ferido": ["Chegaram perto demais.", "Preciso de distância."],
	},
}

# ------------------------------------------------------------- TABELA DE XP
# Mesma curva do RuneScape: nível 99 exige quase 13 milhões de XP.
var _xp_nivel: Array[int] = []

func _init() -> void:
	# _init em vez de _ready: assim a tabela existe antes de qualquer
	# outro autoload tentar usá-la, sem depender da ordem de carregamento.
	_montar_tabela_xp()

func _montar_tabela_xp() -> void:
	_xp_nivel.resize(100)
	_xp_nivel[0] = 0
	_xp_nivel[1] = 0
	var pontos := 0.0
	for n in range(1, 99):
		pontos += floor(float(n) + 300.0 * pow(2.0, float(n) / 7.0))
		_xp_nivel[n + 1] = int(floor(pontos / 4.0))

## Nível correspondente a uma quantidade de XP (1 a 99).
func nivel_por_xp(xp: int) -> int:
	for n in range(99, 0, -1):
		if xp >= _xp_nivel[n]:
			return n
	return 1

## XP total necessário para alcançar um nível.
func xp_para_nivel(nivel: int) -> int:
	return _xp_nivel[clampi(nivel, 1, 99)]

## Caminho completo de um sprite dentro da pasta de assets.
func sprite(caminho: String) -> String:
	return "res://assets/sprites/" + caminho

## A arte nova vem em 2x (1 pixel da arte = 1 pixel da tela com o zoom 2
## do mundo). Aqui a textura passa a "dizer" metade do tamanho: o resto
## do jogo continua contando em unidades de tile (32) e nada muda de
## lugar, só ganha o dobro de detalhe.
const PASTAS_2X := ["mapa/", "personagens/", "monstros/", "itens/", "efeitos/", "ui/"]
const FICAM_1X := ["ui/kit/", "ui/particula.png", "ui/marca_jogador.png", "ui/marca_npc.png"]
var _cache_tex: Dictionary = {}

func e_2x(caminho: String) -> bool:
	for p in FICAM_1X:
		if caminho.begins_with(p):
			return false
	for p in PASTAS_2X:
		if caminho.begins_with(p):
			return true
	return false


func carregar_textura(caminho: String) -> Texture2D:
	if _cache_tex.has(caminho):
		return _cache_tex[caminho]
	var t := load(sprite(caminho)) as Texture2D
	if t != null and e_2x(caminho):
		var img := t.get_image()
		if img != null:
			var it := ImageTexture.create_from_image(img)
			it.set_size_override(Vector2i(maxi(1, img.get_width() / 2), maxi(1, img.get_height() / 2)))
			t = it
	_cache_tex[caminho] = t
	return t


## Personagens e monstros: folha 9 x 4 (ver anim4d.gd).
func e_4d(caminho: String) -> bool:
	return caminho.begins_with("personagens/") or caminho.begins_with("monstros/")


## Retrato de diálogo (busto grande, com expressão).
func retrato_npc(sprite_personagem: String, expressao: String = "neutro") -> Texture2D:
	var nome := sprite_personagem.get_file().get_basename()
	var c := "retratos/%s_%s.png" % [nome, expressao]
	if ResourceLoader.exists(sprite(c)):
		return carregar_textura(c)
	return retrato(sprite_personagem)


## Quantos quadros de animação a folha de sprite tem.
## Em vez de uma tabela que pode ficar desatualizada, o número sai da própria
## imagem: as folhas são tiras horizontais de quadros quadrados, então
## largura dividida por altura dá a quantidade de quadros.
var _cache_quadros: Dictionary = {}

func quadros_de(caminho: String) -> int:
	if e_4d(caminho):
		return 9
	if _cache_quadros.has(caminho):
		return int(_cache_quadros[caminho])
	var t := carregar_textura(caminho)
	var n := 1
	if t != null and t.get_height() > 0:
		n = maxi(1, int(round(float(t.get_width()) / float(t.get_height()))))
	_cache_quadros[caminho] = n
	return n


## Primeiro quadro de uma folha de animação, para usar em retrato.
## Sem isto, um TextureRect mostraria os três quadros lado a lado.
var _cache_retrato: Dictionary = {}

func retrato(caminho: String) -> Texture2D:
	if _cache_retrato.has(caminho):
		return _cache_retrato[caminho]
	var base := carregar_textura(caminho)
	if base != null and e_4d(caminho):
		# primeiro quadro, de frente, só a parte de cima (o pé fica no meio)
		var fw := float(base.get_width()) / 9.0
		var fh := float(base.get_height()) / 4.0
		var at := AtlasTexture.new()
		at.atlas = base
		at.region = Rect2(0, 0, fw, fh * 0.5 + 18.0)
		_cache_retrato[caminho] = at
		return at
	var n := quadros_de(caminho)
	if base == null or n <= 1:
		_cache_retrato[caminho] = base
		return base
	var atlas := AtlasTexture.new()
	atlas.atlas = base
	atlas.region = Rect2(0, 0, float(base.get_width()) / float(n), float(base.get_height()))
	_cache_retrato[caminho] = atlas
	return atlas


## Sorteia quanto sai de uma coleta, com peso maior para 2.
func quantidade_coleta() -> int:
	var total := 0
	for peso in COLETA_PESOS:
		total += int(peso)
	var r := randi() % total
	var acumulado := 0
	for i in range(COLETA_PESOS.size()):
		acumulado += int(COLETA_PESOS[i])
		if r < acumulado:
			return int(COLETA_QUANTIDADES[i])
	return 1


func e_chefe(id_monstro: String) -> bool:
	return CHEFES.has(id_monstro)


## Em que aba do inventário o item entra.
func categoria_de(id: String) -> String:
	var d: Dictionary = ITENS.get(id, {})
	if d.has("equipa"):
		return "equipamento"
	if d.has("cura") or d.has("mana"):
		return "consumivel"
	if id == "moeda" or id == "cristal" or id.begins_with("minerio_ouro"):
		return "valioso"
	return "material"


## Descrição de lore do item, ou vazio se ainda não escrevi uma.


# ------------------------------------------------------------------- BAÚS
## O que pode sair de um baú comum. [id, mínimo, máximo] — mínimo 0 quer
## dizer que às vezes nem aparece.
const LOOT_BAU := [
	["moeda", 22, 75],
	["pocao_vida", 1, 2],
	["pocao_mana", 0, 2],
	["cristal", 0, 1],
	["minerio_ferro", 0, 3],
	["minerio_cobre", 0, 4],
	["madeira", 0, 4],
	["pao", 0, 2],
]

# ---------------------------------------------------------------- RARIDADE
## Serve para a cor do nome na tela de vitória e na ficha do item.
const RARIDADE := {
	"minerio_cobre": "comum",    "minerio_ferro": "comum",   "minerio_ouro": "raro",
	"madeira": "comum",          "pocao_vida": "incomum",    "pocao_mana": "incomum",
	"pao": "comum",              "peixe": "comum",           "espada": "comum",
	"cristal": "raro",           "moeda": "comum",
	"capacete_couro": "comum",   "capacete_ferro": "incomum",
	"escudo_madeira": "comum",   "escudo_ferro": "incomum",
	"armadura_couro": "comum",   "armadura_ferro": "incomum",
	"botas_couro": "comum",      "botas_ferro": "incomum",
	"luvas_couro": "comum",      "manoplas_ferro": "incomum",
	"anel_safira": "raro",       "anel_rubi": "raro",
	"amuleto_vida": "raro",      "amuleto_mana": "raro",
	"espada_prata": "epico",     "capacete_coroa": "epico",
	"manto_viajante": "epico",   "botas_vento": "epico",     "anel_mestre": "lendario",
	"espada_dev": "lendario",    "armadura_dev": "lendario",
	"selo_frag_vento": "epico",  "selo_frag_agua": "epico",
	"selo_frag_fogo": "epico",   "selo_dragao": "lendario",
}

const NOME_RARIDADE := {
	"comum": "Comum", "incomum": "Incomum", "raro": "Raro",
	"epico": "Épico", "lendario": "Lendário",
}

const COR_RARIDADE := {
	"comum":    Color(0.72, 0.76, 0.82),
	"incomum":  Color(0.42, 0.88, 0.48),
	"raro":     Color(0.36, 0.70, 1.00),
	"epico":    Color(0.78, 0.48, 1.00),
	"lendario": Color(1.00, 0.70, 0.26),
}


func raridade_de(id: String) -> String:
	return str(RARIDADE.get(id, "comum"))


func cor_raridade(id: String) -> Color:
	return COR_RARIDADE.get(raridade_de(id), COR_RARIDADE["comum"])


func nome_raridade(id: String) -> String:
	return str(NOME_RARIDADE.get(raridade_de(id), "Comum"))

func lore_de(id: String) -> String:
	return str(LORE.get(id, ""))


## Lista de bônus de uma peça, já em texto pronto para mostrar.
func bonus_de(id: String) -> Array:
	if not EQUIPAMENTOS.has(id):
		return []
	var e: Dictionary = EQUIPAMENTOS[id]
	var saida: Array = []
	for par in [["atq", "Ataque"], ["def", "Defesa"], ["mag", "Magia"], ["vida", "Vida"]]:
		var v := float(e.get(par[0], 0.0))
		if v != 0.0:
			saida.append({"nome": str(par[1]), "valor": int(v)})
	return saida


## Em que slot concreto esta peça cabe, dado o que já está equipado.
func slots_possiveis(id: String) -> Array:
	if not EQUIPAMENTOS.has(id):
		return []
	var slot: String = str(EQUIPAMENTOS[id]["slot"])
	if SLOT_EQUIVALENTE.has(slot):
		return SLOT_EQUIVALENTE[slot]
	return [slot]
