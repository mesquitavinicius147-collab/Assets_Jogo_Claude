extends Node2D
##============================================================================
## NÚMERO FLUTUANTE  —  o "-12" vermelho que pula da cabeça do monstro.
##============================================================================
## Em vez de física de engine, a trajetória é calculada à mão: sobe rápido,
## perde força e cai, com uma deriva lateral. Dá o arco de salto clássico.
##============================================================================

const GRAVIDADE := 560.0
const VIDA := 1.05

var _vel: Vector2 = Vector2.ZERO
var _tempo: float = 0.0
var _label: Label


func montar(texto: String, cor: Color, grande: bool = false) -> void:
	_label = Label.new()
	_label.text = texto
	_label.add_theme_font_size_override("font_size", 30 if grande else 23)
	_label.add_theme_color_override("font_color", cor)
	_label.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.08, 0.95))
	_label.add_theme_constant_override("outline_size", 6)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(120, 34)
	_label.position = Vector2(-60, -17)
	add_child(_label)
	_vel = Vector2(randf_range(-52.0, 52.0), randf_range(-250.0, -205.0))
	scale = Vector2(0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.18, 1.18), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)


func _process(delta: float) -> void:
	_tempo += delta
	_vel.y += GRAVIDADE * delta
	position += _vel * delta
	if _tempo > VIDA * 0.45:
		var t := (_tempo - VIDA * 0.45) / (VIDA * 0.55)
		modulate.a = clampf(1.0 - t, 0.0, 1.0)
	if _tempo >= VIDA:
		queue_free()
