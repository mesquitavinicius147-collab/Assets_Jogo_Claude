# CLAUDE.md — Regras do projeto RPG

Leia este arquivo inteiro antes de qualquer tarefa. Ele vale mais que a
memória de conversas antigas. Se algo aqui estiver desatualizado, corrija
este arquivo no mesmo commit da mudança.

## 1. Quem é quem

- **Samuel** é o dono do jogo e o game designer. Ele não programa: lê
  código, entende a lógica, mas não escreve. Fale em português do Brasil,
  sem jargão desnecessário, e explique decisões técnicas em termos de
  resultado no jogo.
- **Claude** é o desenvolvedor: escreve todo o código, processa a arte e
  testa no Godot antes de entregar.
- **Gemini** gera a arte a partir dos prompts em `Assets/**/GERAR_*.md`.
  Claude não inventa arte por conta própria quando existe uma folha do
  Gemini para aquilo.

## 2. O jogo

RPG single-player 2D, visão de cima em 3/4, tema medieval.
Inspirações: RuneScape antigo (habilidades por uso, coleta), Ragnarok,
Terraria, Solo Leveling (ranks de NPC E→S).

- Sem classes travadas: o jogador evolui as habilidades que usa
  (Ataque, Defesa, Vida, Magia, Mineração, Lenhador, Culinária, Construção).
- NPCs recrutáveis com lealdade: cada um tem condições (moradia, moedas,
  nível de habilidade), falas por situação e rank que sobe com XP.
- Combate em tela separada, estilo Final Fantasy (monstros à esquerda,
  equipe à direita, menus embaixo). Os números dos monstros vieram de
  simulação de 800 batalhas — mexa com cuidado (`dados.gd`, `MONSTROS`).
- Mundo com ciclo de dia e noite, casas com interior (teleporte pela
  porta), esgoto, baús, coleta por golpes com tronco/rocha vazia e renascer.
- Decisão tomada: **não** migrar para isométrico. Fica top-down 3/4.

## 3. Engine e como rodar

- **Godot 4.8** (sempre a versão estável mais nova). GDScript.
- Viewport 1152×648. Autoloads: `Dados`, `Relogio`, `Estado`.
- Cena principal: `principal.tscn` → `scripts/principal.gd`.
- O ambiente do Claude não guarda o Godot entre conversas. No começo de
  uma sessão, baixe o binário Linux oficial do Godot 4.8 e rode headless:

  ```
  godot --headless --editor --quit --path .      # importa, mostra erros
  godot --headless --path . --quit-after 600     # roda ~10 s
  ```

  Para capturas de tela, use xvfb e um autoload temporário de captura
  (nunca commitar esse autoload).
- Toda entrega precisa: importar com 0 erros e rodar com 0 erros.

## 4. Estrutura do repositório

```
Assets/                      arte gerada no Gemini (fonte original)
  REFERENCIA_ESTILO.png      folha de estilo aprovada, anexar nos prompts
  <categoria>/<FOLHA>.jpeg   folha gerada
  <categoria>/GERAR_*.md     prompt exato que gerou a folha (ordem das
                             linhas/colunas está nele)
RPG_Jogo/                    projeto Godot
  CLAUDE.md                  este arquivo
  project.godot, principal.tscn
  scripts/                   todo o código GDScript
  assets/sprites/            PNGs usados pelo jogo (já processados)
  ferramentas/arte/          scripts Python que processam a arte
```

Mapa folha → prompt:

| Folha | Prompt |
|---|---|
| Sprites/SPRITES PERSONAGENS.jpeg | GERAR_SPRITES_PERSONAGENS.md |
| Sprites/SPRITES MONSTROS.jpeg | GERAR_SPRITES_MONSTROS.md |
| Items/SPRITES ITENS.jpeg | GERAR_SPRITES_ITENS.md |
| Tilesets/TILESET MAPA.jpeg | GERAR_TILESET.md |
| Tilesets/TILESETS CASAS.jpeg | GERAR_CASAS.md |
| Props/PROPS INTERNOS.jpeg | GERAR_MOVEIS.md |
| Props/PROPS EXTERNOS.jpeg | GERAR_PROPS_EXTERNOS.md |
| UI - HUD/UI KIT.jpeg | GERAR_UI_KIT.md |
| UI - HUD/UI ICONES.jpeg | GERAR_UI_ICONES.md |
| VFX/VFX MAGIA.jpeg | GERAR_VFX_MAGIAS.md |
| VFX/VFX COMBATE.jpeg | GERAR_VFX_COMBATE.md |
| VFX/VFX SUPORTE.jpeg | GERAR_VFX_SUPORTE.md |
| Backgrounds e Environment/FUNDO DE BATALHA 1..3.jpeg | GERAR_FUNDOS_BATALHA_1..3.md |
| Backgrounds e Environment/MAPA MUNDI.jpeg | GERAR_MAPA_MUNDO.md |
| Backgrounds e Environment/TIRULO.jpeg | GERAR_TELA_TITULO.md |
| Portraits/RETRATO.jpeg | GERAR_RETRATOS.md |

