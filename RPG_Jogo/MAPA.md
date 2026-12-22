# Mapa: elementos visuais aprovados

Decisões do Samuel sobre o que usar nos mapas (vilas, cidades, cavernas etc.).

## Luzes

### 1. Luz de fogo (tochas, lanternas e postes)

Luz quente e alaranjada que treme, com chama animada. É uma das luzes que
serão usadas em cavernas, cidades, vilas e outros lugares.

| Item | Valor |
|---|---|
| Cor da luz | laranja quente (`Color(1.0, 0.6, 0.25)`) |
| Alcance | 192 px (6 blocos de diâmetro) |
| Força de dia | 0,4 |
| Força de noite | 0,95 |
| Chama | `assets/sprites/mapa/chama.png`, 8 quadros, 11 por segundo |
| Código | `scripts/luz_fogo.gd` |

Já acende sozinha em qualquer mapa nestas figuras:

- `lanterna`
- `poste_lampiao`
- `entrada_caverna` (as duas tochas)

Para acender outra figura (braseiro, fogueira, tocha de parede), acrescente
uma linha na tabela `FOGOS` de `scripts/luz_fogo.gd` com a posição do fogo.
Se a figura já tiver uma chama desenhada, apague-a da arte antes, para não
aparecerem duas.

A luz e a chama aparecem com o jogo rodando, não na prévia do editor.
