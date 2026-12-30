local cofre = script.Parent
local clique = cofre:WaitForChild("ClickDetector")

local VIDA_MAXIMA = 10
local TEMPO_PARA_VOLTAR = 2

local vida = VIDA_MAXIMA
local origem = cofre.CFrame
local quebrado = false

local function tremer()
	cofre.CFrame = origem * CFrame.Angles(0, 0, math.rad(math.random(-8, 8)))
	task.wait(0.05)
	cofre.CFrame = origem
end

local function quebrar()
	quebrado = true

	local explosao = Instance.new("Explosion")
	explosao.Position = cofre.Position
	explosao.BlastPressure = 0
	explosao.DestroyJointRadiusPercent = 0 -- não mata o jogador
	explosao.Parent = workspace

	cofre.Transparency = 1
	cofre.CanCollide = false
	task.wait(TEMPO_PARA_VOLTAR)

	vida = VIDA_MAXIMA
	cofre.Transparency = 0
	cofre.CanCollide = true
	quebrado = false
end

clique.MouseClick:Connect(function(jogador)
	if quebrado then
		return
	end

	vida -= 1
	if vida <= 0 then
		quebrar()
	else
		tremer()
	end
end)
