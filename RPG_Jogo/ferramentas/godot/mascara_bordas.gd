extends SceneTree
## Fotografa só as pedras de borda de um plano (para conferir_objetos.py).
## Precisa de tela (não roda em --headless):
##   godot --path . -s ferramentas/godot/mascara_bordas.gd

func _initialize() -> void:
	var plano: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://ferramentas/godot/caverna1_plano.json"))
	var larg := int(plano["largura"])
	var alt := int(plano["altura"])
	var estudio := SubViewport.new()
	estudio.size = Vector2i(larg * 32, alt * 32)
	estudio.transparent_bg = true
	estudio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var pintor := Node2D.new()
	var Montanha = load("res://scripts/montanha.gd")
	pintor.draw.connect(func():
		var m = Montanha.new()
		m.caverna = true
		m.reto_desde = float(plano["raiz"]["camara_x"]) * 32.0
		m.desenhar(pintor, plano["terreno"], larg, alt, []))
	estudio.add_child(pintor)
	root.add_child(estudio)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	estudio.get_texture().get_image().save_png("res://ferramentas/godot/caverna1_bordas.png")
	print("bordas: ok")
	quit()
