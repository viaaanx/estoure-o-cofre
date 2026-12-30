-- Os números do jogo ficam todos aqui. Quer balancear? Mexa só neste arquivo.
local Config = {}

Config.TEMPO_PARA_VOLTAR = 2
Config.INTERVALO_ENTRE_GOLPES = 0.08
Config.ALCANCE_DO_SOCO = 10 -- da câmera até a parede do cofre

Config.CHANCE_DE_CRITICO = 0.1
Config.MULTIPLICADOR_CRITICO = 3
Config.TEMPO_DO_COMBO = 1.5 -- segundos sem bater até o combo zerar
Config.COMBO_MAXIMO = 50 -- cada golpe seguido dá +1% de dano, até este limite

Config.INTERVALO_DA_LUVA = 0.2
Config.ALCANCE_DA_LUVA = 10

Config.MAXIMO_DE_MOEDAS = 1e15

Config.Cofres = {
	{ nome = "Cofre de Lata", material = "Lata", vida = 8, premio = 5, tamanho = 6, cor = Color3.fromRGB(150, 155, 165) },
	{ nome = "Cofre de Bronze", material = "Bronze", vida = 300, premio = 50, tamanho = 8, cor = Color3.fromRGB(176, 112, 60) },
	{ nome = "Cofre de Prata", material = "Prata", vida = 2500, premio = 300, tamanho = 10, cor = Color3.fromRGB(205, 215, 230) },
	{ nome = "Cofre de Ouro", material = "Ouro", vida = 9000, premio = 1200, tamanho = 13, cor = Color3.fromRGB(245, 190, 50) },
	{ nome = "Cofre de Diamante", material = "Diamante", vida = 25000, premio = 4000, tamanho = 16, cor = Color3.fromRGB(90, 220, 245) },
	{ nome = "Cofre de Rubi", material = "Rubi", vida = 70000, premio = 20000, tamanho = 18, cor = Color3.fromRGB(215, 35, 85) },
	{ nome = "Cofre de Obsidiana", material = "Obsidiana", vida = 450000, premio = 110000, tamanho = 20, cor = Color3.fromRGB(60, 40, 90) },
	{ nome = "Cofre Galáctico", material = "Galáxia", vida = 2200000, premio = 750000, tamanho = 23, cor = Color3.fromRGB(125, 70, 255) },
}

-- As chances somam 100 e são iguais para todo mundo. O multiplicador aumenta as moedas daquela explosão.
-- IMPORTANTE: nunca venda sorte, giros ou itens sorteados por Robux. O Roblox trata isso como
-- "item aleatório pago", que tem regras próprias e é bloqueado para parte dos jogadores.
Config.Itens = {
	{ nome = "Moedas Soltas", raridade = "Comum", chance = 60, multiplicador = 1, cor = Color3.fromRGB(230, 230, 230) },
	{ nome = "Relógio de Bolso", raridade = "Incomum", chance = 25, multiplicador = 2, cor = Color3.fromRGB(90, 220, 110), colecionavel = true },
	{ nome = "Colar de Pérolas", raridade = "Raro", chance = 10, multiplicador = 5, cor = Color3.fromRGB(70, 150, 255), colecionavel = true },
	{ nome = "Barra Preciosa", raridade = "Épico", chance = 4, multiplicador = 12, cor = Color3.fromRGB(185, 90, 255), colecionavel = true },
	{ nome = "Coroa Real", raridade = "Lendário", chance = 1, multiplicador = 40, cor = Color3.fromRGB(255, 180, 30), colecionavel = true, anunciar = true },
}

---------------------------------------------------------------- loja de Robux

-- `id` é o número que o Roblox dá quando você cria o item no Creator Dashboard (veja LOJA.md).
-- Com id = 0 o item aparece como "Em breve" no jogo publicado e é entregue de graça no Studio, para testar.
-- `precoSugerido` é só a sugestão: o preço que vale é o que você colocar no Dashboard.
Config.Passes = {
	{ chave = "MoedasEmDobro", id = 0, precoSugerido = 199, nome = "Moedas em Dobro", descricao = "Toda moeda de cofre e da vitrine vale 2x, para sempre.", cor = Color3.fromRGB(255, 190, 40) },
	{ chave = "LuvaAutomatica", id = 0, precoSugerido = 149, nome = "Luva Automática", descricao = "Bate sozinha no cofre mais perto de você.", cor = Color3.fromRGB(235, 80, 80) },
	{ chave = "VitrineDupla", id = 0, precoSugerido = 99, nome = "Vitrine Dupla", descricao = "12 vagas na vitrine em vez de 6, para sempre.", cor = Color3.fromRGB(80, 160, 255) },
	{ chave = "VIP", id = 0, precoSugerido = 249, nome = "VIP", descricao = "Placa VIP, rastro dourado e presente diário em dobro.", cor = Color3.fromRGB(180, 90, 255) },
}

