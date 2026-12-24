extends SceneTree
## Transforma os planos (caverna1 e camara1) nas cenas de res://mapas/.
## Rodar UMA vez. Depois disso quem edita é o Samuel, no editor.

func _init() -> void:
	for nome in ["caverna1"]:
		_montar("res://ferramentas/godot/%s_plano.json" % nome)
	quit()


func _montar(caminho: String) -> void:
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null:
		print("ERRO: plano não encontrado"); quit(1); return
	var plano: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()

	var ts: TileSet = load("res://mapas/tileset_mundo.tres")
	# letra -> id da fonte no TileSet
	var por_letra := {}
	for i in range(ts.get_source_count()):
		var sid := ts.get_source_id(i)
		var src := ts.get_source(sid) as TileSetAtlasSource
		var d := src.get_tile_data(Vector2i.ZERO, 0)
		por_letra[str(d.get_custom_data("letra"))] = sid

	var raiz := Node2D.new()
	raiz.name = str(plano["nome"])
	raiz.set_script(load("res://scripts/mapa_cena.gd"))
	raiz.set("largura", int(plano["largura"]))
	raiz.set("altura", int(plano["altura"]))
	for chave in (plano["raiz"] as Dictionary).keys():
		var v = plano["raiz"][chave]
		raiz.set(str(chave), int(v) if v is float else v)

	var chao := TileMapLayer.new()
	chao.name = "Chao"
	chao.tile_set = ts
	chao.scale = Vector2(0.5, 0.5)   # a arte é 2x; assim o editor mostra igual ao jogo
	raiz.add_child(chao); chao.owner = raiz

	var linhas: Array = plano["terreno"]
	var faltando := {}
	for y in range(linhas.size()):
		var linha: String = str(linhas[y])
		for x in range(linha.length()):
			var l := linha[x]
			if not por_letra.has(l):
				faltando[l] = true
				continue
			chao.set_cell(Vector2i(x, y), int(por_letra[l]), Vector2i.ZERO)
	if not faltando.is_empty():
		print("  ATENÇÃO: letras sem peça no TileSet: ", faltando.keys())

	var caixa := Node2D.new()
	caixa.name = "Objetos"
	raiz.add_child(caixa); caixa.owner = raiz

	var cache := {}
	var postos := 0
	for o in plano["objetos"]:
		var nome := str(o["cena"])
		if not cache.has(nome):
			cache[nome] = load("res://mapas/objetos/%s.tscn" % nome)
		var no: Node2D = (cache[nome] as PackedScene).instantiate()
		no.position = Vector2(float(o["x"]) * 32.0 + 16.0, float(o["y"]) * 32.0 + 16.0)
		for chave in (o["props"] as Dictionary).keys():
			no.set(str(chave), (o["props"] as Dictionary)[chave])
		no.name = _apelido(nome, o)
		caixa.add_child(no); no.owner = raiz
		postos += 1

	var pack := PackedScene.new()
	var e := pack.pack(raiz)
	if e != OK:
		print("ERRO ao empacotar: ", e); quit(1); return
	e = ResourceSaver.save(pack, "res://mapas/cavernas/%s.tscn" % raiz.name)
	print("%s.tscn: %d blocos pintados, %d peças, erro=%d"
		% [raiz.name, chao.get_used_cells().size(), postos, e])
	raiz.free()


## Nome legível na árvore do editor, para o Samuel achar o que procura.
func _apelido(cena: String, o: Dictionary) -> String:
	var p: Dictionary = o["props"]
	match cena:
		"ObjCasa", "ObjEntrada": return str(p.get("modelo", cena))
		"ObjNPC": return "npc_" + str(p.get("quem", ""))
		"ObjMonstro": return "monstro_" + str(p.get("forca", ""))
		"ObjRocha": return "rocha_" + str(p.get("minerio", ""))
		"ObjArvore": return str(p.get("especie", "arvore"))
		"ObjEnfeite": return str(p.get("sprite", "enfeite"))
	return cena
