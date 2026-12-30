-- Roda os scripts do servidor de verdade contra um Roblox de mentira, com relógio acelerado.
-- Rode com: bash testes/rodar.sh
local fontes = require("./fontes")

local agora, epoca = 0, 1800000000
local fila = {}
local erros = {}
local function continuar(co, ...)
	local ok, erro = coroutine.resume(co, ...)
	if not ok then table.insert(erros, tostring(erro) .. "\n" .. debug.traceback(co)) end
end
local task = {}
function task.spawn(f, ...) local co = if type(f) == "thread" then f else coroutine.create(f); continuar(co, ...); return co end
function task.delay(t, f, ...) local a = table.pack(...); table.insert(fila, { t = agora + t, co = coroutine.create(function() f(table.unpack(a, 1, a.n)) end) }) end
function task.defer(f, ...) task.delay(0, f, ...) end
function task.wait(t) table.insert(fila, { t = agora + math.max(t or 0, 0.016), co = coroutine.running() }); coroutine.yield(); return t end
local function avancar(segundos)
	local fim = agora + segundos
	while true do
		local melhor
		for i, e in fila do if e.t <= fim and (not melhor or e.t < fila[melhor].t) then melhor = i end end
		if not melhor then break end
		local e = table.remove(fila, melhor)
		agora = math.max(agora, e.t); continuar(e.co)
	end
	agora = fim
end
local osFalso = { clock = function() return agora end, time = function() return epoca + math.floor(agora) end }

local function sinal()
	local s = { f = {} }
	function s:Connect(f) table.insert(self.f, f) end
	function s:Disparar(...) for _, f in self.f do task.spawn(f, ...) end end
	return s
end

local metodos = {}
local Instancia = {}
local function nova(classe)
	local o = { ClassName = classe, Name = classe, filhos = {}, atributos = {}, p = {} }
	if classe == "RemoteEvent" then o.p.OnServerEvent = sinal(); o.enviados = {} end
	return setmetatable(o, Instancia)
end
Instancia.__index = function(o, k)
	if metodos[k] then return metodos[k] end
	if k == "Parent" then return rawget(o, "pai") end
	local v = rawget(o, "p")[k]
	if v ~= nil then return v end
	for _, f in rawget(o, "filhos") do if f.Name == k then return f end end
	return nil
end
Instancia.__newindex = function(o, k, v)
	if k == "Parent" then
		if o.pai then table.remove(o.pai.filhos, table.find(o.pai.filhos, o)) end
		rawset(o, "pai", v); if v then table.insert(v.filhos, o) end
	else o.p[k] = v end
end
function metodos:FindFirstChild(n) for _, f in self.filhos do if f.Name == n then return f end end return nil end
function metodos:WaitForChild(n) return self:FindFirstChild(n) or error("sem filho " .. n) end
function metodos:GetChildren() return table.clone(self.filhos) end
function metodos:IsA(c) return self.ClassName == c or (c == "BasePart" and self.ClassName == "Part") end
function metodos:Destroy() self.Parent = nil end
function metodos:SetAttribute(k, v) self.atributos[k] = v end
function metodos:GetAttribute(k) return self.atributos[k] end
function metodos:FireClient(j, ...) table.insert(self.enviados, { j, ... }) end
function metodos:FireAllClients(...) table.insert(self.enviados, { "todos", ... }) end
function metodos:Kick(m) self.expulso = m end

local mv = {}; mv.__index = mv
local function vec(x, y, z) return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) }, mv) end
mv.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
mv.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
local cor = {}; cor.__index = cor; function cor:Lerp() return self end
local function novaCor() return setmetatable({}, cor) end
local enum; enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, n) return k .. "." .. n end }) end })
local vazio = { new = function() return {} end, fromScale = function() return {} end, fromOffset = function() return {} end }

-- "Nuvem" compartilhada entre servidores
local nuvem, falhar = {}, false
local function copia(v) if type(v) ~= "table" then return v end local n = {} for k, x in v do n[k] = copia(x) end return n end
local loja = {}
function loja:UpdateAsync(chave, f)
	task.wait(0.2)
	if falhar then error("DataStore fora do ar") end
	local novo = f(copia(nuvem[chave]))
	if novo ~= nil then nuvem[chave] = copia(novo) end
	return novo
