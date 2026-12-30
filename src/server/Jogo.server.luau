-- Tudo que vale moeda é decidido aqui, no servidor. O cliente só mostra os efeitos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local melhorarForca = ReplicatedStorage:WaitForChild("MelhorarForca")

local COR_QUASE_ESTOURANDO = Color3.fromRGB(255, 40, 40)
local aleatorio = Random.new()
local ultimoGolpe = {}

---------------------------------------------------------------- jogadores

local function prepararJogador(jogador)
	if jogador:FindFirstChild("leaderstats") then
		return
	end

	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"

	local moedas = Instance.new("IntValue")
	moedas.Name = "Moedas"
	moedas.Parent = placar

	local forca = Instance.new("IntValue")
	forca.Name = "Força"
	forca.Value = 1
	forca.Parent = placar

	placar.Parent = jogador
end

Players.PlayerAdded:Connect(prepararJogador)
for _, jogador in Players:GetPlayers() do
	prepararJogador(jogador)
end

Players.PlayerRemoving:Connect(function(jogador)
	ultimoGolpe[jogador] = nil
end)

melhorarForca.OnServerEvent:Connect(function(jogador)
	local placar = jogador:FindFirstChild("leaderstats")
	if not placar then
		return
	end

	local custo = Config.custoDaForca(placar["Força"].Value)
	if placar.Moedas.Value >= custo then
		placar.Moedas.Value -= custo
		placar["Força"].Value += 1
	end
end)

---------------------------------------------------------------- cofres

local function criarPeca(modelo, nome, tamanho, posicao, cor, material)
	local peca = Instance.new("Part")
	peca.Name = nome
	peca.Anchored = true
	peca.Size = tamanho
	peca.Position = posicao
	peca.Color = cor
	peca.Material = material
	peca.TopSurface = Enum.SurfaceType.Smooth
	peca.BottomSurface = Enum.SurfaceType.Smooth
	peca.Parent = modelo
	return peca
end

local function criarPlaca(corpo, dados)
	local placa = Instance.new("BillboardGui")
	placa.Name = "Placa"
	placa.Size = UDim2.fromOffset(200, 56)
	placa.StudsOffsetWorldSpace = Vector3.new(0, dados.tamanho / 2 + 2.5, 0)
	placa.MaxDistance = 120
	placa.Adornee = corpo

	local nome = Instance.new("TextLabel")
	nome.Size = UDim2.new(1, 0, 0, 28)
	nome.BackgroundTransparency = 1
	nome.Font = Enum.Font.FredokaOne
	nome.TextScaled = true
	nome.TextColor3 = Color3.new(1, 1, 1)
	nome.TextStrokeTransparency = 0
	nome.Text = dados.nome
	nome.Parent = placa

	local fundo = Instance.new("Frame")
	fundo.Position = UDim2.fromOffset(0, 32)
	fundo.Size = UDim2.new(1, 0, 0, 20)
	fundo.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	fundo.Parent = placa

	local barra = Instance.new("Frame")
	barra.Size = UDim2.fromScale(1, 1)
	barra.BorderSizePixel = 0
	barra.BackgroundColor3 = Color3.fromRGB(90, 220, 110)
	barra.Parent = fundo

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = Color3.new(1, 1, 1)
	texto.TextStrokeTransparency = 0
	texto.ZIndex = 2
	texto.Parent = fundo

	placa.Parent = corpo
	return placa, barra, texto
end

