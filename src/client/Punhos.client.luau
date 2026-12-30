-- Primeira pessoa: os dois punhos na frente da câmera, a mira e o soco.
-- Aqui só se pede o golpe. Quem decide se acertou e quanto tirou é o servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local socar = ReplicatedStorage:WaitForChild("Socar")

local jogador = Players.LocalPlayer
local pastaDosCofres = workspace:WaitForChild("Cofres")

local TEMPO_DO_SOCO = 0.24
local INTERVALO_DO_SOCO = 0.1
local CAMPO_DE_VISAO = 75
local VERMELHO = Color3.fromRGB(215, 45, 50)
local BRANCO = Color3.new(1, 1, 1)

jogador.CameraMode = Enum.CameraMode.LockFirstPerson

---------------------------------------------------------------- punhos

local maos = Instance.new("Folder")
maos.Name = "Punhos"
maos.Parent = workspace

local function criarPeca(nome, tamanho, formato)
	local peca = Instance.new("Part")
	peca.Name = nome
	peca.Shape = formato or Enum.PartType.Block
	peca.Size = tamanho
	peca.Material = Enum.Material.SmoothPlastic
	peca.TopSurface = Enum.SurfaceType.Smooth
	peca.BottomSurface = Enum.SurfaceType.Smooth
	peca.Anchored = true
	peca.CanCollide = false
	peca.CanTouch = false
	peca.CanQuery = false
	peca.CastShadow = false
	peca.Parent = maos
	return peca
end

-- Tudo é pequeno e bem perto da câmera, para a mão não entrar no cofre.
-- lado: -1 é a mão esquerda, 1 é a direita. -Z é para a frente.
local function criarPunho(lado)
	local punho = { lado = lado, inicio = -1, pele = {}, pecas = {} }

	local function juntar(peca, posicao, ehPele)
		table.insert(punho.pecas, { peca = peca, posicao = posicao })
		if ehPele then
			table.insert(punho.pele, peca)
		end
	end

	juntar(criarPeca("Palma", Vector3.new(0.35, 0.27, 0.26)), CFrame.new(0, 0, 0), true)
	for dedo = 1, 4 do
		local x = (dedo - 2.5) * 0.092
		juntar(criarPeca("NoDoDedo", Vector3.new(0.115, 0.115, 0.115), Enum.PartType.Ball), CFrame.new(x, 0.115, -0.13), true)
		juntar(criarPeca("Dedo", Vector3.new(0.08, 0.25, 0.14)), CFrame.new(x, -0.005, -0.18), true)
	end
	juntar(criarPeca("Polegar", Vector3.new(0.1, 0.11, 0.25)), CFrame.new(-lado * 0.19, -0.05, -0.12) * CFrame.Angles(0, lado * 0.45, 0), true)
	-- O cilindro do Roblox deita no eixo X, por isso o giro.
	local deitado = CFrame.Angles(0, math.rad(90), 0)
	juntar(criarPeca("Braco", Vector3.new(2.4, 0.25, 0.25), Enum.PartType.Cylinder), CFrame.new(0, -0.01, 1.3) * deitado, true)
	local faixa = criarPeca("Faixa", Vector3.new(0.14, 0.29, 0.29), Enum.PartType.Cylinder)
	faixa.Color = BRANCO
	juntar(faixa, CFrame.new(0, -0.01, 0.2) * deitado, false)
	return punho
end

local esquerda, direita = criarPunho(-1), criarPunho(1)
local punhos = { esquerda, direita }

-- As mãos têm a cor do avatar, ou viram luvas vermelhas com a Luva Automática.
local function pintar()
	local comLuva = jogador:GetAttribute("Passe_LuvaAutomatica") == true
	local personagem = jogador.Character
	local cores = personagem and personagem:FindFirstChildOfClass("BodyColors")
	for _, punho in punhos do
		local cor = Color3.fromRGB(234, 184, 146)
		if cores then
			cor = if punho.lado < 0 then cores.LeftArmColor3 else cores.RightArmColor3
		end
		for _, peca in punho.pele do
			peca.Color = if comLuva and peca.Name ~= "Braco" then VERMELHO else cor
		end
	end
end

local function aoNascer(personagem)
	pintar()
	personagem.ChildAdded:Connect(function(filho)
		if filho:IsA("BodyColors") then
			filho.Changed:Connect(pintar)
			pintar()
		end
	end)
end
jogador.CharacterAdded:Connect(aoNascer)
if jogador.Character then
	aoNascer(jogador.Character)
