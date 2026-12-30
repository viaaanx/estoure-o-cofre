-- Carrega e salva o progresso. Cada jogador fica "travado" no servidor em que está,
-- para dois servidores nunca gravarem um por cima do outro.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Dados = {}

local VALIDADE_DA_TRAVA = 180
local INTERVALO_DE_SALVAMENTO = 60
local TENTATIVAS_DE_CARGA = 40

local PADRAO = {
	moedas = 0,
	forca = 1,
	renascimentos = 0,
	itens = {},
	turbo = 0, -- segundos restantes
	sobra = 0, -- fração de moeda da renda
	presenteDia = 0,
	sequencia = 0,
	ultimaVez = 0,
	recibos = {}, -- compras já entregues, para nunca entregar duas vezes
}

local perfis = {}

local conseguiu, cofreDeDados = pcall(function()
	return DataStoreService:GetDataStore("Progresso_v1")
end)
if not conseguiu then
	cofreDeDados = nil
end

local function chaveDe(jogador)
	return "jogador_" .. jogador.UserId
end

local function completar(dados)
	for campo, valor in PADRAO do
		if dados[campo] == nil then
			dados[campo] = if type(valor) == "table" then {} else valor
		end
	end
	return dados
end

-- Só existe no Studio: joga sem salvar quando o acesso aos dados está desligado.
local function perfilDeTeste(jogador)
	warn("[Dados] Sem acesso ao salvamento no Studio: o progresso deste teste não será guardado.")
	return { dados = completar({}), emMemoria = true, jogador = jogador }
end

local function gravar(perfil, encerrar)
	if perfil.emMemoria then
		return true
	end

	for tentativa = 1, 3 do
		local perdeuATrava = false
		local ok, erro = pcall(function()
			cofreDeDados:UpdateAsync(chaveDe(perfil.jogador), function(atual)
				perdeuATrava = false
				if not atual or not atual.trava or atual.trava.id ~= perfil.trava then
					perdeuATrava = true
					return nil
				end
				perfil.dados.ultimaVez = os.time()
				return {
					dados = perfil.dados,
					trava = if encerrar then nil else { id = perfil.trava, hora = os.time() },
				}
			end)
		end)

		if ok and perdeuATrava then
			if perfis[perfil.jogador] == perfil and not perfil.encerrando then
				perfil.jogador:Kick("Seu jogo foi aberto em outro servidor. Entre de novo.")
			end
			return false
		elseif ok then
			return true
		end
		warn("[Dados] Falha ao salvar:", erro)
		if tentativa < 3 then
			task.wait(2 * tentativa)
		end
	end
	return false
end

function Dados.pegar(jogador)
	local perfil = perfis[jogador]
	if perfil and not perfil.encerrando then
		return perfil.dados
	end
	return nil
end

function Dados.salvar(jogador)
	local perfil = perfis[jogador]
	if not perfil or perfil.encerrando then
		return false
	end
	return gravar(perfil, false)
end

function Dados.encerrar(jogador)
	local perfil = perfis[jogador]
	if not perfil or perfil.encerrando then
		return
	end
	perfil.encerrando = true
	gravar(perfil, true)
	perfis[jogador] = nil
end

-- Espera o progresso chegar. Devolve nil se o jogador saiu ou se não deu para carregar.
function Dados.carregar(jogador)
	if not cofreDeDados then
		if RunService:IsStudio() then
			perfis[jogador] = perfilDeTeste(jogador)
			return perfis[jogador].dados
		end
		jogador:Kick("Não consegui carregar seu progresso. Tente de novo em instantes.")
		return nil
	end

	local trava = HttpService:GenerateGUID(false)
	for _ = 1, TENTATIVAS_DE_CARGA do
		if jogador.Parent ~= Players then
			return nil
		end

		local carregado = nil
		local ok, erro = pcall(function()
			cofreDeDados:UpdateAsync(chaveDe(jogador), function(atual)
				carregado = nil
				atual = atual or {}
				local dona = atual.trava
				if dona and dona.id ~= trava and os.time() - dona.hora < VALIDADE_DA_TRAVA then
					return nil
				end
				atual.trava = { id = trava, hora = os.time() }
				atual.dados = completar(atual.dados or {})
				carregado = atual.dados
				return atual
			end)
		end)

		if ok and carregado then
			local perfil = { dados = carregado, trava = trava, jogador = jogador }
			perfis[jogador] = perfil
			if jogador.Parent ~= Players then
				Dados.encerrar(jogador)
				return nil
			end
			return carregado
		elseif not ok then
			if RunService:IsStudio() then
				perfis[jogador] = perfilDeTeste(jogador)
				return perfis[jogador].dados
			end
			warn("[Dados] Falha ao carregar:", erro)
		end
		task.wait(5)
	end

	jogador:Kick("Não consegui carregar seu progresso. Tente de novo em instantes.")
	return nil
end

function Dados.iniciar()
	task.spawn(function()
		while true do
			task.wait(INTERVALO_DE_SALVAMENTO)
			for jogador in table.clone(perfis) do
				task.spawn(Dados.salvar, jogador)
			end
		end
	end)

	game:BindToClose(function()
		for jogador in table.clone(perfis) do
			task.spawn(Dados.encerrar, jogador)
		end
		local limite = os.clock() + 25
		while next(perfis) and os.clock() < limite do
			task.wait(0.1)
		end
	end)
end

return Dados
