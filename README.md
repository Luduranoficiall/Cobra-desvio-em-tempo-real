# Cobra Desvio

Jogo da cobrinha clássico, em tempo real: desvie das paredes e do próprio rabo, coma pra crescer
e pontuar. Setas do teclado no desktop, botões na tela no celular. Sem música, sem timing de
batida — cobre o gênero "ação rápida" do portfólio sem o risco de sincronia de áudio (que foi
justamente o motivo de eu não ter feito um rhythm game).

**Jogo e interface 100% escritos em Lua.** Segundo jogo do portfólio em Lua, mesma arquitetura e
mesma ponte do [Depósito Lotado](https://github.com/Luduranoficiall/Sokoban-empurrar-caixa-at-o-alvo-)
(fengari, uma VM de Lua compilada pra JavaScript). A diferença é que aqui o jogo roda em tempo
real: a lógica não espera decisão do jogador pra avançar, um `setInterval` chama um "tick" a cada
150ms independente de input.

## Índice

- [Como jogar](#como-jogar)
- [Como rodar localmente](#como-rodar-localmente)
- [Como funciona](#como-funciona)
- [Diferença de arquitetura pro Depósito Lotado](#diferença-de-arquitetura-pro-depósito-lotado)
- [Testes](#testes)
- [Estrutura de arquivos](#estrutura-de-arquivos)
- [Deploy](#deploy)
- [O que é MVP de propósito](#o-que-é-mvp-de-propósito)

## Como jogar

- Setas do teclado ou os botões na tela pra virar.
- Não dá pra virar 180° de uma vez (não tem como ir direto pra trás em cima do próprio corpo).
- Bateu na parede ou no próprio rabo, acabou. "Jogar de novo" reinicia.

## Como rodar localmente

Não precisa de Node, não precisa de build.

```bash
python3 -m http.server 8080
```

Abre `http://localhost:8080`.

Testes da lógica (precisa de um interpretador Lua instalado):

```bash
lua logica/testes.lua
```

## Como funciona

`Cobra.novoJogo(largura, altura, semente)` cria o estado inicial (cobra de 3 segmentos no meio,
indo pra direita, uma comida sorteada com semente determinística). `Cobra.avancar(estado)` é um
tick puro: calcula a nova posição da cabeça na direção atual (ou na direção enfileirada por
`Cobra.definirDirecao`), confere colisão com parede e com o próprio corpo, come a comida se for o
caso (cresce e sorteia uma comida nova) ou anda normalmente (cabeça entra, cauda sai). A posição
da comida usa o mesmo tipo de gerador com semente (mulberry32, adaptado pra Lua) dos jogos em
TypeScript do portfólio — mesma partida, mesma semente, sempre o mesmo resultado.

## Diferença de arquitetura pro Depósito Lotado

Sokoban é passo a passo: o estado só muda quando o jogador decide alguma coisa. Aqui o jogo é em
tempo real: `web/ui.lua` chama `Cobra.avancar` sozinho, a cada 150ms, via `window:setInterval`,
independente de o jogador apertar tecla ou não. `Cobra.definirDirecao` só enfileira a próxima
direção; quem efetivamente aplica ela é o próximo tick automático. Mesmo assim, `Cobra.avancar`
continua sendo uma função pura, testável chamando ela na mão sem precisar de temporizador nenhum
— o timer é só um detalhe de como a interface decide QUANDO chamar a lógica, não faz parte da
lógica em si.

## Testes

```bash
lua logica/testes.lua
```

21 testes, sem framework: estado inicial, avançar move a cabeça, direção enfileirada é aplicada
no próximo avançar, reversão de 180° é ignorada, direção desconhecida é ignorada, colisão com
parede termina o jogo, comer a comida cresce a cobra e soma pontuação, colidir com o próprio
corpo (não a cauda que está andando embora — esse é o detalhe mais fácil de errar num Snake)
termina o jogo, avançar depois de perder é ignorado, e reprodutibilidade da posição da comida com
a mesma semente.

Testado manualmente também com Playwright headless (Chromium): confirmação de que a cobra anda
sozinha em tempo real sem nenhum input (prova de que o loop de `setInterval` está rodando de
verdade, não só que a lógica pura funciona), mudança de direção via teclado, botão de toque,
detecção de fim de jogo ao bater na parede, e reinício reiniciando o loop de verdade (a cobra
volta a andar sozinha depois de "Jogar de novo", não só reseta a tela).

## Estrutura de arquivos

```
index.html                 shell da página, carrega fengari-web + os dois arquivos .lua
styles.css                  visual (tema arcade, verde sobre preto)
logica/
  cobra.lua                  lógica pura: novoJogo, definirDirecao, avancar
  testes.lua                  suíte de testes (roda com `lua logica/testes.lua`)
web/
  ui.lua                       DOM, teclado, botões de toque, o loop de setInterval
vendor/
  fengari-web.js                VM de Lua compilada pra JS (única dependência do projeto)
```

## Deploy

Site estático puro, sem build: sobe `index.html`, `styles.css`, `logica/`, `web/` e `vendor/`
direto em qualquer hospedagem estática.

## O que é MVP de propósito

- **Tabuleiro 14x14 fixo, velocidade constante**: um jogo maior teria o tick acelerando conforme
  a pontuação sobe. Fora do escopo deste MVP, de propósito.
- **Sem som**: mesmo motivo dos outros jogos do portfólio.
- **Sem recorde salvo**: cada partida é isolada, não guarda histórico entre sessões.
