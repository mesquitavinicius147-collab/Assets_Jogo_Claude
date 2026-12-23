class_name EfeitosUI
extends RefCounted
##============================================================================
## EFEITOS DE INTERFACE — abrir e fechar menus, clique e encontro com monstro.
##============================================================================
## Os tempos são de propósito um pouco lentos: dá para VER o menu crescer
## e sumir, em vez de piscar na tela.
##============================================================================

const ABRIR := 0.34
const FECHAR := 0.26


## Abre o menu: aparece aos poucos, parado no lugar.
static func abrir(c: CanvasItem, dur: float = ABRIR) -> void:
	if c == null:
		return
	_parar(c)
	c.visible = true
	c.modulate.a = 0.0
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE)
	c.set_meta("_tw_ui", tw)


## Fecha o menu: apaga devagar e só então some de verdade.
static func fechar(c: CanvasItem, dur: float = FECHAR) -> void:
	if c == null or not c.visible:
		return
	_parar(c)
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 0.0, dur).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		c.visible = false
		c.modulate.a = 1.0)
	c.set_meta("_tw_ui", tw)


## Uma área do tamanho da tela base, sempre no MEIO da janela. O conteúdo
## dos menus grandes entra nela.
static func area_central(pai: Control) -> Control:
	var a := Control.new()
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.set_anchors_preset(Control.PRESET_CENTER)
	a.offset_left = -576.0
	a.offset_top = -324.0
	a.offset_right = 576.0
	a.offset_bottom = 324.0
	pai.add_child(a)
	return a


static func _parar(c: CanvasItem) -> void:
	if c.has_meta("_tw_ui"):
		var tw = c.get_meta("_tw_ui")
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
		c.remove_meta("_tw_ui")


## Clique: o botão afunda, volta com um pulinho e dá um brilho.
static func clique(b: Control) -> void:
	if b == null or not b.is_inside_tree():
		return
	b.pivot_offset = b.size * 0.5
	if b.has_meta("_tw_clique"):
		var antigo = b.get_meta("_tw_clique")
		if antigo is Tween and (antigo as Tween).is_valid():
			(antigo as Tween).kill()
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2(0.88, 0.88), 0.06).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "scale", Vector2(1.07, 1.07), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE)
	var brilho := b.create_tween()
	brilho.tween_property(b, "self_modulate", Color(1.45, 1.35, 1.0), 0.06)
	brilho.tween_property(b, "self_modulate", Color.WHITE, 0.26)
	b.set_meta("_tw_clique", tw)


## Centraliza todo texto e toda fileira dentro de uma moldura.
static func centralizar(n: Node) -> void:
	if n is Label:
		(n as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif n is HBoxContainer:
		(n as HBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	for c in n.get_children():
		centralizar(c)


## Janelinha de item: qualquer clique na tela a fecha. Chame em _input com as
## janelas abertas. Devolve true quando é hora de fechar. Clique num botão da
## própria janela passa direto, para o botão funcionar.
static func clique_fecha(evento: InputEvent, vp: Viewport, janelas: Array) -> bool:
	if not (evento is InputEventMouseButton):
		return false
	if evento.button_index != MOUSE_BUTTON_LEFT and evento.button_index != MOUSE_BUTTON_RIGHT:
		return false
	var dentro := false
	for j in janelas:
		if j != null and is_instance_valid(j) \
				and (j as Control).get_global_rect().has_point(evento.position):
			dentro = true
	if dentro:
		# solto dentro da janela, fora de um botão: fecha também
		return not evento.pressed and not (vp.gui_get_hovered_control() is BaseButton)
	if not evento.pressed:
		return false
	# o segundo clique de um duplo clique passa, para equipar continuar valendo
	if not evento.double_click:
		vp.set_input_as_handled()
	return true


## Liga o efeito de clique em todo botão que aparecer no jogo, inclusive
## os criados depois (loja, baú, combate...).
static func ligar_cliques(arvore: SceneTree) -> void:
	arvore.node_added.connect(func(n: Node) -> void:
		if n is BaseButton and not n.has_meta("_clique_ok"):
			n.set_meta("_clique_ok", true)
			(n as BaseButton).button_down.connect(func() -> void: clique(n as Control)))
