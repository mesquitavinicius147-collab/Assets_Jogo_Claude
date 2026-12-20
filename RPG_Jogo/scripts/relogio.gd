extends Node
##============================================================================
## RELÓGIO  —  ciclo de dia e noite.
##============================================================================
## O dia inteiro dura DURACAO_DIA segundos de verdade. Diminua esse número
## para testar mais rápido, aumente para um dia mais longo.
##============================================================================

signal periodo_mudou(periodo: String)
signal hora_mudou(hora: float)

const DURACAO_DIA := 420.0          # segundos reais para 24 horas no jogo
const HORA_INICIAL := 8.0
const HORA_ACORDAR := 7.0

# Faixas do dia. A noite é o que sobra.
const MANHA_INICIO := 6.0
const TARDE_INICIO := 12.0
const NOITE_INICIO := 18.0

# Cores do ambiente. O mundo inteiro é multiplicado por elas.
const COR_DIA := Color(1.0, 1.0, 1.0)
const COR_ENTARDECER := Color(1.0, 0.82, 0.66)
const COR_NOITE := Color(0.40, 0.46, 0.72)
const COR_AMANHECER := Color(0.92, 0.84, 0.82)

var hora: float = HORA_INICIAL
var pausado: bool = false
var dias: int = 1

var _periodo_anterior: String = ""


func _ready() -> void:
	_periodo_anterior = periodo()


func _process(delta: float) -> void:
	if pausado:
		return
	avancar(delta * 24.0 / DURACAO_DIA)


func avancar(horas: float) -> void:
	hora += horas
	while hora >= 24.0:
		hora -= 24.0
		dias += 1
	hora_mudou.emit(hora)
	var p := periodo()
	if p != _periodo_anterior:
		_periodo_anterior = p
		periodo_mudou.emit(p)


func periodo() -> String:
	if hora >= NOITE_INICIO or hora < MANHA_INICIO:
		return "noite"
	if hora >= TARDE_INICIO:
		return "tarde"
	return "manha"


func e_noite() -> bool:
	return periodo() == "noite"


func texto() -> String:
	var h := int(hora)
	var mi := int((hora - float(h)) * 60.0)
	var nomes := {"manha": "manhã", "tarde": "tarde", "noite": "noite"}
	return "Dia %d — %02d:%02d (%s)" % [dias, h, mi, nomes[periodo()]]


## Cor com que o mundo é pintado agora. As trocas são suaves nas bordas.
func cor_ambiente() -> Color:
	if hora >= 5.0 and hora < 7.0:
		return COR_NOITE.lerp(COR_AMANHECER, (hora - 5.0) / 2.0)
	if hora >= 7.0 and hora < 8.5:
		return COR_AMANHECER.lerp(COR_DIA, (hora - 7.0) / 1.5)
	if hora >= 8.5 and hora < 16.5:
		return COR_DIA
	if hora >= 16.5 and hora < 18.5:
		return COR_DIA.lerp(COR_ENTARDECER, (hora - 16.5) / 2.0)
	if hora >= 18.5 and hora < 20.0:
		return COR_ENTARDECER.lerp(COR_NOITE, (hora - 18.5) / 1.5)
	return COR_NOITE


## Quanto falta, em horas de jogo, para amanhecer.
func horas_ate_amanhecer() -> float:
	if hora >= NOITE_INICIO:
		return (24.0 - hora) + HORA_ACORDAR
	if hora < HORA_ACORDAR:
		return HORA_ACORDAR - hora
	return 0.0


## Pula para a manhã seguinte. Quem chama cuida da transição na tela.
func dormir_ate_amanhecer() -> void:
	avancar(horas_ate_amanhecer())
