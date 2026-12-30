-- Os números do jogo ficam todos aqui. Quer balancear? Mexa só neste arquivo.
local Config = {}

Config.TEMPO_PARA_VOLTAR = 2
Config.INTERVALO_ENTRE_GOLPES = 0.08

Config.Cofres = {
	{ nome = "Cofre de Lata", vida = 8, premio = 5, tamanho = 6, cor = Color3.fromRGB(150, 155, 165) },
	{ nome = "Cofre de Bronze", vida = 200, premio = 50, tamanho = 8, cor = Color3.fromRGB(176, 112, 60) },
	{ nome = "Cofre de Prata", vida = 1200, premio = 300, tamanho = 10, cor = Color3.fromRGB(205, 215, 230) },
	{ nome = "Cofre de Ouro", vida = 3000, premio = 1200, tamanho = 13, cor = Color3.fromRGB(245, 190, 50) },
	{ nome = "Cofre de Diamante", vida = 5000, premio = 4000, tamanho = 16, cor = Color3.fromRGB(90, 220, 245) },
}

-- As chances somam 100. O multiplicador aumenta as moedas daquela explosão.
Config.Itens = {
	{ nome = "Moedas Soltas", raridade = "Comum", chance = 60, multiplicador = 1, cor = Color3.fromRGB(230, 230, 230) },
	{ nome = "Relógio de Bolso", raridade = "Incomum", chance = 25, multiplicador = 2, cor = Color3.fromRGB(90, 220, 110) },
	{ nome = "Colar de Pérolas", raridade = "Raro", chance = 10, multiplicador = 5, cor = Color3.fromRGB(70, 150, 255) },
	{ nome = "Barra de Ouro", raridade = "Épico", chance = 4, multiplicador = 12, cor = Color3.fromRGB(185, 90, 255) },
	{ nome = "Coroa Real", raridade = "Lendário", chance = 1, multiplicador = 40, cor = Color3.fromRGB(255, 180, 30), anunciar = true },
}

function Config.dano(nivel)
	return nivel
end

function Config.custoDaForca(nivel)
	return math.floor(10 * 1.1 ^ (nivel - 1))
end

function Config.sortearItem(aleatorio)
	local sorteio = aleatorio:NextNumber(0, 100)
	local soma = 0
	for _, item in Config.Itens do
		soma += item.chance
		if sorteio < soma then
			return item
		end
	end
	return Config.Itens[1]
end

-- 1234 -> 1.2K
function Config.abreviar(numero)
	local sufixos = { "", "K", "M", "B", "T" }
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
