# Encomendando a arte do jogo ao Gemini

Guia para gerar os assets em lote, no estilo da folha de referência, de um
jeito que eu consiga recortar sem quebrar. Leia a primeira seção uma vez;
depois é só copiar os prompts prontos.

---

## As três coisas que decidem tudo

Eu conserto muita coisa automaticamente — alinhamento dos quadros, paleta,
tamanho, sombra. **Não** conserto estas três. Se o prompt errar aqui, o
asset não entra no jogo:

**1. Fundo magenta chapado.** `#FF00FF`, cor sólida, sem degradê, sem
textura, sem quadriculado. Magenta porque não existe magenta no desenho —
então eu apago o fundo sem comer pedaço do sprite. Fundo cinza como o da
sua folha me obriga a adivinhar onde acaba a sombra e começa o chão.

**2. Nenhum texto, nenhuma moldura, nenhum rótulo.** A sua folha tinha
títulos, "DOWN/LEFT/RIGHT/UP", molduras decorativas e cantos enfeitados.
Tudo isso eu teria que apagar à mão, célula por célula.

**3. PNG, não JPEG.** JPEG espalha a cor nas bordas e deixa uma auréola
suja em volta de cada peça. Se o Gemini só entregar JPEG, ainda dá, mas
perde qualidade na borda.

O resto — quadro torto, personagem fora do centro, tamanho errado, cor
fora da paleta — **é problema meu e eu resolvo no código.**

---

## O bloco de estilo

Cole este bloco **idêntico** em todo prompt, sem mudar uma vírgula. É o que
faz as peças parecerem do mesmo jogo. E **anexe a folha de referência**
junto, sempre que o Gemini deixar.

```
STYLE (keep identical across every image):
2D pixel art, top-down 3/4 perspective, 16-bit SNES JRPG look.
Thick dark navy outline on every object. Saturated colors, limited palette,
2 to 3 shading tones per color, soft internal shading, no gradients, no
anti-aliasing, no blur. Characters are chunky and readable, about 2 heads
tall, with a soft dark elliptical shadow under the feet. Cool blue-grey
stone palette for dungeon and architecture, warm earthy tones for wood and
leather. Clean crisp pixels. Medieval fantasy, never sci-fi, never modern.

TECHNICAL (mandatory):
Background: solid flat magenta #FF00FF, uniform, no gradient, no texture,
no grid lines, no checkerboard.
NO text, NO labels, NO titles, NO captions, NO frames, NO borders, NO
decorative corners, NO watermark, NO UI panels.
Output PNG with the sprites laid out on a regular grid, equal cell size,
no gaps between cells, no padding around the sheet.
Every subject fully inside its own cell, horizontally centered, feet or
base touching the bottom of the cell, same scale in every cell.

PIXEL RESOLUTION (important):
Draw every character as if it were an 88 pixel tall pixel-art sprite, and
every terrain tile as if it were exactly 64x64 pixels. Chunky deliberate
pixel blocks, every block the same size, no fine sub-pixel detail, no
anti-aliasing, no smooth curves. Render the sheet at the largest image
size available.
```

> **Por que 88 e 64.** O jogo passa a usar tiles de 64 px, e nessa medida a
> tela mostra exatamente a mesma área de mundo que hoje, com quatro vezes
> mais detalhe. O personagem em 88 px fica um pouco mais alto que o tile,
> que é a proporção clássica de RPG. Acima disso deixa de ser pixel art e o
> Gemini começa a errar mais a consistência entre quadros.

---

## 1. Personagens e criaturas

### Direção e animação são coisas separadas

Vale deixar claro, porque confunde:

- **Direção** é para onde o personagem olha → são as **linhas** da grade
- **Animação** é o passo dele → são as **colunas**

Oito direções só fariam falta para andar na diagonal, que é coisa de jogo
isométrico. Não é o nosso caso.

**Três desenhos bastam para um passo convincente.** Eu monto o ciclo final
em código como `parado → pé esquerdo → parado → pé direito`, repetindo o
primeiro quadro no meio. Fica mais macio que três quadros soltos, e o
Gemini só precisa acertar três desenhos em vez de quatro.

### A grade 3×4, usada de dois jeitos

Essa grade já foi testada e funcionou. Vamos usar ela sempre — muda só o
que cada **linha** significa:

| Uso | Linhas são | Quando |
|---|---|---|
| **A — herói** | as 4 direções de UM personagem | só o jogador |
| **B — elenco** | 4 personagens DIFERENTES, só de frente | NPCs e criaturas |

