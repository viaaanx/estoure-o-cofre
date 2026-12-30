-- Interface e efeitos: só aparência, nada daqui dá moeda.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local melhorarForca = ReplicatedStorage:WaitForChild("MelhorarForca")

local jogador = Players.LocalPlayer
local placar = jogador:WaitForChild("leaderstats")
local moedas = placar:WaitForChild("Moedas")
local forca = placar:WaitForChild("Força")
local renascimentos = placar:WaitForChild("Renascimentos")

-- Em primeira pessoa o mouse fica preso na mira, então no computador tudo tem tecla.
local TEM_TECLADO = UserInputService.KeyboardEnabled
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
local botaoMaximo = criarTexto("TextButton", UDim2.fromOffset(84, 64), UDim2.new(0.5, 190, 1, -110), Color3.new(1, 1, 1))
botaoMaximo.BackgroundTransparency = 0
botaoMaximo.Text = if TEM_TECLADO then "[Q] MÁX" else "MÁX"

for _, alvo in { botao, botaoMaximo } do
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 14)
	canto.Parent = alvo
	local margem = Instance.new("UIPadding")
	margem.PaddingTop = UDim.new(0, 10)
	margem.PaddingBottom = UDim.new(0, 10)
	margem.PaddingLeft = UDim.new(0, 14)
	margem.PaddingRight = UDim.new(0, 14)
	margem.Parent = alvo
end

local renda = criarTexto("TextLabel", UDim2.fromOffset(320, 22), UDim2.new(0.5, 0, 0, 88), Color3.fromRGB(150, 240, 160))
local objetivo = criarTexto("TextLabel", UDim2.fromOffset(420, 26), UDim2.new(0.5, 0, 1, -164), Color3.new(1, 1, 1))
local combo, escalaCombo = criarTexto("TextLabel", UDim2.fromOffset(200, 40), UDim2.new(0.5, 0, 0.62, 0), Color3.fromRGB(255, 140, 50))

