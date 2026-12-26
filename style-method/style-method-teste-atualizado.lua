-- Daishyn / Style Method — stylehook8 diagnostico
-- Preferencias locais: ScyFeAutoRollback/config_v4.json
-- Todas as automacoes opcionais comecam desligadas na primeira execucao.
-- API existente: _G.ScyFeAutoRollback.Start / Stop / Unload


-- ============================================================
-- Instancia unica
-- ============================================================

local INSTANCE = {}
if _G.ScyFeAutoRollback and type(_G.ScyFeAutoRollback.Unload) == "function" then
    pcall(_G.ScyFeAutoRollback.Unload)
end
_G.__ScyFeInstance = INSTANCE

local function superseded()
    return _G.__ScyFeInstance ~= INSTANCE
end

-- Espera com limite de tempo (nunca fica preso para sempre)
local function waitUntil(cond, timeout, step)
    local t0 = os.clock()
    step = step or 0.25
    while true do
        local ok, res = pcall(cond)
        if ok and res then return true end
        if os.clock() - t0 >= timeout then return false end
        task.wait(step)
    end
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    waitUntil(function()
        LocalPlayer = Players.LocalPlayer
        return LocalPlayer ~= nil
    end, 30, 0.2)
end
if not LocalPlayer then
    warn("[ScyFe] LocalPlayer indisponivel; script encerrado.")
    return
end

-- ============================================================
-- Log e conexoes
-- ============================================================

local Hooks = { refresh = function() end }

local function log(msg)
    print("[ScyFe] " .. tostring(msg))
end

