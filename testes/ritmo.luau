-- Simula um jogador clicando sem parar, sem comprar nada. Rode com: luau testes/ritmo.luau (veja testes/rodar.sh)
local Config = require("./config_teste")
local GOLPES = 5
local media = 0
for _, i in Config.Itens do media += i.chance / 100 * i.multiplicador end
local function simular(dobro, turbo)
	local t, forca, moedas, r = 0, 1, 0, 0
	local visto, marcos = {}, {}
	local danoExtra = (1 + 0.1 * 2) * 1.5
	while r < 6 and t < 6 * 3600 do
		local melhor, taxa, duracao = 1, 0, 1
		for i, c in Config.Cofres do
			local d = c.vida / (Config.dano(forca, r, turbo) * danoExtra * GOLPES) + Config.TEMPO_PARA_VOLTAR
			local g = c.premio * media * Config.bonusDeRenascimento(r) * (if dobro then 2 else 1) / d
			if d < 60 and g > taxa then melhor, taxa, duracao = i, g, d end
		end
		if not visto[melhor] then visto[melhor] = true; table.insert(marcos, ("%s %.1f min"):format(Config.Cofres[melhor].material, t / 60)) end
		t += duracao; moedas += taxa * duracao
		local custo = Config.custoDoRenascimento(r)
		if moedas >= custo then
			r += 1; moedas = 0; forca = 1
			table.insert(marcos, ("[RENASCEU %d: %.1f min]"):format(r, t / 60))
		end
		-- investe em força enquanto o preço for menor que um quinto do renascimento
		while moedas >= Config.custoDaForca(forca) and Config.custoDaForca(forca) < custo * 0.05 do moedas -= Config.custoDaForca(forca); forca += 1 end
	end
	print(table.concat(marcos, ", "))
end
print("sem comprar nada:"); simular(false, false)
print("com 2x moedas:"); simular(true, false)
