# RPG — protótipo jogável

Protótipo para o **Godot 4.8**. Abre, roda e já dá para jogar.

## Como abrir

1. Godot 4.8, versão **Standard** (a `.NET` é para C#, não serve aqui).
2. Godot → **Importar** → escolha a pasta que tem o `project.godot` → **Importar e Editar**.
3. **F5** para jogar.

## Controles

| Tecla | O que faz |
|---|---|
| `W A S D` / setas | andar |
| `Shift` | **correr** — gasta fôlego, e é assim que você despista um monstro |
| `E` / `Espaço` | interagir (o botão **E** aparece embaixo quando dá) |
| `I` | **Personagem** — habilidades, equipamento e inventário num painel só |
| `O` | equipe |
| `M` | **mapa inteiro** (arraste com o mouse) |
| `Esc` | fechar painel / cancelar |
| clique | a **barra de menus** no canto inferior direito abre tudo pelo mouse |
| `F5` / `F9` | salvar / carregar |

---


## O visual dos menus

Todo menu do jogo — inventário, habilidades, equipamento, mapa, equipe,
loja, baú e a tela de vitória — desenha a sua caixa pelo mesmo lugar:
`scripts/painel_dourado.gd`. Cantos chanfrados, fio de ouro duplo,
losangos nas quinas e o título centrado na faixa de cima. Mudar a cara do
jogo inteiro é mexer num arquivo só.

As barras de vida, mana e fôlego e o marcador de dia seguem a mesma
moldura, com o ícone num medalhão de ouro. O ícone de mana virou uma
**gema azul lapidada** (era uma gota d'água).

O minimapa agora é **recortado**: o mapa se move por dentro do quadrado e
nunca passa da moldura.

## Transição de terrenos

Grama, terra, pedra e os pisos não se encostam mais com corte reto. Cada
terreno tem 8 peças de borda (4 lados e 4 quinas) feitas da própria
textura, recortadas com um limite irregular. Quem tem prioridade maior
invade o menor: a grama avança sobre a terra, a terra sobre a pedra, e
tudo sobre a água — é o que dá a beira de lago em vez de um quadrado azul.

Para mudar a ordem, veja `TERRENO` em `scripts/mapa.gd`.

## O chão por baixo das coisas

Nada mais fica em cima do chão errado. Em vez de um piso fixo por letra,
`_resolver_chao()` lê os vizinhos em anéis crescentes e usa o piso que
mandar na vizinhança. Por isso o mercador pisa no piso da loja, o baú do
esgoto pisa na pedra do esgoto, e o cano tem fundo transparente para o
piso de volta aparecer por baixo.

## A arte

Tudo foi refeito a partir de um acervo **CC0** (domínio público) e passado
por uma paleta autoral, para não ter cara de pacote pronto. Origem, licença
e como trocar cada peça estão em **CREDITOS.md**.

O que mudou: os tiles do mapa, os 10 monstros (agora com animação), o
personagem e os 5 NPCs (montados em camadas, com 3 quadros de caminhada),
28 dos 32 itens, e os três fundos de batalha, que passaram a ter céu,
morros, mata em três planos e clareira iluminada.

## O que existe

### Dia e noite
O dia inteiro dura 7 minutos reais. O mundo muda de cor sozinho, com transição
suave no amanhecer e no entardecer, e **quem aparece depende da hora**:

- **manhã e tarde** — só slimes no campo
- **noite** — morcegos, goblins, aranhas, lobos, esqueletos e magos sombrios
- **esgoto** — ratos, a qualquer hora

No topo da tela há uma barra do período, no estilo de uma bússola: manhã em
amarelo com sol, tarde em laranja, noite em azul escuro com lua, e um
ponteiro vermelho que anda com os minutos.

Para mudar a duração do dia, mexa em `DURACAO_DIA` em `scripts/relogio.gd`.

### Dormir
Tem uma **cama dentro da casa**. À noite, chegue perto e aperte E: a tela
escurece, o tempo pula para as 7h, você e a equipe acordam curados.
De dia a cama não funciona — você não tem sono.

### O esgoto
Há uma **escada** perto da vila. Basta **pisar nela** para descer, sem apertar
nada.
Lá embaixo é um labirinto de salas e corredores com ratos e baús, e a escada
de volta fica onde você chegou.

### Percepção dos monstros
- **Não te veem pelas costas** — só à frente e aos lados
- **Não te veem através de parede** — há um raio de visão de verdade
- Quando percebem, soltam um **"!"** e vêm atrás
- Corra e abra distância: em pouco mais de um segundo fora do alcance eles
  desistem e voltam
- Eles **cansam**: correndo muito, perdem fôlego e passam a só andar
- Dentro da **sua casa** eles não entram: ficam com uma **carinha de raiva**
  e voltam para o lugar deles
- Se um deles travar, ele some sozinho e renasce depois

Só conversa, combate e transição param o mundo. **Abrir menu não pausa o
jogo** — cuidado ao mexer no inventário no meio do mato.

### As casas

A casa e a loja deixaram de ser blocos onde você entra pisando. Agora são
prédios de verdade, com fachada, janelas e **porta**. Encoste na porta e
você é levado para dentro.

Dentro da sua casa tem cozinha com lareira, pia, barril, mesa e cadeira;
sala com tapete e estantes; quarto com **cama** (dorme, e o dia vira) e
armários; e uma despensa com um **baú**. A loja tem o balcão, o Oren atrás
dele, prateleiras e barris.

O relógio **não para** enquanto você está dentro: entrou de manhã, pode
sair de tarde. E o mundo lá fora continua como estava — você volta no
mesmo ponto da porta, não no começo do mapa. A luz de dentro acompanha a
hora, mas mais ameno: a lareira segura a escuridão da noite.

## Os baús

Encoste num baú e aperte E. Abre um menu com o que tem lá dentro:

- **duplo clique** num item traz só aquele para a mochila
- **[ESPAÇO]** traz tudo de uma vez e fecha
- **[ESC]** sai a hora que você quiser, e o que ficou continua lá

Baú não é armário: dá para tirar, não para guardar. Enquanto sobrar
alguma coisa, o sprite no mapa fica **fechado**. Quando você levar tudo,
ele fica **aberto** para sempre, e tentar abrir de novo avisa que já está
vazio. O conteúdo é sorteado uma vez e **sobrevive ao save**.

## Coleta

Árvore e rocha não somem mais num golpe só. Cada uma aguenta **4 ou 5
machadadas**, e cada golpe rende 1 unidade — no minério tem 10% de chance
de o golpe não render nada. Quando esgota:

- a árvore vira um **toco cortado**
- a rocha fica **sem as pepitas**, só a pedra

E a colisão **nunca some**. Era isso que travava você dentro do objeto
quando ele renascia com você em cima. Agora o toco continua sólido, o
recurso renasce no lugar e nada te empurra para o lado.

Dá para dar duas machadadas, sair andando e voltar depois para terminar.

## Fôlego
Correr gasta a barra amarela. Zerou, você anda até recuperar um pouco.
Empurrar parede não gasta fôlego: só cansa quem realmente sai do lugar.

### A loja do Oren
Tem uma casa de mercador perto da vila. Chegue ao **balcão** e aperte E.

- **Comprar** e **Vender** em abas, no mesmo visual dos outros menus
- Poções, comida e madeira **voltam todo dia**
- Cinco equipamentos **exclusivos** que só existem lá, e de **compra única**:
  comprou, o ícone fica escurecido e o contador vira `0/1` para sempre
- Clique num item para ver a ficha, ou **duplo clique** para negociar direto
- Ele paga 60% do valor do item quando você vende

### Batalha em grupo
Monstros que estão encostados uns nos outros entram **na mesma batalha**,
até **4 por vez**. Se vierem seis, quatro entram agora e os outros ficam
esperando no mapa.

### Fim da luta
Ganhou, aparece a **tela de vitória**: painel dourado com a XP ganha, a
barra de progresso do seu nível de Ataque, o ouro e a lista de itens, cada
nome colorido pela raridade (Comum, Incomum, Raro, Épico, Lendário). Não
tem botão de "pegar tudo" — o saque já entrou na bolsa. **ESC** fecha e
devolve você ao mapa.

### Coleta
Árvores e rochas **somem por completo** quando você colhe e voltam depois de
30 segundos. Cada coleta dá **1 a 3 unidades**, sendo 2 o resultado mais comum.

### O menu Personagem (tecla I)
Três colunas num painel só, em cinza claro e cinza escuro:

- **Esquerda** — habilidades, com barra de progresso e contador `182/606`
- **Centro** — 8 slots de equipamento (capacete, arma, escudo, armadura,
  botas, luvas e dois acessórios) em volta do seu personagem, que fica se
  mexendo. **Arraste os itens** da mochila para o slot, e do slot de volta
  para a mochila. Abaixo, o status já somado
- **Direita** — inventário em grade, com abas por tipo. Passe o mouse e
  aparece o seletor vermelho. Clique num item e abre a ficha dele com nome,
  quantidade, efeitos, **a história do item** e os botões **Usar**,
  **Equipar** e **Lixeira** — a lixeira pede confirmação e o item se
  despedaça na tela
- **Duplo clique** equipa a peça ou toma a poção na hora
- Clicar fora da ficha fecha ela; arrastar um item não abre ficha nenhuma
- Poção com a vida cheia não é gasta: o clique simplesmente não faz nada

Dentro da sua casa tem um **baú de testes** ao lado da cama: ele te dá uma
peça de cada equipamento para você experimentar.

Você também começa com dois itens de desenvolvedor:

- **Lâmina do Criador** — +9000 de ataque e magia
- **Égide do Criador** — +9000 de defesa e +90000 de vida

São para você testar o jogo sem sofrer. Para tirá-los do jogo, apague as duas
linhas de `adicionar_item("espada_dev"...)` em `scripts/estado.gd`.

### Combate
Layout no estilo Final Fantasy 7: equipe à direita, inimigos acima e à
esquerda, janelas azuis embaixo.

- A janela de ações **só aparece no seu turno**
- Com um inimigo só, "Atacar" já acerta ele; com vários, você escolhe
- O dano salta da cabeça em vermelho (`-37`), a cura em verde (`+42`)
- Cada golpe tem o seu efeito: **corte** de espada no ataque físico,
  **raio** na faísca, **lascas de gelo**, **labaredas** na explosão e
  anéis arcanos para magia nova sem efeito próprio
- Cura faz anéis brancos subirem do personagem
- Cada monstro tem barra de vida sobre a cabeça com os números dentro
- **Chefe** tem barra maior, moldura dourada e caveira
- O fundo muda conforme onde você está: campo, floresta à noite, esgoto
- Ao acabar, volta sozinho para o mapa

---

## Onde mexer

### `assets/sprites/` — trocar as imagens
Os sprites foram desenhados por código, são originais e **feitos para serem
trocados**. Personagens e monstros são **tiras horizontais de quadros
quadrados** (96x32 = 3 quadros de 32x32). O jogo conta os quadros sozinho
dividindo a largura pela altura, então você pode usar 2, 4 ou 6 quadros
sem mexer em código.

Arte boa, gratuita e liberada para uso comercial (CC0):
- **kenney.nl/assets** — veja "Roguelike/RPG pack" e "Roguelike Character pack"
- **opengameart.org** — procure "Miniworld Sprites"

### `scripts/dados.gd` — o conteúdo
Monstros, itens, magias, NPCs, falas, ranks, equipamentos. Tudo em lista.

### `scripts/mapa.gd` — os dois mundos
Os mapas são **desenhos em texto** no começo do arquivo.

```
SUPERFÍCIE
.  grama     ,  grama escura   t  terra      #  pedra
~  água      A  árvore         c f o  cobre/ferro/ouro
H  parede    h  piso           D  porta      C  cama
E  escada para o esgoto        P  início     B  baú
1 Bren  2 Sera  3 Lia  4 Torin
x fácil   y médio   z difícil   X chefe

ESGOTO
p  piso   g  água suja   n  cano   #  parede
U  escada de volta       Q  chegada    r  rato   B  baú
```

Se fechar uma área com `#`, `~` ou `A`, o que estiver dentro fica inalcançável.

### `scripts/relogio.gd` — o ciclo do dia
Duração, horários e as cores de cada parte do dia.

---

## Como o código está dividido

| Arquivo | Para que serve |
|---|---|
| `dados.gd` | conteúdo editável (autoload) |
| `relogio.gd` | ciclo de dia e noite (autoload) |
| `estado.gd` | níveis, vida, itens, equipamento, equipe, salvar (autoload) |
| `mapa.gd` | os dois mapas, desenho e colisão |
| `principal.gd` | monta tudo e liga as peças |
| `jogador.gd` | movimento, corrida e animação |
| `monstro_mundo.gd` | passeio, cone de visão, alerta e perseguição |
| `recurso.gd` | motor de coleta — serve para qualquer skill |
| `npc_mundo.gd` | NPC e condições de contratação |
| `minimapa.gd` | minimapa e mapa completo |
| `motor_combate.gd` | **a conta do combate, sem nada de tela** |
| `tela_combate.gd` | só a aparência do combate |
| `numero_flutuante.gd` | o `-37` que salta da cabeça |
| `efeito_cura.gd` | anéis e partículas de cura |
| `barra_monstro.gd` | barra de vida comum e de chefe |
| `interface.gd` | HUD, painéis, botão E e diálogos |
| `menu_personagem.gd` | o painel de habilidades, equipamento e inventário |
| `slot_item.gd` | um quadradinho de item, com arrastar e soltar |
| `barra_status.gd` | as barras de vida, mana, fôlego e habilidades |
| `marcador_dia.gd` | a barra de período no topo da tela |
| `tela_loja.gd` | a loja do mercador |
| `tela_bau.gd` | o menu de retirada dos baús |
| `painel_dourado.gd` | a moldura dourada que todo menu usa |
| `tela_vitoria.gd` | o resumo do saque no fim da luta |
| `efeito_combate.gd` | corte, raio, gelo, fogo e arcano |

`motor_combate.gd` não sabe que existe tela. Ele devolve **eventos**
(`dano`, `cura`, `morte`) e a tela decide como mostrar. Trocar o combate por
tempo real no mapa custa a tela, não o jogo.

---

## O que ainda não existe

Navegação e barco, arqueologia, cartas, pets e montarias, alquimia,
coliseu, dungeons com andares e a storyline.