local function criarCofre(dados, x)
	local t = dados.tamanho
	local escuro = dados.cor:Lerp(Color3.new(0, 0, 0), 0.35)

	local modelo = Instance.new("Model")
	modelo.Name = dados.nome
	local corpo = criarPeca(modelo, "Corpo", Vector3.new(t, t, t), Vector3.new(x, t / 2, 0), dados.cor, Enum.Material.Metal)
	criarPeca(modelo, "Porta", Vector3.new(t * 0.8, t * 0.8, 0.5), Vector3.new(x, t / 2, t / 2 + 0.2), escuro, Enum.Material.Metal)
	criarPeca(modelo, "TravaA", Vector3.new(t * 0.35, t * 0.06, 0.4), Vector3.new(x, t / 2, t / 2 + 0.6), Color3.fromRGB(240, 240, 240), Enum.Material.Metal)
	criarPeca(modelo, "TravaB", Vector3.new(t * 0.06, t * 0.35, 0.4), Vector3.new(x, t / 2, t / 2 + 0.6), Color3.fromRGB(240, 240, 240), Enum.Material.Metal)
	modelo.PrimaryPart = corpo

	local luz = Instance.new("PointLight")
	luz.Color = Color3.fromRGB(255, 200, 60)
	luz.Range = t * 2.5
	luz.Brightness = 0
	luz.Parent = corpo

	local placa, barra, texto = criarPlaca(corpo, dados)

	local clique = Instance.new("ClickDetector")
	clique.MaxActivationDistance = 40
	clique.Parent = modelo

	local vida = dados.vida
	local quebrado = false
	local danoPorJogador = {}

	local function atualizarAparencia()
		local proporcao = vida / dados.vida
		corpo.Color = dados.cor:Lerp(COR_QUASE_ESTOURANDO, 1 - proporcao)
		luz.Brightness = (1 - proporcao) * 6
		barra.Size = UDim2.fromScale(proporcao, 1)
		texto.Text = Config.abreviar(vida) .. " / " .. Config.abreviar(dados.vida)
	end

	local function mostrar(visivel)
		for _, peca in modelo:GetChildren() do
			if peca:IsA("BasePart") then
				peca.Transparency = if visivel then 0 else 1
				peca.CanCollide = visivel
			end
		end
		placa.Enabled = visivel
		luz.Enabled = visivel
		clique.MaxActivationDistance = if visivel then 40 else 0
	end

	-- Cada um ganha pela parte do dano que causou, com sorteio próprio.
	local function premiar()
		for jogador, dano in danoPorJogador do
			local placar = jogador:FindFirstChild("leaderstats")
			if jogador.Parent == Players and placar then
				local item = Config.sortearItem(aleatorio)
				local parte = dano / dados.vida
				local moedas = math.max(1, math.floor(dados.premio * parte * item.multiplicador))

				placar.Moedas.Value += moedas
				efeito:FireClient(jogador, "Premio", corpo.Position, moedas, item.nome, item.raridade, item.cor)

				if item.anunciar then
					efeito:FireAllClients("Anuncio", jogador.DisplayName .. " achou " .. item.nome .. "!", item.cor)
				end
			end
		end
	end

	local function estourar()
		quebrado = true

		local explosao = Instance.new("Explosion")
		explosao.Position = corpo.Position
		explosao.BlastRadius = t
		explosao.BlastPressure = 0
		explosao.DestroyJointRadiusPercent = 0 -- não mata o jogador
		explosao.ExplosionType = Enum.ExplosionType.NoCraters
		explosao.Parent = workspace

		mostrar(false)
		premiar()
		task.wait(Config.TEMPO_PARA_VOLTAR)

		vida = dados.vida
		table.clear(danoPorJogador)
		atualizarAparencia()
		mostrar(true)
		quebrado = false
	end

	clique.MouseClick:Connect(function(jogador)
		local placar = jogador:FindFirstChild("leaderstats")
		if quebrado or not placar then
			return
		end

		local agora = os.clock()
		if agora - (ultimoGolpe[jogador] or 0) < Config.INTERVALO_ENTRE_GOLPES then
			return
		end
		ultimoGolpe[jogador] = agora

		local dano = math.min(vida, Config.dano(placar["Força"].Value))
		vida -= dano
		danoPorJogador[jogador] = (danoPorJogador[jogador] or 0) + dano

		atualizarAparencia()
		efeito:FireAllClients("Golpe", modelo, dano)

		if vida <= 0 then
			estourar()
		end
	end)

	atualizarAparencia()
	modelo.Parent = workspace
end

-- Enfileira os cofres da esquerda para a direita, centralizados no mapa.
local ESPACO = 6
local largura = -ESPACO
for _, dados in Config.Cofres do
	largura += dados.tamanho + ESPACO
end

local x = -largura / 2
for _, dados in Config.Cofres do
	criarCofre(dados, x + dados.tamanho / 2)
	x += dados.tamanho + ESPACO
end
