-- Botões da esquerda e os painéis: loja de Robux, coleção e renascimento.
-- Os painéis só abrem quando o jogador toca: nada de oferta pulando na tela.
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local acao = ReplicatedStorage:WaitForChild("Acao")

local jogador = Players.LocalPlayer
local placar = jogador:WaitForChild("leaderstats")
local moedas = placar:WaitForChild("Moedas")
local renascimentos = placar:WaitForChild("Renascimentos")

local TEM_TECLADO = UserInputService.KeyboardEnabled
local BRANCO = Color3.new(1, 1, 1)
local FUNDO = Color3.fromRGB(32, 34, 52)
local CARTAO = Color3.fromRGB(50, 53, 78)
local CINZA = Color3.fromRGB(95, 95, 110)
local VERDE = Color3.fromRGB(50, 180, 80)
local ROXO = Color3.fromRGB(150, 80, 230)

local tela = Instance.new("ScreenGui")
tela.Name = "Paineis"
tela.ResetOnSpawn = false
tela.DisplayOrder = 5
tela.Parent = jogador:WaitForChild("PlayerGui")

---------------------------------------------------------------- peças de interface

local function arredondar(objeto, raio)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, raio)
	canto.Parent = objeto
end

local function criarQuadro(pai, tamanho, posicao, cor)
	local quadro = Instance.new("Frame")
	quadro.Size = tamanho
	quadro.Position = posicao
	quadro.BackgroundColor3 = cor
	quadro.BorderSizePixel = 0
	quadro.Parent = pai
	arredondar(quadro, 12)
	return quadro
end

local function criarTexto(pai, tamanho, posicao, conteudo, altura, cor)
	local texto = Instance.new("TextLabel")
	texto.Size = tamanho
	texto.Position = posicao
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextSize = altura
	texto.TextWrapped = true
	texto.TextColor3 = cor or BRANCO
	texto.Text = conteudo
	texto.Parent = pai
	return texto
end

local function criarBotao(pai, tamanho, posicao, conteudo, cor, aoTocar)
	local botao = Instance.new("TextButton")
	botao.Size = tamanho
	botao.Position = posicao
	botao.BackgroundColor3 = cor
	botao.BorderSizePixel = 0
	botao.Font = Enum.Font.FredokaOne
	botao.TextSize = 18
	botao.TextColor3 = BRANCO
	botao.Text = conteudo
	botao.Parent = pai
	arredondar(botao, 10)
	botao.Activated:Connect(aoTocar)
	return botao
end

local paineis = {}

local function alternar(nome)
	for outro, painel in paineis do
		painel.Visible = outro == nome and not painel.Visible
	end
end

local function criarPainel(nome, titulo, largura, altura)
	local painel = criarQuadro(tela, UDim2.fromOffset(largura, altura), UDim2.fromScale(0.5, 0.5), FUNDO)
	painel.AnchorPoint = Vector2.new(0.5, 0.5)
	painel.Visible = false
	painel.Active = true
	local borda = Instance.new("UIStroke")
	borda.Color = Color3.fromRGB(255, 205, 50)
	borda.Thickness = 3
	borda.Parent = painel

	-- Encolhe em telas pequenas, como a do celular.
	local escala = Instance.new("UIScale")
	escala.Parent = painel
	local function ajustar()
		local tamanho = tela.AbsoluteSize
		escala.Scale = math.clamp(math.min(tamanho.X * 0.94 / largura, tamanho.Y * 0.92 / altura), 0.3, 1)
	end
	tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	ajustar()

	criarTexto(painel, UDim2.new(1, -120, 0, 44), UDim2.fromOffset(60, 8), titulo, 28)
	local fechar = criarBotao(painel, UDim2.fromOffset(40, 40), UDim2.new(1, -50, 0, 10), "X", Color3.fromRGB(220, 65, 65), function()
		painel.Visible = false
	end)
	fechar.Modal = true -- solta o mouse da primeira pessoa enquanto o painel está aberto
	-- Avisa os punhos: com painel aberto o cursor aparece e o clique não é soco.
	painel:GetPropertyChangedSignal("Visible"):Connect(function()
		local aberto = false
		for _, outro in paineis do
			aberto = aberto or outro.Visible
		end
		jogador:SetAttribute("PainelAberto", aberto)
	end)
	paineis[nome] = painel
	return painel
end

local function criarLista(painel, posicao, tamanho, celula)
	local lista = Instance.new("ScrollingFrame")
	lista.Position = posicao
	lista.Size = tamanho
	lista.BackgroundTransparency = 1
	lista.BorderSizePixel = 0
	lista.ScrollBarThickness = 6
	lista.CanvasSize = UDim2.new()
	lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lista.Parent = painel
	local grade = Instance.new("UIGridLayout")
	grade.CellSize = celula
	grade.CellPadding = UDim2.fromOffset(10, 10)
	grade.SortOrder = Enum.SortOrder.LayoutOrder
	grade.Parent = lista
	return lista
end

---------------------------------------------------------------- loja

