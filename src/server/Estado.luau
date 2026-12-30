-- Mexe no progresso do jogador e publica o resultado para a tela.
-- O cliente lê tudo por leaderstats e atributos, mas nunca escreve.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Dados = require(script.Parent.Dados)
local Vitrine = require(script.Parent.Vitrine)

local Estado = {}

local rendas = {}

function Estado.temPasse(jogador, chave)
	return jogador:GetAttribute("Passe_" .. chave) == true
end

function Estado.multiplicadorDeMoedas(jogador, dados)
	return Config.bonusDeRenascimento(dados.renascimentos) * (if Estado.temPasse(jogador, "MoedasEmDobro") then 2 else 1)
end

function Estado.publicar(jogador)
	local dados = Dados.pegar(jogador)
	local placar = jogador:FindFirstChild("leaderstats")
	if not dados or not placar then
		return
	end
	placar.Moedas.Value = dados.moedas
	placar["Força"].Value = dados.forca
	placar.Renascimentos.Value = dados.renascimentos
	jogador:SetAttribute("Turbo", dados.turbo)
end

-- Recalcula a vitrine. Chame quando mudar item, vaga, renascimento ou passe.
function Estado.publicarColecao(jogador)
	local dados = Dados.pegar(jogador)
	if not dados then
		return
	end
	local vagas = if Estado.temPasse(jogador, "VitrineDupla") then Config.VAGAS_COM_PASSE else Config.VAGAS
	local lista, renda = Config.montarVitrine(dados.itens, vagas)
	rendas[jogador] = renda * Estado.multiplicadorDeMoedas(jogador, dados)

	jogador:SetAttribute("Renda", rendas[jogador])
	jogador:SetAttribute("Colecao", HttpService:JSONEncode(dados.itens))
	Vitrine.mostrar(jogador, lista, vagas)
end

function Estado.renda(jogador)
	return rendas[jogador] or 0
end

function Estado.ganhar(jogador, quantia)
	local dados = Dados.pegar(jogador)
	if not dados then
		return
	end
	dados.moedas = math.min(Config.MAXIMO_DE_MOEDAS, dados.moedas + math.floor(quantia))
	Estado.publicar(jogador)
end

function Estado.guardarItem(jogador, indiceDoCofre, indiceDoItem)
	local dados = Dados.pegar(jogador)
	if not dados then
		return
	end
	local chave = indiceDoCofre .. "_" .. indiceDoItem
	dados.itens[chave] = (dados.itens[chave] or 0) + 1
	Estado.publicarColecao(jogador)
end

function Estado.melhorarForca(jogador, maximo)
	local dados = Dados.pegar(jogador)
	if not dados then
		return
	end
	for _ = 1, if maximo then 500 else 1 do
		local custo = Config.custoDaForca(dados.forca)
		if dados.moedas < custo then
			break
		end
		dados.moedas -= custo
		dados.forca += 1
	end
	Estado.publicar(jogador)
end

function Estado.renascer(jogador)
	local dados = Dados.pegar(jogador)
	if not dados or dados.renascimentos >= Config.MAXIMO_DE_RENASCIMENTOS then
		return false
	end
	if dados.moedas < Config.custoDoRenascimento(dados.renascimentos) then
		return false
	end
	dados.moedas = 0
	dados.forca = 1
	dados.renascimentos += 1
	Estado.publicar(jogador)
	Estado.publicarColecao(jogador)
	return true
end

function Estado.esquecer(jogador)
	rendas[jogador] = nil
end

return Estado
