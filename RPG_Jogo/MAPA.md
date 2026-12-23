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
- `casa_forja_fachada` (fornalha: só a luz, sem chama animada, porque o
  fogo já está desenhado)

Para acender outra figura (braseiro, fogueira, tocha de parede), acrescente
uma linha na tabela `FOGOS` de `scripts/luz_fogo.gd` com a posição do fogo.
Se a figura já tiver uma chama desenhada, apague-a da arte antes, para não
aparecerem duas.

A luz e a chama aparecem com o jogo rodando, não na prévia do editor.

## Tempo para renascer

| O quê | Tempo | Onde muda |
|---|---|---|
| Árvores (todas) | 5 minutos | `RECURSOS["A"]` em `scripts/mapa.gd` |

O toco continua lá mesmo se você entrar numa casa e voltar. O tempo não é
guardado no jogo salvo: fechando o jogo, as árvores voltam inteiras. Os
outros tempos (rochas, monstros) ainda serão padronizados.

## Vila1: regras combinadas

- Árvores: só o carvalho e a macieira. São **8 macieiras**, espalhadas.
  Cortar uma macieira até o fim tem 25% de chance de dar 1 maçã.
- A vila (as casas) é lugar seguro: monstros nascem só nos arredores.
- Plantas de rio (juncos) ficam na grama, nunca na areia.
- Nada de árvore em cima das pedras, na frente das portas, na ponte ou
  colada nas casas.

- Enfeites de chão (arbustos, flores, samambaias, tufos e cogumelos): não bloqueiam a passagem e ficam fora da estrada e da frente das casas.

## Pontes e cais

- Na Vila1 as pontes são de madeira, estreitas: só o bastante para o personagem passar.
- Anda-se pelo meio; as muretas e cordas das laterais têm colisão.
- O cais sai da casa de pesca e não chega à outra margem. Em cima dele ficam dois barris na ponta direita; a corda do barco sai do pilar do canto. O barco fica na água, abaixo do cais.
