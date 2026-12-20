# De onde vem cada textura

## A fonte

**Repositório:** <https://github.com/crawl/tiles>
**Pasta usada:** `releases/Nov-2015/`
**Commit do clone:** `a6ea1655db5c044829d9eea19a232fa6fcac87b0` (04/set/2020, branch `master`)
**Total disponível lá:** 7.396 PNGs

É o tileset do **Dungeon Crawl Stone Soup**, empacotado pelo próprio projeto
para reuso. O README do repositório diz, em resumo: os artistas abriram mão
do copyright e devolveram os tiles a uma licença equivalente a domínio
público, **CC Zero**. O repositório mantém duas listas públicas: os
[artistas que aprovaram](https://github.com/crawl/tiles/blob/master/ARTISTS.md)
e os [tiles com licença duvidosa](https://github.com/crawl/tiles/blob/master/TILES_UNDER_UNKNOWN_LICENSE.md),
que já vêm **fora** da pasta `releases/` — ou seja, nada do que usamos está
naquela lista.

CC0 na prática: uso comercial livre, modificação livre, sem obrigação de
crédito. Este arquivo existe por educação e por rastreabilidade, não por
exigência legal.

**Para conferir qualquer linha abaixo**, clique no link: ele abre o arquivo
original no GitHub. Ou clone o acervo inteiro e compare:

```
git clone --depth 1 https://github.com/crawl/tiles.git
```

## Como ler a coluna "o que mudei"

- **gradação** — a passagem pela paleta da casa (`ferramentas/arte/paleta.py`):
  o matiz é puxado para uma das onze rampas autorais, a sombra esfria e a luz
  esquenta. É o que faz peças de origens diferentes parecerem o mesmo jogo.
- **matiz ±N°** — rotação de cor antes da gradação (foi assim que a árvore de
  outono virou verde e a geleia vermelha virou slime verde).
- **desenhado aqui** — não veio de lugar nenhum: é pixel art que escrevi em
  Python, na paleta da casa.

---

## Tiles do mapa

| No jogo | Origem no repositório | O que mudei |
|---|---|---|
| `mapa/grama.png` | [`dngn/floor/grass/grass0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/grass/grass0.png) | só a gradação da paleta |
| `mapa/grama_escura.png` | [`dngn/floor/grass/grass0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/grass/grass0.png) | saturação ×0.86, brilho ×0.58 + gradação |
| `mapa/terra.png` | [`dngn/floor/dirt0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/dirt0.png) | saturação ×0.80, brilho ×0.94 + gradação |
| `mapa/pedra.png` | [`dngn/wall/lab-rock0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/wall/lab-rock0.png) | saturação ×0.26, brilho ×1.08 + gradação |
| `mapa/agua.png` | [`dngn/water/deep_water.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/water/deep_water.png) | saturação ×1.10, brilho ×1.30 + gradação |
| `mapa/agua_esgoto.png` | [`dngn/water/deep_water.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/water/deep_water.png) | matiz -72°, saturação ×0.80, brilho ×0.92 + gradação |
| `mapa/arvore.png` | [`dngn/trees/tree2_red.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/trees/tree2_red.png) | matiz +95°, saturação ×0.95 + gradação |
| `mapa/parede_casa.png` | [`dngn/wall/brick_brown0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/wall/brick_brown0.png) | só a gradação da paleta |
| `mapa/parede_loja.png` | [`dngn/wall/brick_gray0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/wall/brick_gray0.png) | só a gradação da paleta |
| `mapa/parede_esgoto.png` | [`dngn/wall/catacombs0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/wall/catacombs0.png) | só a gradação da paleta |
| `mapa/piso_esgoto.png` | [`dngn/floor/rect_gray0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/rect_gray0.png) | só a gradação da paleta |
| `mapa/piso_loja.png` | [`dngn/floor/cobble_blood1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/cobble_blood1.png) | saturação ×0.90, brilho ×2.05 + gradação |
| `mapa/escada_sobe.png` | [`UNUSED/features/rock_stairs_up.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/UNUSED/features/rock_stairs_up.png) | matiz +20°, saturação ×0.38, brilho ×1.05 + gradação |
| `mapa/escada_desce.png` | [`UNUSED/features/rock_stairs_down.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/UNUSED/features/rock_stairs_down.png) | matiz +20°, saturação ×0.38, brilho ×1.05 + gradação |
| `mapa/piso_madeira.png` | — desenhado aqui — | pixel art própria, na paleta da casa |
| `mapa/balcao.png` | — desenhado aqui — | pixel art própria, na paleta da casa |
| `mapa/cama.png` | — desenhado aqui — | pixel art própria, na paleta da casa |
| `mapa/cano_esgoto.png` | — desenhado aqui — | pixel art própria, na paleta da casa |
| `mapa/bau.png` | — desenhado aqui — | pixel art própria, na paleta da casa |
| `mapa/bau_aberto.png` | — desenhado aqui — | pixel art própria, na paleta da casa |

## Recursos (árvore, toco e jazidas)

| No jogo | Origem | O que mudei |
|---|---|---|
| `mapa/arvore.png` | [`dngn/trees/tree2_red.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/trees/tree2_red.png) | matiz e saturação **calculados a partir da grama**, brilho ×0.68, sombra no pé |
| `mapa/tronco.png` | [`dngn/trees/tree2_red.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/trees/tree2_red.png) | só o terço de baixo da mesma árvore + topo serrado desenhado |
| `mapa/rocha_vazia.png` | [`item/misc/misc_stone.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/misc/misc_stone.png) | dessaturada, ampliada para o tile |
| `mapa/rocha_cobre.png` | [`item/misc/misc_stone.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/misc/misc_stone.png) | mesma pedra + pepitas de cobre desenhadas |
| `mapa/rocha_ferro.png` | [`item/misc/misc_stone.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/misc/misc_stone.png) | mesma pedra + pepitas de ferro desenhadas |
| `mapa/rocha_ouro.png` | [`item/misc/misc_stone.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/misc/misc_stone.png) | mesma pedra + pepitas de ouro desenhadas |

## Monstros

| No jogo | Origem | O que mudei |
|---|---|---|
| `monstros/rato.png` | [`mon/animals/quokka.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/animals/quokka.png) | só a gradação da paleta; animação de 2 quadros (sobe) gerada aqui |
| `monstros/slime_verde.png` | [`mon/amorphous/jelly.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/amorphous/jelly.png) | matiz +118°, saturação ×0.95 + gradação; animação de 2 quadros (escorre) gerada aqui |
| `monstros/slime_azul.png` | [`mon/amorphous/azure_jelly.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/amorphous/azure_jelly.png) | só a gradação da paleta; animação de 2 quadros (escorre) gerada aqui |
| `monstros/morcego.png` | [`mon/animals/bat.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/animals/bat.png) | só a gradação da paleta; animação de 2 quadros (voa) gerada aqui |
| `monstros/goblin.png` | [`mon/goblin.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/goblin.png) | matiz +28°, saturação ×0.85 + gradação; animação de 2 quadros (sobe) gerada aqui |
| `monstros/aranha.png` | [`mon/animals/spider.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/animals/spider.png) | só a gradação da paleta; animação de 2 quadros (sobe) gerada aqui |
| `monstros/lobo.png` | [`mon/animals/wolf.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/animals/wolf.png) | só a gradação da paleta; animação de 2 quadros (sobe) gerada aqui |
| `monstros/esqueleto.png` | [`mon/undead/skeletons/skeleton_humanoid_small.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/undead/skeletons/skeleton_humanoid_small.png) | só a gradação da paleta; animação de 2 quadros (sobe) gerada aqui |
| `monstros/mago_sombrio.png` | [`mon/necromancer.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/necromancer.png) | só a gradação da paleta; animação de 2 quadros (sobe) gerada aqui |
| `monstros/dragao_filhote.png` | [`mon/dragons/swamp_dragon.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/mon/dragons/swamp_dragon.png) | só a gradação da paleta; animação de 2 quadros (voa) gerada aqui |

## Personagem e NPCs (montados em camadas)

| No jogo | Camadas usadas |
|---|---|
| `personagens/jogador.png` | [`base/human_m.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_m.png) + [`legs/pants_blue.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_blue.png) + [`boots/middle_brown.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_brown.png) + [`body/leather_stud.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/leather_stud.png) + [`hair/brown1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/brown1.png) + [`hand1/short_sword_slant.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand1/short_sword_slant.png) + [`hand2/buckler_round.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand2/buckler_round.png) |
| `personagens/npc_aldeao.png` | [`base/human_m.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_m.png) + [`legs/pants_brown.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_brown.png) + [`boots/short_brown2.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/short_brown2.png) + [`body/shirt_white1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/shirt_white1.png) + [`hair/brown2.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/brown2.png) |
| `personagens/npc_soldado.png` | [`base/human_m.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_m.png) + [`legs/leg_armour01.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/leg_armour01.png) + [`boots/middle_gray.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_gray.png) + [`body/half_plate.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/half_plate.png) + [`hair/elf_black.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/elf_black.png) + [`hand1/long_sword_slant.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand1/long_sword_slant.png) + [`hand2/shield_kite1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand2/shield_kite1.png) |
| `personagens/npc_maga.png` | [`base/human_f.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_f.png) + [`legs/pants_black.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_black.png) + [`boots/middle_purple.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_purple.png) + [`body/robe_purple.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/robe_purple.png) + [`hair/fem_black.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/fem_black.png) + [`hand1/staff_mage.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand1/staff_mage.png) |
| `personagens/npc_curandeira.png` | [`base/human_f.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_f.png) + [`legs/pants_l_white.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_l_white.png) + [`boots/middle_brown2.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_brown2.png) + [`body/robe_white.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/robe_white.png) + [`hair/fem_yellow.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/fem_yellow.png) |
| `personagens/npc_arqueiro.png` | [`base/elf_m.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/elf_m.png) + [`legs/pants_darkgreen.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_darkgreen.png) + [`boots/middle_green.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_green.png) + [`body/leather_short.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/leather_short.png) + [`hair/ponytail_yellow.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/ponytail_yellow.png) + [`hand1/bow.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hand1/bow.png) |
| `personagens/npc_mercador.png` | [`base/human_m.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/base/human_m.png) + [`legs/pants_brown.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/legs/pants_brown.png) + [`boots/middle_ybrown.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/boots/middle_ybrown.png) + [`body/robe_green_gold.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/body/robe_green_gold.png) + [`hair/brown1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/player/hair/brown1.png) |

Todos passam pela gradação e ganham **3 quadros de caminhada** gerados aqui.

## Itens

| No jogo | Origem | O que mudei |
|---|---|---|
| `itens/pocao_vida.png` | [`item/potion/ruby.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/potion/ruby.png) | só a gradação da paleta |
| `itens/pocao_mana.png` | [`item/potion/brilliant_blue.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/potion/brilliant_blue.png) | só a gradação da paleta |
| `itens/pao.png` | [`item/food/bread_ration.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/food/bread_ration.png) | só a gradação da paleta |
| `itens/moeda.png` | [`item/gold/08.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/gold/08.png) | só a gradação da paleta |
| `itens/cristal.png` | [`item/misc/misc_crystal.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/misc/misc_crystal.png) | só a gradação da paleta |
| `itens/espada.png` | [`item/weapon/short_sword1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/weapon/short_sword1.png) | só a gradação da paleta |
| `itens/espada_prata.png` | [`item/weapon/rapier1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/weapon/rapier1.png) | saturação ×0.30, brilho ×1.25 + gradação |
| `itens/espada_dev.png` | [`item/weapon/double_sword.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/weapon/double_sword.png) | matiz +40°, saturação ×1.30, brilho ×1.20 + gradação |
| `itens/capacete_couro.png` | [`item/armour/headgear/elven_leather_helm.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/headgear/elven_leather_helm.png) | só a gradação da paleta |
| `itens/capacete_ferro.png` | [`item/armour/headgear/helmet1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/headgear/helmet1.png) | só a gradação da paleta |
| `itens/escudo_madeira.png` | [`item/armour/shields/buckler1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/shields/buckler1.png) | só a gradação da paleta |
| `itens/escudo_ferro.png` | [`item/armour/shields/shield2.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/shields/shield2.png) | só a gradação da paleta |
| `itens/armadura_couro.png` | [`item/armour/leather_armour1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/leather_armour1.png) | só a gradação da paleta |
| `itens/armadura_ferro.png` | [`item/armour/plate1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/plate1.png) | só a gradação da paleta |
| `itens/armadura_dev.png` | [`item/armour/gold_dragon_armour.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/gold_dragon_armour.png) | só a gradação da paleta |
| `itens/botas_couro.png` | [`item/armour/boots1_brown.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/boots1_brown.png) | só a gradação da paleta |
| `itens/botas_ferro.png` | [`item/armour/boots2_jackboots.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/boots2_jackboots.png) | saturação ×0.35, brilho ×1.10 + gradação |
| `itens/botas_vento.png` | [`item/armour/boots4_green.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/boots4_green.png) | matiz +150°, saturação ×0.80, brilho ×1.15 + gradação |
| `itens/luvas_couro.png` | [`item/armour/glove1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/glove1.png) | só a gradação da paleta |
| `itens/manoplas_ferro.png` | [`item/armour/glove3.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/glove3.png) | saturação ×0.30, brilho ×1.15 + gradação |
| `itens/manto_viajante.png` | [`item/armour/cloak3.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/armour/cloak3.png) | só a gradação da paleta |
| `itens/anel_safira.png` | [`item/ring/tourmaline.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/ring/tourmaline.png) | matiz -108°, saturação ×1.25 + gradação |
| `itens/anel_rubi.png` | [`item/ring/ruby.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/ring/ruby.png) | só a gradação da paleta |
| `itens/amuleto_vida.png` | [`item/amulet/crystal_green.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/amulet/crystal_green.png) | só a gradação da paleta |
| `itens/amuleto_mana.png` | [`item/amulet/stone3_blue.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/amulet/stone3_blue.png) | saturação ×1.15, brilho ×1.10 + gradação |
| `itens/madeira.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/peixe.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/capacete_coroa.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/anel_mestre.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/minerio_cobre.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/minerio_ferro.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |
| `itens/minerio_ouro.png` | — desenhado aqui — | pixel art própria, conferida contra a lore do item |

## Ícones

| No jogo | Origem | O que mudei |
|---|---|---|
| `ui/menu_personagem.png` | [`gui/skills/armour.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/gui/skills/armour.png) | tingido na escala de ouro + contorno escuro |
| `ui/menu_salvar.png` | [`item/book/leather.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/book/leather.png) | tingido na escala de ouro + contorno escuro |
| `ui/menu_carregar.png` | [`item/book/light_blue.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/book/light_blue.png) | tingido na escala de ouro + contorno escuro |
| `ui/menu_loja.png` | [`item/gold/08.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/item/gold/08.png) | tingido na escala de ouro + contorno escuro |
| `ui/menu_equipe.png` | [`gui/skills/armour.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/gui/skills/armour.png) | a mesma silhueta três vezes, em tamanhos diferentes |
| `ui/menu_mapa.png` | — desenhado aqui — | pergaminho com rota, desenhado aqui |
| `ui/ic_vida.png` | — desenhado aqui — | pixel art própria |
| `ui/ic_mana.png` | — desenhado aqui — | pixel art própria |
| `ui/ic_stamina.png` | — desenhado aqui — | pixel art própria |
| `ui/ic_xp.png` | — desenhado aqui — | pixel art própria |
| `ui/ic_ouro.png` | — desenhado aqui — | pixel art própria |

## Casa

| No jogo | Origem | O que mudei |
|---|---|---|
| `mapa/porta.png` | [`dngn/doors/closed_door.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/doors/closed_door.png) | só a gradação |
| `mapa/porta_aberta.png` | [`dngn/doors/open_door.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/doors/open_door.png) | só a gradação |
| `mapa/movel_pia.png` | [`dngn/blue_fountain.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/blue_fountain.png) | só a gradação |
| `mapa/parede_interna.png` | [`dngn/wall/brick_brown0.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/wall/brick_brown0.png) | matiz +6°, saturação ×0.55, brilho ×0.78 |
| `mapa/piso_pedra_casa.png` | [`dngn/floor/cobble_blood1.png`](https://github.com/crawl/tiles/blob/master/releases/Nov-2015/dngn/floor/cobble_blood1.png) | matiz +14°, brilho ×1.72 |
| `mapa/movel_mesa.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_cadeira.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_lareira.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_estante.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_barril.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_armario.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/movel_vaso.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/tapete.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/janela.png` | — desenhado aqui — | pixel art própria, tema medieval |
| `mapa/janela_loja.png` | — desenhado aqui — | pixel art própria, tema medieval |

## O que não tem origem externa nenhuma

| Peça | Como foi feita |
|---|---|
| As **48 peças de transição de terreno** | recortadas das nossas próprias texturas de chão com um limite irregular gerado por ruído (`ferramentas/arte/gerar_bordas.py`) |
| Os **3 fundos de batalha** | compostos aqui: céu em degradê, morros ondulados, três planos de mata feitos com o tile de árvore, clareira iluminada e vinheta (`gerar_fundos.py`) |
| A **moldura dourada** de todos os menus | desenhada em GDScript (`scripts/painel_dourado.gd`) |
| As **barras**, o marcador de dia, o minimapa e os números flutuantes | desenhados em GDScript |
| Todas as **animações** | nada no acervo original se mexe: os 3 quadros de caminhada e os 2 de respiração dos monstros são gerados em `gerar_resto.py` |
| A **paleta da casa** | onze rampas autorais em `ferramentas/arte/paleta.py` |

## Refazer tudo do zero

```
git clone --depth 1 https://github.com/crawl/tiles.git /tmp/ct
python3 ferramentas/arte/gerar_mapa.py
python3 ferramentas/arte/gerar_resto.py
python3 ferramentas/arte/gerar_recursos.py
python3 ferramentas/arte/gerar_casa.py
python3 ferramentas/arte/gerar_bordas.py
python3 ferramentas/arte/gerar_icones.py
python3 ferramentas/arte/gerar_fundos.py
```

Os scripts leem de `/tmp/ct/releases/Nov-2015` e escrevem direto em
`assets/sprites/`. Mudar uma escolha é trocar uma linha na tabela do script
e rodar de novo.