local painelDaLoja = criarPainel("Loja", "Loja", 660, 480)
local listaDaLoja = criarLista(painelDaLoja, UDim2.fromOffset(20, 60), UDim2.new(1, -30, 1, -76), UDim2.fromOffset(300, 124))
local atualizadores = {}

local function criarCartao(item, ehPasse, ordem)
	local cartao = criarQuadro(listaDaLoja, UDim2.new(), UDim2.new(), CARTAO)
	cartao.LayoutOrder = ordem
	criarQuadro(cartao, UDim2.new(0, 8, 1, 0), UDim2.new(), item.cor)
	local nome = criarTexto(cartao, UDim2.new(1, -28, 0, 26), UDim2.fromOffset(18, 6), item.nome, 20, item.cor:Lerp(BRANCO, 0.35))
	nome.TextXAlignment = Enum.TextXAlignment.Left
	local descricao = criarTexto(cartao, UDim2.new(1, -28, 0, 44), UDim2.fromOffset(18, 32), "", 14, Color3.fromRGB(215, 215, 230))
	descricao.TextXAlignment = Enum.TextXAlignment.Left
	descricao.TextYAlignment = Enum.TextYAlignment.Top

	local preco = "Em breve"
	local botao = criarBotao(cartao, UDim2.new(1, -28, 0, 34), UDim2.new(0, 18, 1, -42), "", VERDE, function()
		acao:FireServer("Comprar", item.chave)
	end)

	local function atualizar()
		descricao.Text = item.descricao
			or ("Você recebe $" .. Config.abreviar(Config.moedasDoPacote(item.fracao, renascimentos.Value)) .. " na hora.")
		if ehPasse and jogador:GetAttribute("Passe_" .. item.chave) then
			botao.Text = "Já é seu!"
			botao.BackgroundColor3 = CINZA
		else
			botao.Text = preco
			botao.BackgroundColor3 = if preco == "Em breve" then CINZA else VERDE
		end
	end
	table.insert(atualizadores, atualizar)
	if ehPasse then
		jogador:GetAttributeChangedSignal("Passe_" .. item.chave):Connect(atualizar)
	end

	if item.id ~= 0 then
		-- O preço vem do Roblox, porque pode variar por região ou promoção.
		preco = "Comprar"
		task.spawn(function()
			local tipo = if ehPasse then Enum.InfoType.GamePass else Enum.InfoType.Product
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(item.id, tipo)
			end)
			if ok and info and info.PriceInRobux then
				preco = info.PriceInRobux .. " Robux"
				atualizar()
			end
		end)
	elseif RunService:IsStudio() then
		preco = "Testar (" .. item.precoSugerido .. " Robux)"
	end
	atualizar()
end

for indice, passe in Config.Passes do
	criarCartao(passe, true, indice)
end
for indice, produto in Config.Produtos do
	criarCartao(produto, false, 100 + indice)
end
renascimentos.Changed:Connect(function()
	for _, atualizar in atualizadores do
		atualizar()
	end
end)

---------------------------------------------------------------- coleção

local painelDaColecao = criarPainel("Colecao", "Coleção", 660, 480)
local resumo = criarTexto(painelDaColecao, UDim2.new(1, -40, 0, 22), UDim2.fromOffset(20, 52), "", 16, Color3.fromRGB(150, 240, 160))

local chances = {}
for _, item in Config.Itens do
	table.insert(chances, item.raridade .. " " .. item.chance .. "%")
end
criarTexto(painelDaColecao, UDim2.new(1, -40, 0, 20), UDim2.fromOffset(20, 76), "Chances em cada cofre: " .. table.concat(chances, " • "), 13, Color3.fromRGB(200, 200, 220))

local listaDaColecao = criarLista(painelDaColecao, UDim2.fromOffset(20, 104), UDim2.new(1, -30, 1, -118), UDim2.fromOffset(146, 74))
local fichas = {}
local ordem = 0
for indiceDoCofre in Config.Cofres do
	for indiceDoItem, item in Config.Itens do
		if item.colecionavel then
			ordem += 1
			local ficha = criarQuadro(listaDaColecao, UDim2.new(), UDim2.new(), CARTAO)
			ficha.LayoutOrder = ordem
			local texto = criarTexto(ficha, UDim2.new(1, -10, 1, -6), UDim2.fromOffset(5, 3), "", 14)
			fichas[indiceDoCofre .. "_" .. indiceDoItem] = { texto = texto, cofre = indiceDoCofre, item = indiceDoItem }
		end
	end
end

local function atualizarColecao()
	local itens = HttpService:JSONDecode(jogador:GetAttribute("Colecao") or "{}")
	local achados = 0
	for chave, ficha in fichas do
		local copias = itens[chave]
		if copias then
			achados += 1
			local renda = Config.rendaDoItem(ficha.cofre, ficha.item, copias)
			ficha.texto.Text = Config.nomeDoItem(ficha.cofre, ficha.item) .. "\nx" .. copias .. "  •  $" .. string.format("%.1f", renda) .. "/s"
			ficha.texto.TextColor3 = Config.Itens[ficha.item].cor
		else
			ficha.texto.Text = "???\n" .. Config.Cofres[ficha.cofre].nome
			ficha.texto.TextColor3 = Color3.fromRGB(125, 125, 145)
		end
	end
	local vagas = if jogador:GetAttribute("Passe_VitrineDupla") then Config.VAGAS_COM_PASSE else Config.VAGAS
	resumo.Text = achados .. " de " .. ordem .. " itens. Os " .. vagas .. " melhores vão sozinhos para a sua vitrine e rendem moedas."
