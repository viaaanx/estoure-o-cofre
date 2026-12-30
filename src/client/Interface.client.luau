-- Interface e efeitos: só aparência, nada daqui dá moeda.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local melhorarForca = ReplicatedStorage:WaitForChild("MelhorarForca")

local jogador = Players.LocalPlayer
local placar = jogador:WaitForChild("leaderstats")
local moedas = placar:WaitForChild("Moedas")
local forca = placar:WaitForChild("Força")

local AMARELO = Color3.fromRGB(255, 205, 50)

local function animar(objeto, tempo, alvo, estilo)
	local info = TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local animacao = TweenService:Create(objeto, info, alvo)
	animacao:Play()
	return animacao
end

local function tocar(id, volume, velocidade)
	local som = Instance.new("Sound")
	som.SoundId = id
	som.Volume = volume
	som.PlaybackSpeed = velocidade
	som.Parent = workspace
	som:Play()
	Debris:AddItem(som, 3)
end

---------------------------------------------------------------- tela

local tela = Instance.new("ScreenGui")
tela.Name = "Interface"
tela.ResetOnSpawn = false
tela.Parent = jogador:WaitForChild("PlayerGui")

local function criarTexto(classe, tamanho, posicao, cor)
	local texto = Instance.new(classe)
	texto.AnchorPoint = Vector2.new(0.5, 0.5)
	texto.Size = tamanho
	texto.Position = posicao
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = cor
	texto.TextStrokeTransparency = 0
	texto.Text = ""
	texto.Parent = tela

	local escala = Instance.new("UIScale")
	escala.Parent = texto
	return texto, escala
end

local contador, escalaContador = criarTexto("TextLabel", UDim2.fromOffset(320, 56), UDim2.new(0.5, 0, 0, 50), AMARELO)
local aviso, escalaAviso = criarTexto("TextLabel", UDim2.fromScale(0.6, 0.1), UDim2.fromScale(0.5, 0.3), Color3.new(1, 1, 1))
local anuncio = criarTexto("TextLabel", UDim2.fromScale(0.7, 0.06), UDim2.fromScale(0.5, 0.18), Color3.new(1, 1, 1))

local botao, escalaBotao = criarTexto("TextButton", UDim2.fromOffset(280, 64), UDim2.new(0.5, 0, 1, -110), Color3.new(1, 1, 1))
botao.BackgroundTransparency = 0
local canto = Instance.new("UICorner")
canto.CornerRadius = UDim.new(0, 14)
canto.Parent = botao
local margem = Instance.new("UIPadding")
margem.PaddingTop = UDim.new(0, 10)
margem.PaddingBottom = UDim.new(0, 10)
margem.PaddingLeft = UDim.new(0, 14)
margem.PaddingRight = UDim.new(0, 14)
margem.Parent = botao

