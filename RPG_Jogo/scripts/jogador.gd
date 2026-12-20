extends CharacterBody2D
##============================================================================
## JOGADOR  —  movimento em 8 direções, com corrida e animação de passos.
##============================================================================
## Segure Shift para correr. Correr é o que te livra de um monstro que
## já te viu: afaste-se o bastante e ele desiste.
##============================================================================

const VELOCIDADE := 118.0
const VELOCIDADE_CORRIDA := 196.0
## Em vez de sair e parar de uma vez, o corpo ganha e perde velocidade.
## É o que tira a sensação de figura de papel arrastada pelo chão.
const ACELERACAO := 1250.0
const FREIO := 1750.0
## Altura do balanço do passo, em pixels.
const BALANCO := 1.6
const BALANCO_CORRIDA := 2.6

var direcao_olhando: Vector2 = Vector2.DOWN
var travado: bool = false
var correndo: bool = false

var _anim: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


var _respiro: float = 0.0


func _ready() -> void:
	Anim4D.preparar(sprite, "personagens/jogador.png")


func _physics_process(delta: float) -> void:
	if travado:
		velocity = Vector2.ZERO
		correndo = false
		Estado.recuperar_stamina(delta)
		_parar_animacao()
		move_and_slide()
		return

	var entrada := Vector2(
		Input.get_axis("mover_esquerda", "mover_direita"),
		Input.get_axis("mover_cima", "mover_baixo")
	)
	if entrada.length() > 1.0:
		entrada = entrada.normalized()

	# Quer correr? Decide a velocidade antes de andar, mas só GASTA fôlego
	# depois, e só se tiver saído do lugar. Empurrar parede não cansa.
	var quer_correr: bool = Input.is_action_pressed("correr") and entrada != Vector2.ZERO
	correndo = quer_correr and not Estado.esta_exausto()

	if entrada != Vector2.ZERO:
		direcao_olhando = entrada

	var antes := global_position
	var alvo := entrada * (VELOCIDADE_CORRIDA if correndo else VELOCIDADE)
	var taxa := ACELERACAO if entrada != Vector2.ZERO else FREIO
	velocity = velocity.move_toward(alvo, taxa * delta)
	_animar(delta)
	move_and_slide()

	var andou := global_position.distance_to(antes) > 0.4
	if correndo and andou:
		if not Estado.gastar_stamina(delta):
			correndo = false
	else:
		Estado.recuperar_stamina(delta)


func _animar(delta: float) -> void:
	if velocity.length() < 6.0:
		_parar_animacao()
		return
	# o passo acompanha a velocidade real, então sair e parar fica contínuo
	var ritmo := 10.0 if correndo else 7.0
	ritmo *= clampf(velocity.length() / (VELOCIDADE_CORRIDA if correndo else VELOCIDADE),
		0.35, 1.15)
	_anim += delta * ritmo
	Anim4D.aplicar(sprite, direcao_olhando, _anim, 2 if correndo else 1)
	sprite.scale = sprite.scale.lerp(Vector2.ONE, 0.3)
	sprite.position.y = move_toward(sprite.position.y, 0.0, 84.0 * delta)


func _parar_animacao() -> void:
	_anim = 0.0
	_respiro += get_physics_process_delta_time()
	Anim4D.aplicar(sprite, direcao_olhando, 0.0, 0)
	Anim4D.respirar(sprite, _respiro)
	var passo := 84.0 * get_physics_process_delta_time()
	sprite.position.y = move_toward(sprite.position.y, 0.0, passo)


func esta_andando() -> bool:
	return velocity.length() > 1.0
