# Lanterna das Almas — desenho dos menus

Aprovado pelo Samuel em 26/dez/2026. É o **desenho** do menu: ainda não está
programado no jogo (Godot).

| Aba Alma | Aba Bestiário |
|---|---|
| ![Aba Alma](tela_aba_alma.png) | ![Aba Bestiário](tela_aba_bestiario.png) |

- `imagens/`: molduras, sprites centralizados, peças do kit e ícones usados.
- `fontes/`: código das duas telas do protótipo (referência de posições, cores e
  textos; não abre sozinho no navegador).

Tela de 1152×648, a mesma do jogo.

## Lista de criaturas (esquerda)

- Filtros: Todas, Ataque, Defesa, Magia.
- "Monstros com alma" (os de origem) e, abaixo, "Formas evoluídas (só bestiário)".
- Moldura na cor do tipo, em tom suave: ataque vermelho, defesa azul, magia lilás.
  Sem alma capturada: bege. Nunca vista: "?".
- Sprite sem sombra, centralizado pelo desenho inteiro, dentro da moldura.
- "Criaturas vistas" no rodapé.

## Aba Alma

- Descrição curta do efeito (sem explicar como evoluir) e o valor atual.
- Uma carta dourada por nível: 1, 2 e 3 estrelas; o último nível tem coroa.
  Alma com três níveis: o terceiro já é o da coroa.
- Sprite transparente atrás do percentual; almas que faltam na placa de baixo.
- "Evoluir" só acende com almas suficientes.

## Aba Bestiário

Onde encontrar, o que deixa cair (ícone e quantidade) e força. Com rolagem.

## Regras combinadas

- Só os monstros de origem têm alma. As formas evoluídas têm apenas bestiário.
- Pegar a alma de uma forma maior pula níveis. **Em aberto:** se existe
  "fragmento de alma" (comum, soma) e "alma completa" (rara, pula direto).
- Os números (percentuais, quantidade de almas, derrotados) são de exemplo e
  precisam ser testados no combate.