local function pular(escala, tamanho)
	escala.Scale = tamanho
	animar(escala, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function atualizarTela()
	local custo = Config.custoDaForca(forca.Value)
	contador.Text = "$ " .. Config.abreviar(moedas.Value)
	botao.Text = (if TEM_TECLADO then "[E] " else "") .. "Força " .. forca.Value .. " > " .. (forca.Value + 1) .. "   $" .. Config.abreviar(custo)
	botao.BackgroundColor3 = if moedas.Value >= custo
		then Color3.fromRGB(50, 180, 80)
		else Color3.fromRGB(95, 95, 110)
	botaoMaximo.BackgroundColor3 = botao.BackgroundColor3

	local turbo = jogador:GetAttribute("Turbo") or 0
	renda.Text = "+$" .. string.format("%.1f", jogador:GetAttribute("Renda") or 0) .. "/s da vitrine"
	if turbo > 0 then
		renda.Text ..= string.format("  •  Turbo %d:%02d", turbo // 60, turbo % 60)
	end

	-- Sempre mostra o próximo passo.
	if renascimentos.Value < Config.MAXIMO_DE_RENASCIMENTOS and moedas.Value >= Config.custoDoRenascimento(renascimentos.Value) then
		objetivo.Text = if TEM_TECLADO then "Você já pode RENASCER! Aperte R" else "Você já pode RENASCER! Botão roxo à esquerda"
	elseif forca.Value == 1 and renascimentos.Value == 0 then
		objetivo.Text = if moedas.Value < custo
			then "Chegue perto do Cofre de Lata e soque até ele estourar!"
			elseif TEM_TECLADO then "Agora aperte E para ficar mais forte!"
			else "Agora toque em Força!"
	else
		objetivo.Text = ""
	end
end

local moedasAntes = moedas.Value
moedas.Changed:Connect(function(valor)
	atualizarTela()
	-- A renda de cada segundo não faz o contador pular, só os ganhos de verdade.
	if valor - moedasAntes > (jogador:GetAttribute("Renda") or 0) + 1 then
		pular(escalaContador, 1.3)
	end
	moedasAntes = valor
end)
renascimentos.Changed:Connect(atualizarTela)
jogador:GetAttributeChangedSignal("Turbo"):Connect(atualizarTela)
jogador:GetAttributeChangedSignal("Renda"):Connect(atualizarTela)

forca.Changed:Connect(function()
	atualizarTela()
	pular(escalaBotao, 1.15)
	tocar("rbxasset://sounds/electronicpingshort.wav", 0.6, 1.6)
end)

botao.Activated:Connect(function()
	melhorarForca:FireServer()
end)
botaoMaximo.Activated:Connect(function()
	melhorarForca:FireServer(true)
end)
UserInputService.InputBegan:Connect(function(entrada, naInterface)
	if naInterface then
		return
	end
	if entrada.KeyCode == Enum.KeyCode.E then
		melhorarForca:FireServer()
	elseif entrada.KeyCode == Enum.KeyCode.Q then
		melhorarForca:FireServer(true)
	end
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

local function numeroDeDano(posicao, dano, critico)
	local ponto = Instance.new("Attachment")
	ponto.Parent = workspace.Terrain
	ponto.WorldPosition = posicao

	local placa = Instance.new("BillboardGui")
	placa.Size = if critico then UDim2.fromOffset(190, 74) else UDim2.fromOffset(110, 44)
	placa.AlwaysOnTop = true
	placa.Adornee = ponto
	placa.Parent = ponto

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = if critico then Color3.fromRGB(255, 90, 40) else Color3.new(1, 1, 1)
	texto.TextStrokeTransparency = 0
	texto.Text = (if critico then "CRÍTICO! " else "-") .. Config.abreviar(dano)
	texto.Parent = placa

	animar(placa, 0.7, { StudsOffset = Vector3.new(0, 4, 0) })
	animar(texto, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
	Debris:AddItem(ponto, 0.8)
end

local function moedaVoando(posicao, atraso, cor)
	local moeda = Instance.new("Part")
	moeda.Shape = Enum.PartType.Cylinder
	moeda.Size = Vector3.new(0.3, 1.4, 1.4)
	moeda.Color = cor or AMARELO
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

function efeitos.Golpe(modelo, dano, critico, autor, sequencia)
	if not modelo or not modelo.PrimaryPart then
		return
	end
	-- Número e som só para quem bateu: com o servidor cheio, a tela ficaria ilegível.
	if autor == jogador then
		-- O número sai na frente dos olhos: o centro de um cofre grande fica fora da vista.
		local lugar = workspace.CurrentCamera.CFrame * CFrame.new((math.random() - 0.5) * 4, 0.8, -7)
		numeroDeDano(lugar.Position, dano, critico)
		tocar("rbxasset://sounds/snap.mp3", if critico then 0.8 else 0.4, 0.8 + sequencia * 0.012 + math.random() * 0.2)
		if sequencia >= 5 then
			mostrarTexto(combo, "COMBO x" .. sequencia, Color3.fromRGB(255, 140, 50), Config.TEMPO_DO_COMBO)
			pular(escalaCombo, 1.15)
		end
	end
	tremer(modelo)
end

function efeitos.Premio(posicao, quantia, nome, raridade, cor)
	mostrarTexto(aviso, raridade .. ": " .. nome .. "  +$" .. Config.abreviar(quantia), cor, 1.8)
	pular(escalaAviso, 1.6)
	task.spawn(tremerCamera)
	for indice = 1, 16 do
		task.spawn(moedaVoando, posicao, indice * 0.04, if indice % 4 == 0 then cor else nil)
	end
end

function efeitos.Anuncio(conteudo, cor)
	mostrarTexto(anuncio, conteudo, cor, 5)
end

function efeitos.Chuva(quantia, nome)
	mostrarTexto(anuncio, nome .. " fez chover moedas! +$" .. Config.abreviar(quantia), AMARELO, 5)
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if raiz then
		for indice = 1, 40 do
			local acima = Vector3.new(math.random(-25, 25), 35, math.random(-25, 25))
			task.delay(indice * 0.05, moedaVoando, raiz.Position + acima, 1 + indice * 0.01)
		end
	end
end

-- Os itens das vitrines giram devagar.
RunService.RenderStepped:Connect(function(intervalo)
	for _, item in CollectionService:GetTagged("ItemDaVitrine") do
		item.CFrame *= CFrame.Angles(0, intervalo * 1.5, 0)
	end
end)

efeito.OnClientEvent:Connect(function(tipo, ...)
	efeitos[tipo](...)
end)
