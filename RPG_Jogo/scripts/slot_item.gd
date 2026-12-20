extends Control
##============================================================================
## SLOT  —  um quadradinho do inventário ou do equipamento.
##============================================================================
## Serve aos dois lados: o do inventário pode ser arrastado, o do
## equipamento aceita o que for do tipo certo. O seletor vermelho é só
## uma borda, sem preenchimento, do tamanho exato do quadrado.
##============================================================================

signal clicado(slot)
signal duplo_clique(slot)
signal soltou(dados, slot)

const COR_FUNDO := Color(0.105, 0.130, 0.225)
const COR_FUNDO_EQUIP := Color(0.072, 0.092, 0.170)
const COR_BORDA := Color(0.46, 0.38, 0.19)
const COR_SELETOR := Color(1.00, 0.88, 0.54)

var tipo: String = "inventario"      # "inventario" ou "equipamento"
var slot_equip: String = ""
var indice: int = -1
var id_item: String = ""
var quantidade: int = 0
var ativo: bool = true               # false = aba não mostra este item

var _hover: bool = false
var _pressionado: bool = false
var _tex: Texture2D = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(func(): _hover = true; queue_redraw())
	mouse_exited.connect(func(): _hover = false; queue_redraw())


func definir(id: String, qtd: int) -> void:
	id_item = id
	quantidade = qtd
	_tex = null
	if id != "" and Dados.ITENS.has(id):
		_tex = Dados.carregar_textura(str(Dados.ITENS[id]["sprite"]))
	queue_redraw()


func _gui_input(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton):
		return
	if evento.button_index != MOUSE_BUTTON_LEFT:
		return
	if evento.pressed:
		if evento.double_click and id_item != "":
			_pressionado = false
			duplo_clique.emit(self)
		else:
			_pressionado = true
		return
	# A ficha abre no SOLTAR, e só se não virou arraste. Assim arrastar
	# uma peça para um slot não abre a janela junto.
	if _pressionado and id_item != "" and not get_viewport().gui_is_dragging():
		clicado.emit(self)
	_pressionado = false


func _get_drag_data(_pos: Vector2) -> Variant:
	# vitrine de loja não se arrasta
	if id_item == "" or tipo == "loja":
		return null
	_pressionado = false
	var previa := TextureRect.new()
	previa.texture = _tex
	previa.custom_minimum_size = Vector2(40, 40)
	previa.size = Vector2(40, 40)
	previa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	previa.modulate = Color(1, 1, 1, 0.85)
	var env := Control.new()
	env.add_child(previa)
	previa.position = Vector2(-20, -20)
	set_drag_preview(env)
	return {"id": id_item, "origem": tipo, "slot": slot_equip, "indice": indice}


func _can_drop_data(_pos: Vector2, dados: Variant) -> bool:
	if typeof(dados) != TYPE_DICTIONARY:
		return false
	var id: String = str(dados.get("id", ""))
	if id == "":
		return false
	if tipo == "inventario":
		# devolver do equipamento para a mochila
		return str(dados.get("origem", "")) == "equipamento"
	# slot de equipamento: só aceita peça que cabe nele
	return Dados.slots_possiveis(id).has(slot_equip)


func _drop_data(_pos: Vector2, dados: Variant) -> void:
	soltou.emit(dados, self)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, COR_FUNDO_EQUIP if tipo == "equipamento" else COR_FUNDO, true)
	draw_rect(r, COR_BORDA, false, 1.0)
	if _tex != null:
		var escala: float = minf((size.x - 10.0) / float(_tex.get_width()),
			(size.y - 10.0) / float(_tex.get_height()))
		var tam := Vector2(_tex.get_width(), _tex.get_height()) * escala
		draw_texture_rect(_tex, Rect2((size - tam) * 0.5, tam), false)
	elif tipo == "equipamento" and slot_equip != "":
		var fonte := ThemeDB.fallback_font
		var nome: String = str(Dados.NOMES_SLOT.get(slot_equip, ""))
		var lw := fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(fonte, Vector2(size.x * 0.5 - lw * 0.5, size.y * 0.5 + 3.0), nome,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.46, 0.49, 0.54))
	if quantidade > 1:
		var fonte2 := ThemeDB.fallback_font
		var txt := str(quantidade)
		var lw2 := fonte2.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var p := Vector2(size.x - lw2 - 3.0, size.y - 3.0)
		draw_string_outline(fonte2, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0, 0, 0, 0.9))
		draw_string(fonte2, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.95, 0.96, 0.98))
	if _hover:
		draw_rect(r, COR_SELETOR, false, 2.0)
