##============================================================================
## MAPAS DE TEXTO — formato ANTIGO, mantido só para os mapas que ainda não
## foram convertidos para cena (.tscn).
##
## Mapa novo NÃO entra aqui: desenhe no Godot e salve em res://mapas/.
## Veja mapas/COMO_DESENHAR_UM_MAPA.md.
##
## Legenda das letras (só para ler os mapas antigos):
##   .  grama        ,  grama escura   t  terra / caminho
##   #  pedra        ~  água           A  árvore (cortável)
##   c  cobre        f  ferro          o  ouro
##   H  parede casa  h  piso de madeira  D  porta
##   C  cama         E  escada para o esgoto
##   P  início       B  baú
##   1 Bren  2 Sera  3 Lia  4 Torin  5 mercador
##   x fácil  y médio  z difícil  X chefe  r rato
##============================================================================
const MAPAS := {
	"mundo": {
		"largura": 56, "altura": 38, "externo": true,
		"fundo_dia": "combate/fundo_campo.png",
		"fundo_noite": "combate/fundo_campo_noite.png",
		"ascii": """
########################################################
##################################################.##,##
##.##,#########################################....#...#
#....,###,.#####################################.......#
#.......#...#########################.#######.##.......#
#.......fo#######ft###########################.#...,...#
#.........######.#.#########X####.c###########c.,......#
#.,......########.t#..#.###ot.#......##########........#
#.........########...f###.c#.c........#########...z.,..#
#,....,..,#.####.z...A.c............,.,##.##.#.,.,..z..#
#..........#..c.....Az...A....A........y.,f,#..Az...,..#
#.,.......fz,,.....A...................y,A.#,..y.....A.#
#...,...B........AA.A..A..,.,.,z......,...c....,.......#
#A........A..,..,......A,......,...A.y,.....,........,.#
#........,,..,.,.,....................A.A,AAA.AAA.A...A#
#.....A................HWHHHHW........A.,A,..A..A.A...A#
#.,..................t.HHHHHHH....3AxA..A.A.A...A..AAAA#
#.......xAx.....,A.1...HWHHHHW...t........A..A.A.A,A...#
#....,.............xt..HHHHHHH.......A..AA...AAAAAAA.AA#
#..........A...........HHHdHHH...txA.....ty.AA.AAAAA.A.#
#..A...AA...A,............tt.....t,.,.A.AA.,AAAAAA...AA#
#..............x....t.....Pt..tttt2....AA.AAA.AAA.AA.A.#
#,.......xttttttttttttttttttttttttttttttA.A...A,AAAA...#
#.....,..,..A..A,...t..tt.tLLLLLLLLL.x.........AAAy.t..#
#.....,.A~~,A.A,,.A,....AEtLLYLLLYLLx.AAAAA.A.y,A..AAA,#
#..,..~..~~.~~.~....,.xA..tLLLLLLLLLyx.A..A,A.A,AAAAAA.#
#.......~~~~~~~~..,.......tLLLLLLLLLx.....,..A,AA......#
#....A~~~~~~~~~~,~........tLLYLLLYLL,.A.A....AA...y...A#
#....,~~~~~~~~~~~~~~....4.tLLLLLLLLL..AA..AA..y,A...A.A#
#.A..~~~~~~~~~~~~~~..~A,..tLLLLeLLLLA.A....,.A..A.AA.,.#
#.A.,.~~~~~~~~~~~~~~~~.A..,...,ttA.......A.AA.AA.A..A..#
#..,A~~~~~~~~~~~~~~~~~.........tt.....,...AAAB...A.A.A.#
#...,.~.~~~~~.~~~~~~~~.....,...tt.....A...A,,.A.A.AA,.A#
#...,.~.~~.~~.~~~~.~.A.........tt.....AAA..A.AAAA.A.A,.#
#......~..~....~,.~..,.........tt.,.,A..A..............#
#..................A......,....tt........,..........A,.#
#,....,.......,,.A,..,.......A,........................#
########################################################
""",
	},
	"esgoto": {
		"largura": 42, "altura": 30, "externo": false,
		"fundo_dia": "combate/fundo_esgoto.png",
		"fundo_noite": "combate/fundo_esgoto.png",
		"ascii": """
##########################################
#########################n################
###n#############ppppprppppp##############
###pppppppppp####pppppprpBpp##############
###pppppppppp####pppppppppppn#npppprppp###
###pppppppppp####pppppppppppppppppppppp###
###pppUpppppppppppppppppppppppppppppppp###
###pppQpppppBppppppppppppppp###pppppppp###
###pppppppppppppppppppppppppppppppppppr###
###pppppppppppppppppppppppprppppppppppp###
##########pp###################pppppppp###
##########pp###################pppppprp###
##########pp#######ppppppppp####n#pp######
####pppppppppppp###ppppppppr######pp######
####pppppppppppp###ppppppppp######pp######
####ppggpggggggp###ppprpppppppppppppppp###
####pgpgpgpgpggpppppppppppppppppppppppp###
####pgpggggggggppppppppBpppp#pppppppppp###
####ppppprpppppp#############pppppppppp###
####ppppppppppprppppppppppppppppppppppp###
#############ppppppppppppppppppprpppppp###
#############rp##############pppppppppp###
######pppppppppppppp###pppppppppppppppp###
######pppppppppppppp###pppppprpppppp#n####
######pgppggpgggpggp###pppppprpppppp######
######pgpggpgppppggppppppppppppppppp######
######ppppppppppppprppppppprprrppppp######
######pppppppppppppp###########n##########
#######n##################################
##########################################
""",
	},
	"casa_jogador": {
		"largura": 22, "altura": 16, "externo": false, "casa": true,
		"ascii": """
wwwwwwwwwwwwwwwwwwwwww
wqqqqqqqwhhhhhhhhhhhhw
wqFqqNqqwhh________hSw
wqqqqqqqwhh________hSw
wqjqMiqqwhh________hhw
wqqqqqqqwhhhhhhhhhhhhw
wwwwhwwwhhhhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
wwhhhhwwwwwwwwhhhhwwww
whhhhhhhhhwhhhhhhhhhhw
wCaahhhhhhwhhhhhhhTvhw
whhhhhhhhhwhhhhhhhhhhw
whhhhhhhhhwhhhhhhhhhhw
whhhhhhhhhhhhhhhhhhhhw
wwwwwwwwwwwwsswwwwwwww
""",
	},
	"casa_loja": {
		"largura": 18, "altura": 12, "externo": false, "casa": true,
		"ascii": """
wwwwwwwwwwwwwwwwww
wkKkKkkkkkkkkKkKkw
wjkkkkkkkkkkkkkkjw
wkkkkkkk5kkkkkkkkw
wkkkkkkkkkkkkkkkkw
wkkJJJJJJJJJJJJkkw
wkkkkkkkkkkkkkkkkw
wkkkkkkkkkkkkkkkkw
wkkkkkkkkkkkkkkkkw
wjkkkkkkkkkkkkkkvw
wkkkkkkkkkkkkkkkkw
wwwwwwwwsswwwwwwww
""",
	},
}