end
jogador:GetAttributeChangedSignal("Colecao"):Connect(atualizarColecao)
jogador:GetAttributeChangedSignal("Passe_VitrineDupla"):Connect(atualizarColecao)
atualizarColecao()

---------------------------------------------------------------- renascimento

local painelDeRenascer = criarPainel("Renascer", "Renascer", 440, 290)
local explicacao = criarTexto(painelDeRenascer, UDim2.new(1, -40, 0, 140), UDim2.fromOffset(20, 60), "", 18)
local botaoDeRenascer = criarBotao(painelDeRenascer, UDim2.new(1, -60, 0, 54), UDim2.new(0, 30, 1, -74), "", ROXO, function()
	if moedas.Value >= Config.custoDoRenascimento(renascimentos.Value) then
		acao:FireServer("Renascer")
		alternar("")
	end
end)

local function atualizarRenascimento()
	local vezes = renascimentos.Value
	if vezes >= Config.MAXIMO_DE_RENASCIMENTOS then
		explicacao.Text = "Você chegou ao renascimento máximo. Lenda!"
		botaoDeRenascer.Text = "MÁXIMO"
		botaoDeRenascer.BackgroundColor3 = CINZA
		return
	end
	local custo = Config.custoDoRenascimento(vezes)
	explicacao.Text = string.format(
		"Suas moedas e sua Força voltam ao começo.\nSua coleção e suas compras ficam.\n\nDano e moedas: %.1fx agora, %.1fx depois.",
		Config.bonusDeRenascimento(vezes),
		Config.bonusDeRenascimento(vezes + 1)
	)
	botaoDeRenascer.Text = "Renascer por $" .. Config.abreviar(custo)
	botaoDeRenascer.BackgroundColor3 = if moedas.Value >= custo then ROXO else CINZA
end
moedas.Changed:Connect(atualizarRenascimento)
renascimentos.Changed:Connect(atualizarRenascimento)
atualizarRenascimento()

---------------------------------------------------------------- botões da esquerda

local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0, 0.5)
barra.Position = UDim2.new(0, 12, 0.5, 0)
barra.Size = UDim2.fromOffset(120, 210)
barra.BackgroundTransparency = 1
barra.Parent = tela
local pilha = Instance.new("UIListLayout")
pilha.Padding = UDim.new(0, 8)
pilha.VerticalAlignment = Enum.VerticalAlignment.Center
pilha.SortOrder = Enum.SortOrder.LayoutOrder
pilha.Parent = barra

local TECLAS = {
	[Enum.KeyCode.L] = "Loja",
	[Enum.KeyCode.C] = "Colecao",
	[Enum.KeyCode.R] = "Renascer",
}

for indice, dados in {
	{ nome = "Loja", texto = if TEM_TECLADO then "[L] Loja" else "Loja", cor = VERDE },
	{ nome = "Colecao", texto = if TEM_TECLADO then "[C] Coleção" else "Coleção", cor = Color3.fromRGB(70, 140, 240) },
	{ nome = "Renascer", texto = if TEM_TECLADO then "[R] Renascer" else "Renascer", cor = ROXO },
} do
	local botao = criarBotao(barra, UDim2.fromOffset(120, 44), UDim2.new(), dados.texto, dados.cor, function()
		alternar(dados.nome)
	end)
	botao.LayoutOrder = indice
end

local botaoDaLuva = criarBotao(barra, UDim2.fromOffset(120, 44), UDim2.new(), "", CINZA, function()
	acao:FireServer("Luva")
end)
botaoDaLuva.LayoutOrder = 4

local function atualizarLuva()
	local ligada = jogador:GetAttribute("LuvaLigada") == true
	botaoDaLuva.Visible = jogador:GetAttribute("Passe_LuvaAutomatica") == true
	botaoDaLuva.Text = if ligada then "Luva: ligada" else "Luva: desligada"
	if TEM_TECLADO then
		botaoDaLuva.Text = "[G] " .. botaoDaLuva.Text
	end
	botaoDaLuva.TextSize = 15
	botaoDaLuva.BackgroundColor3 = if ligada then Color3.fromRGB(235, 80, 80) else CINZA
end
jogador:GetAttributeChangedSignal("LuvaLigada"):Connect(atualizarLuva)
jogador:GetAttributeChangedSignal("Passe_LuvaAutomatica"):Connect(atualizarLuva)
atualizarLuva()

UserInputService.InputBegan:Connect(function(entrada, naInterface)
	if naInterface then
		return
	end
	if TECLAS[entrada.KeyCode] then
		alternar(TECLAS[entrada.KeyCode])
	elseif entrada.KeyCode == Enum.KeyCode.G then
		acao:FireServer("Luva")
	end
end)