O modo B é o que resolve o seu problema de não querer cuidar de asset por
asset: **4 personagens por imagem**. Sete NPCs viram 2 imagens. Dez
criaturas viram 3. E se amanhã você quiser mais vinte NPCs, são 5 imagens.

---

### Modo A — o jogador (4 direções)

Cole o bloco de estilo e depois:

```
Create ONE sprite sheet for a single character.

GRID: exactly 3 columns by 4 rows, 12 cells total, equal size, no gaps.
Row 1 = facing the camera (front). Row 2 = facing left.
Row 3 = facing right (the mirrored version of row 2, pointing the
opposite way). Row 4 = seen from behind (back).
Within each row the 3 cells are a walk cycle of the SAME drawing:
cell 1 = standing still, cell 2 = left foot forward,
cell 3 = right foot forward. Only the legs and arms move between cells.
The head, clothing, colors and proportions must be IDENTICAL in all 12 cells.

CHARACTER: a young human adventurer, short brown hair, brown leather
studded armour, blue trousers, brown boots, short sword in the right hand,
small round wooden buckler in the left hand
```

---

### Modo B — o elenco (4 personagens por imagem)

É o mesmo tamanho de grade, então sai com a mesma qualidade. Cole o bloco
de estilo e depois:

```
Create ONE sprite sheet containing FOUR DIFFERENT characters.

GRID: exactly 3 columns by 4 rows, 12 cells total, equal size, no gaps.
Each ROW is a different character, always seen FROM THE FRONT, facing the
camera. The three cells of a row are a walk cycle of that same character:
cell 1 = standing still, cell 2 = left foot forward,
cell 3 = right foot forward. Only the legs and arms move within a row.

CRITICAL: the four characters must stay clearly distinct from each other.
Do not blend their clothing, colors or features between rows. Each row
shows only its own character, drawn identically in all three of its cells.
All four characters are the same height and the same art style.

THE FOUR CHARACTERS, one per row, in this exact order:
ROW 1: <<<A>>>
ROW 2: <<<B>>>
ROW 3: <<<C>>>
ROW 4: <<<D>>>
```

**A ordem das linhas é a única coisa que eu não consigo adivinhar.**
Mantenha exatamente a ordem abaixo e eu sei quem é quem.

#### Imagem `npcs_01`

| Linha | Arquivo | Descrição para colar |
|---|---|---|
| 1 | `npc_aldeao` | a plain human villager, brown hair, simple off-white shirt, brown trousers, short brown boots, no weapon |
| 2 | `npc_soldado` | a human guard, black hair, grey steel half-plate armour, steel leg armour, long sword in the right hand, kite shield in the left hand |
| 3 | `npc_maga` | a young human sorceress, long black hair, deep purple robe, black trousers, a wooden mage staff with a glowing blue crystal on top |
| 4 | `npc_curandeira` | a human healer woman, long blonde hair, white and cream robe, light trousers, a small gold symbol on her chest, holding nothing |

#### Imagem `npcs_02`

| Linha | Arquivo | Descrição |
|---|---|---|
| 1 | `npc_arqueiro` | a slim elf archer, blonde ponytail, dark green short leather armour, dark green trousers, a wooden bow in the left hand, quiver on the back |
| 2 | `npc_mercador` | a cheerful merchant man, brown hair, green robe with gold trim, brown trousers, a coin pouch on the belt |
| 3 | `npc_ferreiro` | a stocky human blacksmith, bald with a thick black beard, leather apron over a grey shirt, a smithing hammer in the right hand |
| 4 | `npc_fazendeiro` | an older human farmer, grey hair under a straw hat, patched brown tunic, a wooden hoe in both hands |

#### Imagem `criaturas_01`

| Linha | Arquivo | Descrição |
|---|---|---|
| 1 | `rato` | a giant brown rat with a long pink tail and small red eyes |
| 2 | `goblin` | a small green goblin with pointed ears, a rusty dagger and a torn brown loincloth |
| 3 | `esqueleto` | a human skeleton warrior holding a chipped short sword |
| 4 | `lobo` | a dark grey shadow wolf with glowing yellow eyes |

#### Imagem `criaturas_02`

| Linha | Arquivo | Descrição |
|---|---|---|
| 1 | `aranha` | a large black spider with eight legs and red markings on the abdomen |
| 2 | `mago_sombrio` | a dark sorcerer in a black hooded robe, face hidden, purple magic glowing in one hand |
| 3 | `dragao` | a small green baby dragon with short wings, standing on four legs |
| 4 | `orc` | a big green orc warrior with tusks, crude iron armour and a heavy axe |

