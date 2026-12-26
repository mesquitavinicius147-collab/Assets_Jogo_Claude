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
| Sprites/NPCs/SPRITES PERSONAGENS.jpeg | GERAR_SPRITES_PERSONAGENS.md |
| Sprites/Monstros/SPRITES MONSTROS.jpeg | GERAR_SPRITES_MONSTROS.md |
| Items/SPRITES ITENS.jpeg | GERAR_SPRITES_ITENS.md |
| Tilesets/TILESET MAPA.jpeg | GERAR_TILESET.md |
| Tilesets/TILESETS CASAS 1.jpeg | GERAR_CASAS.md |
| Tilesets/TILESETS CASAS 2.jpeg | GERAR_CASAS_2.md |
| Tilesets/TILESETS CASAS 3.jpeg | GERAR_CASAS_3.md |
| Tilesets/ENTRADA CAVERNA.jpeg | GERAR_ENTRADA_CAVERNA.md |
| Props/PROPS INTERNOS.jpeg | GERAR_PROPS_INTERNOS.md |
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
- O tileset Crawl Stone Soup (CC0) foi a fonte antiga e já saiu do jogo.
  Não pesquise nem use mais.
- As folhas atuais estão em **JPEG**: o recorte precisa limpar a franja
  rosada da compressão. Prompts novos pedem **PNG**.

- **Folha com nome começando em `INT_`** (em `Assets/Props/`) = objetos
  interativos. Baú só abre se vier de uma folha `INT_`; os demais são
  cosméticos (detalhes em `MAPA.md`, seção Baús).

## 6. Pipeline de arte (Gemini → jogo)

Tudo sai de dois scripts (rodar com `python3 -I`, de `ferramentas/arte/`):

- `processar_seres.py` — personagens e monstros, 4 direções x 9 quadros.
- `processar_mundo.py` — chão, bordas, objetos, casas, itens, ícones,
  kit de UI, VFX, fundos de batalha e retratos.
- `gemini_lib.py` — recorte do magenta (JPEG), grade, escala, sombra.

Rodou os scripts? Rode também o import do Godot (`--editor --quit`): o
jogo rodando direto NÃO reimporta PNG alterado.

Regras do recorte:
- Fundo magenta vira transparente; a franja rosada do JPEG some (1º anel)
  ou escurece até virar contorno (2º anel). Nunca apague roxo do desenho
  (túnica da maga): só o que encosta no fundo.
- VFX: fundo preto vira alfa pelo brilho (sem material aditivo). As linhas
  de grade da folha caem com a margem de 4% de cada célula.
- A folha de itens veio com 13 linhas: a 2ª é uma variação das espadas
  (salva como `itens/<espada>_2.png`).
- Props externos (10 linhas): a linha 2 são os tocos de cada árvore e a
  linha 3 os pares rocha com minério / mesma rocha extraída. O toco do jogo
  é o próprio pé da árvore cortado, com o miolo de madeira do toco do
  Gemini por cima, então tem a largura exata do tronco (`tocos()` em
  `processar_mundo.py`). Rocha esgotada de qualquer minério usa
  `rocha_ferro_vazia` (as vazias de cobre e ouro ainda mostram pepitas).
- O kit de UI tem as duas abas grudadas: o script separa `aba_sel`/`aba`.
- Sombra é sempre desenhada pelo Claude (elipse), nunca a do Gemini.

Personagens e monstros (`anim4d.gd`):
- Folha 9 colunas x 4 linhas. Linha 0 frente, 1 esquerda, 2 direita,
  3 costas. Coluna 0 parado, 1-4 andando, 5-8 correndo.
- A animação é sintetizada da pose parada SEM cortar o desenho do corpo:
  levanta um pé de cada vez (só o pé), corpo sobe no meio do passo e, na
  corrida de lado, inclina. Quem está parado não se mexe (sem respiração).
  Slime pula (achata/estica), morcego bate asa e voa, mago sombrio flutua.
