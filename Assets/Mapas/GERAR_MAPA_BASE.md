# Gerar a base de um mapa

Vou anexar uma **imagem de referência**. Crie a partir dela a **base de um mapa**
para um RPG 2D.

A referência manda no **formato** (salas, caminhos, entradas, saídas) e no
**tema** (masmorra, caverna, vila, floresta, casa etc.). O acabamento segue as
regras abaixo, mesmo que a referência seja um rascunho, uma foto ou um desenho
em outro estilo.

## Estilo
- Pixel art 16-bit, estilo JRPG, tema medieval.
- Visão de cima em 3/4. **Não** usar isométrico nem perspectiva.
- Traço nítido, sem borrão, sem brilho exagerado.
- Luz igual no mapa todo, sem sombras grandes nem áreas escurecidas sobre o piso.

## Formato da imagem
- Horizontal, 16:9, na maior resolução possível, em **PNG**.
- Só o mapa: sem moldura, texto, legenda, números, minimapa ou marca.

## Grade (o mais importante)
- Pense o mapa sobre uma grade invisível de **30 colunas de quadrados iguais**,
  começando no canto superior esquerdo.
- **Não desenhe as linhas da grade.**
- Toda parede, borda, piso, degrau, rio e caminho começa e termina **exatamente
  na linha de um quadrado**.
- **Nada de meio quadrado:** cada quadrado é inteiro "dá para andar" ou inteiro
  "não dá para andar".
- Paredes laterais e de baixo: **1 quadrado** de espessura.
- Paredes do fundo (as que mostram a frente): **3 quadrados** de altura.
- Caminhos e corredores: pelo menos **3 quadrados** de largura.

## O que desenhar
Somente a estrutura fixa:
- chão e caminhos;
- paredes, penhascos, muros e limites;
- água, pontes, escadas e desníveis;
- vãos de portas, arcos e bocas de caverna.

## O que NÃO desenhar
Personagens, monstros, NPCs, animais, baús, itens, móveis, barris, caixas,
tochas, placas, ossos, pedras soltas, plantas soltas ou qualquer outro objeto,
**mesmo que apareçam na referência**. Eles serão colocados depois.

## Portas e passagens
- Toda porta, arco ou boca de caverna tem o **tamanho do personagem**: o vão tem
  cerca de **1 quadrado e meio de altura** e **1 e meio de largura**. Nunca uma
  porta gigante.
- O bloco de chão em frente a cada porta fica livre.
- Caminho que leva para outro mapa **vai até a borda da imagem**.
- Escadas ficam livres, sem nada em cima ou bloqueando a subida.

## Em volta do mapa
- **Lugar fechado** (masmorra, caverna, casa, esgoto): tudo que está fora das
  paredes é **preto liso** (#0A0A0A), sem textura.
- **Lugar aberto** (vila, floresta, campo, praia): o limite é feito de penhasco,
  água, muro ou mata fechada, também em quadrados inteiros.

## Antes de entregar, confira
1. Há algum objeto, personagem ou monstro? Remova.
2. Alguma parede ou caminho termina no meio de um quadrado? Ajuste.
3. As saídas chegam até a borda?
4. As portas estão no tamanho do personagem?
