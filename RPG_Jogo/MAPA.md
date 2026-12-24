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

Dentro de caverna vale sempre a força de noite. Peças de caverna:
`tocha_caverna` (parede) e `braseiro_cav` (câmara do chefe).

## Regras para TODOS os mapas (22/dez/2026)

1. **Nada em cima das bordas.** Nada, absolutamente nada (caixa, teia, osso,
   minério, enfeite) fica sobre as pedras ou a moldura que contornam o mapa.
   Peça de parede (tocha, bandeira, teia) fica inteira na face da parede.
   Escadas: o degrau e o bloco de chegada, em cima e embaixo, ficam livres.
2. **Nada em cima de nada.** Nenhum bloco, item ou decoração fica dentro, atrás
   ou na frente de outro. Se ficaram grudados, muda um para um lugar vazio, onde
   apareça inteiro. Vale da Caverna 1 em diante; a Vila1 fica como está.
   Exceção: peça que faz parte do conjunto (a ponte e o trilho em cima dela).

Para conferir um plano de mapa: `ferramentas/godot/conferir_objetos.py`
(antes, `mascara_bordas.gd` fotografa as bordas). Mudança feita à mão no editor
tem que ser olhada a olho.

## Caverna 1: regras combinadas

- Ordem: caverna, ponte sobre o rio com cachoeira, caverna, corredor que vira para o norte, porta, sala do chefe.
- Todas as pedras (parede, chão, rochas de minério) na mesma cor, a das pedras da montanha.
- Primeira caverna: cobre e ferro. Segunda: ferro e ouro. A Vila1 não tem minério.
- 8 a 10 morcegos nas cavernas. Na sala do chefe, só o dragão filhote.
- A porta do chefe começa trancada por magia; a estátua do dragão fica à esquerda
  dela, embaixo da tocha, e destranca ao receber o Selo do Dragão.
- A porta do chefe é embutida na parede, como o arco da Vila1, e as tochas ficam no alto.
- A sala do chefe fica no MESMO mapa; porta e escada teletransportam, sempre um bloco à frente e no centro.
- O dragão dorme acorrentado e só luta depois que o jogador fala com ele.
- A sala do chefe é em pé: entra por baixo, plataforma com duas escadas no alto.
- O piso da entrada é o mesmo da sala. Embaixo dela não há parede nem moldura: o
  chão some no escuro, mostrando que foi por ali que se entrou e se volta.
- A moldura da sala é alinhada aos blocos, uma pedra por bloco, sem falha nos cantos.
- Esqueletos, elmo com lança e correntes também decoram as outras partes da caverna.
- Caixas e baús são só visuais.
- Lista de blocos e curvas: `Assets/Tilesets/GERAR_CAVERNA.md`, `GERAR_SALA_CHEFE.md` e `GERAR_DRAGAO_ACORRENTADO.md`.

## Baús

- A partir de 22/dez/2026, baú desenhado em mapa fica **reto, de frente**: nada de
  baú na diagonal ou de lado. Na caverna a peça é `bau_cav`.

### Quais baús abrem (decisão do Samuel, 23/dez/2026)

- **Interativo** (o jogador pode abrir): somente o baú que vem de uma folha da
  pasta `Assets/Props/` cujo nome começa com `INT_`.
- **Todos os outros baús**, de qualquer outra folha, são só decoração, sem função.
- Folhas atuais: `INT_BAUS_FECHADOS1.jpeg` e `INT_BAUS_ABERTOS1.jpeg`
  (8 x 8, mesma ordem: a célula N de uma é o par da célula N da outra).
  Prompts: `GERAR_BAUS_FECHADOS.md` e `GERAR_BAUS_ABERTOS.md`.

## Colisões (regra do Samuel, 23/dez/2026)

Vale para **todo mapa**, sempre que as colisões forem calculadas:

- Não olhar só o bloco inteiro: **considerar também os meios blocos** (e
  qualquer fração). Se o piso ocupa só parte do bloco, essa parte fica livre e
  apenas o pedaço de parede bloqueia.
- O limite é onde a parede começa na imagem, não a linha da grade.
- Em mapa sobre imagem: o bloco com meia parede fica livre e a parede entra em
  `bloqueios`, num retângulo do tamanho dela (32 unidades = 1 bloco).
- Testar empurrando o personagem contra essas paredes e mostrar ao Samuel a
  imagem das colisões antes de fechar o mapa.
- Não pedir ao Gemini para refazer a base por causa de meio bloco.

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