- O pé fica 16 unidades abaixo do centro do quadro (centro do tile).
- Ordem dos personagens na folha: jogador, soldado (Bren), maga (Sera),
  curandeira (Lia), arqueira (Torin), mercador (Oren), ferreiro, aldeão.
  Torin é MULHER (elfa arqueira), decisão do Samuel: o nome fica, sempre
  tratar no feminino ("a arqueira Torin"). Os identificadores internos
  `arqueiro`/`npc_arqueiro` continuam como estão.
- Ordem dos monstros: rato, slime verde, slime azul, morcego, goblin,
  aranha, lobo, esqueleto, mago sombrio, dragão filhote. Altura de cada um
  em unidades: `ALTURA_MONSTRO` em `processar_seres.py`.

## 7. Escala e visual

- Mundo: `TAM_TILE = 32` unidades, zoom de câmera 2.0 (não mudou).
- A arte nova é **2x**: o PNG do tile tem 64 px e o Godot mostra com
  metade do tamanho (`Dados.carregar_textura` usa `size_override`). Pastas
  2x: `mapa/ personagens/ monstros/ itens/ efeitos/ ui/` (menos `ui/kit/`,
  `ui/particula`, `ui/marca_*`). `combate/` e `retratos/` são 1x.
- Objeto mais alto que o tile: a imagem tem espaço vazio embaixo para o
  centro cair no centro do tile. Móveis altos viram nós próprios
  (`mapa.objetos_altos`) para o jogador poder passar atrás.
- Casas do mundo: a imagem inteira da casa (`casa_*_fachada.png`) vai por
  cima do bloco H/L, com a porta da imagem alinhada à porta do mapa.
- UI: peças do UI KIT esticadas em 9 partes (`kit_ui.gd`). Painéis de
  madeira escura com aro de ouro, fita azul no título, espaços de item de
  pergaminho, botões de madeira. Textos sempre escritos pela engine.
- Ícone de mana é um cristal, nunca uma gota.
- Efeitos só no que se mexe (pedido do Samuel, o jogo estava travando).
- Efeitos (`efeitos_ui.gd`): todo botão afunda e brilha no clique; todos os
  menus (menos o do loot) ficam parados no centro e só aparecem e somem
  (0,34 s / 0,26 s), sem fundo escuro e sem encolher. Encontro com
  monstro: faísca de impacto + 3 pulsos de luz com tranco de zoom enquanto
  a tela esmaece em 1,55 s; a batalha aparece por trás da cortina.
- Batalha: jogador e monstros pisam na mesma linha reta.
- Desempenho: o mapa é pintado UMA vez numa imagem (duas, pela água) em
  `mapa.gd` (`_refazer_desenho`). Nunca voltar a redesenhar o chão por quadro.
- Fundo de batalha: dragão → covil; perto de 7+ árvores → floresta; mundo
  de dia → campo, de noite → campo à noite; esgoto → esgoto.

### Regras dos menus (decisão do Samuel, 23/dez/2026)

Valem para TODOS os menus, atuais e novos:
- **Palavra com moldura atrás fica dentro dela e centralizada** (fita, botão,
  placa, janela, aviso). Use `KitUI.base_texto` no desenho e
  `EfeitosUI.centralizar` nos contêineres.
- **Nada em cima das bordas:** conteúdo (slot, texto, barra, desenho) nunca
  pisa na moldura. Conferir a largura do conteúdo contra o miolo do painel.
- Slot de equipamento vazio mostra a **silhueta** da peça (preto transparente),
  sem nome escrito; equipado, a silhueta some e a peça fica no meio.
- Janelinha de detalhe de item **não tem botão "Fechar"**: qualquer clique a
  fecha (`EfeitosUI.clique_fecha`).

### Regra de tamanho de portas (decisão do Samuel)

**Toda entrada, porta, portal, boca de caverna, escada de acesso etc. tem o
tamanho do personagem principal**: o vão por onde se passa tem a altura dele
(cerca de 50 unidades, 100 px no arquivo 2x) e um pouco mais que a largura.
Nunca porta enorme com personagem pequeno. Vale para arte nova, prompts do
Gemini e fator de escala no recorte (`ESCALA_PORTA`).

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