#### Imagem `criaturas_03` — as que não têm pernas

Para estas, **troque** a frase do ciclo de caminhada por:

```
The three cells of a row are an idle animation of that same creature:
cell 1 = resting, cell 2 = body stretched or wings open,
cell 3 = resting again. Only the body shape changes, never the colors.
```

| Linha | Arquivo | Descrição |
|---|---|---|
| 1 | `slime_verde` | a round green gelatinous slime blob with two simple dark eyes |
| 2 | `slime_azul` | a round blue gelatinous slime blob with two simple dark eyes |
| 3 | `morcego` | a small dark purple bat with wide membrane wings |
| 4 | `cobra` | a green snake coiled on the ground, tongue out |

---

### E as outras direções dos NPCs?

Não geramos, e é de propósito. NPC fica parado, conversa ou anda pouco —
de frente já resolve, e é o que o jogo faz hoje sem ninguém reclamar. Vale
o corte: economiza suas gerações e tira a maior fonte de erro.

Se um NPC virar companheiro de verdade, que anda com você, aí sim vale uma
imagem dele sozinho no **modo A**.

## 2. Tilesets (terreno)

Terreno é o que mais precisa **encaixar sem emenda**. Essa é a palavra que
não pode faltar no prompt: *seamless tileable*.

```
Create ONE texture sheet of SEAMLESS TILEABLE terrain tiles.

GRID: exactly 4 columns by 3 rows, 12 cells total, equal size, no gaps.
Each cell is EXACTLY 64x64 pixels of pixel art and TILES SEAMLESSLY when
repeated: the left edge must continue into the right edge, and the top
edge into the bottom edge, with no visible seam and no border drawn around
the cell. Top-down view, flat, no perspective, no objects on top.

The 12 tiles, in reading order:
1 green grass   2 darker green grass   3 dry brown dirt   4 muddy earth
5 grey cobblestone floor   6 cracked stone floor   7 wooden plank floor
8 polished light stone floor   9 deep blue water   10 shallow water
11 dark mossy sewer stone   12 bare rock / mountain stone
```

E uma segunda imagem só para paredes, que não precisam encaixar nos quatro
lados mas precisam encaixar de lado:

```
Create ONE texture sheet of SEAMLESS TILEABLE WALL textures, front-facing
3/4 view, like the wall row of the reference sheet.

GRID: exactly 4 columns by 2 rows, 8 cells total, equal size, no gaps.
Each cell is EXACTLY 64x64 pixels and tiles seamlessly left-to-right.
No objects, no doors.

The 8 walls: 1 grey stone brick   2 dark grey stone brick
3 brown clay brick   4 mossy green stone   5 sandstone block
6 dark catacomb stone   7 wooden plank wall   8 rough cave rock
```

---

## 3. Props (objetos de cenário)

Props **não encaixam**: são objetos soltos, com fundo magenta em volta.

```
Create ONE sheet of standalone scenery objects, top-down 3/4 view.

GRID: exactly 5 columns by 4 rows, 20 cells total, equal size, no gaps.
Each object is drawn at roughly 64 pixels wide, stands alone on the magenta
background, centered, base touching the bottom of its cell. No ground, no floor tile, no shadow box — only a
soft dark elliptical shadow directly under the object.

The 20 objects, in reading order:
1 closed wooden treasure chest with iron bands
2 open treasure chest with gold coins spilling out
3 wooden barrel   4 wooden crate   5 wooden table
6 wooden chair   7 bookshelf full of colored books
8 wooden wardrobe   9 stone fireplace with burning fire
10 stone water basin   11 potted green plant   12 red carpet rug
13 closed wooden door   14 open wooden door   15 stone well
16 wall torch with flame   17 stone pillar   18 wooden shop counter
19 bed with pillow and red blanket   20 tree stump freshly cut with visible rings
```

E uma segunda para natureza:

```
Create ONE sheet of standalone nature objects, top-down 3/4 view.
Same rules: 4 columns by 2 rows, 8 cells, magenta background, soft shadow
under each, nothing else.

1 round leafy green tree   2 taller pine tree
3 small bush   4 grey boulder with no ore
5 grey boulder with orange copper ore veins
6 grey boulder with silver iron ore veins
7 grey boulder with gold ore veins
8 cluster of tall grass
```

