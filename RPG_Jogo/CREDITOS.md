# De onde vem a arte

Quase tudo que você vê foi montado a partir do **Dungeon Crawl Stone Soup
tileset**, publicado em <https://github.com/crawl/tiles> sob **CC0 1.0**
(domínio público). CC0 é a licença mais livre que existe: pode usar em
projeto comercial, modificar, vender, e **não precisa nem dar crédito**.

Este arquivo existe porque dar crédito continua sendo educado — e porque
daqui a seis meses você vai querer saber de onde veio cada coisa.

## O que veio de lá

| No jogo | Origem |
|---|---|
| Tiles de grama, terra, pedra, água, tijolo, catacumba, calcário | `dngn/floor`, `dngn/wall`, `dngn/water` |
| Árvores | `dngn/trees` (recoloridas de outono para verde) |
| Escadas | `UNUSED/features` |
| Os 10 monstros | `mon/` (quokka, morcego, geleias, goblin, aranha, lobo, esqueleto, necromante, dragão do pântano) |
| Personagem e os 5 NPCs | `player/` — montados em camadas: corpo + calça + bota + roupa + cabelo + arma |
| 28 dos 32 itens | `item/` |
| Portas, fonte (pia) e a rocha das jazidas | `dngn/doors`, `dngn/blue_fountain`, `item/misc/misc_stone` |
| Ícones dos menus | `gui/skills`, `item/book`, `item/gold` (tingidos de ouro) |

## O que é nosso

- **A paleta da casa** (`ferramentas/arte/paleta.py`): onze rampas de cor
  autorais, com a sombra puxando para o frio e a luz para o quente. **Tudo**
  que entra no jogo passa por ela. É isso que faz peças de origens
  diferentes parecerem o mesmo jogo, em vez de um pacote genérico.
- **Baú, cama, balcão, cano, piso de madeira, rochas com minério** —
  desenhados do zero na paleta.
- **Peixe, madeira e os três minérios** (itens) — desenhados do zero.
- **Os três fundos de batalha** — compostos aqui: céu em degradê, morros,
  três planos de mata, clareira iluminada e vinheta.
- **Toda a interface** — barras, ícones de menu, marcador de dia, minimapa,
  moldura dourada da vitória, ícones de XP e ouro.
- **As animações** — ninguém no acervo original anda. Os 3 quadros de cada
  personagem e os 2 de cada monstro foram gerados aqui.
- **A mobília medieval** — mesa, cadeira, lareira, estante, barril,
  armário, vaso, tapete e janela, desenhados do zero na paleta.
- **As 48 peças de transição de terreno**, recortadas das próprias
  texturas com um limite irregular gerado por ruído.
- **A moldura dourada** de todos os menus, as barras e os ícones.

## Trocar uma peça

Toda a arte está em `assets/sprites/`. Jogue o PNG novo por cima, com o
mesmo nome e o mesmo tamanho, e o jogo pega sozinho:

- `mapa/` — 32×32
- `itens/` — 24×24
- `personagens/` — tira de **3** quadros quadrados (96×32)
- `monstros/` — tira de **2** ou mais quadros quadrados
- `combate/` — 1152×648

Os scripts que geraram tudo estão em `ferramentas/arte/`. Para rodar de
novo você precisa clonar o acervo ao lado:

```
git clone --depth 1 https://github.com/crawl/tiles.git /tmp/ct
python3 ferramentas/arte/gerar_mapa.py
python3 ferramentas/arte/gerar_resto.py
python3 ferramentas/arte/gerar_fundos.py
```
