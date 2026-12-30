-- Os lotes atrás do spawn, onde os itens de cada jogador ficam à mostra.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Vitrine = {}

local LOTES_POR_FILA = 8
local FILAS = 2
local LARGURA, FUNDO = 24, 22
local COLUNAS = 4

local lotes = {}
local loteDe = {}

local function criarPeca(pai, tamanho, posicao, cor, material)
	local peca = Instance.new("Part")
	peca.Anchored = true
	peca.Size = tamanho
	peca.Position = posicao
	peca.Color = cor
	peca.Material = material
	peca.TopSurface = Enum.SurfaceType.Smooth
	peca.BottomSurface = Enum.SurfaceType.Smooth
	peca.Parent = pai
	return peca
end

local function criarTexto(pai, distancia, tamanho)
	local placa = Instance.new("BillboardGui")
	placa.Size = tamanho
	placa.MaxDistance = distancia
	placa.Adornee = pai
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = Color3.new(1, 1, 1)
	texto.TextStrokeTransparency = 0
	texto.Parent = placa
	placa.Parent = pai
	return texto, placa
end

function Vitrine.iniciar()
	local pasta = Instance.new("Folder")
	pasta.Name = "Vitrines"
	pasta.Parent = workspace

	for fila = 1, FILAS do
		for coluna = 1, LOTES_POR_FILA do
			local x = (coluna - (LOTES_POR_FILA + 1) / 2) * (LARGURA + 4)
			local z = 85 + (fila - 1) * (FUNDO + 14)
			local modelo = Instance.new("Model")
			modelo.Name = "Lote"
			local piso = criarPeca(modelo, Vector3.new(LARGURA, 0.4, FUNDO), Vector3.new(x, 0.2, z), Color3.fromRGB(45, 48, 70), Enum.Material.SmoothPlastic)
			criarPeca(modelo, Vector3.new(LARGURA, 0.5, 0.5), Vector3.new(x, 0.45, z - FUNDO / 2), Color3.fromRGB(255, 205, 50), Enum.Material.Neon)
			local texto, placa = criarTexto(piso, 140, UDim2.fromOffset(220, 40))
			placa.StudsOffsetWorldSpace = Vector3.new(0, 10, 0)
			texto.Text = "Vitrine livre"
			modelo.Parent = pasta
			table.insert(lotes, { modelo = modelo, texto = texto, centro = Vector3.new(x, 0.4, z) })
		end
	end
end

local function limpar(lote)
	if lote.itens then
		lote.itens:Destroy()
		lote.itens = nil
	end
	lote.assinatura = nil
end

function Vitrine.reservar(jogador)
	for _, lote in lotes do
		if not lote.dono then
			lote.dono = jogador
			loteDe[jogador] = lote
			lote.texto.Text = "Vitrine de " .. jogador.DisplayName
			return
		end
	end
end

function Vitrine.liberar(jogador)
	local lote = loteDe[jogador]
	if lote then
		limpar(lote)
		lote.dono = nil
		lote.texto.Text = "Vitrine livre"
		loteDe[jogador] = nil
	end
end

function Vitrine.mostrar(jogador, lista, vagas)
	local lote = loteDe[jogador]
	if not lote then
		return
	end

	-- Cópias repetidas não mudam o que aparece, então só remonta quando precisa.
	local chaves = { tostring(vagas) }
	for _, entrada in lista do
		table.insert(chaves, entrada.chave)
	end
	local assinatura = table.concat(chaves, ",")
	if lote.assinatura == assinatura then
		return
	end
	limpar(lote)
	lote.assinatura = assinatura

	local pasta = Instance.new("Folder")
	pasta.Name = "Itens"
	for indice = 1, vagas do
		local coluna = (indice - 1) % COLUNAS
		local linha = (indice - 1) // COLUNAS
		local base = lote.centro + Vector3.new((coluna - (COLUNAS - 1) / 2) * 5.5, 0, -6 + linha * 6)
		criarPeca(pasta, Vector3.new(3, 2, 3), base + Vector3.new(0, 1, 0), Color3.fromRGB(235, 235, 245), Enum.Material.Marble)

		local entrada = lista[indice]
		if entrada then
			local item = Config.Itens[entrada.item]
			local peca = criarPeca(pasta, Vector3.new(1.6, 1.6, 1.6), base + Vector3.new(0, 3.6, 0), item.cor, Enum.Material.Neon)
			peca.CanCollide = false
			CollectionService:AddTag(peca, "ItemDaVitrine")
			local miolo = criarPeca(pasta, Vector3.new(2.3, 0.3, 2.3), base + Vector3.new(0, 2.2, 0), Config.Cofres[entrada.cofre].cor, Enum.Material.Metal)
			miolo.CanCollide = false
			local texto, placa = criarTexto(peca, 45, UDim2.fromOffset(130, 26))
			placa.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
			texto.Text = Config.nomeDoItem(entrada.cofre, entrada.item)
			texto.TextColor3 = item.cor
		end
	end
	pasta.Parent = lote.modelo
	lote.itens = pasta
end

return Vitrine
