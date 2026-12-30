-- Cenário: luz, praça e o cofre-forte atrás dos cofres. Só aparência.
local Lighting = game:GetService("Lighting")

local Mapa = {}

local function peca(pai, tamanho, posicao, cor, material)
	local nova = Instance.new("Part")
	nova.Anchored = true
	nova.Size = tamanho
	nova.Position = posicao
	nova.Color = cor
	nova.Material = material
	nova.TopSurface = Enum.SurfaceType.Smooth
	nova.BottomSurface = Enum.SurfaceType.Smooth
	nova.Parent = pai
	return nova
end

function Mapa.iniciar(largura)
	Lighting.ClockTime = 18.2
	Lighting.Brightness = 2.5
	Lighting.Ambient = Color3.fromRGB(95, 85, 125)
	Lighting.OutdoorAmbient = Color3.fromRGB(125, 110, 150)

	local ar = Instance.new("Atmosphere")
	ar.Density = 0.25
	ar.Color = Color3.fromRGB(255, 200, 170)
	ar.Parent = Lighting
	local brilho = Instance.new("BloomEffect")
	brilho.Intensity = 0.6
	brilho.Size = 24
	brilho.Threshold = 1.2
	brilho.Parent = Lighting
	local cores = Instance.new("ColorCorrectionEffect")
	cores.Saturation = 0.2
	cores.Contrast = 0.08
	cores.Parent = Lighting

	local pasta = Instance.new("Folder")
	pasta.Name = "Cenario"

	local OURO = Color3.fromRGB(255, 205, 50)
	local ESCURO = Color3.fromRGB(38, 40, 60)
	peca(pasta, Vector3.new(largura + 30, 0.2, 60), Vector3.new(0, 0.1, 15), Color3.fromRGB(70, 72, 95), Enum.Material.Slate)
	peca(pasta, Vector3.new(largura + 30, 40, 4), Vector3.new(0, 20, -28), ESCURO, Enum.Material.Concrete)
	peca(pasta, Vector3.new(largura + 30, 1, 1), Vector3.new(0, 38, -25.6), OURO, Enum.Material.Neon)
	peca(pasta, Vector3.new(largura + 30, 0.4, 0.6), Vector3.new(0, 0.4, 45), OURO, Enum.Material.Neon)
	for lado = -1, 1, 2 do
		peca(pasta, Vector3.new(6, 46, 6), Vector3.new(lado * (largura / 2 + 14), 23, -27), Color3.fromRGB(225, 220, 205), Enum.Material.Marble)
	end

	local letreiro = peca(pasta, Vector3.new(90, 14, 1), Vector3.new(0, 48, -28), ESCURO, Enum.Material.Metal)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Back -- o lado +Z, virado para o spawn
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 20
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = OURO
	texto.Text = "ESTOURE O COFRE"
	texto.Parent = face
	face.Parent = letreiro

	pasta.Parent = workspace
end

return Mapa
