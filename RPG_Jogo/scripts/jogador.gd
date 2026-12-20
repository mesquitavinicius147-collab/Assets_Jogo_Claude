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


func _ready() -> void:
	sprite.hframes = Dados.quadros_de("personagens/jogador.png")
	sprite.frame = 0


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
		if absf(entrada.x) > 0.1:
			sprite.flip_h = entrada.x < 0.0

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
	# ciclo de passos: quadro 1 e 2 alternando, 0 é a pose parada
	var ritmo := 11.0 if correndo else 7.0
	# o passo acompanha a velocidade real, então sair e parar fica contínuo
	ritmo *= clampf(velocity.length() / (VELOCIDADE_CORRIDA if correndo else VELOCIDADE),
		0.35, 1.15)
	_anim += delta * ritmo
	# sobe e desce de leve no ritmo do passo: é o que dá peso ao andar
	var altura := BALANCO_CORRIDA if correndo else BALANCO
	sprite.position.y = -absf(sin(_anim * PI)) * altura
	sprite.frame = 1 + (int(_anim) % 2)
	# leve balanço do corpo ao correr
	var bal := sin(_anim * 3.2) * (0.035 if correndo else 0.02)
	sprite.scale = Vector2(1.0 - bal, 1.0 + bal)


func _parar_animacao() -> void:
	_anim = 0.0
	sprite.frame = 0
	sprite.scale = sprite.scale.lerp(Vector2.ONE, 0.25)
	# desce de volta ao chão sem salto
	var passo := 84.0 * get_physics_process_delta_time()
	sprite.position.y = move_toward(sprite.position.y, 0.0, passo)


func esta_andando() -> bool:
	return velocity.length() > 1.0