end
jogador.CharacterAppearanceLoaded:Connect(pintar)
jogador:GetAttributeChangedSignal("Passe_LuvaAutomatica"):Connect(pintar)

local proximo, ultimoSoco, tranco = direita, 0, 0

local function animarSoco()
	proximo.inicio = os.clock()
	ultimoSoco = os.clock()
	proximo = if proximo == direita then esquerda else direita
end

---------------------------------------------------------------- mira

local tela = Instance.new("ScreenGui")
tela.Name = "Mira"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.Parent = jogador:WaitForChild("PlayerGui")

local ponto = Instance.new("Frame")
ponto.AnchorPoint = Vector2.new(0.5, 0.5)
ponto.Position = UDim2.fromScale(0.5, 0.5)
ponto.Size = UDim2.fromOffset(8, 8)
ponto.BackgroundColor3 = BRANCO
ponto.Parent = tela
local redondo = Instance.new("UICorner")
redondo.CornerRadius = UDim.new(1, 0)
redondo.Parent = ponto
local contorno = Instance.new("UIStroke")
contorno.Thickness = 2
contorno.Parent = ponto

-- Nome e vida do cofre mirado: de perto, a placa em cima dele fica fora da vista.
local alvoNaTela = Instance.new("Frame")
alvoNaTela.AnchorPoint = Vector2.new(0.5, 0)
alvoNaTela.Position = UDim2.new(0.5, 0, 0.5, 26)
alvoNaTela.Size = UDim2.fromOffset(240, 46)
alvoNaTela.BackgroundTransparency = 1
alvoNaTela.Visible = false
alvoNaTela.Parent = tela

local function criarTexto(tamanho, posicao)
	local texto = Instance.new("TextLabel")
	texto.Size = tamanho
	texto.Position = posicao
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = BRANCO
	texto.TextStrokeTransparency = 0
	texto.ZIndex = 3
	texto.Parent = alvoNaTela
	return texto
end
local nomeDoAlvo = criarTexto(UDim2.new(1, 0, 0, 22), UDim2.new())
local vidaDoAlvo = criarTexto(UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 25))
local fundoDaVida = Instance.new("Frame")
fundoDaVida.Position = UDim2.fromOffset(0, 24)
fundoDaVida.Size = UDim2.new(1, 0, 0, 20)
fundoDaVida.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
fundoDaVida.BorderSizePixel = 0
fundoDaVida.Parent = alvoNaTela
local barraDaVida = Instance.new("Frame")
barraDaVida.Size = UDim2.fromScale(1, 1)
barraDaVida.BackgroundColor3 = Color3.fromRGB(90, 220, 110)
barraDaVida.BorderSizePixel = 0
barraDaVida.ZIndex = 2
barraDaVida.Parent = fundoDaVida

local function mirar()
	local camera = workspace.CurrentCamera
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = { pastaDosCofres }
	local batida = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * 60, filtro)
	if not batida then
		return nil, false, nil
	end
	local cofre = batida.Instance:FindFirstAncestorOfClass("Model")
	return cofre, batida.Distance <= Config.ALCANCE_DO_SOCO, batida.Position
end

---------------------------------------------------------------- faíscas

local lugarDaFaisca = Instance.new("Attachment")
lugarDaFaisca.Parent = workspace.Terrain
local faiscas = Instance.new("ParticleEmitter")
faiscas.Enabled = false
faiscas.Color = ColorSequence.new(Color3.fromRGB(255, 220, 110))
faiscas.LightEmission = 0.8
faiscas.Size = NumberSequence.new(0.35, 0)
faiscas.Lifetime = NumberRange.new(0.2, 0.4)
faiscas.Speed = NumberRange.new(8, 16)
faiscas.SpreadAngle = Vector2.new(180, 180)
faiscas.Parent = lugarDaFaisca

---------------------------------------------------------------- soco

local function mouseNaMira()
	return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not jogador:GetAttribute("PainelAberto")
end

local function darSoco()
	if os.clock() - ultimoSoco < INTERVALO_DO_SOCO then
		return
	end
	animarSoco()
	local cofre, alcanca, lugar = mirar()
	if cofre and alcanca then
		socar:FireServer(cofre)
		lugarDaFaisca.WorldPosition = lugar
	end
end

UserInputService.InputBegan:Connect(function(entrada, naInterface)
	if naInterface then
		return
	end
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 then
		if mouseNaMira() then
			darSoco()
		end
	elseif entrada.KeyCode == Enum.KeyCode.ButtonR2 then
		darSoco()
	end
end)

