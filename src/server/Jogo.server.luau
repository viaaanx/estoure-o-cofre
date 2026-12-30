-- Tudo que vale moeda é decidido aqui, no servidor. O cliente só mostra os efeitos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local melhorarForca = ReplicatedStorage:WaitForChild("MelhorarForca")
local socar = ReplicatedStorage:WaitForChild("Socar")
local acao = ReplicatedStorage:WaitForChild("Acao")

local Servidor = script.Parent:WaitForChild("Servidor")
local Dados = require(Servidor.Dados)
local Estado = require(Servidor.Estado)
local Loja = require(Servidor.Loja)
local Mapa = require(Servidor.Mapa)
local Vitrine = require(Servidor.Vitrine)

local COR_QUASE_ESTOURANDO = Color3.fromRGB(255, 40, 40)
local OURO = Color3.fromRGB(255, 205, 50)
local aleatorio = Random.new()
local ultimoGolpe = {}
local combos = {}
local cofres = {}
local cofrePorModelo = {}

local pastaDosCofres = Instance.new("Folder")
pastaDosCofres.Name = "Cofres"
pastaDosCofres.Parent = workspace

---------------------------------------------------------------- jogadores

local function criarPlacar(jogador)
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in { "Moedas", "Força", "Renascimentos" } do
		local valor = Instance.new("IntValue")
		valor.Name = nome
		valor.Parent = placar
	end
	return placar
end

-- Presente do dia e o que a vitrine rendeu com o jogador fora.
local function darBoasVindas(jogador, dados, ultimaVez)
	local agora = os.time()
	local avisos = {}

	if ultimaVez > 0 then
		local segundos = math.clamp(agora - ultimaVez, 0, Config.HORAS_FORA * 3600)
		local ganho = math.floor(Estado.renda(jogador) * segundos * Config.RENDA_FORA)
		if ganho > 0 then
			Estado.ganhar(jogador, ganho)
			table.insert(avisos, "Sua vitrine rendeu $" .. Config.abreviar(ganho))
		end
	end

	local hoje = agora // 86400
	if hoje > dados.presenteDia then
		dados.sequencia = if hoje == dados.presenteDia + 1 then dados.sequencia + 1 else 1
		dados.presenteDia = hoje
		local presente = Config.presenteDiario(dados.sequencia, dados.renascimentos, Estado.temPasse(jogador, "VIP"))
		Estado.ganhar(jogador, presente)
		table.insert(avisos, "Presente do dia " .. dados.sequencia .. ": +$" .. Config.abreviar(presente))
	end

	if #avisos > 0 then
		efeito:FireClient(jogador, "Anuncio", table.concat(avisos, "  •  "), OURO)
	end
end

local function prepararJogador(jogador)
	local dados = Dados.carregar(jogador)
	if not dados then
		return
	end

	local ultimaVez = dados.ultimaVez -- guarda antes que um salvamento atualize
	local placar = criarPlacar(jogador)
	Vitrine.reservar(jogador)
	Loja.carregarPasses(jogador)
	if not Dados.pegar(jogador) then
		Vitrine.liberar(jogador) -- saiu enquanto carregava
		return
	end

	placar.Moedas.Value = dados.moedas
	placar["Força"].Value = dados.forca
	placar.Renascimentos.Value = dados.renascimentos
	placar.Parent = jogador
	Estado.publicar(jogador)
	Estado.publicarColecao(jogador)
	darBoasVindas(jogador, dados, ultimaVez)
end

local function despedir(jogador)
	ultimoGolpe[jogador] = nil
	combos[jogador] = nil
	Vitrine.liberar(jogador)
	Estado.esquecer(jogador)
	Dados.encerrar(jogador)
end

melhorarForca.OnServerEvent:Connect(function(jogador, maximo)
	Estado.melhorarForca(jogador, maximo == true)
end)