Lanterna das Almas (26/dez/2026): desenho dos menus (abas Alma e Bestiário)
aprovado, em `Design/Lanterna_das_Almas/` na raiz do repositório (ler o
`LEIA-ME.md` de lá). Ainda não está programado no jogo.

Editor de mapas (23/dez/2026): `ferramentas/editor/Editor_de_Mapas.html`, na
raiz do repositório (abrir no navegador com dois cliques). Lê o GitHub,
recorta sozinho as folhas `INT_`, marca interativos em azul, edita entradas e
saídas e gera o pedido do mapa (um `.zip` com o `.md` e a imagem base; abrir o
zip e ler o `.md`). Abas separadas de NPCs e Monstros. Baús: itens únicos e de
quantidade (`pocao_vida x5`); ao montar o baú, cadastrar em `dados.gd` o item que
faltar, com `empilha` para os de quantidade.

Mapas ficam em `mapas/<tema>/`: `vilas`, `cidades`, `masmorras`, `cavernas`,
`interiores` (lista em `PASTAS_MAPA`, `principal.gd`). Nome de mapa não se repete.
Ao receber um pedido: o Claude mapeia as colisões (paredes pela base, objetos
pelas peças) e mostra ao Samuel uma imagem com os blocos bloqueados antes de
fechar o mapa. Ele não quer marcar colisão à mão.

Os 64 baús `INT_BAUS_*` já estão recortados; Vila1 e Caverna1 seguem com o
baú antigo. O pirata (linha 4, coluna 1) saiu na diagonal nas
duas folhas: falta refazer.

**Mapa sobre imagem pronta (fluxo do Samuel):** ele gera a base no Gemini com
`Assets/Mapas/GERAR_MAPA_BASE.md`, monta no editor e envia o `.zip`. Para trazer
ao jogo:
1. Salvar a base em `Assets/Mapas/<nome>_base.<ext>` e rodar
   `processar_base.py <nome> <bloco> <colunas> <linhas>` (gera
   `assets/mapas/<nome>.png`, 64 px por bloco).
2. Criar a cena em `mapas/<tema>/` (modelo: `montar_caverna1.gd`), com
   `fundo_imagem` = a imagem; na grade, `q` é livre e `#` bloqueia. Paredes que
   ocupam parte do bloco vão em `bloqueios` (ver `MAPA.md`, Colisões).
3. Baús: `ObjBau.modelo` (ex.: `bau_bronze`) e `conteudo` (`"item:qtd"`);
   cadastrar em `dados.gd` o item que faltar. Monstro escolhido:
   `ObjMonstro.especie`.
A Masmora1 foi só um teste e não está no jogo.

Não alterar os mapas Vila1 e Caverna1 (pedido do Samuel, 23/dez/2026).

Feito:
- Mundo, casas com interior, esgoto, baús com tela própria, coleta por
  golpes, dia e noite, combate, loja, tela de vitória com loot, menu de
  personagem (habilidades + equipamento + inventário), HUD, minimapa.
- **Toda a arte do jogo veio das folhas do Gemini** (dez/2026): personagens
  e monstros animados em 4 direções (andar e correr), NPCs parados que viram
  para quem fala com eles (e bloqueiam a passagem), chão com variação e água animada, árvores (na
  Vila1 só carvalho e macieira; regras da vila no MAPA.md), casas inteiras, móveis, itens, ícones, UI do kit, VFX de
  combate e cura, 12 fundos de batalha, retratos com expressão no diálogo.
- Efeitos de clique, de abrir/fechar menu e de encontro com monstro.

- Acabamento do chão (22/dez/2026): bordas refeitas (preenchimento em
  `borda_*`, sombrinha em `filete_*`, todas as sombrinhas desenhadas antes),
  pedrinhas e terra sem emenda (`tornar_continuo_corte`), e transição entre
  calçamento/terra e grama/grama escura.