-- No celular o soco tem botão próprio, para o dedo que gira a câmera não bater sem querer.
if UserInputService.TouchEnabled then
	local botao = Instance.new("TextButton")
	botao.AnchorPoint = Vector2.new(1, 1)
	botao.Position = UDim2.new(1, -130, 1, -30)
	botao.Size = UDim2.fromOffset(96, 96)
	botao.BackgroundColor3 = VERMELHO
	botao.Font = Enum.Font.FredokaOne
	botao.TextSize = 22
	botao.TextColor3 = BRANCO
	botao.Text = "SOCAR"
	botao.Parent = tela
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(1, 0)
	canto.Parent = botao
	botao.InputBegan:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch then
			darSoco()
		end
	end)
end

efeito.OnClientEvent:Connect(function(tipo, _, _, critico, autor)
	if tipo ~= "Golpe" or autor ~= jogador then
		return
	end
	-- Golpe da Luva Automática: ninguém clicou, então o punho se mexe agora.
	if jogador:GetAttribute("LuvaLigada") and os.clock() - ultimoSoco > 0.18 then
		animarSoco()
		local _, alcanca, lugar = mirar()
		if alcanca then
			lugarDaFaisca.WorldPosition = lugar
		end
	end
	tranco = if critico then 5 else 2
	faiscas:Emit(if critico then 24 else 8)
end)

---------------------------------------------------------------- a cada quadro

local passo, balanco = 0, Vector2.zero
local direcaoAntes = nil

local function atualizar(intervalo)
	local camera = workspace.CurrentCamera
	local agora = os.clock()

	tranco *= math.exp(-14 * intervalo)
	camera.FieldOfView = CAMPO_DE_VISAO - tranco

	-- As mãos balançam ao andar e ficam um pouco para trás quando a câmera gira.
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local vivo = humanoide ~= nil and humanoide.Health > 0
	local andando = if humanoide then humanoide.MoveDirection.Magnitude else 0
	passo += intervalo * (2 + andando * 8)
	local amplitude = 0.008 + andando * 0.022

	local giro = if direcaoAntes then camera.CFrame:VectorToObjectSpace(direcaoAntes) else Vector3.new(0, 0, -1)
	direcaoAntes = camera.CFrame.LookVector
	local alvo = Vector2.new(math.clamp(giro.X, -0.15, 0.15), math.clamp(giro.Y, -0.15, 0.15))
	balanco = balanco:Lerp(alvo, 1 - math.exp(-12 * intervalo))

	for _, punho in punhos do
		local fase = passo + (if punho.lado > 0 then math.pi else 0)
		local descanso = Vector3.new(
			punho.lado * 0.55 + balanco.X,
			-0.48 + math.sin(fase) * amplitude + balanco.Y,
			-1.05
		)
		local avanco = 0
		local progresso = (agora - punho.inicio) / TEMPO_DO_SOCO
		if progresso < 0.3 then
			avanco = math.sin(progresso / 0.3 * math.pi / 2) -- vai rápido
		elseif progresso < 1 then
			avanco = math.cos((progresso - 0.3) / 0.7 * math.pi / 2) -- volta devagar
		end

		local lugar = descanso:Lerp(Vector3.new(punho.lado * 0.08, -0.14, -1.75), avanco)
		local angulo = CFrame.Angles(
			math.rad(42 - 30 * avanco),
			punho.lado * math.rad(14 + 8 * avanco),
			punho.lado * math.rad(8 - 20 * avanco)
		)
		local base = camera.CFrame * CFrame.new(lugar) * angulo
		for _, item in punho.pecas do
			item.peca.CFrame = base * item.posicao
			item.peca.LocalTransparencyModifier = if vivo then 0 else 1
		end
	end

	local travado = mouseNaMira()
	UserInputService.MouseIconEnabled = not travado
	ponto.Visible = travado or UserInputService.TouchEnabled

	local cofre, alcanca = mirar()
	local vida = cofre and cofre:GetAttribute("Vida")
	alvoNaTela.Visible = vida ~= nil and ponto.Visible
	ponto.BackgroundColor3 = if cofre and alcanca then Color3.fromRGB(255, 90, 60) else BRANCO
	if cofre and vida then
		local maxima = cofre:GetAttribute("VidaMaxima")
		nomeDoAlvo.Text = if alcanca then cofre.Name else cofre.Name .. ": chegue mais perto"
		vidaDoAlvo.Text = Config.abreviar(vida) .. " / " .. Config.abreviar(maxima)
		barraDaVida.Size = UDim2.fromScale(vida / maxima, 1)
	end
end

RunService:BindToRenderStep("Punhos", Enum.RenderPriority.Camera.Value + 1, atualizar)