local function pular(escala, tamanho)
	escala.Scale = tamanho
	animar(escala, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function atualizarTela()
	local custo = Config.custoDaForca(forca.Value)
	contador.Text = "$ " .. Config.abreviar(moedas.Value)
	botao.Text = "Força " .. forca.Value .. " > " .. (forca.Value + 1) .. "   $" .. Config.abreviar(custo)
	botao.BackgroundColor3 = if moedas.Value >= custo
		then Color3.fromRGB(50, 180, 80)
		else Color3.fromRGB(95, 95, 110)
end

moedas.Changed:Connect(function()
	atualizarTela()
	pular(escalaContador, 1.3)
end)

forca.Changed:Connect(function()
	atualizarTela()
	pular(escalaBotao, 1.15)
	tocar("rbxasset://sounds/electronicpingshort.wav", 0.6, 1.6)
end)

botao.Activated:Connect(function()
	melhorarForca:FireServer()
end)

atualizarTela()

---------------------------------------------------------------- efeitos

local origens = {}

local function tremer(modelo)
	origens[modelo] = origens[modelo] or modelo:GetPivot()
	local origem = origens[modelo]
	local angulo = math.rad(math.random(3, 7)) * (if math.random() < 0.5 then -1 else 1)
	modelo:PivotTo(origem * CFrame.Angles(0, 0, angulo))
	task.wait(0.05)
	modelo:PivotTo(origem)
end

local function numeroDeDano(posicao, dano)
	local ponto = Instance.new("Attachment")
	ponto.Parent = workspace.Terrain
	ponto.WorldPosition = posicao

	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromOffset(110, 44)
	placa.AlwaysOnTop = true
	placa.Adornee = ponto
	placa.Parent = ponto

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = Color3.new(1, 1, 1)
	texto.TextStrokeTransparency = 0
	texto.Text = "-" .. Config.abreviar(dano)
	texto.Parent = placa

	animar(placa, 0.7, { StudsOffset = Vector3.new(0, 4, 0) })
	animar(texto, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
	Debris:AddItem(ponto, 0.8)
end

local function moedaVoando(posicao, atraso)
	local moeda = Instance.new("Part")
	moeda.Shape = Enum.PartType.Cylinder
	moeda.Size = Vector3.new(0.3, 1.4, 1.4)
	moeda.Color = AMARELO
	moeda.Material = Enum.Material.Neon
	moeda.CFrame = CFrame.new(posicao) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	moeda.CanTouch = false
	moeda.CanQuery = false
	moeda.Parent = workspace
	moeda.AssemblyLinearVelocity = Vector3.new(math.random(-28, 28), math.random(45, 75), math.random(-10, 40))
	moeda.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), math.random(-20, 20), math.random(-20, 20))
	Debris:AddItem(moeda, 5)

	task.wait(1 + atraso)

	-- Depois de cair, a moeda é puxada para o jogador.
	moeda.Anchored = true
	moeda.CanCollide = false
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if raiz then
		animar(moeda, 0.25, { Position = raiz.Position, Size = Vector3.new(0.1, 0.5, 0.5) }).Completed:Wait()
		tocar("rbxasset://sounds/electronicpingshort.wav", 0.25, 1 + atraso)
	end
	moeda:Destroy()
end

local function tremerCamera()
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not humanoide then
		return
	end
	for forcaDoTremor = 8, 1, -1 do
		local limite = forcaDoTremor / 14
		humanoide.CameraOffset = Vector3.new((math.random() - 0.5) * limite * 2, (math.random() - 0.5) * limite * 2, 0)
		task.wait(0.03)
	end
	humanoide.CameraOffset = Vector3.zero
end

local vezDoTexto = {}

local function mostrarTexto(texto, conteudo, cor, tempo)
	vezDoTexto[texto] = (vezDoTexto[texto] or 0) + 1
	local vez = vezDoTexto[texto]
	texto.Text = conteudo
	texto.TextColor3 = cor
	task.delay(tempo, function()
		if vezDoTexto[texto] == vez then
			texto.Text = ""
		end
	end)
end

local efeitos = {}

function efeitos.Golpe(modelo, dano)
	if not modelo or not modelo.PrimaryPart then
		return
	end
	local corpo = modelo.PrimaryPart
	local lado = (math.random() - 0.5) * corpo.Size.X
	numeroDeDano(corpo.Position + Vector3.new(lado, 0, corpo.Size.Z / 2 + 1), dano)
	tocar("rbxasset://sounds/snap.mp3", 0.4, 0.8 + math.random() * 0.4)
	tremer(modelo)
end

function efeitos.Premio(posicao, quantia, nome, raridade, cor)
	mostrarTexto(aviso, raridade .. ": " .. nome .. "  +$" .. Config.abreviar(quantia), cor, 1.8)
	pular(escalaAviso, 1.6)
	task.spawn(tremerCamera)
	for indice = 1, 16 do
		task.spawn(moedaVoando, posicao, indice * 0.04)
	end
end

function efeitos.Anuncio(conteudo, cor)
	mostrarTexto(anuncio, conteudo, cor, 5)
end

efeito.OnClientEvent:Connect(function(tipo, ...)
	efeitos[tipo](...)
end)