---

## 4. Itens e equipamentos

Itens são ícones vistos de frente, não de cima.

```
Create ONE icon sheet of RPG inventory items, front-facing icon view
(not top-down), like the item row of the reference sheet.

GRID: exactly 6 columns by 6 rows, 36 cells total, equal size, no gaps.
Each item is drawn as a 64x64 pixel icon, centered in its own cell on the
magenta background.
No shadow box, no frame, no label.

The 36 items, in reading order:
1 raw copper ore chunk   2 raw iron ore chunk   3 raw gold ore chunk
4 stack of cut wooden logs   5 red health potion bottle
6 blue mana potion bottle   7 loaf of bread   8 grilled fish on a skewer
9 plain iron sword   10 glowing purple arcane crystal
11 pile of gold coins   12 brown leather helmet   13 iron helmet with nose guard
14 round wooden shield with iron rim   15 iron kite shield
16 brown leather chest armour   17 iron plate chest armour
18 brown leather boots   19 iron greaves   20 brown leather gloves
21 articulated iron gauntlets   22 gold ring with a blue sapphire
23 gold ring with a red ruby   24 amulet with a green stone on a gold chain
25 amulet with a cut blue crystal on a gold chain
26 ornate glowing golden greatsword   27 glowing golden plate armour
28 slender silver rapier   29 light gold circlet with a pale blue gem
30 blue travelling cloak with gold embroidery
31 light green boots with small white wings
32 gold ring with a large purple amethyst
33 brass key   34 rolled parchment scroll   35 leather backpack
36 small iron lantern
```

---

## Como entregar no GitHub

Um repositório só, com esta estrutura. O nome do arquivo é o que eu uso
para saber onde cada coisa entra:

```
assets-rpg/
  personagens/   jogador.png            (modo A, 4 direções)
                 npcs_01.png  npcs_02.png      (modo B, 4 NPCs cada)
  criaturas/     criaturas_01.png  criaturas_02.png  criaturas_03.png
  terreno/       terreno_01.png  paredes_01.png
  props/         props_cenario.png  props_natureza.png
  itens/         itens_01.png
  LEIA.md
```

O `LEIA.md` é curto e **é o que me faz acertar**. Uma linha por arquivo:

```
jogador.png        modo A   3x4   direcoes: baixo, esq, dir, cima
npcs_01.png        modo B   3x4   linhas: aldeao, soldado, maga, curandeira
npcs_02.png        modo B   3x4   linhas: arqueiro, mercador, ferreiro, fazendeiro
criaturas_01.png   modo B   3x4   linhas: rato, goblin, esqueleto, lobo
criaturas_02.png   modo B   3x4   linhas: aranha, mago_sombrio, dragao, orc
criaturas_03.png   modo B   3x4   linhas: slime_verde, slime_azul, morcego, cobra
terreno_01.png     tiles    4x3   grama, grama_escura, terra, lama, ...
```

Sem isso eu sei fatiar, mas não sei **quem é quem** — e aí teria que te
perguntar, ou adivinhar olhando (que é caro).

---

## Antes de subir, confira 4 coisas

Abra a imagem e olhe. Se algum destes falhar, **gere de novo** — sai mais
barato que eu tentar salvar:

1. O fundo está magenta chapado, sem quadriculado nem degradê?
2. Não sobrou nenhum texto, rótulo ou moldura?
3. A grade tem o número de células que você pediu?
4. No modo A: é o mesmo personagem nos 12 quadros, ou ele mudou de roupa
   no meio? No modo B: as 4 linhas são 4 personagens **distintos**, ou o
   Gemini misturou dois?

O item 4 é o que mais falha. Se o mago mudar de barba entre os quadros, a
animação vai ficar estranha e não tem conserto automático.

---

## O que eu faço depois

Para você saber o que **não** precisa se preocupar:

- apago o fundo magenta e dou transparência de verdade
- acho cada célula da grade e fatio
- acho a caixa de cada sprite e **realinho**: centralizo na horizontal e
  encosto o pé na base, para a animação não tremer
- reduzo para o tamanho do jogo (64 px por tile, a partir desta leva)
- passo pela paleta da casa, para tudo fechar entre si
- monto as tiras de animação no formato que o Godot espera
- ligo cada peça no `dados.gd` e nos mapas

Se o estilo das suas gerações ficar bom e consistente, essa paleta da casa
vira só um ajuste fino — e aí a arte passa a ser **sua** de ponta a ponta.