local conns = {}
local function track(c)
    conns[#conns + 1] = c
    return c
end

-- ============================================================
-- Utilidades de texto/lista
-- ============================================================

local function norm(s)
    s = tostring(s or "")
    s = s:gsub("<[^>]+>", "")
    s = s:gsub("\194\160", " "):gsub("\226\128\139", "")
    s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return s:lower()
end

local function nameKey(s)
    -- A raridade e um rotulo da opcao; o painel do jogo pode exibir apenas o nome.
    local key = norm(s)
    key = key:gsub("%s*%(%s*ultra%s*%)%s*$", "")
    key = key:gsub("%s*%(%s*secret%s*%)%s*$", "")
    return (key:gsub("%s+", ""))
end

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deepCopy(x) end
    return out
end

local function toList(v)
    local out = {}
    if type(v) == "table" then
        for _, x in ipairs(v) do
            if type(x) == "string" and x ~= "" then out[#out + 1] = x end
        end
    elseif type(v) == "string" and v ~= "" then
        out[1] = v
    end
    return out
end

local function splitCSV(str)
    local out = {}
    for part in tostring(str or ""):gmatch("[^,;]+") do
        local t = part:gsub("^%s+", ""):gsub("%s+$", "")
        if t ~= "" then out[#out + 1] = t end
    end
    return out
end

local function indexOf(list, value)
    for i, v in ipairs(list) do
        if v == value then return i end
    end
    return nil
end

-- ============================================================
-- Listas do jogo
-- ============================================================

local SLOT_ORDER = { "1", "2", "3", "4", "+" }

local STYLE_LIST = {}
local STYLE_SET = {}    -- norm(nome) -> nome
for _, n in ipairs({
    "Akari", "Akari (Ultra)", "Akuto", "Azmei", "Bakuri", "Encho", "Feiko", "Hakka", "Hakochi", "Hidari", "Hinto",
    "Hirakumi", "Ibara", "Imaezi", "Jinko", "Jinko (Secret)", "Kazana", "Kijo", "Kisuki", "Koshoti", "Kozai", "Kumo",
    "Koruto", "Kyamo", "Kyoshin", "Mamori", "Mikage", "Ninyoku", "Okazu", "Oyatsu", "Riku", "Roketto", "Ronin",
    "Sagumi", "Sanju", "Sazuroku", "Shiro", "Taichou", "The Twins", "Timeskip Hinto", "Timeskip Kyamo",
    "Timeskip Okazu", "Tonkura", "Tsuchiro", "Uchikai", "Yakisukai", "Yogan", "Yokai", "Yomosuke",
}) do
    if not STYLE_SET[norm(n)] then
        STYLE_SET[norm(n)] = n
        STYLE_LIST[#STYLE_LIST + 1] = n
    end
end
table.sort(STYLE_LIST, function(a, b) return a:lower() < b:lower() end)

local ABILITY_LIST = {
    "Shield Breaker", "Magnetic Pull", "Lead Feet", "Extra Touch", "Redirection Jump",
    "Curve Spike", "Divine Strength", "Steel Block", "Zero Gravity Set",
    "Boom Jump", "Moonball", "Super Sprint", "Team Spirit", "Rolling Thunder", "Fourth Touch",
}
local ABILITY_SET = {}
for _, n in ipairs(ABILITY_LIST) do ABILITY_SET[norm(n)] = n end

-- ============================================================
-- Configuracao e progresso (arquivo)
-- ============================================================

local ROOT = "ScyFeAutoRollback"
local CONFIG_FILE = ROOT .. "/config_v4.json"
local PREVIOUS_FILE = ROOT .. "/config_v3.json"
local LEGACY_FILE = ROOT .. "/config.json"

local function fsReady()
    return type(writefile) == "function" and type(readfile) == "function"
        and type(isfile) == "function" and type(isfolder) == "function"
        and type(makefolder) == "function"
end

local function readJson(path)
    if not fsReady() then return nil end
    local ok, raw = pcall(function()
        if isfile(path) then return readfile(path) end
        return nil
    end)
    if not ok or type(raw) ~= "string" or raw == "" then return nil end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok2 and type(data) == "table" then return data end
    return nil
end

local DEFAULT_SETTINGS = {
    mode = "Style",
    targetStyles = {},
    extraStyles = "",
    spinType = "Normal",
    targetAbilities = {},
    extraAbilities = "",
    abilityType = "Normal",
    slots = {},                 -- vazio = slot atual
    useRollback = false,
    spinsPerCycle = 10,
    interval = 0.5,
    autoStart = false,
    rejoinOnHit = false,
    saveWait = 3,
    autoCodes = false,
    autoLevelRewards = false,
}

-- Converte o config antigo (v2) para o formato atual
local function migrateLegacy(old)
    local s = {}
    for _, k in ipairs({ "mode", "spinType", "abilityType", "useRollback", "spinsPerCycle", "interval",
        "autoStart", "rejoinOnHit", "saveWait", "autoCodes" }) do
        if old[k] ~= nil then s[k] = old[k] end
    end
    s.targetStyles = toList(old.targetStyles or old.targetStyle)
    s.extraStyles = tostring(old.extraStyles or "")
    s.targetAbilities = toList(old.targetAbilities or old.targetAbility)
    s.extraAbilities = tostring(old.extraAbilities or "")
    local slot = tostring(old.slot or "")
    if indexOf(SLOT_ORDER, slot) then s.slots = { slot } end
    return s
end

local function sanitizeSettings(s)
    -- v3 guardava "slotMode": so o modo Manual tinha slots escolhidos; os demais viram "slot atual"
    if s.slotMode ~= nil and s.slotMode ~= "Manual" then s.slots = {} end
    for k in pairs(s) do
        if DEFAULT_SETTINGS[k] == nil then s[k] = nil end
    end
    for k, v in pairs(DEFAULT_SETTINGS) do
        if s[k] == nil then s[k] = deepCopy(v) end
    end
    if s.mode ~= "Ability" then s.mode = "Style" end
    if s.spinType ~= "Lucky" then s.spinType = "Normal" end
    if s.abilityType ~= "Lucky" then s.abilityType = "Normal" end
    s.targetStyles = toList(s.targetStyles)
    s.targetAbilities = toList(s.targetAbilities)
    s.extraStyles = tostring(s.extraStyles or "")
    s.extraAbilities = tostring(s.extraAbilities or "")
    local slots = {}
    for _, v in ipairs(toList(s.slots)) do
        if indexOf(SLOT_ORDER, v) and not indexOf(slots, v) then slots[#slots + 1] = v end
    end
    s.slots = slots
    s.spinsPerCycle = math.clamp(math.floor(tonumber(s.spinsPerCycle) or 10), 1, 9999)
    s.interval = math.clamp(tonumber(s.interval) or 0.5, 0.1, 10)
    s.saveWait = math.clamp(tonumber(s.saveWait) or 3, 0, 30)
    for _, k in ipairs({ "useRollback", "autoStart", "rejoinOnHit", "autoCodes", "autoLevelRewards" }) do
        s[k] = s[k] == true
    end
    return s
end

local Store = { cfg = nil }

do
    local data = readJson(CONFIG_FILE)
    local migrated = not (data and type(data.settings) == "table")
    if migrated then data = readJson(PREVIOUS_FILE) end
    local cfg = { version = 4, settings = {}, progress = {}, discovered = {} }
    if data and type(data.settings) == "table" then
        cfg.settings = data.settings
        if type(data.discovered) == "table" then cfg.discovered = data.discovered end
        if type(data.progress) == "table" then cfg.progress = data.progress end
    elseif migrated then
        local legacy = readJson(LEGACY_FILE)
        if legacy then cfg.settings = migrateLegacy(legacy) end
    end
    if migrated then
        for _, key in ipairs({"autoStart", "autoCodes", "autoLevelRewards", "useRollback", "rejoinOnHit"}) do
            cfg.settings[key] = false
        end
        for _, progress in pairs(cfg.progress) do
            if type(progress) == "table" then progress.resume = false end
        end
    end
    Store.cfg = cfg
end

local S = sanitizeSettings(Store.cfg.settings)
Store.cfg.settings = S

-- Somente codigos extras opcionais; as preferencias da GUI tem prioridade.
local override = nil
if type(getgenv) == "function" then
    local okEnv, env = pcall(getgenv)
    if okEnv and type(env) == "table" and type(env.ScyFeAutoRollbackConfig) == "table" then
        override = env.ScyFeAutoRollbackConfig
    end
end

-- Progresso fica por conta (UserId)
local function newProgress()
    return {
        done = {},            -- { name, slot, confirmed, at }
        huntSig = "",
        huntDone = false,
        cycles = 0,
        resume = false,
        resumeAt = 0,
        pending = nil,        -- { name, slot, at } aguardando confirmacao
        codes = { done = {}, bad = {}, pending = {} },
    }
end

local function P()
    local key = tostring(LocalPlayer.UserId)
    local p = Store.cfg.progress[key]
    if type(p) ~= "table" then
        p = newProgress()
        Store.cfg.progress[key] = p
    end
    if type(p.done) ~= "table" then p.done = {} end
    if type(p.codes) ~= "table" then p.codes = {} end
    for _, k in ipairs({ "done", "bad", "pending" }) do
        if type(p.codes[k]) ~= "table" then p.codes[k] = {} end
    end
    p.slotLocks = nil   -- removido na v4
    p.codes.log = nil
    return p
end

local saveStatus = "Não salvo"
local function saveStore()
    if not fsReady() then
        saveStatus = "Apenas nesta sessão"
        return false
    end
    local ok, err = pcall(function()
        if not isfolder(ROOT) then makefolder(ROOT) end
        writefile(CONFIG_FILE, HttpService:JSONEncode(Store.cfg))
    end)
    saveStatus = ok and "Salvo localmente" or "Falha ao salvar"
    if not ok then log("Config: " .. tostring(err)) end
    return ok
end

-- ============================================================
-- Sessao, alvos e progresso
-- ============================================================

local Session = { active = false, token = 0, tries = 0, startedAt = 0, luckyRolls = 0 }

-- Discord: somente notificacoes opt-in para o proprio usuario.
-- A URL fica na configuracao local da conta, nunca em logs ou mensagens.
local Discord = { status = "Desativado", avatar = nil, testing = false }
function Discord.config()
    local p = P()
    if type(p.discord) ~= "table" then p.discord = {} end
    local d = p.discord
    d.enabled = d.enabled == true
    if type(d.url) ~= "string" then d.url = "" end
    return d
end
function Discord.validURL(url)
    return type(url) == "string" and #url <= 300
        and url:match("^https://discord%.com/api/webhooks/%d+/[%w_%-]+$") ~= nil
end
function Discord.setStatus(value)
    Discord.status = value
    Hooks.refresh()
end
function Discord.request(options)
    local fn = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
    if not fn then return nil, "HTTP indisponível" end
    local ok, response = pcall(fn, options)
    if not ok or type(response) ~= "table" then return nil, "Falha HTTP" end
    local code = tonumber(response.StatusCode or response.Status or response.status_code)
    if not code or code < 200 or code >= 300 then
        return nil, code and ("HTTP " .. tostring(code)) or "Sem confirmação HTTP"
    end
    return response
end
function Discord.headshot()
    if Discord.avatar then return Discord.avatar end
    local url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
        .. tostring(LocalPlayer.UserId) .. "&size=150x150&format=Png&isCircular=false"
    local response = Discord.request({Url = url, Method = "GET"})
    if not response then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(response.Body or response.body or "") end)
    local item = ok and type(data) == "table" and type(data.data) == "table" and data.data[1]
    local image = type(item) == "table" and item.state == "Completed" and item.imageUrl
    if type(image) == "string" and image:match("^https://[%w%-]+%.rbxcdn%.com/") then
        Discord.avatar = image
        return image
    end
    return nil
end
function Discord.duration(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    return string.format("%02dh %02dm %02ds", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end
function Discord.send(url, event)
    if superseded() or not Discord.validURL(url) then return false, "URL inválida" end
    local embed = {
        title = event.test and "Teste de conexão" or "Objetivo obtido",
        description = event.test and "Webhook configurada corretamente." or "Alvo detectado pelo Style Method. Salvamento ainda não confirmado.",
        color = 0x8576B5,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ", event.at),
        footer = {text = "DAISHYN / STYLE METHOD"},
    }
    if not event.test then
        embed.fields = {
            {name = "Nick da conta", value = LocalPlayer.Name, inline = true},
            {name = event.mode == "Ability" and "Habilidade obtida" or "Estilo obtido", value = tostring(event.name):sub(1, 200), inline = true},
            {name = "Horário", value = "<t:" .. tostring(event.at) .. ":F>", inline = false},
            {name = "Tempo de sessão", value = Discord.duration(event.elapsed), inline = true},
            {name = "Lucky Spins (estimativa)", value = tostring(event.lucky), inline = true},
        }
        -- Somente a imagem publica do avatar da conta local, sem cookies ou tokens Roblox.
        local avatar = Discord.headshot()
        if avatar then embed.thumbnail = {url = avatar} end
    end
    -- Revalida a escolha do usuario depois da consulta externa.
    local d = Discord.config()
    if superseded() or d.url ~= url or (not event.test and not d.enabled) then return false, "Envio cancelado" end
    local response, err = Discord.request({
        Url = url .. "?wait=true", Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = HttpService:JSONEncode({username = "Daishyn Logs", embeds = {embed}, allowed_mentions = {parse = {}}}),
    })
    return response ~= nil, err
end
function Discord.notifyHit(name, mode)
    local d = Discord.config()
    if not d.enabled or not Discord.validURL(d.url) then return nil end
    local event = {name = name, mode = mode, at = os.time(), elapsed = os.time() - Session.startedAt, lucky = Session.luckyRolls}
    local job = {done = false}
    local url = d.url
    Discord.setStatus("Enviando objetivo…")
    task.spawn(function()
        local ran, sent, err = pcall(Discord.send, url, event)
        job.done = true
        Discord.setStatus(ran and sent and "Objetivo enviado" or (ran and err or "Falha no envio"))
    end)
    return job
end

local function persist()
    local p = P()
    p.resume = Session.active
    p.resumeAt = os.time()
    p.resumeJob = tostring(game.JobId or "")
    saveStore()
end

local Catalog = {}
function Catalog.clean(raw)
    local name = tostring(raw or ""):gsub("<[^>]+>", ""):gsub("\194\160", " "):gsub("\226\128\139", "")
    name = name:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    local k = norm(name)
    if k == "" or #name > 100 or not name:find("%a") then return nil end
    if k == "godly" or k == "legendary" or k == "rare" or k == "common" or k == "secret" or k == "ultra" or k == "evo" or k == "outros" or k == "secreto" or k == "true" or k == "false" or k == "success" or k == "ok" or k == "error" then return nil end
    if k == "loading" or k == "loading..." or k == "carregando" or k == "carregando..." or k == "none" or k == "nil" or k == "unknown" or k == "n/a" or k == "rolling" or k == "rolling..." or k == "spin" or k == "style" or k == "ability" or k == "select" then return nil end
    if name:find("[\r\n]") or name:find("[<>]") then return nil end
    return name
end
function Catalog.add(mode, raw, observed)
    local name = Catalog.clean(raw)
    if not name then return nil end
    local k = norm(name)
    local list, set = STYLE_LIST, STYLE_SET
    if mode == "Ability" then list, set = ABILITY_LIST, ABILITY_SET end
    if not set[k] then
        for _, existing in ipairs(list) do
            if nameKey(existing) == nameKey(name) then k = norm(existing); break end
        end
    end
    if not set[k] then
        set[k] = name
        list[#list + 1] = name
        table.sort(list, function(a,b) return norm(a) < norm(b) end)
    end
    if observed then
        local saved = Store.cfg.discovered
        if type(saved[mode]) ~= "table" then saved[mode] = {} end
        if not saved[mode][k] then saved[mode][k] = set[k]; saveStore() end
    end
    return set[k]
end
function Catalog.sync()
    for _, mode in ipairs({"Style", "Ability"}) do
        local saved = Store.cfg.discovered[mode]
        if type(saved) == "table" then
            for _, name in pairs(saved) do if type(name) == "string" then Catalog.add(mode, name, false) end end
        end
        local picked = mode == "Style" and S.targetStyles or S.targetAbilities
        local extra = mode == "Style" and S.extraStyles or S.extraAbilities
        local merged, seen = {}, {}
        local function add(n)
            local name = Catalog.add(mode, n, false)
            if name and not seen[nameKey(name)] then
                seen[nameKey(name)] = true; merged[#merged + 1] = name
            end
        end
        for _, n in ipairs(picked) do add(n) end
        for _, n in ipairs(splitCSV(extra)) do add(n) end
        if mode == "Style" then S.targetStyles, S.extraStyles = merged, ""
        else S.targetAbilities, S.extraAbilities = merged, "" end
    end
end
Catalog.sync()

local function modeInfo()
    if S.mode == "Ability" then
        return {
            service = "AbilityService", panel = "Abilities",
            lucky = (S.abilityType == "Lucky"), set = ABILITY_SET,
        }
    end
    return {
        service = "StyleService", panel = "Styles",
        lucky = (S.spinType == "Lucky"), set = STYLE_SET,
    }
end

-- Alvos do modo atual: marcados na lista + digitados em "Outros", sem repetir
local function activeTargets()
    local picked, extra
    if S.mode == "Ability" then
        picked, extra = S.targetAbilities, S.extraAbilities
    else
        picked, extra = S.targetStyles, S.extraStyles
    end
    local out, seen = {}, {}
    for _, n in ipairs(picked) do
        local k = norm(n)
        if not seen[k] then
            seen[k] = true
            out[#out + 1] = n
        end
    end
    for _, n in ipairs(splitCSV(extra)) do
        local k = norm(n)
        if not seen[k] then
            seen[k] = true
            out[#out + 1] = n
        end
    end
    return out
end

local function isCompleted(name)
    local k = nameKey(name)
    for _, e in ipairs(P().done) do
        if e.confirmed and nameKey(e.name) == k then return true end
    end
    return false
end

local function remainingTargets()
    local out = {}
    for _, n in ipairs(activeTargets()) do
        if not isCompleted(n) then out[#out + 1] = n end
    end
    return out
end

-- Nome do alvo pendente que corresponde ao texto lido, ou nil
local function matchTarget(current)
    if current == nil then return nil end
    local k = nameKey(current)
    for _, n in ipairs(remainingTargets()) do
        if nameKey(n) == k then return n end
    end
    return nil
end

local function huntSignature()
    local keys = {}
    for _, n in ipairs(activeTargets()) do keys[#keys + 1] = norm(n) end
    table.sort(keys)
    return S.mode .. "|" .. table.concat(keys, ",")
end

-- Se mudou modo ou lista de alvos, a caca recomeca
local function syncHunt()
    local p = P()
    local sig = huntSignature()
    if sig ~= p.huntSig then
        p.huntSig = sig
        p.done = {}
        p.huntDone = false
        p.pending = nil
    end
end

local function saveAll()
    Catalog.sync()
    syncHunt()
    persist()
end

local function recordCompleted(name, slot)
    local p = P()
    p.done[#p.done + 1] = { name = name, slot = slot, confirmed = true, at = os.time() }
    saveStore()
end

syncHunt()

-- ============================================================
-- Remotes do Knit
-- ============================================================

local function knitServices()
    local pk = ReplicatedStorage:FindFirstChild("Packages")
    local idx = pk and pk:FindFirstChild("_Index")
    if not idx then return nil end
    local cand = idx:FindFirstChild("sleitnick_knit@1.7.0")
    if not cand then
        for _, c in ipairs(idx:GetChildren()) do
            if c.Name:sub(1, 14) == "sleitnick_knit" then
                cand = c
                break
            end
        end
    end
    local knit = cand and cand:FindFirstChild("knit")
    return knit and knit:FindFirstChild("Services")
end

local function findRemote(serviceName, remoteName)
    local services = knitServices()
    local svc = services and services:FindFirstChild(serviceName)
    local folder = svc and svc:FindFirstChild("RF")
    return folder and folder:FindFirstChild(remoteName)
end

-- A chave do rollback tem um zero-width space (U+200B) entre "Spike" e o byte 143.
-- Escrita com escapes decimais para o caractere invisivel nao se perder ao copiar.
local ROLLBACK_KEY = "Spike\226\128\139\143"

-- ============================================================
-- Leitura do estilo/habilidade atual
-- ============================================================

local function getLobbyPanel(panelName)
    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    local interface = gui and gui:FindFirstChild("Interface")
    local lobby = interface and interface:FindFirstChild("Lobby")
    return lobby and lobby:FindFirstChild(panelName)
end

-- O campo dedicado ao resultado e a unica fonte para autorizar outro giro.
local function readPanel(panelName)
    local panel = getLobbyPanel(panelName)
    local topPanel = panel and panel:FindFirstChild("TopPanel")
    local displayName = topPanel and topPanel:FindFirstChild("DisplayName")
    if not displayName then return nil end
    local ok, txt = pcall(function() return displayName.Text end)
    if not ok or type(txt) ~= "string" then return nil end
    return Catalog.clean(txt)
end

-- Campos separados confirmados no dump. Limitado ao Character local.
local Identity = { character = nil, tag = nil, jersey = nil, source = "Aguardando", useNametag = false }
function Identity.resolve()
    local character = LocalPlayer.Character
    if Identity.character ~= character then
        Identity.character, Identity.tag, Identity.jersey = character, nil, nil
    end
    if not character then return nil, nil end
    if not Identity.tag or not Identity.tag:IsDescendantOf(character) then
        Identity.tag = character:FindFirstChild("Nametag", true)
    end
    if not Identity.jersey or not Identity.jersey:IsDescendantOf(character) then
        Identity.jersey = character:FindFirstChild("JerseyBack", true)
    end
    return Identity.tag, Identity.jersey
end
function Identity.text(node)
    if not node or not node:IsA("TextLabel") then return nil end
    return Catalog.clean(node.Text)
end
function Identity.read()
    local tag, jersey = Identity.resolve()
    local group = tag and tag:FindFirstChild("Container")
    local primary = Identity.text(group and group:FindFirstChild("StyleName"))
    local shirt = Identity.text(jersey and jersey:FindFirstChild("StyleName"))
    return primary, shirt
end
function Identity.levelText()
    local tag = Identity.resolve()
    local group = tag and tag:FindFirstChild("Container")
    local label = group and group:FindFirstChild("PlayerLvl")
    return label and label:IsA("TextLabel") and label.Text or nil
end
function Identity.currentSlotOnly()
    return S.mode == "Style" and #S.slots == 0
end
local function readCurrent()
    if Identity.currentSlotOnly() and Identity.useNametag then
        local primary = Identity.read()
        Identity.source = primary and "Nametag local" or "Nametag indisponível"
        return primary
    end
    local panel = readPanel(modeInfo().panel)
    Identity.source = panel and "Painel do jogo" or "Sem leitura"
    return panel
end

-- ============================================================
-- Selecao de slot (so estilo). O jogo decide o que e permitido.
-- ============================================================

local BLOCK_WORDS = { "buy", "purchase", "robux", "shop", "gamepass", "product", "premium", "vip" }

local function looksLikePurchase(inst)
    local path = inst:GetFullName():lower()
    for _, w in ipairs(BLOCK_WORDS) do
        if path:find(w, 1, true) then return true end
    end
    return false
end

-- Clica num GuiButton chamando os eventos dele
local function pressButton(btn)
    local fired = false
    if type(firesignal) == "function" then
        local a = pcall(firesignal, btn.MouseButton1Click)
        local b = pcall(firesignal, btn.Activated)
        fired = a or b
    end
    if not fired and type(getconnections) == "function" then
        for _, sig in ipairs({ btn.MouseButton1Click, btn.Activated }) do
            local okc, list = pcall(getconnections, sig)
            if okc and type(list) == "table" then
                for _, c in ipairs(list) do
                    if pcall(function() c:Fire() end) then fired = true end
                end
            end
        end
    end
    return fired
end

-- Botao do slot dentro do painel de estilos (nunca botoes de compra)
local function findSlotButton(slot)
    local styles = getLobbyPanel("Styles")
    if not styles then return nil end
    local names, texts
    if slot == "+" then
        names = { ["slot5"] = true, ["5"] = true, ["plus"] = true, ["extra"] = true, ["extraslot"] = true, ["addslot"] = true }
        texts = { ["+"] = true, ["5"] = true }
    else
        names = { [slot] = true, ["slot" .. slot] = true }
        texts = { [slot] = true }
    end
    for _, d in ipairs(styles:GetDescendants()) do
        if d:IsA("GuiButton") and not looksLikePurchase(d) then
            local nm = (d.Name:lower():gsub("[%s_%-]", ""))
            if names[nm] then return d end
            if d:IsA("TextButton") and texts[norm(d.Text)] then return d end
        end
    end
    return nil
end

-- Clica no slot (ate 5 tentativas, 1s entre elas)
local function selectSlot(slot, alive)
    alive = alive or function() return true end
    for _ = 1, 5 do
        local btn = findSlotButton(slot)
        if btn and pressButton(btn) then return true end
        if not alive() then return false end
        task.wait(1)
    end
    return false
end

-- ============================================================
-- Nivel do jogador
-- ============================================================

local function parseLevel(text)
    text = tostring(text or ""):upper()
    text = text:gsub("<[^>]+>", "")
    local n = text:match("^%s*LVL%.?%s*(%d+)%s*$")
        or text:match("^%s*LVL%.?%s*(%d+)%s*%-.*$")
        or text:match("^%s*LEVEL%s*(%d+)%s*$")
        or text:match("^%s*NIVEL%s*(%d+)%s*$")
    return n and tonumber(n) or nil
end

local levelLabelCache = nil

-- Atributo, leaderstats ou o texto "LVL 204" do HUD. Devolve o nivel (ou nil)
local function getPlayerLevel()
    local attr = LocalPlayer:GetAttribute("Level")
    if type(attr) == "number" then return attr end

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, nm in ipairs({ "Level", "LVL", "Lvl", "Nivel" }) do
            local v = ls:FindFirstChild(nm)
            if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
        end
    end

    local tagLevel = parseLevel(Identity.levelText())
    if tagLevel then return tagLevel end

    if levelLabelCache and levelLabelCache.Parent then
        local n = parseLevel(levelLabelCache.Text)
        if n then return n end
    end
    levelLabelCache = nil

    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    if not gui then return nil end
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible then
            local n = parseLevel(d.Text)
            if n then
                local path = d:GetFullName():lower()
                if not (path:find("leaderboard", 1, true) or path:find("scoreboard", 1, true)
                    or path:find("friends", 1, true) or path:find("playerlist", 1, true)) then
                    levelLabelCache = d
                    return n
                end
            end
        end
    end
    return nil
end

-- ============================================================
-- Codigos
-- ============================================================

-- Lista conferida em 25/11/2026 (volleyballlegends.wiki, rocodes.gg e progameguides.com;
-- a wiki cita o anuncio oficial do Discord). Os codigos das updates 94 a 96 ja constam como
-- expirados nas fontes mais recentes. Regra do jogo: resgate exige nivel 15.
local CODE_MIN_LEVEL = 15
local BUILTIN_CODES = { "UPDATE_97", "YOGAN_RETURNS", "TURKEY_STAMPEDE" }

-- Busca a mesma fonte utilizada pelo SecretForn. A lista local e o fallback.
local codeFeed = { list = {}, checkedAt = -math.huge, status = "Lista interna" }
local codeRuntime = { status = "Aguardando", retryAt = {}, unconfirmed = {} }
local codesBusy = false

local function refreshCodeFeed(force)
    if not force and os.clock() - codeFeed.checkedAt < 600 then return end
    codeFeed.checkedAt = os.clock()
    local ok, html = pcall(function()
        return game:HttpGet("https://beebom.com/haikyuu-legends-codes/")
    end)
    if not ok or type(html) ~= "string" or #html > 3000000 then
        codeFeed.status = #codeFeed.list > 0 and "Lista online em cache" or "Lista interna (fonte indisponível)"
        return
    end
    local found, seen = {}, {}
    -- O SecretForn procura itens marcados NEW. Aqui a leitura fica restrita a <li>.
    for item in html:gmatch("<[lL][iI][^>]*>(.-)</[lL][iI]%s*>") do
        local text = item:gsub("<[^>]+>", " "):gsub("&nbsp;", " ")
        if text:upper():find("%(%s*NEW%s*%)") then
            local code = text:match("([A-Z][A-Z0-9_]+)")
            if code and #code >= 3 and #code <= 64 and code ~= "NEW" and not seen[code] then
                seen[code] = true
                found[#found + 1] = code
            end
        end
        if #found >= 3 then break end
    end
    if #found > 0 then
        codeFeed.list = found
        codeFeed.status = "Lista online · " .. #found .. " novos"
    else
        codeFeed.status = #codeFeed.list > 0 and "Lista online em cache" or "Lista interna (sem novos identificados)"
    end
end

local function codeList()
    local out, seen = {}, {}
    local function add(c)
        if type(c) ~= "string" then return end
        c = c:gsub("^%s+", ""):gsub("%s+$", ""):upper()
        if c:match("^[A-Z0-9_]+$") and #c <= 64 and not seen[c] then
            seen[c] = true
            out[#out + 1] = c
        end
    end
    for _, c in ipairs(codeFeed.list) do add(c) end
    for _, c in ipairs(BUILTIN_CODES) do add(c) end
    if override and type(override.codes) == "table" then
        for _, c in ipairs(override.codes) do add(c) end
    end
    return out
end

-- Falha de transporte, false e respostas desconhecidas nao provam codigo expirado.
local function classifyCodeResult(ok, res, detail)
    if not ok then return "retry" end
    local parts = {}
    if type(res) == "string" then parts[#parts + 1] = res end
    if type(detail) == "string" then parts[#parts + 1] = detail end
    if type(res) == "table" then
        for _, key in ipairs({"Message", "message", "Error", "error", "Status", "status", "Reason", "reason"}) do
            if type(res[key]) == "string" then parts[#parts + 1] = res[key] end
        end
    end
    local t = table.concat(parts, " "):lower()
    if t:find("level", 1, true) or t:find("lvl", 1, true) or t:find("nivel", 1, true) or t:find("nível", 1, true) then return "level" end
    if t:find("already", 1, true) or t:find("ja resgat", 1, true) or t:find("já resgat", 1, true) then return "done" end
    if t:find("invalid", 1, true) or t:find("expired", 1, true) or t:find("not valid", 1, true)
        or t:find("inval", 1, true) or t:find("expirad", 1, true) then return "bad" end
    if res == true or (type(res) == "table" and (res.Success == true or res.success == true or res.Redeemed == true or res.redeemed == true)) then return "ok" end
    if res == false or (type(res) == "table" and (res.Success == false or res.success == false)) then return "unconfirmed" end
    if t == "ok" or t == "success" or t:find("successfully redeemed", 1, true) or t == "redeemed" then return "ok" end
    return "unconfirmed"
end

local function pendingCodesCount()
    local n = 0
    for _ in pairs(P().codes.pending) do n = n + 1 end
    return n
end

local function canTryCode(cs, code)
    return not cs.done[code] and not cs.bad[code] and not codeRuntime.unconfirmed[code]
        and os.clock() >= (codeRuntime.retryAt[code] or 0)
end

local function eligibleCodes()
    local cs, n = P().codes, 0
    for _, code in ipairs(codeList()) do
        if canTryCode(cs, code) then n = n + 1 end
    end
    return n
end

local function codeSummary()
    local cs = P().codes
    local ok, bad, uncertain = 0, 0, 0
    for _ in pairs(cs.done) do ok = ok + 1 end
    for _ in pairs(cs.bad) do bad = bad + 1 end
    for _ in pairs(codeRuntime.unconfirmed) do uncertain = uncertain + 1 end
    return ok, pendingCodesCount(), bad, uncertain
end

local function runCodes(manual)
    if codesBusy or superseded() or (not manual and not S.autoCodes) then return end
    codesBusy = true
    codeRuntime.status = "Verificando códigos…"
    Hooks.refresh()
    local okRun, errRun = pcall(function()
        local savedCodes = P().codes
        if savedCodes.resultVersion ~= 2 then
            -- A versao anterior marcava erros e respostas desconhecidas como definitivos.
            savedCodes.done, savedCodes.bad, savedCodes.pending = {}, {}, {}
            savedCodes.resultVersion = 2
            saveStore()
        end
        refreshCodeFeed(manual == true and os.clock() - codeFeed.checkedAt >= 60)
        if superseded() then return end
        local cs = P().codes
        local level = getPlayerLevel()
        if not level then
            codeRuntime.status = "Nível não identificado. Tente novamente."
            return
        end
        if level < CODE_MIN_LEVEL then
            for _, code in ipairs(codeList()) do
                if not cs.done[code] and not cs.bad[code] then cs.pending[code] = CODE_MIN_LEVEL end
            end
            saveStore()
            codeRuntime.status = "Aguardando nível " .. CODE_MIN_LEVEL
            return
        end
        local rf = findRemote("CodeService", "Redeem")
        if not rf then
            codeRuntime.status = "Serviço de códigos indisponível"
            return
        end
        local attempted = 0
        for _, code in ipairs(codeList()) do
            if superseded() or (not manual and not S.autoCodes) then break end
            if canTryCode(cs, code) then
                attempted = attempted + 1
                codeRuntime.status = "Resgatando " .. code
                Hooks.refresh()
                local ok, res, detail = pcall(function() return rf:InvokeServer(code) end)
                local status = classifyCodeResult(ok, res, detail)
                log(string.format("codigo %s -> %s (%s)", code, status, tostring(res)))
                if status == "level" then
                    cs.pending[code] = CODE_MIN_LEVEL
                    codeRuntime.retryAt[code] = os.clock() + 60
                elseif status == "bad" then
                    cs.bad[code] = true
                    cs.pending[code] = nil
                elseif status == "ok" or status == "done" then
                    cs.done[code] = true
                    cs.pending[code] = nil
                elseif status == "retry" then
                    codeRuntime.retryAt[code] = os.clock() + 120
                else
                    -- Sem confirmacao: nao marca como resgatado, nem repete na mesma sessao.
                    codeRuntime.unconfirmed[code] = true
                    cs.pending[code] = nil
                end
                saveStore()
                task.wait(0.5)
            end
        end
        codeRuntime.status = attempted == 0 and "Nenhum código novo disponível" or "Verificação finalizada"
    end)
    codesBusy = false
    if not okRun then
        codeRuntime.status = "Falha na verificação; tente novamente"
        log("erro nos codigos: " .. tostring(errRun))
    end
    Hooks.refresh()
end

-- ============================================================
-- Maquina de estados
-- ============================================================

local Machine = { state = "INITIALIZING", detail = "" }

-- IDLE e ERROR podem ser alcancados de qualquer estado
local TRANSITIONS = {
    INITIALIZING = { LOADING = true },
    IDLE = { LOADING = true },
    LOADING = { READY = true, COMPLETED = true },
    READY = { ROLLING = true, SAVING = true, COMPLETED = true, LOADING = true },
    ROLLING = { READY = true, SAVING = true, REJOINING = true },
    SAVING = { REJOINING = true, READY = true, COMPLETED = true },
    REJOINING = { LOADING = true },
    ERROR = { LOADING = true },
    COMPLETED = { LOADING = true },
}

local function setState(name, detail)
    local cur = Machine.state
    if name ~= cur and name ~= "IDLE" and name ~= "ERROR" then
        local allowed = TRANSITIONS[cur]
        if not (allowed and allowed[name]) then
            log("transicao invalida " .. cur .. " -> " .. name .. " (ignorada)")
            return false
        end
    end
    Machine.state = name
    Machine.detail = detail or ""
    Hooks.refresh()
    return true
end

local function setDetail(text)
    Machine.detail = text or ""
    Hooks.refresh()
end

-- msg: texto curto para o usuario | detail: informacao tecnica (so no console)
local function fail(msg, detail)
    log("ERRO: " .. tostring(detail or msg))
    Session.active = false
    setState("ERROR", tostring(msg))
    persist()
end

local function completeHunt()
    P().huntDone = true
    Session.active = false
    setState("COMPLETED", "")
    persist()
end

local function alwaysAlive() return true end

local function waitTime(seconds, alive)
    alive = alive or alwaysAlive
    local t0 = os.clock()
    while alive() and os.clock() - t0 < seconds do
        task.wait(0.1)
    end
end

-- ============================================================
-- Preparacao: somente dependencias do giro, sem verificar o carregamento do lobby.
-- ============================================================

local function ensureReady(alive)
    -- Sequencia de entrada: encerra carregamento 3x, aguarda e abre o modo.
    -- Nao verifica lobby, personagem ou texto do estilo antes de preparar o menu.
    local mode = S.mode
    Identity.useNametag = false
    local function valid()
        return alive() and S.mode == mode
    end
    local function remote(name)
        return findRemote("GameService", name)
    end
    setDetail("Conectando serviços de giro…")
    while valid() and (not remote("NotifyLoadingScreenEnded")
        or (not Identity.currentSlotOnly() and not remote("SetFlag")) or not findRemote(modeInfo().service, "Roll")) do
        task.wait(0.5)
    end
    if not valid() then return false, "cancelado" end

    local successes = 0
    for attempt = 1, 3 do
        if not valid() then return false, "cancelado" end
        setDetail(string.format("Encerrando carregamento (%d/3)", attempt))
        local notify = remote("NotifyLoadingScreenEnded")
        if notify then
            local ok, response = pcall(function() return notify:InvokeServer() end)
            if ok and response ~= false then successes = successes + 1 end
        end
        if attempt < 3 then waitTime(0.35, valid) end
    end
    if not valid() then return false, "cancelado" end
    if successes == 0 then log("Nenhuma chamada de encerramento foi confirmada") end
    setDetail("Preparando seção de giro…")
    waitTime(2.5, valid)
    if not valid() then return false, "cancelado" end

    if Identity.currentSlotOnly() then
        setDetail("Identificando personagem equipado…")
        if waitUntil(function() return not valid() or Identity.read() ~= nil end, 12, 0.2) and valid() and Identity.read() then
            local flag = remote("SetFlag")
            if flag then
                local ok, response = pcall(function() return flag:InvokeServer("Style1") end)
                if not ok or response == false then log("Preparação Style1 não confirmada: " .. tostring(response)) end
            end
            if not valid() then return false, "cancelado" end
            Identity.useNametag = true
            Identity.source = "Nametag local"
            return true
        end
        if not valid() then return false, "cancelado" end
    end

    local wanted = mode == "Ability" and "Ability1" or "Style1"
    local panelName = modeInfo().panel
    local function menuVisible()
        local node = getLobbyPanel(panelName)
        if not node then return false end
        while node and node ~= LocalPlayer do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("LayerCollector") and not node.Enabled then return false end
            node = node.Parent
        end
        return true
    end
    for attempt = 1, 3 do
        if not valid() then return false, "cancelado" end
        setDetail(string.format("Abrindo %s (%d/3)", mode == "Ability" and "habilidades" or "personagens", attempt))
        local flag = remote("SetFlag")
        if flag then
            local ok, response = pcall(function() return flag:InvokeServer(wanted) end)
            if not ok or response == false then log("SetFlag não confirmado: " .. tostring(response)) end
        end
        -- A resposta do remote nao comprova que o menu apareceu.
        local started = os.clock()
        while valid() and os.clock() - started < 1.5 do
            if menuVisible() then
                waitTime(0.35, valid)
                return valid(), "cancelado"
            end
            task.wait(0.1)
        end
    end
    if not valid() then return false, "cancelado" end
    return false, "menu"
end

-- ============================================================
-- Giro
-- ============================================================

-- Um pedido de giro por vez; nao repete pedido de resultado ambiguo.
local function spinWithRetry(alive)
    if not alive() then return false, "cancelado" end
    local info = modeInfo()
    local rf = findRemote(info.service, "Roll")
    if not rf then
        return false, "Serviço de giro indisponível (" .. info.service .. ")", "Serviço indisponível."
    end
    local ok, res = pcall(function() return rf:InvokeServer(info.lucky) end)
    if not ok then
        return false, "Erro de execução: " .. tostring(res), "Erro de execução. Consulte F9."
    end
    if res == false then
        -- Booleano sem contrato documentado: não conta nem reenvia antes da confirmação.
        log("Roll retornou false; aguardando confirmação do resultado atual.")
        return true, res
    end
    if info.lucky then Session.luckyRolls = Session.luckyRolls + 1 end
    return true, res
end

-- Retorno textual/estruturado so corrobora a leitura quando corresponde exatamente ao painel.
local function resultName(res)
    if type(res) == "string" then return norm(res) end
    if type(res) == "table" then
        local value = res.Style or res.style or res.Ability or res.ability or res.Name or res.name
        if type(value) == "string" then return norm(value) end
    end
    return nil
end

local function waitForTarget(maxWait, alive, before, response, mode)
    local t0 = os.clock()
    local acknowledged = resultName(response)
    local info = modeInfo()
    if acknowledged then
        local known = false
        for name in pairs(info.set) do if nameKey(name) == nameKey(acknowledged) then known = true; break end end
        if not known and not matchTarget(acknowledged) then acknowledged = nil end
    end
    local interval = math.max(0.1, tonumber(maxWait) or 0.5)
    local signature = huntSignature()
    local last, stableAt = nil, t0
    while alive() and S.mode == mode and huntSignature() == signature do
        local current = readCurrent()
        local k = current and nameKey(current) or nil
        local now = os.clock()
        if k ~= last then last, stableAt = k, now end
        local hit = matchTarget(current)
        if hit and now - stableAt >= 0.05 then
            if acknowledged and nameKey(acknowledged) ~= k then return nil, nil, false end
            Catalog.add(mode, current, true)
            return hit, current, true
        end
        -- A named target in the response must be confirmed by the current source;
        -- never keep rolling if that response conflicts with the visible result.
        -- Same name is not by itself evidence of a new roll. Only use a matching
        -- known response or an actual change in the observed slot.
        if k and now - t0 >= interval and now - stableAt >= math.min(interval, 0.1) then
            if (acknowledged and nameKey(acknowledged) == k) or (not acknowledged and k ~= nameKey(before)) then
                Catalog.add(mode, current, true)
                return nil, current, true
            end
        end
        if now - t0 >= math.max(8, interval + 2) then return nil, nil, false end
        task.wait(0.05)
    end
    return nil, nil, false
end

-- REJOIN: reentra no jogo mantendo o que foi salvo. Tenta ate 4 vezes.
local function teleportRejoin(alive, text)
    alive = alive or alwaysAlive
    for attempt = 1, 4 do
        if not alive() then return false, "cancelado" end
        setState("REJOINING", string.format("%s (%d/4)", text, attempt))
        pcall(function() TeleportService:Teleport(game.PlaceId) end)
        waitTime(12, alive)
    end
    return false, "teleport nao completou"
end

-- ROLLBACK: desfaz as acoes desde o ultimo save e reentra
local function rollbackAndRejoin(alive)
    local rf = nil
    local t0 = os.clock()
    while alive() and not rf and os.clock() - t0 < 15 do
        rf = findRemote("SettingsService", "UpdateKeybind")
        if not rf then task.wait(0.5) end
    end
    if not alive() then return false, "cancelado" end
    if not rf then return false, "remote UpdateKeybind nao encontrado" end

    local p = P()
    p.cycles = (tonumber(p.cycles) or 0) + 1
    setState("REJOINING", "rollback")
    persist() -- grava resume=true para o autoexec continuar depois do teleport

    local ok, result = pcall(function()
        return rf:InvokeServer("MouseButton1", true, ROLLBACK_KEY)
    end)
    if not ok or result == false then return false, "rollback não confirmado: " .. tostring(result) end
    if not alive() then return false, "cancelado" end
    return teleportRejoin(alive, "rollback")
end

-- ============================================================
-- Slot do proximo objetivo e confirmacao
-- ============================================================

-- Primeiro slot escolhido que ainda nao guarda um objetivo concluido.
-- Sem slots escolhidos (ou em habilidades) existe um unico lugar: o atual.
local function chooseSlot()
    if S.mode == "Ability" or #S.slots == 0 then
        if #P().done > 0 then return nil end
        return (S.mode == "Ability") and "-" or "Atual"
    end
    local used = {}
    for _, e in ipairs(P().done) do
        if e.slot then used[e.slot] = true end
    end
    for _, sl in ipairs(SLOT_ORDER) do
        if indexOf(S.slots, sl) and not used[sl] then return sl end
    end
    return nil
end

-- Depois do rejoin: confirma que o resultado foi realmente salvo
local function confirmPending(alive)
    local p = P()
    local pend = p.pending
    if not pend then return true end
    setDetail("Confirmando " .. pend.name)
    if pend.slot and pend.slot ~= "Atual" and pend.slot ~= "-" then
        if not selectSlot(pend.slot, alive) then
            if not alive() then return false, "cancelado" end
            return false, "Slot " .. pend.slot .. " indisponível para confirmar " .. pend.name .. "."
        end
        waitTime(1, alive)
    end

    local t0 = os.clock()
    while alive() and os.clock() - t0 < 12 do
        local seen = readCurrent()
        if seen and nameKey(seen) == nameKey(pend.name) then
            recordCompleted(pend.name, pend.slot)
            p.pending = nil
            saveStore()
            return true
        end
        task.wait(0.5)
    end
    if not alive() then return false, "cancelado" end
    p.pending = nil
    saveStore()
    return false, pend.name .. " não foi confirmado após o rejoin."
end

-- ============================================================
-- Codigos na inicializacao (uma vez por execucao do script)
-- ============================================================

local codesStartupDone = false
local function codesStartup()
    if codesStartupDone then
        waitUntil(function() return not codesBusy end, 40, 0.5)
        return
    end
    codesStartupDone = true
    waitUntil(function() return findRemote("CodeService", "Redeem") ~= nil end, 30, 1)
    waitUntil(function() return getPlayerLevel() ~= nil end, 20, 1)
    if S.autoCodes and not superseded() then runCodes() end
end

-- ============================================================
-- Loop de giro e sessao
-- ============================================================

-- Gira ate vir um alvo. Devolve o nome do alvo; nil se parou/errou/deu rollback
local function rollLoop(alive)
    Session.tries = 0
    local mode = S.mode
    local signature = huntSignature()
    while alive() do
        if signature ~= huntSignature() then fail("Alvos alterados; reinicie a sessão."); return nil end
        local before = readCurrent()
        if not before then fail("Estilo/habilidade atual não identificado; nenhum giro enviado."); return nil end
        local already = matchTarget(before)
        if already then return already end
        if S.useRollback and Session.tries >= S.spinsPerCycle then
            local ok, err = rollbackAndRejoin(alive)
            if alive() and not ok then fail("Rollback não concluído.", err) end
            return nil
        end
        setState("ROLLING", "")
        local ok, response, diagnostic = spinWithRetry(alive)
        if not alive() then return nil end
        if not ok then fail(diagnostic or "Falha ao girar.", response); return nil end
        local hit, observed, confirmed = waitForTarget(S.interval, alive, before, response, mode)
        if not alive() then return nil end
        if signature ~= huntSignature() then fail("Alvos alterados; confira o resultado antes de reiniciar."); return nil end
        if response == false then
            if not confirmed or not observed or nameKey(observed) == nameKey(before) then
                fail("Giro não confirmado (retorno false).", "Nenhuma mudança comprovada; nenhum novo giro foi enviado.")
                return nil
            end
            if modeInfo().lucky then Session.luckyRolls = Session.luckyRolls + 1 end
        end
        if not confirmed then fail("Resultado não confirmado. Confira o estilo antes de reiniciar."); return nil end
        Session.tries = Session.tries + 1
        if hit then return hit end
    end
    return nil
end

local function sessionMain(token)
    local function alive()
        return Session.active and token == Session.token and not superseded()
    end

    setState("LOADING", "")
    if #activeTargets() == 0 then
        fail("Selecione ao menos um alvo.")
        return
    end
    local okReady, missing = ensureReady(alive)
    if not alive() then return end
    if not okReady then
        if missing == "remote" then
            fail("Serviço de spin indisponível.")
        elseif missing == "menu" then
            fail("Não foi possível abrir a seção. Abra pelo jogo e tente iniciar novamente.")
        elseif missing == "cancelado" then
            fail("Preparação cancelada; confira o modo selecionado.")
        else
            fail("Não foi possível preparar a seção de giro.")
        end
        return
    end

    -- Os codigos ja rodam em tarefa separada; nao bloqueiam o inicio dos giros.
    local okC, errC = confirmPending(alive)
    if not alive() then return end
    if not okC then
        fail(errC)
        return
    end

    while alive() do
        setState("READY", "")
        if #activeTargets() == 0 then
            fail("Selecione ao menos um alvo.")
            return
        end
        if #remainingTargets() == 0 then
            completeHunt()
            return
        end

        local slot = chooseSlot()
        if not slot then
            fail("Sem slot livre para o próximo objetivo.")
            return
        end
        if slot ~= "Atual" and slot ~= "-" then
            if not selectSlot(slot, alive) then
                if alive() then fail("Slot " .. slot .. " indisponível.") end
                return
            end
            waitTime(1, alive)
            if not alive() then return end
        end
        Session.slot = slot

        -- o slot ja tem um alvo? registra sem gastar spin
        local pre = matchTarget(readCurrent())
        if pre then
            recordCompleted(pre, slot)
        else
            local hit = rollLoop(alive)
            if not hit then return end

            setState("SAVING", hit)
            P().pending = { name = hit, slot = slot, at = os.time() }
            persist()
            -- Notifica apenas um alvo novo, nunca um estilo que ja estava no slot.
            local notification = Discord.notifyHit(hit, S.mode)

            waitTime(S.saveWait, alive)
            if S.rejoinOnHit and notification then
                local deadline = os.clock() + 5
                while alive() and not notification.done and os.clock() < deadline do task.wait(0.1) end
            end
            if not alive() then return end
            if S.rejoinOnHit then
                local okT, errT = teleportRejoin(alive, "Guardando " .. hit)
                if alive() and not okT then fail("Rejoin não concluído.", errT) end
                return
            end
            -- sem rejoin: confirma na hora (o servidor so salva ao sair do jogo)
            local okP, errP = confirmPending(alive)
            if not alive() then return end
            if not okP then
                fail(errP)
                return
            end
        end
    end
end

local function resetProgress()
    local p = P()
    p.done = {}
    p.huntDone = false
    p.pending = nil
    p.cycles = 0
    saveStore()
    Hooks.refresh()
end

-- fresh = true: inicio manual. Se a caca anterior terminou, comeca uma nova
local function startSession(fresh)
    if Session.active then return false end
    if fresh and P().huntDone then resetProgress() end
    Session.active = true
    Session.token = Session.token + 1
    Session.tries = 0
    Session.startedAt = os.time()
    Session.luckyRolls = 0
    Session.slot = nil
    persist()
    local token = Session.token
    task.spawn(function()
        local ok, err = pcall(sessionMain, token)
        if not ok and token == Session.token and Session.active then
            fail("Erro inesperado.", err)
        end
    end)
    return true
end

local function stopSession()
    Session.active = false
    Session.token = Session.token + 1
    setState("IDLE", "")
    persist()
end

-- Resgate de nivel: mesmo endpoint de Claim Level Rewards das referencias.
local rewards = { busy = false, status = "Aguardando", lastTry = -math.huge, lastLevel = nil }
local function claimLevelRewards(manual)
    if superseded() or rewards.busy then return end
    if not manual and not S.autoLevelRewards then return end
    if Machine.state == "SAVING" or Machine.state == "REJOINING" then
        rewards.status = "Aguardando fim da operação"
        Hooks.refresh()
        return
    end
    local now = os.clock()
    if now - rewards.lastTry < 10 then return end
    rewards.busy = true
    rewards.lastTry = now
    rewards.status = "Consultando…"
    Hooks.refresh()
    local ok, result = pcall(function()
        local rf = findRemote("LevelService", "ClaimLevelRewards")
        if not rf or not rf:IsA("RemoteFunction") then error("Serviço indisponível", 0) end
        return rf:InvokeServer()
    end)
    rewards.busy = false
    if superseded() then return end
    if ok and result ~= false then
        rewards.lastLevel = getPlayerLevel()
        rewards.status = "Solicitação enviada"
    else
        rewards.status = "Não confirmado; tente novamente"
        if not ok then log("Recompensas: " .. tostring(result)) end
    end
    Hooks.refresh()
end

local function startBackground()
    task.spawn(function()
        while not superseded() do
            task.wait(30)
            if superseded() then break end
            if S.autoLevelRewards and not rewards.busy then
                local lvl = getPlayerLevel()
                if os.clock() - rewards.lastTry >= 120 or (lvl ~= nil and lvl ~= rewards.lastLevel and os.clock() - rewards.lastTry >= 30) then
                    task.spawn(claimLevelRewards, false)
                end
            end
            if S.autoCodes and not codesBusy and (eligibleCodes() > 0 or os.clock() - codeFeed.checkedAt >= 600)
                and Machine.state ~= "SAVING" and Machine.state ~= "REJOINING" then
                local lvl = getPlayerLevel()
                if lvl and lvl >= CODE_MIN_LEVEL then runCodes() end
            end
        end
    end)
end

-- ============================================================
-- GUI (dentro de uma funcao para nao estourar o limite de variaveis locais do chunk)
-- ============================================================

local function buildGui()
-- Interface nova para teste em executor. Lógica operacional da versão original preservada.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
assert(player, "Execute este laboratório no cliente após entrar no jogo")
local playerGui = player:WaitForChild("PlayerGui")
local guiParent = playerGui
if type(gethui) == "function" then
    local ok, hiddenGui = pcall(gethui)
    if ok and typeof(hiddenGui) == "Instance" then guiParent = hiddenGui end
end
local function removePrevious(parent)
    local ok, previous = pcall(function() return parent:FindFirstChild("DaishynStyleMethod") end)
    if ok and previous then pcall(function() previous:Destroy() end) end
end
removePrevious(playerGui)
if guiParent ~= playerGui then removePrevious(guiParent) end

local theme = {
    bg = Color3.fromRGB(12, 12, 14), side = Color3.fromRGB(17, 17, 19),
    panel = Color3.fromRGB(22, 22, 24), field = Color3.fromRGB(32, 32, 35),
    selected = Color3.fromRGB(43, 43, 48), text = Color3.fromRGB(241, 241, 243),
    muted = Color3.fromRGB(160, 160, 169), line = Color3.fromRGB(53, 53, 59),
    discord = Color3.fromRGB(88, 101, 242), success = Color3.fromRGB(70, 201, 139),
    warning = Color3.fromRGB(234, 181, 79), error = Color3.fromRGB(239, 83, 80),
}
local state = {
    page = "Início", visible = true, destroyed = false, popup = nil,
    key = Enum.KeyCode.RightControl, capturing = false, notifications = true,
    scale = 1, transparency = 0, showBubble = true, active = false,
    mode = "Personagens", spin = "Normal", targets = {}, slots = {},
    rollback = false, rejoin = false, autoStart = false, autoRewards = false,
    autoCodes = false, discord = false, webhook = "", spins = "10", interval = "1", wait = "5",
}
local connections, pages, navButtons, searchItems, refreshers = {}, {}, {}, {}, {}
local activeDrag, activeSlider
local closePopup, selectPage, refreshAll, showNotice, setVisible, reflow

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end
local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end
local function pad(object, left, top, right, bottom)
    create("UIPadding", {PaddingLeft = UDim.new(0, left), PaddingTop = UDim.new(0, top), PaddingRight = UDim.new(0, right), PaddingBottom = UDim.new(0, bottom)}, object)
end
local function list(object, gap)
    create("UIListLayout", {Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder}, object)
end
local function frame(parent, color, properties)
    local props = properties or {}
    props.BackgroundColor3 = color
    props.BorderSizePixel = 0
    return create("Frame", props, parent)
end
local function label(parent, text, size, color, properties)
    local props = properties or {}
    if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
    props.Text = text
    props.Font = props.Font or Enum.Font.BuilderSans
    props.TextSize = size
    props.TextColor3 = color
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return create("TextLabel", props, parent)
end
local function button(parent, text, properties)
    local props = properties or {}
    props.Text = text
    props.Font = props.Font or Enum.Font.BuilderSans
    props.TextSize = props.TextSize or 14
    props.TextColor3 = props.TextColor3 or theme.text
    props.BackgroundColor3 = props.BackgroundColor3 or theme.field
    props.BorderSizePixel = 0
    props.AutoButtonColor = false
    local result = create("TextButton", props, parent)
    round(result, 6)
    return result
end
local function input(parent, placeholder, properties)
    local props = properties or {}
    props.PlaceholderText = placeholder
    props.Text = props.Text or ""
    props.ClearTextOnFocus = false
    props.BackgroundColor3 = theme.field
    props.BorderSizePixel = 0
    props.TextColor3 = theme.text
    props.PlaceholderColor3 = theme.muted
    props.TextSize = 14
    props.Font = Enum.Font.BuilderSans
    props.TextXAlignment = Enum.TextXAlignment.Left
    local result = create("TextBox", props, parent)
    round(result, 6)
    pad(result, 10, 0, 10, 0)
    return result
end
local gui = create("ScreenGui", {Name = "DaishynStyleMethod", ResetOnSpawn = false, DisplayOrder = 998, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
if type(protect_gui) == "function" then pcall(protect_gui, gui) end
if type(syn) == "table" and type(syn.protect_gui) == "function" then pcall(syn.protect_gui, gui) end
local parented = pcall(function() gui.Parent = guiParent end)
if not parented or not gui.Parent then gui.Parent = playerGui end
local root = create("CanvasGroup", {Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(860, 540), BackgroundColor3 = theme.bg, BorderSizePixel = 0, ClipsDescendants = true}, gui)
round(root, 12)
local sidebar = frame(root, theme.side, {Name = "Sidebar", Size = UDim2.new(0, 160, 1, 0)})
local logo = create("ImageLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(13, 17), Size = UDim2.fromOffset(29, 29), Image = "rbxthumb://type=Asset&id=93183238335305&w=150&h=150", ScaleType = Enum.ScaleType.Fit}, sidebar)
local brand = label(sidebar, "DAISHYN\nSTYLE", 15, theme.text, {Position = UDim2.fromOffset(49, 11), Size = UDim2.new(1, -55, 0, 44), Font = Enum.Font.BuilderSansBold})
local navigation = create("ScrollingFrame", {Name = "Navigation", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 70), Size = UDim2.new(1, -16, 1, -80), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = theme.line}, sidebar)
list(navigation, 5)
local main = frame(root, theme.bg, {Name = "Main", Position = UDim2.fromOffset(160, 0), Size = UDim2.new(1, -160, 1, 0)})
local header = frame(main, theme.bg, {Name = "Header", Size = UDim2.new(1, 0, 0, 52), Active = true})
local title = label(header, "Início", 18, theme.text, {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -165, 1, 0), Font = Enum.Font.BuilderSansMedium})
local searchButton = button(header, "⌕", {Position = UDim2.new(1, -144, 0, 10), Size = UDim2.fromOffset(34, 32), TextSize = 21})
local minimize = button(header, "–", {Position = UDim2.new(1, -104, 0, 10), Size = UDim2.fromOffset(34, 32), TextSize = 20})
local exitButton = button(header, "×", {Position = UDim2.new(1, -64, 0, 10), Size = UDim2.fromOffset(34, 32), TextSize = 20})
local content = frame(main, theme.bg, {Name = "Content", Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 1, -52)})
local bubble = button(gui, "D", {Name = "Restore", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = theme.panel, Font = Enum.Font.BuilderSansBold, TextSize = 19, Visible = false})
round(bubble, 22)
local notices = frame(gui, theme.bg, {Name = "Notices", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(260, 90), BackgroundTransparency = 1})
list(notices, 5)

local popupLayer = frame(root, theme.bg, {Name = "PopupLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 20})
local catcher = button(popupLayer, "", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20})
local popup = frame(popupLayer, theme.panel, {Name = "Popup", Size = UDim2.fromOffset(300, 220), ZIndex = 21, ClipsDescendants = true})
round(popup, 8)
local popupConnections = {}
local function popupConnect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(popupConnections, c)
end
closePopup = function()
    for _, connection in ipairs(popupConnections) do connection:Disconnect() end
    table.clear(popupConnections)
    for _, child in ipairs(popup:GetChildren()) do if not child:IsA("UICorner") then child:Destroy() end end
    popupLayer.Visible = false
    state.popup = nil
end
connect(catcher.Activated, closePopup)
local function openPopup(kind, height)
    closePopup()
    state.popup = kind
    popupLayer.Visible = true
    local width = math.max(120, math.min(400, root.AbsoluteSize.X - 24))
    local availableHeight = math.max(80, root.AbsoluteSize.Y - 24)
    popup.Size = UDim2.fromOffset(width, math.min(height, availableHeight))
    popup.Position = UDim2.fromOffset(math.floor((root.AbsoluteSize.X - width) / 2), math.max(12, math.floor((root.AbsoluteSize.Y - popup.Size.Y.Offset) / 2)))
end
showNotice = function(message, color)
    if state.destroyed or not state.notifications then return end
    local item = label(notices, message, 13, color or theme.text, {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 0, BackgroundColor3 = theme.panel, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true})
    round(item, 7)
    task.delay(3, function() if not state.destroyed and item.Parent then item:Destroy() end end)
end
local function confirm(message, action)
    openPopup("confirm", 150)
    label(popup, message, 15, theme.text, {Position = UDim2.fromOffset(16, 15), Size = UDim2.new(1, -32, 0, 66), TextWrapped = true, ZIndex = 22})
    local cancel = button(popup, "Cancelar", {Position = UDim2.new(0, 12, 1, -46), Size = UDim2.new(0.5, -18, 0, 34), ZIndex = 22})
    local accept = button(popup, "Confirmar", {Position = UDim2.new(0.5, 6, 1, -46), Size = UDim2.new(0.5, -18, 0, 34), BackgroundColor3 = theme.error, ZIndex = 22})
    popupConnect(cancel.Activated, closePopup)
    popupConnect(accept.Activated, function() closePopup(); action() end)
end
local function normalize(value)
    value = string.lower(value)
    for a, b in pairs({["á"]="a", ["à"]="a", ["ã"]="a", ["â"]="a", ["é"]="e", ["ê"]="e", ["í"]="i", ["ó"]="o", ["ô"]="o", ["õ"]="o", ["ú"]="u", ["ç"]="c"}) do value = value:gsub(a, b) end
    return value
end
local function register(pageName, sectionName, name, row, body)
    table.insert(searchItems, {page = pageName, section = sectionName, name = name, row = row, body = body})
end
local function page(name)
    local scroll = create("ScrollingFrame", {Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = theme.line, Visible = false}, content)
    pad(scroll, 16, 12, 16, 16)
    list(scroll, 12)
    pages[name] = scroll
    local nav = button(navigation, name, {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = theme.side, TextXAlignment = Enum.TextXAlignment.Left})
    pad(nav, 12, 0, 8, 0)
    navButtons[name] = nav
    connect(nav.Activated, function() selectPage(name) end)
    return scroll
end
selectPage = function(name)
    if not pages[name] then return end
    closePopup()
    state.page = name
    title.Text = name
    for pageName, scroller in pairs(pages) do
        scroller.Visible = pageName == name
        navButtons[pageName].BackgroundColor3 = pageName == name and theme.selected or theme.side
        navButtons[pageName].TextColor3 = pageName == name and theme.text or theme.muted
    end
end
local function section(parent, name)
    local box = frame(parent, theme.panel, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
    round(box, 8)
    pad(box, 12, 8, 12, 10)
    list(box, 5)
    local heading = button(box, name .. "   ▾", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = theme.panel, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSansMedium, TextSize = 15})
    local body = frame(box, theme.panel, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
    list(body, 5)
    connect(heading.Activated, function() body.Visible = not body.Visible; heading.Text = name .. (body.Visible and "   ▾" or "   ▸"); closePopup() end)
    return body
end
local function row(parent, height)
    return frame(parent, theme.panel, {Size = UDim2.new(1, 0, 0, height or 40)})
end
local function textRow(parent, pageName, sectionName, name, value)
    local r = row(parent, 36)
    label(r, name, 14, theme.text, {Size = UDim2.new(0.55, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd})
    local v = label(r, value, 13, theme.muted, {Position = UDim2.fromScale(0.55, 0), Size = UDim2.new(0.45, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
    register(pageName, sectionName, name, r, parent)
    return v
end
local function action(parent, pageName, sectionName, name, callback, color)
    local b = button(parent, name, {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = color or theme.field})
    register(pageName, sectionName, name, b, parent)
    connect(b.Activated, callback)
    return b
end
local function toggle(parent, pageName, sectionName, name, key, onChange)
    local r = row(parent, 40)
    label(r, name, 14, theme.text, {Size = UDim2.new(1, -62, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd})
    local b = button(r, "", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(40, 22)})
    round(b, 11)
    local knob = frame(b, theme.text, {Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16)})
    round(knob, 8)
    local function refresh()
        b.BackgroundColor3 = state[key] and theme.text or theme.field
        knob.BackgroundColor3 = state[key] and theme.bg or theme.text
        local position = UDim2.fromOffset(state[key] and 21 or 3, 3)
        TweenService:Create(knob, TweenInfo.new(0.12), {Position = position}):Play()
    end
    table.insert(refreshers, refresh)
    connect(b.Activated, function() state[key] = not state[key]; refresh(); if onChange then onChange(state[key]) end end)
    register(pageName, sectionName, name, r, parent)
    refresh()
end
local function field(parent, pageName, sectionName, name, key, placeholder, numeric, changed)
    local r = row(parent, 70)
    label(r, name, 14, theme.text, {Size = UDim2.new(1, 0, 0, 26)})
    local box = input(r, placeholder, {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 34), Text = state[key]})
    connect(box.FocusLost, function()
        if numeric and not tonumber(box.Text) then box.Text = state[key]; showNotice("Digite um número válido.", theme.warning); return end
        state[key] = box.Text
        if changed then changed(box) end
        state[key] = box.Text
    end)
    register(pageName, sectionName, name, r, parent)
    return box
end
local function dropdown(parent, pageName, sectionName, name, key, options, multi, changed)
    local function values() return type(options) == "function" and options() or options end
    local r = row(parent, 70)
    label(r, name, 14, theme.text, {Size = UDim2.new(1, 0, 0, 26)})
    local b = button(r, "", {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
    pad(b, 10, 0, 10, 0)
    local function refresh()
        if multi then
            local selected = {}
            for _, option in ipairs(values()) do if state[key][option] then table.insert(selected, option) end end
            b.Text = (#selected > 0 and table.concat(selected, ", ") or "Nenhum selecionado") .. "   ▾"
        else b.Text = tostring(state[key]) .. "   ▾" end
    end
    table.insert(refreshers, refresh)
    connect(b.Activated, function()
        openPopup("dropdown", 300)
        local query = input(popup, "Pesquisar...", {Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 34), ZIndex = 22})
        local sc = create("ScrollingFrame", {Position = UDim2.fromOffset(10, 52), Size = UDim2.new(1, -20, 1, -62), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ZIndex = 22}, popup)
        list(sc, 4)
        local buttons = {}
        for _, option in ipairs(values()) do
            local opt = button(sc, "", {Size = UDim2.new(1, -5, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 23})
            pad(opt, 10, 0, 8, 0)
            local function updateOption() opt.Text = (multi and (state[key][option] and "✓   " or "○   ") or "") .. option end
            updateOption()
            buttons[option] = opt
            popupConnect(opt.Activated, function()
                if multi then state[key][option] = not state[key][option]; updateOption() else state[key] = option; closePopup() end
                if changed then changed(state[key]) end
                refresh()
            end)
        end
        popupConnect(query:GetPropertyChangedSignal("Text"), function()
            local search = normalize(query.Text)
            for option, opt in pairs(buttons) do opt.Visible = string.find(normalize(option), search, 1, true) ~= nil end
        end)
    end)
    register(pageName, sectionName, name, r, parent)
    refresh()
end
local function slider(parent, pageName, sectionName, name, minimum, maximum, key, apply)
    local r = row(parent, 60)
    label(r, name, 14, theme.text, {Size = UDim2.new(1, -65, 0, 25)})
    local value = label(r, "", 13, theme.muted, {Position = UDim2.new(1, -65, 0, 0), Size = UDim2.fromOffset(65, 25), TextXAlignment = Enum.TextXAlignment.Right})
    local track = button(r, "", {Position = UDim2.fromOffset(0, 35), Size = UDim2.new(1, 0, 0, 12)})
    local fill = frame(track, theme.text, {Size = UDim2.fromScale(0, 1)})
    round(fill, 6)
    local function refresh()
        local fraction = (state[key] - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(fraction, 1)
        value.Text = tostring(math.floor(state[key] * 100 + 0.5)) .. "%"
    end
    local function move(x)
        local fraction = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        state[key] = math.floor((minimum + fraction * (maximum - minimum)) * 100 + 0.5) / 100
        refresh(); apply(state[key])
    end
    connect(track.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            activeSlider = {input = i, move = move}; move(i.Position.X)
        end
    end)
    table.insert(refreshers, refresh)
    register(pageName, sectionName, name, r, parent)
    refresh()
end
refreshAll = function() for _, refresh in ipairs(refreshers) do refresh() end end

local function setFromList(list)
    local result = {}
    for _, name in ipairs(list) do result[name] = true end
    return result
end
local function selectedList(selected, options)
    local result = {}
    for _, name in ipairs(options) do if selected[name] then table.insert(result, name) end end
    return result
end
local function targetOptions() return S.mode == "Ability" and ABILITY_LIST or STYLE_LIST end
local function syncTargets()
    state.mode = S.mode == "Ability" and "Habilidades" or "Personagens"
    state.spin = S.mode == "Ability" and S.abilityType or S.spinType
    state.targets = setFromList(S.mode == "Ability" and S.targetAbilities or S.targetStyles)
end
syncTargets()
state.slots = setFromList(S.slots)
state.rollback, state.rejoin, state.autoStart = S.useRollback, S.rejoinOnHit, S.autoStart
state.autoRewards, state.autoCodes = S.autoLevelRewards, S.autoCodes
state.discord = Discord.config().enabled
state.spins, state.interval, state.wait = tostring(S.spinsPerCycle), tostring(S.interval), tostring(S.saveWait)
local home = page("Início")
local targets = page("Alvos")
local slots = page("Slots")
local routine = page("Rotina")
local rewardsPage = page("Resgates")
local settings = page("Ajustes")
local overview = section(home, "Visão geral")
local greeting = row(overview, 64)
create("ImageLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(48, 48), Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"}, greeting)
label(greeting, player.DisplayName, 17, theme.text, {Position = UDim2.fromOffset(60, 5), Size = UDim2.new(1, -60, 0, 26), Font = Enum.Font.BuilderSansMedium, TextTruncate = Enum.TextTruncate.AtEnd})
label(greeting, "@" .. player.Name .. "  ·  Style Method", 12, theme.muted, {Position = UDim2.fromOffset(60, 31), Size = UDim2.new(1, -60, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd})
local session = section(home, "Sessão")
local sessionStatus = textRow(session, "Início", "Sessão", "Status", "—")
local sessionTarget = textRow(session, "Início", "Sessão", "Objetivo atual", "—")
local sessionSlot = textRow(session, "Início", "Sessão", "Slot em uso", "—")
local elapsed = textRow(session, "Início", "Sessão", "Tempo da sessão", "—")
action(session, "Início", "Sessão", "Iniciar", function() startSession(true); Hooks.refresh() end)
action(session, "Início", "Sessão", "Parar", function() stopSession(); Hooks.refresh() end)
local targetSection = section(targets, "Objetivos")
dropdown(targetSection, "Alvos", "Objetivos", "Categoria", "mode", {"Personagens", "Habilidades"}, false, function(value)
    if Session.active then stopSession() end
    S.mode = value == "Habilidades" and "Ability" or "Style"
    saveAll(); syncTargets(); refreshAll()
end)
dropdown(targetSection, "Alvos", "Objetivos", "Tipo de giro", "spin", {"Normal", "Lucky"}, false, function(value)
    if Session.active then stopSession() end
    if S.mode == "Ability" then S.abilityType = value else S.spinType = value end
    saveAll()
end)
dropdown(targetSection, "Alvos", "Objetivos", "Alvos", "targets", targetOptions, true, function(selected)
    if Session.active then stopSession() end
    local list = selectedList(selected, targetOptions())
    if S.mode == "Ability" then S.targetAbilities = list else S.targetStyles = list end
    saveAll()
end)
state.newTarget = ""
local targetBox = field(targetSection, "Alvos", "Objetivos", "Adicionar nome exato", "newTarget", "Nome do alvo", false)
action(targetSection, "Alvos", "Objetivos", "Adicionar alvo", function()
    local name = Catalog.add(S.mode, targetBox.Text, false)
    if not name then showNotice("Nome inválido.", theme.warning); return end
    if Session.active then stopSession() end
    local picked = S.mode == "Ability" and S.targetAbilities or S.targetStyles
    if not indexOf(picked, name) then table.insert(picked, name) end
    saveAll(); syncTargets(); targetBox.Text = ""; refreshAll()
    showNotice("Alvo adicionado.", theme.success)
end)
local slotSection = section(slots, "Slots selecionados")
dropdown(slotSection, "Slots", "Slots selecionados", "Slots", "slots", SLOT_ORDER, true, function(selected)
    S.slots = selectedList(selected, SLOT_ORDER); saveAll()
end)
label(slotSection, "Sem seleção, usa o slot atual.", 12, theme.muted, {Size = UDim2.new(1, 0, 0, 25)})
local cadence = section(routine, "Ritmo da sessão")
field(cadence, "Rotina", "Ritmo da sessão", "Spins por rollback", "spins", "Quantidade", true, function(box)
    S.spinsPerCycle = math.clamp(math.floor(tonumber(box.Text)), 1, 9999); box.Text = tostring(S.spinsPerCycle); saveAll()
end)
field(cadence, "Rotina", "Ritmo da sessão", "Intervalo (s)", "interval", "Segundos", true, function(box)
    S.interval = math.clamp(math.floor(tonumber(box.Text) * 100 + 0.5) / 100, 0.1, 10); box.Text = tostring(S.interval); saveAll()
end)
field(cadence, "Rotina", "Ritmo da sessão", "Espera do rejoin (s)", "wait", "Segundos", true, function(box)
    S.saveWait = math.clamp(math.floor(tonumber(box.Text) * 10 + 0.5) / 10, 0, 30); box.Text = tostring(S.saveWait); saveAll()
end)
local automation = section(routine, "Opções de sessão")
toggle(automation, "Rotina", "Opções de sessão", "Rollback se nada vier", "rollback", function(v) S.useRollback = v; saveAll() end)
toggle(automation, "Rotina", "Opções de sessão", "Rejoin ao pegar", "rejoin", function(v) S.rejoinOnHit = v; saveAll() end)
toggle(automation, "Rotina", "Opções de sessão", "Iniciar automaticamente", "autoStart", function(v)
    S.autoStart = v; saveAll()
    if v and not Session.active and not P().huntDone and #activeTargets() > 0 then startSession(false) end
end)
local rewardSection = section(rewardsPage, "Recompensas")
toggle(rewardSection, "Resgates", "Recompensas", "Coletar níveis automaticamente", "autoRewards", function(v)
    S.autoLevelRewards = v; saveAll(); if v then task.spawn(claimLevelRewards, false) else rewards.status = "Automático desligado" end
end)
action(rewardSection, "Resgates", "Recompensas", "Coletar níveis agora", function() task.spawn(claimLevelRewards, true) end)
local rewardStatus = textRow(rewardSection, "Resgates", "Recompensas", "Status", "—")
local codeSection = section(rewardsPage, "Códigos")
toggle(codeSection, "Resgates", "Códigos", "Resgatar códigos automaticamente", "autoCodes", function(v) S.autoCodes = v; saveAll() end)
action(codeSection, "Resgates", "Códigos", "Resgatar agora", function()
    if codesBusy or Machine.state == "SAVING" or Machine.state == "REJOINING" then showNotice("Aguarde.", theme.warning); return end
    task.spawn(runCodes, true)
end)
local codeStatus = textRow(codeSection, "Resgates", "Códigos", "Status", "—")
local interface = section(settings, "Interface")
slider(interface, "Ajustes", "Interface", "Tamanho", 0.7, 1.25, "scale", function() reflow() end)
slider(interface, "Ajustes", "Interface", "Transparência", 0, 0.5, "transparency", function(v) root.GroupTransparency = v end)
toggle(interface, "Ajustes", "Interface", "Botão flutuante", "showBubble", function() bubble.Visible = not state.visible and state.showBubble end)
toggle(interface, "Ajustes", "Interface", "Notificações", "notifications")
local keyButton = action(interface, "Ajustes", "Interface", "Tecla de abertura", function() state.capturing = true; showNotice("Pressione uma tecla. Escape cancela.") end)
local function refreshKey() keyButton.Text = "Tecla de abertura: " .. state.key.Name end
table.insert(refreshers, refreshKey); refreshKey()
local preferences = section(settings, "Configurações")
local savedStatus = textRow(preferences, "Ajustes", "Configurações", "Configuração", saveStatus)
action(preferences, "Ajustes", "Configurações", "Salvar agora", function() showNotice(saveStore() and "Configurações salvas." or saveStatus, saveStatus == "Salvo localmente" and theme.success or theme.warning) end)
local discord = section(settings, "Discord")
toggle(discord, "Ajustes", "Discord", "Enviar objetivos obtidos", "discord", function(v)
    local d = Discord.config(); d.enabled = v; saveStore()
    Discord.setStatus(not v and "Desativado" or (Discord.validURL(d.url) and "Aguardando objetivo" or "Configure a URL"))
end)
state.webhook = ""
local webhookBox = field(discord, "Ajustes", "Discord", "URL da webhook", "webhook", "Cole a URL privada do Discord", false, function(box)
    local value = box.Text:match("^%s*(.-)%s*$")
    if value == "" then return end
    if not Discord.validURL(value) then Discord.setStatus("URL inválida: use discord.com"); showNotice(Discord.status, theme.error); return end
    local d = Discord.config(); d.url = value; d.enabled = false; state.discord = false; state.webhook = ""; box.Text = ""
    saveStore(); Discord.setStatus("URL salva; ative o envio"); refreshAll()
end)
action(discord, "Ajustes", "Discord", "Testar conexão", function()
    local d = Discord.config()
    if Discord.testing then return end
    if not Discord.validURL(d.url) then Discord.setStatus("Configure a URL"); showNotice(Discord.status, theme.warning); return end
    Discord.testing = true; local url = d.url; Discord.setStatus("Testando…")
    task.spawn(function()
        local ok, sent, err = pcall(Discord.send, url, {test = true, at = os.time()})
        Discord.testing = false
        Discord.setStatus(ok and sent and "Conexão confirmada" or (ok and err or "Falha no teste"))
    end)
end, theme.discord)
action(discord, "Ajustes", "Discord", "Remover webhook", function()
    local d = Discord.config(); d.enabled = false; d.url = ""; state.discord = false; state.webhook = ""; webhookBox.Text = ""; saveStore(); Discord.setStatus("Webhook removida"); refreshAll()
end)
local discordStatus = textRow(discord, "Ajustes", "Discord", "Status Discord", Discord.status)
label(discord, "Ao ativar, os dados públicos da sessão serão enviados à webhook escolhida. A URL é salva localmente em texto simples.", 12, theme.muted, {Size = UDim2.new(1, 0, 0, 48), TextWrapped = true})
action(settings, "Ajustes", "Interface", "Descarregar script", function() confirm("Descarregar o Style Method?", function() if _G.ScyFeAutoRollback then _G.ScyFeAutoRollback.Unload() end end) end, theme.error)
local function updateSession()
    sessionStatus.Text = Machine.state .. (Machine.detail ~= "" and (" · " .. Machine.detail) or "")
    sessionTarget.Text = remainingTargets()[1] or "—"
    sessionSlot.Text = Session.active and tostring(Session.slot or "Atual") or "—"
    elapsed.Text = Session.active and (tostring(math.floor(math.max(0, os.time() - Session.startedAt) / 60)) .. " min") or "—"
    rewardStatus.Text = rewards.status; codeStatus.Text = codeRuntime.status
    savedStatus.Text = saveStatus; discordStatus.Text = Discord.status
end
Hooks.refresh = function() if not state.destroyed then updateSession() end end
task.spawn(function() while not state.destroyed do if state.visible then updateSession() end; task.wait(1) end end)

local function globalSearch()
    openPopup("search", 340)
    local query = input(popup, "Pesquisar opções...", {Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 34), ZIndex = 22})
    local sc = create("ScrollingFrame", {Position = UDim2.fromOffset(10, 52), Size = UDim2.new(1, -20, 1, -62), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ZIndex = 22}, popup)
    list(sc, 4)
    local results = {}
    for _, item in ipairs(searchItems) do
        local b = button(sc, item.page .. " / " .. item.name, {Size = UDim2.new(1, -5, 0, 34), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Visible = false, ZIndex = 23})
        pad(b, 8, 0, 8, 0)
        table.insert(results, {button = b, item = item})
        popupConnect(b.Activated, function()
            selectPage(item.page)
            item.body.Visible = true
            task.defer(function()
                if state.destroyed or not item.row.Parent then return end
                local scroller = pages[item.page]
                local offset = item.row.AbsolutePosition.Y - scroller.AbsolutePosition.Y + scroller.CanvasPosition.Y - 12
                scroller.CanvasPosition = Vector2.new(0, math.max(0, offset))
            end)
        end)
    end
    popupConnect(query:GetPropertyChangedSignal("Text"), function()
        local q = normalize(query.Text)
        for _, result in ipairs(results) do
            local item = result.item
            result.button.Visible = q ~= "" and string.find(normalize(item.page .. " " .. item.section .. " " .. item.name), q, 1, true) ~= nil
        end
    end)
    query:CaptureFocus()
end
connect(searchButton.Activated, globalSearch)
setVisible = function(visible)
    closePopup(); state.capturing = false; activeSlider = nil; activeDrag = nil
    state.visible = visible; root.Visible = visible; bubble.Visible = not visible and state.showBubble
end
connect(minimize.Activated, function() setVisible(false) end)
connect(bubble.Activated, function() setVisible(true) end)
connect(exitButton.Activated, function() confirm("Descarregar o Style Method?", function() if _G.ScyFeAutoRollback then _G.ScyFeAutoRollback.Unload() end end) end)
local function viewport()
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(860, 540)
end
reflow = function()
    if state.destroyed then return end
    local view = viewport()
    local width = math.max(180, math.min(860 * state.scale, view.X - 16))
    local height = math.max(160, math.min(540 * state.scale, view.Y - 16))
    root.Size = UDim2.fromOffset(width, height)
    local narrow = width < 560
    sidebar.Size = UDim2.new(0, narrow and 105 or 160, 1, 0)
    main.Position = UDim2.fromOffset(narrow and 105 or 160, 0)
    main.Size = UDim2.new(1, narrow and -105 or -160, 1, 0)
    brand.Visible = not narrow
    logo.Position = UDim2.fromOffset(narrow and 35 or 13, 17)
    local pos = root.AbsolutePosition
    root.AnchorPoint = Vector2.new(0, 0)
    root.Position = UDim2.fromOffset(math.clamp(pos.X, 0, math.max(0, view.X - width)), math.clamp(pos.Y, 0, math.max(0, view.Y - height)))
    closePopup()
end
local cameraConnection
local function watchCamera()
    if cameraConnection then cameraConnection:Disconnect(); cameraConnection = nil end
    local camera = workspace.CurrentCamera
    if camera then cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(reflow) end
    reflow()
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
connect(header.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        local position = root.AbsolutePosition
        root.AnchorPoint = Vector2.new(0, 0); root.Position = UDim2.fromOffset(position.X, position.Y)
        activeDrag = {input = i, start = i.Position, position = position}
    end
end)
connect(UIS.InputChanged, function(i)
    if activeSlider and (i == activeSlider.input or (activeSlider.input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then activeSlider.move(i.Position.X) end
    if activeDrag and (i == activeDrag.input or (activeDrag.input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
        local delta = i.Position - activeDrag.start
        local view = viewport()
        root.Position = UDim2.fromOffset(math.clamp(activeDrag.position.X + delta.X, 0, math.max(0, view.X - root.AbsoluteSize.X)), math.clamp(activeDrag.position.Y + delta.Y, 0, math.max(0, view.Y - root.AbsoluteSize.Y)))
    end
end)
connect(UIS.InputEnded, function(i)
    if activeDrag and i == activeDrag.input then activeDrag = nil end
    if activeSlider and i == activeSlider.input then activeSlider = nil end
end)
connect(UIS.InputBegan, function(i, processed)
    if state.capturing and i.UserInputType == Enum.UserInputType.Keyboard then
        if i.KeyCode == Enum.KeyCode.Escape then state.capturing = false; showNotice("Captura cancelada."); return end
        if i.KeyCode ~= Enum.KeyCode.Unknown then state.key = i.KeyCode; state.capturing = false; refreshKey(); showNotice("Tecla alterada.", theme.success) end
        return
    end
    if i.KeyCode == Enum.KeyCode.Escape and state.popup then closePopup(); return end
    if not UIS:GetFocusedTextBox() and i.KeyCode == state.key then setVisible(not state.visible) end
end)
connect(gui.Destroying, function()
    state.destroyed = true
    closePopup()
    if cameraConnection then cameraConnection:Disconnect(); cameraConnection = nil end
    for _, connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    activeSlider = nil; activeDrag = nil
end)
selectPage("Início")
task.defer(function() if not state.destroyed then watchCamera() end end)

return gui
end

if Discord.config().enabled then
    Discord.status = Discord.validURL(Discord.config().url) and "Aguardando objetivo" or "Configure a URL"
end
local ScreenGui = buildGui()

-- ============================================================
-- API, descarregar e inicio automatico
-- ============================================================

local function unload()
    Session.active = false
    Session.token = Session.token + 1
    persist() -- resume = false: reexecutar o script nao inicia sozinho
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    pcall(function() ScreenGui:Destroy() end)
    if _G.__ScyFeInstance == INSTANCE then _G.__ScyFeInstance = nil end
    _G.ScyFeAutoRollback = nil
end

_G.ScyFeAutoRollback = {
    Start = function() return startSession(true) end,
    Stop = function() stopSession() end,
    State = S,
    Machine = Machine,
    Unload = unload,
}

log("Daishyn Style Method stylehook7 carregado. RightShift ou bolha D abre/fecha.")
-- Persiste a migracao imediatamente. Preferencias novas sao opcionais.
local resumeAfterTeleport = P().resume == true and type(P().resumeJob) == "string"
    and P().resumeJob ~= "" and P().resumeJob ~= tostring(game.JobId or "")
    and os.time() - (tonumber(P().resumeAt) or 0) < 3600
P().resume = false
saveStore()
startBackground()
setState("IDLE", "")

if S.autoCodes then
    task.spawn(function()
        if not superseded() and S.autoCodes then codesStartup() end
    end)
end
if S.autoLevelRewards then task.spawn(claimLevelRewards, false) end

if (S.autoStart or resumeAfterTeleport) and not P().huntDone then
    local startupToken = Session.token
    task.spawn(function()
        if not superseded() and (S.autoStart or resumeAfterTeleport) and Session.token == startupToken and not Session.active and not P().huntDone then
            startSession(false)
        end
    end)
end