end

local donos, prompts, guid = {}, {}, 0
local function servidor(estudio, comIds)
	local S = { }
	local jogadores = nova("Players"); jogadores.p.PlayerAdded = sinal(); jogadores.p.PlayerRemoving = sinal()
	local ws, luz, rs, pasta = nova("Workspace"), nova("Lighting"), nova("RS"), nova("Folder")
	local mps = { PromptGamePassPurchaseFinished = sinal() }
	function mps:UserOwnsGamePassAsync(u, p) task.wait(0.1); return donos[u .. "_" .. p] == true end
	function mps:PromptGamePassPurchase(j, id) table.insert(prompts, { "passe", j, id }) end
	function mps:PromptProductPurchase(j, id) table.insert(prompts, { "produto", j, id }) end
	local fechar
	local servicos = {
		Players = jogadores, Lighting = luz, ReplicatedStorage = rs, MarketplaceService = mps,
		RunService = { IsStudio = function() return estudio end },
		HttpService = { GenerateGUID = function() guid += 1; return "g" .. guid end, JSONEncode = function(_, t) return t end },
		DataStoreService = { GetDataStore = function() return loja end },
		CollectionService = { AddTag = function() end },
	}
	local game = { GetService = function(_, n) return servicos[n] or error("serviço " .. n) end, BindToClose = function(_, f) fechar = f end }
	local cache = {}
	local function filho(pai, classe, nome) local i = nova(classe); i.Name = nome; i.Parent = pai; return i end
	local sss = nova("SSS")
	local require_
	local function carregar(nome, script)
		return fontes[nome](game, ws, script, require_, task, osFalso, { new = nova }, { new = vec, zero = vec(0, 0, 0) }, { new = novaCor, fromRGB = novaCor }, vazio, vazio, enum, vazio, vazio,
			{ new = function() return { NextNumber = function(_, a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end } end }, function(...) end)
	end
	function require_(m) if cache[m] == nil then cache[m] = carregar(m.Name, m) end return cache[m] end
	local cfg = filho(rs, "ModuleScript", "Config")
	S.efeito, S.forca, S.acao = filho(rs, "RemoteEvent", "Efeito"), filho(rs, "RemoteEvent", "MelhorarForca"), filho(rs, "RemoteEvent", "Acao")
	S.socar = filho(rs, "RemoteEvent", "Socar")
	pasta.Name = "Servidor"; pasta.Parent = sss
	for _, n in { "Dados", "Estado", "Loja", "Mapa", "Vitrine" } do filho(pasta, "ModuleScript", n) end
	S.Config = require_(cfg)
	if comIds then
		for i, p in S.Config.Passes do p.id = 100 + i end
		for i, p in S.Config.Produtos do p.id = 200 + i end
	end
	function jogadores:GetPlayers() return self:GetChildren() end
	local lista = {}
	rawset(jogadores, "GetPlayers", function() return jogadores:GetChildren() end)
	rawset(jogadores, "GetPlayerByUserId", function(_, u) for _, j in jogadores.filhos do if j.UserId == u then return j end end return nil end)
	carregar("Jogo", filho(sss, "Script", "Jogo"))
	S.Dados, S.mps, S.ws = require_(pasta.Dados), mps, ws
	function S.entrar(id)
		local j = nova("Player"); j.Name = "J" .. id; j.p.UserId = id; j.p.DisplayName = "J" .. id; j.p.CharacterAdded = sinal()
		local c = nova("Model"); local r = filho(c, "Part", "HumanoidRootPart"); r.Position = vec(0, 3, 40); filho(c, "Part", "Head"); j.p.Character = c
		j.Parent = jogadores; jogadores.PlayerAdded:Disparar(j); return j
	end
	function S.sair(j) jogadores.PlayerRemoving:Disparar(j); j.Parent = nil end
	function S.fechar() task.spawn(fechar) end
	function S.ir(j, i)
		local c = ws.Cofres:FindFirstChild(S.Config.Cofres[i].nome)
		j.Character.HumanoidRootPart.Position = c.Corpo.Position + vec(0, 0, c.Corpo.Size.Z / 2 + 5)
		return { Disparar = function(_, quem) S.socar.OnServerEvent:Disparar(quem, c) end }
	end
	function S.recibo(j, produto, compra) local r; task.spawn(function() r = mps.ProcessReceipt({ PlayerId = j.UserId, ProductId = produto, PurchaseId = compra }) end); avancar(10); return r end
	return S
end

local passou = 0
local function conferir(nome, ok) if ok then passou += 1; print("ok    " .. nome) else table.insert(erros, "FALHOU: " .. nome); print("FALHA " .. nome) end end
local DADO, NAO = "ProductPurchaseDecision.PurchaseGranted", "ProductPurchaseDecision.NotProcessedYet"

------------------------------------------------------------ jogo básico
local A = servidor(false, true)
local j = A.entrar(1); avancar(5)
local d = A.Dados.pegar(j)
conferir("carrega e dá o presente do dia", d and d.moedas == 100 and j.leaderstats.Moedas.Value == 100)
local clique = A.ir(j, 1)
for _ = 1, 30 do clique:Disparar(j); avancar(0.1) end
conferir("estourar cofre dá moeda", d.moedas > 100)
A.forca.OnServerEvent:Disparar(j, true)
conferir("comprar força no máximo", d.forca > 5 and d.moedas >= 0)
local longe = A.ir(j, 1); j.Character.HumanoidRootPart.Position = vec(500, 0, 0)
local antes = #A.efeito.enviados; avancar(3); longe:Disparar(j)
conferir("não bate de longe", #A.efeito.enviados == antes)
for i = 1, #A.Config.Cofres do
	local soco = A.ir(j, i); avancar(3); antes = #A.efeito.enviados; soco:Disparar(j)
	conferir("de perto alcança o " .. A.Config.Cofres[i].nome, #A.efeito.enviados > antes)
end
A.socar.OnServerEvent:Disparar(j, nil); A.socar.OnServerEvent:Disparar(j, "x"); A.socar.OnServerEvent:Disparar(j, j)
d.itens = { ["5_5"] = 1 }; d.moedas = A.Config.custoDoRenascimento(0) - 1
A.acao.OnServerEvent:Disparar(j, "Renascer"); conferir("não renasce sem dinheiro", d.renascimentos == 0)
d.moedas += 1; A.acao.OnServerEvent:Disparar(j, "Renascer")
conferir("renasce, zera e mantém coleção", d.renascimentos == 1 and d.moedas == 0 and d.forca == 1 and d.itens["5_5"] == 1)
avancar(10); conferir("vitrine rende", d.moedas >= 1000 and d.moedas <= 1500)

------------------------------------------------------------ compras
A.acao.OnServerEvent:Disparar(j, "Comprar", "MoedasM")
conferir("abre a compra certa", prompts[#prompts][1] == "produto" and prompts[#prompts][3] == 202)
A.acao.OnServerEvent:Disparar(j, "Comprar", { 1 }); A.acao.OnServerEvent:Disparar(j, "Comprar", "nada"); A.acao.OnServerEvent:Disparar(j, 5)
conferir("pedido inválido é ignorado", #prompts == 1)
d.itens = {}; j.leaderstats.Moedas.Value = 0; A.Dados.pegar(j).moedas = 0
A.acao.OnServerEvent:Disparar(j, "Luva"); conferir("luva só com o passe", not j:GetAttribute("LuvaLigada"))
local pacote = A.Config.moedasDoPacote(0.25, 1)
local r1 = A.recibo(j, 202, "c1"); local depois = d.moedas
local r2 = A.recibo(j, 202, "c1")
conferir("entrega o pacote", r1 == DADO and depois >= pacote)
conferir("recibo repetido não entrega de novo", r2 == DADO and d.moedas < pacote * 2)
conferir("produto desconhecido não confirma", A.recibo(j, 999, "c2") == NAO)
falhar = true; local r3 = A.recibo(j, 204, "c3"); falhar = false
conferir("sem salvar, não confirma", r3 == NAO)
local r4 = A.recibo(j, 204, "c3")
conferir("na nova tentativa confirma e entrega uma vez", r4 == DADO and d.turbo > 850 and d.turbo <= 900)
local k = A.entrar(2); avancar(5); local mk = A.Dados.pegar(k).moedas
A.recibo(j, 205, "c4"); conferir("chuva paga o servidor todo", A.Dados.pegar(k).moedas == mk + A.Config.moedasDoPacote(0.05, 0))
A.mps.PromptGamePassPurchaseFinished:Disparar(j, 102, true); donos["1_102"] = true
A.mps.PromptGamePassPurchaseFinished:Disparar(k, 101, false)
conferir("passe só ativa se comprou", j:GetAttribute("Passe_LuvaAutomatica") and not k:GetAttribute("Passe_MoedasEmDobro"))
A.ir(j, 1); local m0 = d.moedas; avancar(20); conferir("luva bate sozinha", d.moedas > m0)

------------------------------------------------------------ salvamento
local moedasSalvas = d.moedas
A.sair(j); avancar(3)
conferir("sair salva e destrava", nuvem.jogador_1.trava == nil and nuvem.jogador_1.dados.moedas == moedasSalvas)
conferir("sair libera a vitrine e o recibo espera", A.recibo(j, 201, "c9") == NAO)
local B = servidor(false, true)
local j2 = B.entrar(1); avancar(5); local d2 = B.Dados.pegar(j2)
conferir("progresso volta em outro servidor", d2 and d2.renascimentos == 1 and d2.moedas >= moedasSalvas)
conferir("passe volta ao entrar", j2:GetAttribute("Passe_LuvaAutomatica") == true)
conferir("recibo antigo não entrega no outro servidor", (function() local m = d2.moedas; local r = B.recibo(j2, 202, "c1"); return r == DADO and d2.moedas < m + pacote end)())
local j3 = A.entrar(1); avancar(20); conferir("dois servidores: o segundo espera", A.Dados.pegar(j3) == nil)
B.sair(j2); avancar(10); conferir("quando o primeiro solta, o segundo entra", A.Dados.pegar(j3) ~= nil)
A.fechar(); avancar(30)
conferir("desligar o servidor salva todos", nuvem.jogador_1.trava == nil and nuvem.jogador_2.trava == nil)
falhar = true; local x = B.entrar(3); avancar(400); falhar = false
conferir("se não carregar, expulsa em vez de zerar", x.expulso ~= nil and nuvem.jogador_3 == nil)
nuvem.jogador_4 = { dados = { itens = { ["5_5"] = 1 }, ultimaVez = osFalso.time() - 100 * 3600, presenteDia = 99999999 } }
local y = B.entrar(4); avancar(1); conferir("renda fora do jogo tem teto", (function() local m = B.Dados.pegar(y).moedas; return m >= 288000 and m < 288300 end)())

------------------------------------------------------------ sem ids
local C = servidor(false, false); local c = C.entrar(5); avancar(3); local n = #prompts
C.acao.OnServerEvent:Disparar(c, "Comprar", "VIP"); C.acao.OnServerEvent:Disparar(c, "Comprar", "MoedasG")
conferir("jogo publicado sem id não dá nada de graça", #prompts == n and not c:GetAttribute("Passe_VIP") and C.Dados.pegar(c).moedas == 100)
falhar = true; local D = servidor(true, false); local e = D.entrar(6); avancar(3); falhar = false
D.acao.OnServerEvent:Disparar(e, "Comprar", "VIP"); D.acao.OnServerEvent:Disparar(e, "Comprar", "MoedasG"); avancar(1)
conferir("Studio sem salvamento joga e testa compras", e:GetAttribute("Passe_VIP") and D.Dados.pegar(e).moedas >= 100000 and e.Character.Head:FindFirstChild("PlacaVIP") ~= nil)

print(passou .. " passaram, " .. #erros .. " erros")
for _, erro in erros do print(erro) end
if #erros > 0 then error("testes falharam") end