- Editor do Godot = jogo: `mapa_cena.gd` (@tool) desenha o chão com bordas
  e montanha e mostra cada peça com a figura certa e as casas no tamanho
  real. `mapa.gd` também roda no editor (não depender de autoload no desenho).

Próximos passos:
- Montanha (modelo pedido pelo Samuel): tem de parecer NATURAL, nunca muro
  reto. `scripts/montanha.gd` pega o contorno dos blocos `#`, arredonda e
  entorta a linha e assenta a montanha pedra por pedra (crista, paredão de
  uns 3 blocos com dobras de luz e sombra, pedras caídas e capim no pé).
  As pedras saem de `Assets/Tilesets/PENHASCO.jpeg` (`penhascos()` gera
  `mapa/monte_pedras_atlas.png` e `scripts/montanha_pedras.gd`), no tom do
  arco. TODAS as pedras têm a MESMA cor (nada de pedra clara e escura
  misturadas; o sombreado dentro de cada pedra fica). Perto das entradas o
  pé fica reto. A entrada é só o arco (`arco()`).
- Luzes dos mapas: ver `MAPA.md` (luz de fogo com chama animada em
  `scripts/luz_fogo.gd`).
- **Caverna 1 (22/dez/2026):** `mapas/cavernas/Caverna1.tscn`, ligada ao arco da Vila1.
  Caverna e sala do chefe no MESMO mapa: porta e escada usam destino
  `"tp:x,y"` (teletransporte, `principal.gd`). `caverna = true` liga parede de
  rocha no escuro (`montanha.gd`), trilho automático, cachoeira, margem de
  areia escura e rochas `_cav`; a partir de `camara_x` a parede é de blocos.
  Na caverna o dragão dorme (`monstro_mundo.dormindo`) até o jogador falar com
  ele. Morcegos (grupo `m`) nascem em todos os pontos. Arte:
  `ferramentas/arte/processar_caverna.py`. Ferramentas de nascimento (não
  repetir): `desenhar_caverna1.py` e `montar_caverna1.gd`.
  Sala do chefe e dragão usam as folhas `SALA_CHEFE.jpeg` e
  `DRAGAO_ACORRENTADO.jpeg` (`processar_sala.py`): folhas `dragao_acorrentado`
  (mapa acordado e batalha) e `dragao_dormindo`. Regra: nada sobre bordas e nada
  sobre nada (`MAPA.md`), conferido por `conferir_objetos.py`.

- **Porta do chefe trancada (23/dez/2026):** `ObjEntrada.tranca = "selo_chefe"`.
  A estátua do dragão (enfeite `estatua_dragao_vazia` na Caverna1) recebe o
  `selo_dragao` com E; o feito fica em `Estado.marcos` (salvo) e a porta abre.
  Itens com `"chave": true` não vendem nem têm lixeira: têm "Soltar" no menu e
  voltam com E (`Estado.itens_chao`, salvo). Arte:
  `Assets/Tilesets/ESTATUA_DRAGAO.jpeg` (`processar_estatua.py`).
  A DECIDIR pelo Samuel: como conseguir os 3 fragmentos e como juntá-los. Por
  enquanto os 3 e o selo pronto estão no baú de testes da casa.

