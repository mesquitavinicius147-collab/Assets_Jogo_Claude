extends SceneTree
## Constrói o TileSet da paleta e as cenas de objeto que o Samuel arrasta.
## Rodar:  godot --headless --path . --script ferramentas/godot/construir.gd

# letra -> arquivo do tile. A letra é o que o mapa.gd entende.
const PALETA := [
	[".", "grama",            "Grama"],
	[",", "grama_escura",     "Grama escura (floresta)"],
	["t", "terra",            "Terra"],
	["G", "terra_batida",     "Terra batida (caminho)"],
	["m", "calcamento_musgo", "Calçamento"],
	["b", "areia",            "Areia"],
	["R", "cascalho",         "Cascalho"],
	["u", "lama",             "Lama"],
	["l", "ponte",            "Ponte / tábuas"],
	["#", "pedra",            "Pedra (penhasco)"],
	["~", "agua",             "Água"],
	["h", "piso_madeira",     "Piso de madeira"],
	["q", "piso_pedra_casa",  "Piso de pedra"],
	["k", "piso_loja",        "Piso de loja"],
	["p", "piso_esgoto",      "Piso de esgoto"],
	["g", "agua_esgoto",      "Água suja"],
	["w", "parede_interna",   "Parede interna"],
	["W", "janela",           "Janela"],
	["_", "tapete",           "Tapete"],
	["O", "cav_chao",         "Chão da caverna"],
	["=", "cav_trilho",       "Trilho (a curva sai sozinha)"],
	["^", "cav_camara",       "Piso da câmara"],
	["-", "cav_plataforma",   "Plataforma do chefe"],
	["%", "cav_escada",       "Escada da plataforma"],
	["|", "cav_degrau_borda", "Beirada da plataforma"],
	["@", "cav_agua",         "Água da caverna"],
	["V", "cav_cascata",      "Cachoeira"],
]

const OBJETOS := [
	["ObjArvore",  "obj_arvore",  "mapa/arvore.png"],
	["ObjRocha",   "obj_rocha",   "mapa/rocha_cobre.png"],
	["ObjBau",     "obj_bau",     "mapa/bau.png"],
	["ObjNPC",     "obj_npc",     "personagens/npc_soldado.png"],
	["ObjMonstro", "obj_monstro", "monstros/slime_verde.png"],
	["ObjCasa",    "obj_casa",    "mapa/casa_jogador_fachada.png"],
	["ObjEntrada", "obj_entrada", "mapa/entrada_caverna.png"],
	["ObjInicio",  "obj_inicio",  "personagens/jogador.png"],
	["ObjSaida",   "obj_saida",   "mapa/porta_aberta.png"],
	["ObjEnfeite", "obj_enfeite", "mapa/barril.png"],
]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://mapas/objetos")
	_tileset()
	_objetos()
	print("CONSTRUIR: ok")
	quit()


func _tileset() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(64, 64)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "letra")
	ts.set_custom_data_layer_type(0, TYPE_STRING)
	var id := 0
	for p in PALETA:
		var caminho := "res://assets/sprites/mapa/%s.png" % p[1]
		if not ResourceLoader.exists(caminho):
			print("  FALTA tile: ", caminho)
			continue
		var src := TileSetAtlasSource.new()
		src.texture = load(caminho)
		src.texture_region_size = Vector2i(64, 64)
		src.create_tile(Vector2i.ZERO)
		ts.add_source(src, id)
		ts.get_source(id).get_tile_data(Vector2i.ZERO, 0).set_custom_data("letra", p[0])
		id += 1
	var erro := ResourceSaver.save(ts, "res://mapas/tileset_mundo.tres")
	print("  tileset: %d peças, erro=%d" % [id, erro])


func _objetos() -> void:
	for o in OBJETOS:
		var raiz := Node2D.new()
		raiz.name = o[0]
		raiz.set_script(load("res://scripts/objetos/%s.gd" % o[1]))
		var sp := Sprite2D.new()
		sp.name = "Previa"
		var cam := "res://assets/sprites/%s" % o[2]
		if ResourceLoader.exists(cam):
			sp.texture = load(cam)
		else:
			print("  FALTA previa: ", cam)
		# a arte é 2x: metade do tamanho faz o editor mostrar igual ao jogo
		sp.scale = Vector2(0.5, 0.5)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		raiz.add_child(sp)
		sp.owner = raiz
		var pack := PackedScene.new()
		pack.pack(raiz)
		ResourceSaver.save(pack, "res://mapas/objetos/%s.tscn" % o[0])
		raiz.free()
	print("  objetos: %d cenas" % OBJETOS.size())
