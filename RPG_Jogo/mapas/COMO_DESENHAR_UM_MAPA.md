# Como desenhar um mapa

Guia para o Samuel. Não precisa mexer em código em nenhum passo.

---

## O que é cada coisa

| Arquivo | O que é | Quem mexe |
|---|---|---|
| `mapas/vilas/Vila1.tscn` | **o desenho** do mapa: onde fica cada coisa | você |
| `scripts/mapa.gd` | **as regras**: o que bloqueia, o que se colhe, dia e noite | o Claude |
| `mapas/tileset_mundo.tres` | a paleta de terrenos que você pinta | o Claude |
| `mapas/objetos/*.tscn` | as peças que você arrasta | o Claude |

O desenho é seu e você muda quando quiser. As regras valem para **todos** os
mapas de uma vez.

---

## Abrir o mapa

1. Abra o Godot e o projeto.
2. No painel **FileSystem** (canto de baixo à esquerda), entre em `mapas/`.
3. Abra a pasta `vilas` e clique duas vezes em `Vila1.tscn`.

Você vê a vila inteira. Na árvore à esquerda tem dois itens:

- **Chao** — o terreno pintado
- **Objetos** — tudo que foi arrastado (casas, árvores, NPCs...)

---

## Pintar o chão

1. Clique em **Chao** na árvore à esquerda.
2. Embaixo abre o painel **TileMap**, com a paleta: grama, terra, calçamento,
   areia, pedra, água, ponte e outros.
3. Clique no terreno que quer e pinte na tela com o botão esquerdo.
4. Botão direito apaga.

Dicas:
- **A borda entre terrenos é automática.** Pinte terra no meio da grama e a
  transição aparece sozinha, sem você desenhar nada.
- **A grama já varia sozinha**: flores e pedrinhas nascem espalhadas. Não
  precisa pintar variação na mão.
- **A água se mexe sozinha** e bloqueia a passagem.
- **Pedra** é penhasco: bloqueia, e a beira vira paredão de frente.

---

## Pôr as peças

Arraste de `mapas/objetos/` para a tela, **dentro do nó Objetos**.
Depois clique na peça e veja o painel **Inspector**, à direita: é lá que
você configura.

| Peça | O que configurar |
|---|---|
| `ObjArvore` | espécie (folhosa, pinheiro, macieira, bétula...) |
| `ObjRocha` | minério: cobre, ferro ou ouro |
| `ObjBau` | "simples" = só poção, comida e material |
| `ObjNPC` | quem é: Bren, Sera, Lia, Torin, mercador... |
| `ObjMonstro` | força: fácil, médio, difícil, chefe, rato |
| `ObjCasa` | modelo da casa e para qual mapa a porta leva |
| `ObjEntrada` | caverna, mina ou masmorra, e para onde leva |
| `ObjInicio` | onde o jogador aparece — **use só um** |
| `ObjSaida` | a beira que leva para outro mapa |
| `ObjEnfeite` | qualquer peça solta (barril, rede, junco, cerca...) |

### Três coisas que importam

**1. Casa e entrada de caverna: o ponto é a PORTA.**
Ponha o nó no bloco exato em que o jogador entra. A imagem sobe a partir dali,
centrada na porta. `blocos_largura` e `blocos_altura` dizem o tamanho do corpo
sólido atrás — é o que impede o jogador de atravessar a parede.

**2. Deixar `destino` vazio não quebra nada.**
Uma saída ou uma caverna sem destino simplesmente não faz nada quando o
jogador pisa nela. Dá para desenhar a entrada hoje e fazer o mapa de dentro
mês que vem.

**3. `ObjEnfeite` aceita qualquer peça do jogo.**
Escreva o nome do arquivo sem a pasta e sem `.png`. Os nomes estão em
`assets/sprites/mapa/`. Exemplos: `barril`, `juncos`, `poste_lampiao`,
`varal_peixes`, `cerca_h`, `poco`, `estalagmites`, `cristais_azuis`.
Marque **bloqueia** se o jogador não puder passar por cima.

---

## Testar

Aperte **F5**. O jogo abre na Vila1 e você anda nela.
Mudou alguma coisa? **Ctrl+S** e **F5** de novo.

---

## Fazer um mapa novo

1. `Cena → Nova Cena → Node2D`, e renomeie (ex.: `Caverna1`).
2. No Inspector, no canto de cima, clique no ícone de rolo e escolha
   `scripts/mapa_cena.gd`. Aparecem os campos: largura, altura, externo...
   - **externo** desligado = sem dia e noite (caverna, interior).
   - **chao_padrao** é a letra do terreno onde você não pintar nada.
3. Adicione um filho `TileMapLayer`, **chame de `Chao`** (o nome importa),
   ponha `tileset_mundo.tres` no campo TileSet e a escala em `0.5, 0.5`.
4. Adicione um filho `Node2D` e **chame de `Objetos`** (o nome importa).
5. Pinte, arraste as peças, e salve em `mapas/` com o nome que quiser.
6. Para o jogo começar nesse mapa, me peça: é uma linha no `principal.gd`.
   Para chegar nele por uma porta, basta escrever o nome do arquivo (sem
   `.tscn`) no campo **destino** de uma `ObjSaida`, `ObjCasa` ou `ObjEntrada`.

---

## Quando me chamar

- Peça nova que ainda não existe (um tipo de objeto, uma mecânica).
- Trabalho em massa: "tira metade das árvores daqui", "empurra o mapa 3 blocos".
- Erro. Me mande o texto da aba **Saída** ou **Depurador** do Godot.

**Importante:** se você editar o mapa no seu computador e depois me pedir
algo nele, me mande sua versão (commit no GitHub ou o arquivo). Senão eu
trabalho num mapa velho e o seu ajuste se perde.