## 5. Fonte da arte

- **Padrão: a pasta `Assets/` deste repositório.** A arte é do Samuel,
  sem necessidade de licença ou crédito.
- O tileset Crawl Stone Soup (CC0) foi a fonte antiga. Não pesquise nem
  use mais. O que ainda existe dele em `assets/sprites/` será substituído
  pelas folhas do Gemini; `FONTES.md` e `CREDITOS.md` descrevem essa arte
  antiga e devem ser atualizados quando ela sair.
- As folhas atuais estão em **JPEG**: o recorte precisa limpar a franja
  rosada da compressão. Prompts novos pedem **PNG**.

## 6. Pipeline de arte (Gemini → jogo)

Ferramenta principal: `ferramentas/arte/extrair_gemini.py`
(rodar com `python3 -I`).

- Fundo magenta `#FF00FF`: chave com tolerância ~110 e remoção dos pixels
  roxos misturados na borda. Resíduo magenta aceito: 0%.
- VFX usam fundo **preto** (mistura aditiva no Godot); as folhas têm
  linhas de grade cinza que precisam ser apagadas.
- Grade detectada automaticamente por faixas de projeção; confira a
  contagem contra o prompt (a folha de itens mostra 13 faixas para 12
  linhas — uma corda de arco solta).
- Cada quadro de personagem/monstro é realinhado: centro em X, pés na base.
  A **sombra é desenhada pelo Claude** (elipse própria), nunca a do Gemini.
- Animação de andar é **sintetizada** pelo Claude a partir da pose parada
  (balanço + inclinação), ciclo de 4 quadros parado→A→parado→B.
- Personagens e monstros: **4 direções** (frente, esquerda, direita,
  costas). Coluna 2 = esquerda, coluna 3 = direita, coluna 4 = costas.
- Ordem dos personagens na folha: jogador, soldado (Bren), maga (Sera),
  curandeira (Lia), arqueira (Torin), mercador (Oren), ferreiro, aldeão.
  Torin é MULHER (elfa arqueira), decisão do Samuel: o nome fica, sempre
  tratar no feminino ("a arqueira Torin"). Os identificadores internos
  `arqueiro`/`npc_arqueiro` continuam como estão.
- Ordem dos monstros: rato, slime verde, slime azul, morcego, goblin,
  aranha, lobo, esqueleto, mago sombrio, dragão filhote.

## 7. Escala e visual

- Hoje: `TAM_TILE = 32` com zoom de câmera 2.0.
- Planejado: tiles de **64 px** com zoom 1.0 (mesmo enquadramento, 4× mais
  detalhe). Ainda não implementado no código.
- UI planejada: kit de pergaminho creme + madeira + ouro (`UI KIT`),
  montado no Godot com 9-slice. Textos e números sempre escritos pela
  engine, nunca pela imagem. A UI atual ainda é azul-marinho + ouro
  (`painel_dourado.gd`).
- Ícone de mana é um cristal, nunca uma gota.

## 8. Como trabalhar

- **Uma conversa por tarefa.** Comece clonando este repositório, lendo
  este arquivo e só os scripts que a tarefa toca.
- Não mude o que não foi pedido. Se uma decisão de design não estiver
  aqui, pergunte ao Samuel em uma frase.
- Teste no Godot antes de commitar. Commits pequenos, mensagem em
  português dizendo o que mudou no jogo.
- Ao terminar, atualize a seção 9 deste arquivo.
- Se o Samuel relatar erro, peça o texto da aba Saída/Depurador do Godot.

## 9. Situação atual (atualize sempre)

Feito:
- Mundo, casas com interior, esgoto, baús com tela própria, coleta por
  golpes, dia e noite, combate, loja, tela de vitória com loot, menu de
  personagem (habilidades + equipamento + inventário), HUD com barras,
  marcador de dia, minimapa com moldura dourada.
- Todas as folhas de arte do Gemini geradas e salvas em `Assets/`.

Próximos passos:
1. Processar as folhas do Gemini e trocar a arte do jogo (começar por
   personagens e monstros nas 4 direções).
2. Migrar para tiles de 64 px.
3. Remontar a UI com o UI KIT.
4. Cadastrar os 96 itens novos em `dados.gd` (nome, descrição, preço,
   atributos) e os drops de monstro.
5. Usar fundos de batalha novos por região e dia/noite.

Pendências:
- Samuel relatou "muitos erros" ao rodar uma versão antiga no computador
  dele; o texto do erro nunca chegou. No ambiente do Claude a versão atual
  importa e roda com 0 erros.