-- Os pacotes de moedas valem uma fração do próximo renascimento, então continuam úteis no jogo todo.
Config.Produtos = {
	{ chave = "MoedasP", id = 0, precoSugerido = 25, nome = "Punhado de Moedas", fracao = 0.05, cor = Color3.fromRGB(80, 185, 100) },
	{ chave = "MoedasM", id = 0, precoSugerido = 99, nome = "Mala de Moedas", fracao = 0.25, cor = Color3.fromRGB(60, 170, 130) },
	{ chave = "MoedasG", id = 0, precoSugerido = 299, nome = "Carro-Forte", fracao = 1, cor = Color3.fromRGB(40, 150, 160) },
	{ chave = "Turbo", id = 0, precoSugerido = 49, nome = "Turbo 2x Dano", descricao = "Dano em dobro por 15 minutos de jogo. Comprar de novo soma o tempo.", segundos = 900, cor = Color3.fromRGB(255, 120, 40) },
	{ chave = "Chuva", id = 0, precoSugerido = 79, nome = "Chuva de Moedas", descricao = "Todo mundo do servidor ganha 5% do próprio renascimento em moedas.", chuva = 0.05, cor = Color3.fromRGB(255, 90, 160) },
}

---------------------------------------------------------------- contas

Config.MAXIMO_DE_RENASCIMENTOS = 20

function Config.bonusDeRenascimento(renascimentos)
	return 1 + 0.5 * renascimentos
end

function Config.custoDoRenascimento(renascimentos)
	return 100000 * 3 ^ renascimentos
end

function Config.moedasDoPacote(fracao, renascimentos)
	return math.floor(Config.custoDoRenascimento(renascimentos) * fracao)
end

function Config.dano(nivel, renascimentos, turbo)
	return math.floor(nivel * Config.bonusDeRenascimento(renascimentos or 0) * (if turbo then 2 else 1))
end

function Config.custoDaForca(nivel)
	return math.floor(10 * 1.1 ^ (nivel - 1))
end

function Config.presenteDiario(sequencia, renascimentos, vip)
	return math.floor(100 * math.min(sequencia, 7) * Config.bonusDeRenascimento(renascimentos) * (if vip then 2 else 1))
end

Config.VAGAS = 6
Config.VAGAS_COM_PASSE = 12
Config.HORAS_FORA = 4 -- a vitrine rende no máximo este tempo com o jogador fora
Config.RENDA_FORA = 0.25 -- e rende esta parte do normal

-- Renda por segundo. Cada cópia repetida dá +5%, até +100%.
function Config.rendaDoItem(indiceDoCofre, indiceDoItem, copias)
	local base = Config.Cofres[indiceDoCofre].premio * Config.Itens[indiceDoItem].multiplicador * 0.0005
	return math.max(0.5, base) * (1 + math.min(copias - 1, 20) * 0.05)
end

-- itens = { ["5_2"] = 3 } quer dizer 3 cópias do item 2 do cofre 5.
-- Devolve os melhores itens, do que mais rende para o que menos rende.
function Config.montarVitrine(itens, vagas)
	local lista = {}
	for chave, copias in itens do
		local cofre, item = string.match(chave, "^(%d+)_(%d+)$")
		local indiceDoCofre, indiceDoItem = tonumber(cofre), tonumber(item)
		if indiceDoCofre and indiceDoItem and Config.Cofres[indiceDoCofre] and Config.Itens[indiceDoItem] then
			table.insert(lista, {
				chave = chave,
				cofre = indiceDoCofre,
				item = indiceDoItem,
				copias = copias,
				renda = Config.rendaDoItem(indiceDoCofre, indiceDoItem, copias),
			})
		end
	end
	table.sort(lista, function(a, b)
		if a.renda == b.renda then
			return a.chave < b.chave
		end
		return a.renda > b.renda
	end)
	for indice = #lista, vagas + 1, -1 do
		lista[indice] = nil
	end

	local renda = 0
	for _, entrada in lista do
		renda += entrada.renda
	end
	return lista, renda
end

function Config.nomeDoItem(indiceDoCofre, indiceDoItem)
	return Config.Itens[indiceDoItem].nome .. " de " .. Config.Cofres[indiceDoCofre].material
end

function Config.sortearItem(aleatorio)
	local sorteio = aleatorio:NextNumber(0, 100)
	local soma = 0
	for indice, item in Config.Itens do
		soma += item.chance
		if sorteio < soma then
			return item, indice
		end
	end
	return Config.Itens[1], 1
end

-- 1234 -> 1.2K
function Config.abreviar(numero)
	local sufixos = { "", "K", "M", "B", "T", "Qa" }
	local indice = 1
	while numero >= 1000 and indice < #sufixos do
		numero /= 1000
		indice += 1
	end
	if indice == 1 then
		return tostring(math.floor(numero))
	end
	return string.format("%.1f%s", math.floor(numero * 10) / 10, sufixos[indice])
end

return Config