acao.OnServerEvent:Connect(function(jogador, tipo, valor)
	if tipo == "Renascer" then
		if Estado.renascer(jogador) then
			local vezes = jogador.leaderstats.Renascimentos.Value
			efeito:FireAllClients("Anuncio", jogador.DisplayName .. " renasceu! (" .. vezes .. ")", Color3.fromRGB(200, 120, 255))
		end
	elseif tipo == "Luva" and Estado.temPasse(jogador, "LuvaAutomatica") then
		jogador:SetAttribute("LuvaLigada", not jogador:GetAttribute("LuvaLigada"))
	elseif tipo == "Comprar" then
		Loja.comprar(jogador, valor)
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

local function criarCofre(indiceDoCofre, dados, x)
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

	modelo:SetAttribute("VidaMaxima", dados.vida)

	local vida = dados.vida
	local quebrado = false
	local danoPorJogador = {}

	local function atualizarAparencia()
		local proporcao = vida / dados.vida
		modelo:SetAttribute("Vida", vida)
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
				peca.CanQuery = visivel -- estourado, sai da mira
			end
		end
		placa.Enabled = visivel
		luz.Enabled = visivel
	end

	-- Cada um ganha pela parte do dano que causou, com sorteio próprio.
	local function premiar()
		for jogador, dano in danoPorJogador do
			local progresso = Dados.pegar(jogador)
			if progresso then
				local item, indiceDoItem = Config.sortearItem(aleatorio)
				local parte = dano / dados.vida
				local bonus = Estado.multiplicadorDeMoedas(jogador, progresso)
				local moedas = math.max(1, math.floor(dados.premio * parte * item.multiplicador * bonus))
				local nome = item.nome

				Estado.ganhar(jogador, moedas)
				-- Só guarda item quem fez pelo menos 5% do estrago.
				if item.colecionavel and parte >= 0.05 then
					nome = Config.nomeDoItem(indiceDoCofre, indiceDoItem)
					Estado.guardarItem(jogador, indiceDoCofre, indiceDoItem)
				end
				efeito:FireClient(jogador, "Premio", corpo.Position, moedas, nome, item.raridade, item.cor)

				if item.anunciar then
					efeito:FireAllClients("Anuncio", jogador.DisplayName .. " achou " .. nome .. "!", item.cor)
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

	-- Da posição até a parede mais próxima, não até o centro: os cofres têm tamanhos bem diferentes.
	local function distanciaAte(posicao)
		local d = posicao - corpo.Position
		local fora = Vector3.new(
			math.max(0, math.abs(d.X) - t / 2),
			math.max(0, math.abs(d.Y) - t / 2),
			math.max(0, math.abs(d.Z) - t / 2)
		)
		return fora.Magnitude
	end

	local function golpear(jogador)
		local progresso = Dados.pegar(jogador)
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if quebrado or not progresso or not raiz then
			return
		end
		-- A folga cobre a diferença entre a câmera e o corpo, e o atraso da rede.
		if distanciaAte(raiz.Position) > Config.ALCANCE_DO_SOCO + 4 then
			return
		end

		local agora = os.clock()
		local intervalo = agora - (ultimoGolpe[jogador] or 0)
		if intervalo < Config.INTERVALO_ENTRE_GOLPES then
			return
		end
		ultimoGolpe[jogador] = agora

		local combo = if intervalo <= Config.TEMPO_DO_COMBO then math.min((combos[jogador] or 0) + 1, Config.COMBO_MAXIMO) else 0
		combos[jogador] = combo

		local critico = aleatorio:NextNumber() < Config.CHANCE_DE_CRITICO
		local dano = Config.dano(progresso.forca, progresso.renascimentos, progresso.turbo > 0)
		dano = math.floor(dano * (1 + combo / 100) * (if critico then Config.MULTIPLICADOR_CRITICO else 1))
		dano = math.min(vida, math.max(1, dano))
		vida -= dano
		danoPorJogador[jogador] = (danoPorJogador[jogador] or 0) + dano

		atualizarAparencia()
		efeito:FireAllClients("Golpe", modelo, dano, critico, jogador, combo)

		if vida <= 0 then
			estourar()
		end
	end

	atualizarAparencia()
	modelo.Parent = pastaDosCofres
	local cofre = { distanciaAte = distanciaAte, golpear = golpear, inteiro = function()
		return not quebrado
	end }
	table.insert(cofres, cofre)
	cofrePorModelo[modelo] = cofre
end

-- Enfileira os cofres da esquerda para a direita, centralizados no mapa.
local ESPACO = 6
local largura = -ESPACO
for _, dados in Config.Cofres do
	largura += dados.tamanho + ESPACO
end

local x = -largura / 2
for indice, dados in Config.Cofres do
	criarCofre(indice, dados, x + dados.tamanho / 2)
	x += dados.tamanho + ESPACO
end

---------------------------------------------------------------- partida

-- O cliente só diz em qual cofre mirou. Distância, ritmo e dano são conferidos em golpear.
socar.OnServerEvent:Connect(function(jogador, modelo)
	local cofre = modelo and cofrePorModelo[modelo]
	if cofre then
		cofre.golpear(jogador)
	end
end)

Mapa.iniciar(largura)
Vitrine.iniciar()
Dados.iniciar()
Loja.iniciar()

Players.PlayerAdded:Connect(prepararJogador)
Players.PlayerRemoving:Connect(despedir)
for _, jogador in Players:GetPlayers() do
	task.spawn(prepararJogador, jogador)
end

-- Uma vez por segundo: renda da vitrine e relógio do turbo.
task.spawn(function()
	while true do
		task.wait(1)
		for _, jogador in Players:GetPlayers() do
			local dados = Dados.pegar(jogador)
			if dados and jogador:FindFirstChild("leaderstats") then
				local total = dados.sobra + Estado.renda(jogador)
				local inteiras = math.floor(total)
				dados.sobra = total - inteiras
				if dados.turbo > 0 then
					dados.turbo -= 1
				end
				Estado.ganhar(jogador, inteiras)
			end
		end
	end
end)

-- Luva Automática: bate no cofre inteiro mais próximo.
task.spawn(function()
	while true do
		task.wait(Config.INTERVALO_DA_LUVA)
		for _, jogador in Players:GetPlayers() do
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if raiz and jogador:GetAttribute("LuvaLigada") and Estado.temPasse(jogador, "LuvaAutomatica") then
				local perto, menor = nil, Config.ALCANCE_DA_LUVA
				for _, cofre in cofres do
					local distancia = cofre.distanciaAte(raiz.Position)
					if cofre.inteiro() and distancia < menor then
						perto, menor = cofre, distancia
					end
				end
				if perto then
					task.spawn(perto.golpear, jogador)
				end
			end
		end
	end
end)
