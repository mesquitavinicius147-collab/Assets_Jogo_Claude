# Caverna 1: blocos, curvas, tilesets e pedido ao Gemini

Mapa `RPG_Jogo/mapas/cavernas/Caverna1.tscn` (entra pelo arco de pedra da Vila1). A
sala do chefe está no mesmo mapa; a porta teletransporta até ela. Peças da
sala: `GERAR_SALA_CHEFE.md`. Dragão: `GERAR_DRAGAO_ACORRENTADO.md`.

```
BOCA -> CAVERNA 1 -> PONTE -> CAVERNA 2 -> CORREDOR -> PORTA => SALA DO CHEFE
```

## 1. Cor: uma rampa só

Parede, chão, câmara, ponte e rochas usam as cores das pedras da montanha
(`PENHASCO.jpeg`). Nada de rocha clara em caverna escura.

| Uso | Cor |
|---|---|
| Contorno | #2E2C36 |
| Sombra | #3F3E48 |
| Chão / meio-escuro | #54575C |
| Meio | #676B6C |
| Claro | #86877F |
| Ponto de luz | #A39D90 |

O chão usa os tons escuros e a parede os claros, para se ver onde se anda.

## 2. Terreno (pinta-se no editor, camada "Chao")

| Letra | Nome no editor | O que é | Bloqueia | Arte hoje |
|---|---|---|---|---|
| `#` | Pedra (penhasco) | parede de rocha, contorno arredondado automático | sim | Gemini (`PENHASCO`) |
| `O` | Chão da caverna | lajes irregulares | não | folha, linha 1 |
| `=` | Trilho | a peça certa sai sozinha | não | folha, linha 2 |
| `@` | Água da caverna | rio, 2 quadros | sim | folha, linha 4 |
| `V` | Cachoeira | 2 quadros | sim | folha, linha 4 |
| `^` | Piso da câmara | blocos cortados | não | folha, linha 1 |
| `-` | Plataforma do chefe | piso mais alto | não | folha, linha 1 |
| `%` | Escada | sobe para a plataforma | não | desenhada por código, com a pedra da folha |
| `\|` | Beirada da plataforma | degrau que não se atravessa | sim | folha, linha 5 |

## 3. Curvas, laterais e quinas

- **Parede:** não precisa de peça de curva. Pinta-se `#` em escada e o jogo
  arredonda o contorno, põe o paredão no fundo (cerca de 3 blocos), a borda
  de pedras nos lados e embaixo, e pedras caídas no pé.
- **Sala do chefe:** mapa próprio, em pé. Entra por baixo, abre em trapézio,
  plataforma no alto com duas escadas. `camara_x = 1` deixa as linhas retas,
  com alvenaria no fundo e moldura de pedras em volta.
- **Trilho (16 peças, `mapa/cav_trilho_0..15`):** retas (2), curvas (4),
  T (4), cruzamento (1), batentes de fim de linha (4) e bloco solto (1).
  O número é a soma dos vizinhos com trilho: cima 1, direita 2, baixo 4,
  esquerda 8.
- **Margem do rio:** pedrinhas automáticas onde a água encosta no chão.

## 4. Luzes e peças

Luz de fogo do MAPA.md: tochas nas cavernas (`tocha_caverna`), duas na porta
do chefe e 6 braseiros na sala. Baús sempre de frente (`bau_cav`). A lista
completa do que está no mapa é o próprio `Caverna1.tscn`, editável no Godot.

## 6. Pedido ao Gemini que gerou a folha (para refazer)

Anexar `REFERENCIA_ESTILO.png`. Salvar nesta pasta como `CAVERNA.jpeg`.

```
TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Output the image directly.

Match the attached references: same outline weight, same pixel block
size, same stone texture.

ART STYLE
2D pixel art tileset for a top-down 16-bit SNES JRPG, 3/4 view, inside
a medieval mine cave. Thick dark outline, 2 to 3 shading tones per
color. No gradients, no anti-aliasing, no blur, no isometric view.

STONE PALETTE (mandatory for EVERY stone in the image)
Use ONLY this warm grey ramp: #2E2C36, #3F3E48, #54575C, #676B6C,
#86877F, #A39D90. No blue stone, no brown stone, no near-white stone.
Floors use the darker tones, walls and objects use the lighter tones.
Ores are the only other colors: copper #C4643C, iron #6282AA,
gold #E0A622. Wood is warm brown.

TECHNICAL RULES
Background: solid flat magenta #FF00FF. No grid lines, no text, no
characters, no monsters, no cast shadows. Never use pink or purple.
Square PNG. An exact grid of 6 columns by 6 rows, equal cells, wide
magenta gap between cells. Floor and wall tiles fill their cell edge
to edge and repeat seamlessly. Objects are centered in their cell.

ROW 1 - FLOORS (seamless, seen from straight above)
1. irregular flagstone cave floor
2. the same floor with small pebbles
3. the same floor with cracks
4. large square cut stone blocks (boss room floor)
5. lighter cut stone blocks (raised platform floor)
6. cut stone stairs going up to the RIGHT

ROW 2 - MINE RAILS (wooden sleepers, grey iron rails, magenta between
the sleepers, rails touching the cell edges at exactly the middle)
1. straight, left to right
2. straight, top to bottom
3. curve joining the TOP edge and the RIGHT edge
4. curve joining the RIGHT edge and the BOTTOM edge
5. curve joining the BOTTOM edge and the LEFT edge
6. curve joining the LEFT edge and the TOP edge

ROW 3 - RAIL JUNCTIONS AND MINE CARTS
1. four way crossing
2. T junction: left, right and bottom
3. straight rail ending in a wooden buffer stop at the right
4. mine cart full of copper ore
5. mine cart full of iron ore
6. mine cart full of gold ore

ROW 4 - WATER
1. dark cave water, frame 1 (seamless)
2. dark cave water, frame 2 (seamless)
3. waterfall falling down a rock face, top piece
4. waterfall, middle piece, repeats vertically
5. waterfall, bottom piece with white foam
6. a few small wet rocks for the water edge

ROW 5 - BOSS ROOM
1. front face of a wall of large cut stone blocks (seamless sideways)
2. top rim of that wall: a row of square coping stones
3. platform ledge: lit top edge and dark front face
4. a tall square stone pillar block
5. an iron brazier on a tripod with coals, NO flame
6. a pile of bones and a skull

ROW 6 - DECORATION
1. wall torch in an iron bracket, NO flame
2. stack of three wooden crates
3. closed wooden chest with iron bands
4. pickaxe and shovel leaning on a crate
5. cluster of three stalagmites
6. large grey boulder

FINAL CHECK
Every stone uses the same warm grey ramp. Exactly 6 x 6 cells, in this
order. Torch and brazier have NO flame (the game animates the fire).
```
