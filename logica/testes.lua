-- Runner de testes sem dependência nenhuma: roda com `lua logica/testes.lua`.

dofile("logica/cobra.lua")

local total, falhas = 0, 0

local function verificar(descricao, condicao)
  total = total + 1
  if condicao then
    print("OK   - " .. descricao)
  else
    falhas = falhas + 1
    print("FAIL - " .. descricao)
  end
end

-- 1. Estado inicial.
do
  local estado = Cobra.novoJogo(10, 10, 1)
  verificar("cobra inicial tem 3 segmentos", #estado.cobra == 3)
  verificar("direção inicial é direita", estado.direcaoAtual == "direita")
  verificar("pontuação inicial é 0", estado.pontuacao == 0)
  verificar("fase inicial é jogando", estado.fase == "jogando")
  verificar("comida não nasce em cima da cobra", not (estado.comida.x == estado.cobra[1].x and estado.comida.y == estado.cobra[1].y))
end

-- 2. Avançar move a cabeça na direção atual.
do
  local estado = Cobra.novoJogo(10, 10, 1)
  local cabecaAntes = estado.cobra[1]
  local depois = Cobra.avancar(estado)
  verificar("avançar move a cabeça um passo na direção atual (direita)", depois.cobra[1].x == cabecaAntes.x + 1 and depois.cobra[1].y == cabecaAntes.y)
  verificar("avançar não altera o estado original (imutável)", estado.cobra[1].x == cabecaAntes.x)
  verificar("cobra mantém o mesmo tamanho quando não come", #depois.cobra == #estado.cobra)
end

-- 3. Definir direção enfileira e é aplicada no próximo avançar.
do
  local estado = Cobra.novoJogo(10, 10, 1)
  local comDirecao = Cobra.definirDirecao(estado, "baixo")
  local depois = Cobra.avancar(comDirecao)
  verificar("direção enfileirada é aplicada no avançar", depois.direcaoAtual == "baixo")
  verificar("cabeça se move pra baixo depois de definir direção baixo", depois.cobra[1].y == estado.cobra[1].y + 1)
end

-- 4. Reversão de 180° é ignorada.
do
  local estado = Cobra.novoJogo(10, 10, 1) -- direção atual: direita
  local depois = Cobra.definirDirecao(estado, "esquerda")
  verificar("virar 180° (esquerda estando indo pra direita) é ignorado", depois.direcaoFila == nil)
end

-- 5. Direção desconhecida é ignorada.
do
  local estado = Cobra.novoJogo(10, 10, 1)
  local depois = Cobra.definirDirecao(estado, "diagonal")
  verificar("direção desconhecida é ignorada", depois == estado or depois.direcaoFila == nil)
end

-- 6. Colisão com parede termina o jogo.
do
  local estado = Cobra.novoJogo(5, 5, 1)
  -- cobra começa no meio (2,2) indo pra direita; anda até bater na borda (largura 5: colunas 0..4)
  local e = estado
  for _ = 1, 10 do
    e = Cobra.avancar(e)
    if e.fase ~= "jogando" then break end
  end
  verificar("cobra bate na parede da direita e perde", e.fase == "perdeu")
end

-- 7. Comer a comida cresce a cobra e soma pontuação, sem perder.
do
  -- monta um estado controlado: cobra pequena com a comida bem na frente da cabeça
  local estado = Cobra.novoJogo(10, 10, 1)
  estado.comida = { x = estado.cobra[1].x + 1, y = estado.cobra[1].y }
  local tamanhoAntes = #estado.cobra
  local depois = Cobra.avancar(estado)
  verificar("comer a comida cresce a cobra em 1 segmento", #depois.cobra == tamanhoAntes + 1)
  verificar("comer a comida soma 1 ponto", depois.pontuacao == estado.pontuacao + 1)
  verificar("comer a comida não termina o jogo", depois.fase == "jogando")
  verificar("uma comida nova é sorteada depois de comer", not (depois.comida.x == estado.comida.x and depois.comida.y == estado.comida.y))
end

-- 8. Colidir com o próprio corpo (não a cauda que está andando embora) termina o jogo.
do
  local estado = Cobra.novoJogo(10, 10, 1)
  -- bloco 2x3 fechado: a cabeça em (5,5) indo pra esquerda bate em (4,5), que é
  -- o segundo segmento do corpo — continua ocupado mesmo depois da cauda andar.
  estado.cobra = {
    { x = 5, y = 5 }, { x = 4, y = 5 }, { x = 4, y = 4 }, { x = 5, y = 4 }, { x = 6, y = 4 }, { x = 6, y = 5 },
  }
  estado.direcaoAtual = "esquerda"
  local depois = Cobra.avancar(estado)
  verificar("mover a cabeça pra cima do próprio corpo (não a cauda) termina o jogo", depois.fase == "perdeu")
end

-- 9. Depois de perder, avançar não faz mais nada.
do
  local estado = Cobra.novoJogo(3, 3, 1)
  local perdido = estado
  for _ = 1, 5 do
    perdido = Cobra.avancar(perdido)
    if perdido.fase == "perdeu" then break end
  end
  local depoisDePerder = Cobra.avancar(perdido)
  verificar("avançar depois de perder é ignorado", depoisDePerder == perdido)
end

-- 10. A cauda libera espaço no mesmo tick em que anda (não é colisão consigo mesma).
do
  local estado = Cobra.novoJogo(10, 10, 1)
  -- cobra de 3 segmentos em linha reta: a cabeça pode andar em círculo curto sem
  -- colidir com a própria cauda, já que ela anda embora a cada passo.
  local e = Cobra.definirDirecao(estado, "cima")
  e = Cobra.avancar(e)
  verificar("mover em L curto não colide com a própria cauda que andou embora", e.fase == "jogando")
end

-- 11. Reprodutibilidade: mesma semente gera o mesmo jogo inicial.
do
  local a = Cobra.novoJogo(10, 10, 777)
  local b = Cobra.novoJogo(10, 10, 777)
  verificar("mesma semente gera a mesma posição de comida", a.comida.x == b.comida.x and a.comida.y == b.comida.y)
end

print()
print(total .. " teste(s), " .. falhas .. " falha(s)")
if falhas > 0 then
  os.exit(1)
end
