-- Tudo que envolve Robux. Só vende coisa de resultado certo: nada aqui é sorteado.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local efeito = ReplicatedStorage:WaitForChild("Efeito")
local Dados = require(script.Parent.Dados)
local Estado = require(script.Parent.Estado)

local Loja = {}

local MAXIMO_DE_RECIBOS = 100
local OURO = Color3.fromRGB(255, 205, 50)

local passes, passesPorId = {}, {}
for _, passe in Config.Passes do
	passes[passe.chave] = passe
	if passe.id ~= 0 then
		passesPorId[passe.id] = passe
	end
end

local produtos, produtosPorId = {}, {}
for _, produto in Config.Produtos do
	produtos[produto.chave] = produto
	if produto.id ~= 0 then
		produtosPorId[produto.id] = produto
	end
end

---------------------------------------------------------------- visual VIP

local function enfeitarVIP(jogador, personagem)
	local cabeca = personagem:WaitForChild("Head", 10)
	local raiz = personagem:WaitForChild("HumanoidRootPart", 10)
	if not cabeca or not raiz or cabeca:FindFirstChild("PlacaVIP") or not Estado.temPasse(jogador, "VIP") then
		return
	end

	local placa = Instance.new("BillboardGui")
	placa.Name = "PlacaVIP"
	placa.Size = UDim2.fromOffset(80, 28)
	placa.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
	placa.MaxDistance = 80
	placa.PlayerToHideFrom = jogador -- em primeira pessoa atrapalharia o próprio dono
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.FredokaOne
	texto.TextScaled = true
	texto.TextColor3 = OURO
	texto.TextStrokeTransparency = 0
	texto.Text = "VIP"
	texto.Parent = placa
	placa.Parent = cabeca

	local cima = Instance.new("Attachment")
	cima.Position = Vector3.new(0, 1, 0)
	cima.Parent = raiz
	local baixo = Instance.new("Attachment")
	baixo.Position = Vector3.new(0, -1, 0)
	baixo.Parent = raiz
	local rastro = Instance.new("Trail")
	rastro.Attachment0 = cima
	rastro.Attachment1 = baixo
	rastro.Color = ColorSequence.new(OURO)
	rastro.Transparency = NumberSequence.new(0.2, 1)
	rastro.Lifetime = 0.6
	rastro.LightEmission = 0.6
	rastro.Parent = raiz
end

---------------------------------------------------------------- passes

local function ativarPasse(jogador, passe)
	jogador:SetAttribute("Passe_" .. passe.chave, true)
	if passe.chave == "LuvaAutomatica" then
		jogador:SetAttribute("LuvaLigada", true)
	elseif passe.chave == "VIP" and jogador.Character then
		task.spawn(enfeitarVIP, jogador, jogador.Character)
	end
	Estado.publicarColecao(jogador)
end

-- Confere no Roblox quais passes o jogador já tem.
function Loja.carregarPasses(jogador)
	jogador.CharacterAdded:Connect(function(personagem)
		if Estado.temPasse(jogador, "VIP") then
			enfeitarVIP(jogador, personagem)
		end
	end)

	local faltando = 0
	for _, passe in Config.Passes do
		if passe.id == 0 then
			continue
		end
		faltando += 1
		task.spawn(function()
			for tentativa = 1, 3 do
				local ok, tem = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(jogador.UserId, passe.id)
				end)
				if ok then
					if tem then
						ativarPasse(jogador, passe)
					end
					break
				end
				task.wait(tentativa * 2)
			end
			faltando -= 1
		end)
	end

	-- Espera um pouco para o presente diário e a renda já contarem com os passes.
	local limite = os.clock() + 8
	while faltando > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end

---------------------------------------------------------------- produtos

local function entregar(jogador, dados, produto)
	if produto.fracao then
		local quantia = Config.moedasDoPacote(produto.fracao, dados.renascimentos)
		Estado.ganhar(jogador, quantia)
		efeito:FireClient(jogador, "Anuncio", "Compra entregue: +$" .. Config.abreviar(quantia), OURO)
	elseif produto.segundos then
		dados.turbo += produto.segundos
		Estado.publicar(jogador)
		efeito:FireClient(jogador, "Anuncio", "Turbo ligado: dano em dobro!", produto.cor)
	elseif produto.chuva then
		for _, outro in Players:GetPlayers() do
			local dadosDoOutro = Dados.pegar(outro)
			if dadosDoOutro then
				local quantia = Config.moedasDoPacote(produto.chuva, dadosDoOutro.renascimentos)
				Estado.ganhar(outro, quantia)
				efeito:FireClient(outro, "Chuva", quantia, jogador.DisplayName)
			end
		end
	end
end

-- O Roblox chama isto a cada compra, e chama de novo até receber PurchaseGranted.
-- Só confirmamos depois que a entrega E o número do recibo foram gravados juntos:
-- se o servidor cair no meio, a compra é entregue na próxima vez, e nunca duas vezes.
local function processarRecibo(recibo)
	local jogador = Players:GetPlayerByUserId(recibo.PlayerId)
	local dados = jogador and Dados.pegar(jogador)
	if not jogador or not dados then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local compra = tostring(recibo.PurchaseId)
	if not table.find(dados.recibos, compra) then
		local produto = produtosPorId[recibo.ProductId]
		if not produto then
			warn("[Loja] Produto sem cadastro no Config:", recibo.ProductId)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		table.insert(dados.recibos, compra)
		if #dados.recibos > MAXIMO_DE_RECIBOS then
			table.remove(dados.recibos, 1)
		end
		entregar(jogador, dados, produto)
	end

	if Dados.salvar(jogador) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

---------------------------------------------------------------- pedidos da tela

function Loja.comprar(jogador, chave)
	if type(chave) ~= "string" then
		return
	end
	local passe, produto = passes[chave], produtos[chave]
	local dados = Dados.pegar(jogador)
	local item = passe or produto
	if not item or not dados then
		return
	end
	if passe and Estado.temPasse(jogador, chave) then
		return
	end

	if item.id == 0 then
		if RunService:IsStudio() then
			-- Compra de mentira, só no Studio, para testar antes de criar os itens.
			if passe then
				ativarPasse(jogador, passe)
			else
				entregar(jogador, dados, produto)
			end
		else
			efeito:FireClient(jogador, "Anuncio", "Esse item chega em breve!", item.cor)
		end
	elseif passe then
		MarketplaceService:PromptGamePassPurchase(jogador, passe.id)
	else
		MarketplaceService:PromptProductPurchase(jogador, produto.id)
	end
end

function Loja.iniciar()
	MarketplaceService.ProcessReceipt = processarRecibo

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(jogador, id, comprou)
		local passe = passesPorId[id]
		if comprou and passe and not Estado.temPasse(jogador, passe.chave) then
			ativarPasse(jogador, passe)
			efeito:FireClient(jogador, "Anuncio", passe.nome .. " ativado. Valeu!", passe.cor)
		end
	end)
end

return Loja