0. **FEITO em 22/dez/2026: mapas no editor do Godot (primeira etapa).**
   O desenho dos mapas saiu do código. Como funciona agora:
   - `scripts/mapa.gd` ficou só com as REGRAS (colisão, coleta, porta, dia e
     noite, bordas, fundo de batalha). Os mapas de texto antigos saíram para
     `scripts/mapas_texto.gd` e continuam funcionando.
   - `mapa.carregar_cena()` lê um mapa desenhado. `principal.gd` prefere
     `res://mapas/<tema>/<nome>.tscn`; se não existir, cai no texto antigo. É assim
     que os dois sistemas convivem.
   - Por dentro, a grade de letras CONTINUA sendo a representação: o TileSet
     guarda a letra em custom data e o `carregar_cena` preenche a mesma
     `grade`. Por isso chão, bordas, água e colisão não precisaram mudar.
   - Colisão NÃO está no TileSet: continua na `LEGENDA` do `mapa.gd`. Casa e
     entrada de caverna bloqueiam por `solidos_extra` (fora do desenho, para
     o chão pintado continuar aparecendo embaixo).
   - `mapas/tileset_mundo.tres` (19 terrenos), `mapas/objetos/*.tscn` (10
     peças com campos no Inspetor), `mapas/vilas/Vila1.tscn` (o mapa inicial).
   - `MAPA_INICIAL` em `principal.gd` manda em que mapa o jogo começa: hoje
     "Vila1". Saída ou caverna com `destino` vazio não faz nada (não quebra).
   - Ferramentas de nascimento (rodar só uma vez, não repetir):
     `ferramentas/godot/construir.gd` (tileset + cenas de objeto),
     `desenhar_vila1.py` (traça o mapa) e `montar_vila1.gd` (vira .tscn).
     A partir daqui quem edita a Vila1 é o Samuel, no editor.
   - Guia do Samuel: `mapas/COMO_DESENHAR_UM_MAPA.md`.
   - A Vila1 tem: 6 casas (pesca na beira do rio, com cais e barco), entrada
     de caverna encravada no penhasco noroeste, rio com ponte, cerca de 100 árvores,
     2 baús simples, 5 NPCs e a MESMA distribuição de
     monstros do mapa antigo (12 fácil / 10 médio / 7 difícil; o dragão foi para a Caverna1).
   - A folha de entrada de caverna foi recortada: `entrada_caverna`,
     `entrada_mina`, `entrada_masmorra` + 16 peças (paredes com tocha, veios
     de ouro e ferro, estalagmites, estalactites, cristais).

   FALTA nesta frente:
   - Converter `esgoto`, `casa_jogador` e `casa_loja` para cena e aposentar
     o `mapas_texto.gd`. O mapa `mundo` antigo foi substituído pela Vila1.
   - O mapa a leste da ponte (a `ObjSaida` já está lá, com `destino` vazio).
   - Das folhas novas de `Assets/Props/` só árvores, tocos, muda e rochas
     foram reprocessados. O resto (baús retos, demais objetos) não: rodar o
     `processar_mundo.py` inteiro muda cerca de 50 desenhos.
   - 32 peças de casa (horta, fazenda, forja, pesca, igreja) ainda sem uso.

1. Cadastrar em `dados.gd` os itens novos que já têm ícone (96 em
   `itens/`): nome, descrição, preço, atributos, drops de monstro.
2. Usar a tela de título (`combate/titulo.png`) e o mapa do reino
   (`combate/mapa_reino.png`) — já recortados, ainda sem tela no jogo.
3. Ícones de habilidade (`ui/hab_*`), de comando (`ui/cmd_*`) e de status
   (`ui/st_*`) já existem; falta usar nos menus e no combate.
4. NPC ferreiro (`personagens/npc_ferreiro.png`) existe, sem NPC no jogo.
5. Fundos de mina, montanha, masmorra, lago, cemitério, neve e ruínas
   esperam essas regiões existirem.

Regras de mapa (dez/2026): nada de árvore em cima das pedras da borda; o
bloco logo à frente de cada porta fica sempre livre (o jogo garante); baús
com clareira em volta; nada desenhado fora do mapa; areia sem contorno.
Pontes e cais: o pedido ao Gemini está em `Assets/Tilesets/GERAR_PONTES.md`.
Vila1 usa a ponte de madeira e o cais (nós `ponte_madeira` e `cais_pesca`,
tabela PONTES em mapa.gd; arte por `ferramentas/arte/processar_pontes.py`).
O cais não atravessa o rio nem pode cobrir o pilar da casa. Pontes de pedra estão em Assets, ainda sem uso.

Pendências:
- Samuel relatou "muitos erros" ao rodar uma versão antiga no computador
  dele; o texto do erro nunca chegou. A versão atual importa e roda com
  0 erros no ambiente do Claude.
