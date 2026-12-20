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
const ESCALA_FECHADO := Vector2(0.90, 0.90)


## Abre o menu: cresce um pouco a partir do centro e aparece aos poucos.
static func abrir(c: CanvasItem, dur: float = ABRIR) -> void:
	if c == null:
		return
	_parar(c)
	c.visible = true
	c.modulate.a = 0.0
	if c is Control:
		var ctl := c as Control
		ctl.pivot_offset = ctl.size * 0.5
		ctl.scale = ESCALA_FECHADO
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE)
	if c is Control:
		tw.tween_property(c, "scale", Vector2.ONE, dur) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	c.set_meta("_tw_ui", tw)


## Fecha o menu: encolhe, apaga e só então some de verdade.
static func fechar(c: CanvasItem, dur: float = FECHAR) -> void:
	if c == null or not c.visible:
		return
	_parar(c)
	if c is Control:
		var ctl := c as Control
		ctl.pivot_offset = ctl.size * 0.5
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate:a", 0.0, dur).set_trans(Tween.TRANS_SINE)
	if c is Control:
		tw.tween_property(c, "scale", ESCALA_FECHADO, dur) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		c.visible = false
		c.modulate.a = 1.0
		if c is Control:
			(c as Control).scale = Vector2.ONE)
	c.set_meta("_tw_ui", tw)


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


## Liga o efeito de clique em todo botão que aparecer no jogo, inclusive
## os criados depois (loja, baú, combate...).
static func ligar_cliques(arvore: SceneTree) -> void:
	arvore.node_added.connect(func(n: Node) -> void:
		if n is BaseButton and not n.has_meta("_clique_ok"):
			n.set_meta("_clique_ok", true)
			(n as BaseButton).button_down.connect(func() -> void: clique(n as Control)))
