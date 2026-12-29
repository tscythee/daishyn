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

local Hooks = { refresh = function() end, objective = function() end, sound = function() end }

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
    return (norm(s):gsub("%s+", ""))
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
    "Akari", "Akuto", "Azmei", "Bakuri", "Encho", "Feiko", "Hakka", "Hakochi", "Hidari", "Hinto",
    "Hirakumi", "Ibara", "Ikasama", "Imaezi", "Jinko", "Kazana", "Kijo", "Kisuki", "Koshoti", "Kozai", "Kumo",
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
    uiSounds = true,
    uiSoundVolume = 25,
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
    s.slots = {} -- Usar sempre o slot atual.
    s.spinsPerCycle = math.clamp(math.floor(tonumber(s.spinsPerCycle) or 10), 1, 9999)
    s.interval = math.clamp(tonumber(s.interval) or 0.5, 0.1, 10)
    s.saveWait = math.clamp(tonumber(s.saveWait) or 3, 0, 30)
    s.uiSounds = s.uiSounds == true
    s.uiSoundVolume = math.clamp(tonumber(s.uiSoundVolume) or 25, 0, 100)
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
        if type(data.sharedWebhook) == "string" then cfg.sharedWebhook = data.sharedWebhook end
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
    if type(p.rollHistory) ~= "table" then p.rollHistory = {} end
    p.totalRolls = math.max(0, tonumber(p.totalRolls) or 0)
    p.attempts = math.max(0, tonumber(p.attempts) or 0)
    p.huntStartedAt = tonumber(p.huntStartedAt) or 0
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

local Session = { active = false, token = 0, tries = 0, startedAt = 0, luckyRolls = 0, spinPending = false, rollbackPending = false }

-- Discord: somente notificacoes opt-in para o proprio usuario.
-- A URL fica na configuracao local da conta, nunca em logs ou mensagens.
local Discord = { status = "Desativado", avatar = nil, testing = false }
function Discord.config()
    local p = P()
    if type(p.discord) ~= "table" then p.discord = {} end
    local d = p.discord
    if type(d.url) ~= "string" then d.url = "" end
    if d.url == "" and type(Store.cfg.sharedWebhook) == "string" and Discord.validURL(Store.cfg.sharedWebhook) then
        d.url = Store.cfg.sharedWebhook
    end
    d.enabled = Discord.validURL(d.url)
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
        color = event.test and 0x2EAD64 or 0xD84545,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ", event.at),
        footer = {text = "DAISHYN / STYLE METHOD"},
    }
    if event.test then
        embed.fields = {
            {name = "Nick da conta", value = LocalPlayer.Name, inline = true},
            {name = "UserId", value = tostring(LocalPlayer.UserId), inline = true},
            {name = "Modo", value = event.mode == "Ability" and "Habilidades" or "Estilos", inline = true},
            {name = "Objetivos selecionados", value = tostring(event.targets or "Nenhum"):sub(1, 1000), inline = false},
            {name = "Notificações", value = event.enabled and "Ativadas" or "Desativadas", inline = true},
        }
    else
        embed.fields = {
            {name = "Nick da conta", value = LocalPlayer.Name, inline = true},
            {name = event.mode == "Ability" and "Habilidade obtida" or "Estilo obtido", value = tostring(event.name):sub(1, 200), inline = true},
            {name = "Horário", value = "<t:" .. tostring(event.at) .. ":F>", inline = false},
            {name = "Tempo de sessão", value = Discord.duration(event.elapsed), inline = true},
            {name = "Lucky Spins (estimativa)", value = tostring(event.lucky), inline = true},
        }
    end
    -- Somente a imagem pública do avatar da conta local.
    local avatar = Discord.headshot()
    if avatar then embed.thumbnail = {url = avatar} end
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
        p.cycles = 0; p.huntStartedAt = 0; p.totalRolls = 0; p.attempts = 0; p.rollHistory = {}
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
    Hooks.sound("error")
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
    if Session.spinPending then return false, "giro anterior ainda pendente", "Giro anterior ainda pendente." end
    Session.spinPending = true
    local ok, res = pcall(function() return rf:InvokeServer(info.lucky) end)
    Session.spinPending = false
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
            -- true confirma a aceitação do pedido mesmo quando o resultado se repete.
            -- nil/false não confirmam um giro repetido; não reenviar um pedido ambíguo.
            if (acknowledged and nameKey(acknowledged) == k) or (not acknowledged and (k ~= nameKey(before) or response == true)) then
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
    if #P().done > 0 then
        local current = readCurrent()
        if not current then return nil end
        for _, entry in ipairs(P().done) do
            if type(entry.name) == "string" and nameKey(entry.name) == nameKey(current) then return nil end
        end
    end
    return S.mode == "Ability" and "-" or "Atual"
end

-- Depois do rejoin: confirma que o resultado foi realmente salvo
local function confirmPending(alive)
    local p = P()
    local pend = p.pending
    if not pend then return true end
    setDetail("Confirmando " .. pend.name)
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
    -- Preserve o resultado pendente: o jogador pode selecionar o slot correto no jogo.
    saveStore()
    return false, pend.name .. " não foi confirmado no slot atual. Confira no jogo e tente novamente."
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
local function readLuckyBalance(mode)
    -- Apenas valores explicitamente identificados; ausência de dados não significa saldo zero.
    local names = mode == "Ability" and {LuckyAbilitySpins=true, AbilityLuckySpins=true}
        or {LuckyStyleSpins=true, StyleLuckySpins=true, LuckySpins=true}
    local function numeric(v)
        if type(v) == "number" and v >= 0 and v == math.floor(v) then return v end
    end
    for key in pairs(names) do
        local n = numeric(LocalPlayer:GetAttribute(key))
        if n then return n end
    end
    for _, node in ipairs(LocalPlayer:GetDescendants()) do
        if names[node.Name] and (node:IsA("IntValue") or node:IsA("NumberValue")) then
            local n = numeric(node.Value)
            if n then return n end
        end
    end
    return nil
end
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
        local balance = modeInfo().lucky and readLuckyBalance(mode) or nil
        if S.useRollback and Session.tries > 0 and balance == 0 then
            setDetail("Lucky Spins esgotados; iniciando rollback.")
            local ok, err = rollbackAndRejoin(alive)
            if alive() and not ok then fail("Rollback não concluído.", err) end
            return nil
        end
        if S.useRollback and Session.tries >= S.spinsPerCycle then
            local ok, err = rollbackAndRejoin(alive)
            if alive() and not ok then fail("Rollback não concluído.", err) end
            return nil
        end
        setState("ROLLING", "")
        local recovery = {pending=false, timedOut=false}
        Session.rollSequence = (Session.rollSequence or 0) + 1
        local rollSequence = Session.rollSequence
        task.delay(5, function()
            if not alive() or Session.rollSequence ~= rollSequence or not Session.spinPending or recovery.timedOut or signature ~= huntSignature() then return end
            local seen = readCurrent()
            if not seen then
                setDetail("Giro sem resposta: personagem não identificado; aguardando.")
                return
            end
            local found = matchTarget(seen)
            if found then
                recovery.timedOut = true
                Session.active = false
                Session.token += 1
                P().pending = {name=found,slot=Session.slot,at=os.time()}
                setState("IDLE", "Objetivo identificado: " .. found .. ". Confira o salvamento.")
                persist()
                Hooks.objective(found, mode, P().huntStartedAt, P().totalRolls, P().attempts)
                return
            end
            setDetail(string.format("Aguardando giro %d/%d; sem rollback antes do limite.", Session.tries + 1, S.spinsPerCycle))
        end)
        local ok, response, diagnostic = spinWithRetry(alive)
        if not alive() or recovery.timedOut then return nil end
        if not ok then fail(diagnostic or "Falha ao girar.", response); return nil end
        local hit, observed, confirmed = waitForTarget(S.interval, alive, before, response, mode)
        if not alive() then return nil end
        if signature ~= huntSignature() then fail("Alvos alterados; confira o resultado antes de reiniciar."); return nil end
        if response == false then
            if not confirmed or not observed then
                fail("Giro não confirmado (retorno false).", "Nenhuma mudança comprovada; nenhum novo giro foi enviado.")
                return nil
            end
            if modeInfo().lucky then Session.luckyRolls = Session.luckyRolls + 1 end
        end
        if not confirmed then fail("Resultado não confirmado. Confira o estilo antes de reiniciar."); return nil end
        Session.tries = Session.tries + 1
        local progress = P()
        progress.totalRolls += 1
        local cleanName = Catalog.clean(observed)
        if cleanName then
            local historyKey = mode .. ":" .. cleanName
            local item = progress.rollHistory[historyKey]
            if type(item) ~= "table" then item = {name=cleanName, mode=mode, count=0}; progress.rollHistory[historyKey]=item end
            item.count = (tonumber(item.count) or 0) + 1
        end
        saveStore()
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
    local okReady, missing
    local retries = 0
    repeat
        okReady, missing = ensureReady(alive)
        if not alive() then return end
        if not okReady then
            if missing == "cancelado" then return end
            retries += 1
            local delaySeconds = math.min(30, 3 * retries)
            setDetail("Seção indisponível. Nova tentativa em " .. delaySeconds .. " s.")
            waitTime(delaySeconds, alive)
        end
    until okReady or not alive()
    if not alive() then return end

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
            setDetail("Aguardando um slot disponível; confira a seleção no jogo.")
            waitTime(3, alive)
            if not alive() then return end
            continue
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
            Hooks.objective(hit, S.mode, P().huntStartedAt, P().totalRolls, P().attempts)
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
    p.huntStartedAt = 0; p.totalRolls = 0; p.attempts = 0; p.rollHistory = {}
    saveStore()
    Hooks.refresh()
end

-- fresh = true: inicio manual. Se a caca anterior terminou, comeca uma nova
local function startSession(fresh)
    if Session.active or Session.spinPending or Session.rollbackPending then return false end
    if fresh and P().huntDone then resetProgress() end
    Session.active = true
    local progress = P()
    if progress.huntStartedAt <= 0 then progress.huntStartedAt = os.time() end
    progress.attempts += 1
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

    local C = {
        bg = Color3.fromRGB(12, 12, 12),
        panel = Color3.fromRGB(23, 23, 23),
        row = Color3.fromRGB(28, 28, 28),
        rowHi = Color3.fromRGB(43, 43, 43),
        line = Color3.fromRGB(66, 66, 66),
        line2 = Color3.fromRGB(92, 92, 92),
        text = Color3.fromRGB(243, 243, 243),
        sub = Color3.fromRGB(172, 172, 172),
        dim = Color3.fromRGB(135, 135, 135),
        accent = Color3.fromRGB(205, 205, 205),
        accentSoft = Color3.fromRGB(52, 52, 52),
        ok = Color3.fromRGB(140, 190, 158),
        warn = Color3.fromRGB(195, 172, 111),
        err = Color3.fromRGB(198, 128, 128),
    }

    local ROW_H = 43
    local HEADER_H = 70
    local TAB_H = 40
    local FOOTER_H = 30

    local function getHiddenParent()
        if type(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and hui then return hui end
        end
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then return cg end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local function protect(gui)
        if type(protect_gui) == "function" then pcall(protect_gui, gui) end
        if type(syn) == "table" and type(syn.protect_gui) == "function" then
            pcall(syn.protect_gui, gui)
        end
    end

    local function newInstance(class, props, parent)
        local inst = Instance.new(class)
        for k, v in pairs(props or {}) do inst[k] = v end
        if parent then inst.Parent = parent end
        return inst
    end

    local function corner(inst, radius)
        return newInstance("UICorner", { CornerRadius = UDim.new(0, radius or 6) }, inst)
    end

    local function stroke(inst, color, thickness)
        return newInstance("UIStroke", {
            Color = color or C.line,
            Thickness = thickness or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, inst)
    end

    local function padding(inst, l, r, t, b)
        return newInstance("UIPadding", {
            PaddingLeft = UDim.new(0, l),
            PaddingRight = UDim.new(0, r),
            PaddingTop = UDim.new(0, t),
            PaddingBottom = UDim.new(0, b),
        }, inst)
    end

    local function vlist(inst, gap)
        return newInstance("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, gap or 5),
        }, inst)
    end

    local function tween(inst, props, t)
        pcall(function()
            TweenService:Create(inst, TweenInfo.new(t or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
        end)
    end

    local ui = { dynamic = {} }

    -- --------------------------------------------------------
    -- Janela
    -- --------------------------------------------------------

    local ScreenGui = newInstance("ScreenGui", {
        Name = "ScyFe_AutoRollback",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9999,
    })
    protect(ScreenGui)
    ScreenGui.Parent = getHiddenParent()

    local FloatBtn = newInstance("TextButton", {
        Size = UDim2.fromOffset(46, 46),
        Position = UDim2.new(0, 14, 0.5, -24),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        Text = "D",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 23,
        AutoButtonColor = false,
        Selectable = false,
        ZIndex = 50,
    }, ScreenGui)
    corner(FloatBtn, 23)

    local FloatStroke = stroke(FloatBtn, C.line2, 1.5)

    Hooks.objective = function(name, mode, started, rolls, attempts)
        if superseded() then return end
        Hooks.sound("success")
        local previous=ScreenGui:FindFirstChild("ObjectiveNotice"); if previous then previous:Destroy() end
        local shade=newInstance("Frame", {Name="ObjectiveNotice",BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.4,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Active=true,ZIndex=79}, ScreenGui)
        local notice=newInstance("Frame", {Name="Dialogo",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.8,0,0,160),BackgroundColor3=C.panel,BorderSizePixel=0,ZIndex=80}, shade)
        newInstance("UISizeConstraint",{MaxSize=Vector2.new(440,160)},notice);corner(notice,12);stroke(notice,C.line2,1)
        local elapsed=math.max(0,os.time()-(tonumber(started) or os.time()))
        newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(14,15),Size=UDim2.new(1,-28,0,100),Font=Enum.Font.GothamMedium,TextSize=15,TextWrapped=true,TextColor3=C.text,ZIndex=81,Text="Estilo / habilidade conseguida\n"..tostring(name).."\nTempo: "..math.floor(elapsed/60).." min  |  Giros: "..tostring(rolls).."  |  Tentativas: "..tostring(attempts)},notice)
        local close=newInstance("TextButton",{Text="Fechar",Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,BackgroundColor3=C.row,Position=UDim2.new(.5,-55,1,-40),Size=UDim2.fromOffset(110,30),ZIndex=81},notice);corner(close,6)
        track(close.Activated:Connect(function() shade:Destroy() end))
    end

    local Window = newInstance("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(800, 520),
        BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 10,
    }, ScreenGui)
    corner(Window, 10)
    stroke(Window, C.line, 1)

    local function applyWindowSize()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
        Window.Size = UDim2.fromOffset(math.max(1, math.min(vp.X - 24, 800)), math.max(1, math.min(vp.Y - 32, 520)))
    end
    applyWindowSize()
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyWindowSize)) end
    end)

    -- Arrastar. onTap so dispara se nao houve arrasto
    local function makeDraggable(handle, target, onTap)
        local dragging, moved, activeInput = false, false, nil
        local dragStart, posStart
        track(handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then return end
                dragging, moved, activeInput = true, false, input
                dragStart, posStart = input.Position, target.Position
            end
        end))
        track(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if not (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then return end
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            if moved then
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(800,600)
                local desiredX = posStart.X.Scale * vp.X + posStart.X.Offset + delta.X
                local desiredY = posStart.Y.Scale * vp.Y + posStart.Y.Offset + delta.Y
                local w, h = target.AbsoluteSize.X, target.AbsoluteSize.Y
                local ax, ay = target.AnchorPoint.X, target.AnchorPoint.Y
                desiredX = math.clamp(desiredX, w*ax, math.max(w*ax, vp.X-w*(1-ax)))
                desiredY = math.clamp(desiredY, h*ay, math.max(h*ay, vp.Y-h*(1-ay)))
                target.Position = UDim2.fromOffset(desiredX, desiredY)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if input ~= activeInput then return end
            dragging, activeInput = false, nil
            if not moved and onTap then onTap() end
        end))
    end

    local guiVisible = false
    local function setGuiVisible(v)
        guiVisible = v
        Window.Visible = v
    end

    local Header = newInstance("Frame", {
        Size = UDim2.new(1, 0, 0, HEADER_H),
        BackgroundTransparency = 1,
        ZIndex = 11,
    }, Window)

    local Mark = newInstance("TextLabel", {
        Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(38, 38),
        BackgroundColor3 = C.accentSoft, BorderSizePixel = 0,
        Text = "D", Font = Enum.Font.GothamBold, TextSize = 23,
        TextColor3 = C.text, ZIndex = 12,
    }, Header)
    corner(Mark, 10)
    stroke(Mark, C.accent, 1)
    newInstance("TextLabel", {
        Position = UDim2.fromOffset(66, 12), Size = UDim2.new(1, -120, 0, 23),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 18,
        Text = "DAISHYN / Style Method", TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
    }, Header)
    local TitleLabel = newInstance("TextLabel", {
        Position = UDim2.fromOffset(66, 36), Size = UDim2.new(1, -120, 0, 17),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12,
        Text = "Visão geral", TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
    }, Header)

    local CloseBtn = newInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = C.row,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = C.sub,
        Text = "−",
        AutoButtonColor = false,
        ZIndex = 13,
    }, Header)
    corner(CloseBtn, 6)

    local TabBar = newInstance("ScrollingFrame", {
        Position = UDim2.fromOffset(0, HEADER_H),
        Size = UDim2.new(0, 174, 1, -(HEADER_H + FOOTER_H)),
        BackgroundColor3 = C.panel,
        BackgroundTransparency = .3,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.line2,
        ZIndex = 11,
    }, Window)
    padding(TabBar, 10, 10, 12, 10)
    newInstance("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, TabBar)

    newInstance("Frame", {
        Position = UDim2.fromOffset(174, HEADER_H),
        Size = UDim2.new(0, 1, 1, -HEADER_H),
        BackgroundColor3 = C.line,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, Window)

    local PagesHolder = newInstance("Frame", {
        Position = UDim2.fromOffset(175, HEADER_H),
        Size = UDim2.new(1, -175, 1, -(HEADER_H + FOOTER_H)),
        BackgroundTransparency = 1,
        ZIndex = 11,
    }, Window)

    local Footer = newInstance("Frame", {Position = UDim2.new(0,0,1,-FOOTER_H), Size = UDim2.new(1,0,0,FOOTER_H), BackgroundColor3 = C.panel, BorderSizePixel = 0, ZIndex = 11}, Window)
    newInstance("Frame", {Size = UDim2.new(1,0,0,1), BackgroundColor3 = C.line, BorderSizePixel = 0, ZIndex = 12}, Footer)
    local footerState = newInstance("TextLabel", {Position = UDim2.fromOffset(14,1), Size = UDim2.new(0.48,-14,1,-1), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 12}, Footer)
    local footerConfig = newInstance("TextLabel", {Position = UDim2.new(0.48,0,0,1), Size = UDim2.new(0.52,-14,1,-1), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, Text = "", ZIndex = 12}, Footer)
    ui.dynamic[#ui.dynamic+1] = function()
        footerState.Text = Session.active and "Sessão ativa" or "Sessão parada"
        footerState.TextColor3 = Session.active and C.ok or C.sub
        footerConfig.Text = saveStatus
        footerConfig.TextColor3 = saveStatus == "Salvo localmente" and C.sub or C.warn
    end
    Header.Active = true
    makeDraggable(Header, Window, nil)
    makeDraggable(FloatBtn, FloatBtn, function() setGuiVisible(not guiVisible) end)
    track(CloseBtn.MouseButton1Click:Connect(function() setGuiVisible(false) end))
    track(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift then setGuiVisible(not guiVisible) end
    end))

    -- --------------------------------------------------------
    -- Componentes
    -- --------------------------------------------------------

    local Pages = {}

    local function newPage(key, title)
        local sf = newInstance("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = C.line2,
            Visible = false,
            ZIndex = 12,
        }, PagesHolder)
        padding(sf, 14, 14, 12, 14)
        vlist(sf, 6)
        local pg = { title = title, frame = sf, n = 0 }
        Pages[key] = pg
        return pg
    end

    local function nextOrder(pg)
        pg.n = pg.n + 1
        return pg.n
    end

    local function section(pg, text)
        return newInstance("TextLabel", {Size = UDim2.new(1,0,0,24), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = text, LayoutOrder = nextOrder(pg), ZIndex = 13}, pg.frame)
    end

    local function baseRow(pg, height)
        local row = newInstance("Frame", {
            Size = UDim2.new(1, 0, 0, height or ROW_H),
            BackgroundColor3 = C.row,
            BorderSizePixel = 0,
            LayoutOrder = nextOrder(pg),
            ZIndex = 13,
        }, pg.frame)
        corner(row, 6)
        stroke(row, C.line, 1)
        return row
    end

    local function rowLabel(row, text, rightPad)
        return newInstance("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -(rightPad or 10), 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = text,
            ZIndex = 14,
        }, row)
    end

    local function rowSwitch(pg, text, get, set)
        local row = baseRow(pg)
        rowLabel(row, text, 60)
        local trackFrame = newInstance("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(44, 24),
            BorderSizePixel = 0,
            ZIndex = 14,
        }, row)
        corner(trackFrame, 12)
        stroke(trackFrame, C.line2, 1)
        local knob = newInstance("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            ZIndex = 15,
        }, trackFrame)
        corner(knob, 8)
        local click = newInstance("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 16,
        }, row)
        local function paint(animate)
            local on = get() == true
            local pos = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0)
            trackFrame.BackgroundColor3 = on and C.accent or C.panel
            knob.BackgroundColor3 = on and C.bg or C.sub
            if animate then tween(knob, { Position = pos }, 0.12) else knob.Position = pos end
        end
        click:SetAttribute("StyleMethodSoundManaged", true)
        track(click.MouseButton1Click:Connect(function()
            local before = get() == true
            set(not before)
            local after = get() == true
            if before ~= after then Hooks.sound(after and "on" or "off") end
            paint(true)
        end))
        paint(false)
    end

    local function rowInput(pg, text, get, set)
        local row = baseRow(pg)
        rowLabel(row, text, 100)
        local box = newInstance("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(80, 30),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            ClearTextOnFocus = false,
            Text = tostring(get()),
            ZIndex = 14,
        }, row)
        corner(box, 7)
        stroke(box, C.line, 1)
        track(box.FocusLost:Connect(function()
            set(box.Text)
            box.Text = tostring(get())
        end))
    end

    local function rowInputWide(pg, text, get, set, placeholder)
        local row = baseRow(pg, 68)
        newInstance("TextLabel", {
            Position = UDim2.fromOffset(10, 4),
            Size = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = text,
            ZIndex = 14,
        }, row)
        local box = newInstance("TextBox", {
            Position = UDim2.fromOffset(10, 26),
            Size = UDim2.new(1, -20, 0, 32),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            PlaceholderText = placeholder or "",
            PlaceholderColor3 = C.dim,
            ClearTextOnFocus = false,
            Text = tostring(get()),
            ZIndex = 14,
        }, row)
        corner(box, 7)
        stroke(box, C.line, 1)
        padding(box, 8, 8, 0, 0)
        track(box.FocusLost:Connect(function()
            set(box.Text)
            box.Text = tostring(get())
        end))
    end

    -- Lista que abre logo abaixo da linha. multi = true permite marcar varios
    local function rowDropdown(pg, text, options, get, set, multi)
        local row = baseRow(pg)
        rowLabel(row, text, 162)
        local valueLabel = newInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -26, 0.5, 0),
            Size = UDim2.new(0, 126, 0, 22),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = C.sub,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            ZIndex = 14,
        }, row)
        local chevron = newInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = C.sub,
            Text = "v",
            ZIndex = 14,
        }, row)
        local click = newInstance("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 16,
        }, row)

        local list = newInstance("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            Visible = false,
            ClipsDescendants = true,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = C.line2,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            LayoutOrder = nextOrder(pg),
            ZIndex = 15,
        }, pg.frame)
        corner(list, 6)
        stroke(list, C.line, 1)
        padding(list, 4, 4, 4, 4)
        vlist(list, 2)

        local items = {}
        local open = false
        local catalog = multi and (options == STYLE_LIST or options == ABILITY_LIST)
        -- Rarity reference: rblxguide.com/games/volleyball-legends/styles and /abilities.
        local groups = {
            {"Evo", Color3.fromRGB(241,208,117), "Encho", ""},
            {"Ultra", Color3.fromRGB(183,143,255), "Akari|Hakka|Mamori|Ronin", ""},
            {"Secreto", Color3.fromRGB(240,115,135), "Feiko|Hidari|Ibara|Jinko|Kazana|Kijo|Kisuki|Kumo|Mikage|Riku|Roketto|Sanju|Shiro|Taichou|The Twins|Timeskip Hinto|Timeskip Kyamo|Timeskip Okazu|Yogan", "Shield Breaker|Magnetic Pull|Lead Feet|Extra Touch"},
            {"Godly", Color3.fromRGB(236,160,91), "Bakuri|Hirakumi|Kyamo|Okazu", "Godly|Redirection Jump|Curve Spike|Divine Strength"},
            {"Lendário", Color3.fromRGB(220,193,98), "Azmei|Kozai|Kyoshin|Sazuroku|Uchikai|Yokai|Yomosuke", "Legendary|Steel Block|Zero Gravity Set"},
            {"Raro", Color3.fromRGB(109,166,241), "Imaezi|Ninyoku|Oyatsu|Tsuchiro", "Rare|Boom Jump|Moonball"},
            {"Comum", Color3.fromRGB(166,172,186), "Hakochi|Hinto|Koshoti|Sagumi|Tonkura", "Common|Super Sprint|Team Spirit|Rolling Thunder"},
            {"Outros / não classificados", C.sub, "", ""},
        }
        local mapping, headers, membership = {}, {}, {}
        if catalog then
            for gi, g in ipairs(groups) do
                for name in string.gmatch(g[options == STYLE_LIST and 3 or 4], "[^|]+") do
                    mapping[name] = gi
                end
            end
        end
        local search, addName
        if catalog then
            search = newInstance("TextBox", {
                Size = UDim2.new(1,-8,0,34), BackgroundColor3 = C.row,
                BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = C.text, PlaceholderColor3 = C.sub,
                PlaceholderText = "Pesquisar nome ou raridade...", Text = "",
                ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 0, ZIndex = 17,
            }, list)
            corner(search, 8)
            padding(search, 10, 10, 0, 0)
            addName = newInstance("TextButton", {
                Size = UDim2.new(1,-8,0,34), BackgroundColor3 = C.accentSoft,
                BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
                TextColor3 = C.text, Text = "Adicionar nome", AutoButtonColor = true,
                TextTruncate = Enum.TextTruncate.AtEnd, Visible = false,
                LayoutOrder = 1, ZIndex = 17,
            }, list)
            corner(addName, 7)
            for gi, g in ipairs(groups) do
                headers[gi] = newInstance("TextLabel", {
                    Size = UDim2.new(1,-8,0,27), BackgroundTransparency = 1,
                    Text = g[1], TextColor3 = g[2], Font = Enum.Font.GothamBold,
                    TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = gi*1000, ZIndex = 16,
                }, list)
                padding(headers[gi], 8, 0, 0, 0)
            end
        end
        local function paint()
            local v = get()
            if multi then
                valueLabel.Text = (#v == 0) and "nenhum" or (catalog and (tostring(#v).." selecionado(s)") or table.concat(v, ", "))
            else
                valueLabel.Text = tostring(v)
            end
            for opt, item in pairs(items) do
                local on = multi and indexOf(v, opt) ~= nil or (not multi and v == opt)
                item.TextColor3 = catalog and (on and groups[membership[opt]][2] or C.text) or (on and C.text or C.sub)
                item.Text = (multi and (on and "✓   " or "○   ") or (on and "> " or "   ")) .. opt
                if catalog then item.BackgroundColor3 = on and C.line2 or C.row end
            end
        end
        local function filter()
            if not catalog then return end
            local q = norm(search.Text)
            local candidate = Catalog.clean(search.Text)
            local known = false
            if candidate then
                for _, opt in ipairs(options) do if norm(opt) == q then known = true; break end end
            end
            addName.Visible = candidate ~= nil and not known
            if candidate then addName.Text = "+ Usar nome: " .. candidate end
            local counts = {}
            for opt, item in pairs(items) do
                local gi = membership[opt]
                local visible = q == "" or opt:lower():find(q,1,true) ~= nil or groups[gi][1]:lower():find(q,1,true) ~= nil
                item.Visible = visible
                if visible then counts[gi] = (counts[gi] or 0)+1 end
            end
            for gi, header in pairs(headers) do
                header.Visible = counts[gi] ~= nil
                header.Text = groups[gi][1] .. "  ·  " .. tostring(counts[gi] or 0)
            end
            list.CanvasPosition = Vector2.zero
        end
        local syncItems
        local function setOpen(v)
            if v and syncItems then syncItems(); paint(); if catalog then filter() end end
            open = v
            list.Visible = v
            list.Size = v and UDim2.new(1, 0, 0, catalog and 240 or math.min(#options * 26 + 8, 156)) or UDim2.new(1, 0, 0, 0)
            chevron.Text = v and "^" or "v"
        end
        syncItems = function()
        for i, opt in ipairs(options) do
            local gi = mapping[opt] or #groups
            membership[opt] = gi
            if not items[opt] then
            local item = newInstance("TextButton", {
                Size = UDim2.new(1, -8, 0, catalog and 34 or 24),
                BackgroundColor3 = C.row,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                TextSize = 12,
                TextColor3 = C.sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = opt,
                AutoButtonColor = false,
                LayoutOrder = catalog and (gi*1000+i) or i,
                ZIndex = 16,
            }, list)
            corner(item, catalog and 7 or 4)
            padding(item, 10, 8, 0, 0)
            items[opt] = item
            track(item.MouseButton1Click:Connect(function()
                if multi then
                    local cur = deepCopy(get())
                    local idx = indexOf(cur, opt)
                    if idx then table.remove(cur, idx) else cur[#cur + 1] = opt end
                    set(cur)
                else
                    set(opt)
                    setOpen(false)
                end
                paint()
            end))
            end
            if catalog then items[opt].LayoutOrder = gi*1000+i end
        end
        end
        syncItems()
        if catalog then
            track(addName.MouseButton1Click:Connect(function()
                local name = Catalog.clean(search.Text)
                if not name then return end
                local mode = options == STYLE_LIST and "Style" or "Ability"
                name = Catalog.add(mode, name, false)
                if not name then return end
                local cur = deepCopy(get())
                local exists = false
                for _, n in ipairs(cur) do if norm(n) == norm(name) then exists = true; break end end
                if not exists then cur[#cur + 1] = name; set(cur) end
                syncItems(); paint(); filter()
            end))
            track(search:GetPropertyChangedSignal("Text"):Connect(filter))
            filter()
        end
        track(click.MouseButton1Click:Connect(function() setOpen(not open) end))
        paint()
    end

    local function rowChips(pg, text, options, isOn, toggle)
        local row = baseRow(pg, 68)
        newInstance("TextLabel", {
            Position = UDim2.fromOffset(10, 4),
            Size = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = text,
            ZIndex = 14,
        }, row)
        local holder = newInstance("Frame", {
            Position = UDim2.fromOffset(10, 28),
            Size = UDim2.new(1, -20, 0, 32),
            BackgroundTransparency = 1,
            ZIndex = 14,
        }, row)
        newInstance("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
        }, holder)
        local count = #options
        local chips = {}
        local function paint()
            for opt, b in pairs(chips) do
                local on = isOn(opt)
                b.BackgroundColor3 = on and C.text or C.panel
                b.TextColor3 = on and C.bg or C.sub
            end
        end
        for i, opt in ipairs(options) do
            local b = newInstance("TextButton", {
                Size = UDim2.new(1 / count, -((count - 1) * 4) / count, 1, 0),
                BackgroundColor3 = C.panel,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = C.sub,
                Text = opt,
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 15,
            }, holder)
            corner(b, 5)
            stroke(b, C.line, 1)
            chips[opt] = b
            track(b.MouseButton1Click:Connect(function()
                toggle(opt)
                paint()
            end))
        end
        paint()
    end

    local function rowKV(pg, key, getValue, getColor)
        local row = baseRow(pg, 36)
        newInstance("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(0.4, -10, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = C.sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = key,
            ZIndex = 14,
        }, row)
        local value = newInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 0),
            Size = UDim2.new(0.6, -10, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            ZIndex = 14,
        }, row)
        ui.dynamic[#ui.dynamic + 1] = function()
            value.Text = tostring(getValue())
            value.TextColor3 = getColor and getColor() or C.text
        end
    end

    -- Texto de varias linhas. hideWhenEmpty esconde a linha quando nao ha texto
    local function rowInfo(pg, getText, color, hideWhenEmpty)
        local row = newInstance("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = C.row,
            BorderSizePixel = 0,
            LayoutOrder = nextOrder(pg),
            ZIndex = 13,
        }, pg.frame)
        corner(row, 9)
        stroke(row, C.line, 1)
        padding(row, 10, 10, 7, 7)
        local lbl = newInstance("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = color or C.sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            Text = "",
            ZIndex = 14,
        }, row)
        ui.dynamic[#ui.dynamic + 1] = function()
            local t = getText()
            lbl.Text = t
            if hideWhenEmpty then row.Visible = (t ~= "") end
        end
    end

    local function rowButton(pg, text, onClick, colors)
        local row = baseRow(pg)
        local normalColor = colors and colors.normal or C.row
        local hoverColor = colors and colors.hover or C.rowHi
        row.BackgroundColor3 = normalColor
        local titleLabel = rowLabel(row, text, 135)
        if colors and colors.text then titleLabel.TextColor3 = colors.text end
        local hintLabel = newInstance("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 120, 0, 18),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = C.dim,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = "Executar ›",
            ZIndex = 14,
        }, row)
        local click = newInstance("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 16,
        }, row)
        track(click.MouseEnter:Connect(function() tween(row, { BackgroundColor3 = hoverColor }, 0.1) end))
        track(click.MouseLeave:Connect(function() tween(row, { BackgroundColor3 = normalColor }, 0.1) end))
        track(click.MouseButton1Click:Connect(function()
            tween(row, { BackgroundColor3 = hoverColor }, 0.06)
            task.delay(0.12, function() if row.Parent then tween(row, { BackgroundColor3 = normalColor }, 0.12) end end)
            onClick(hintLabel)
        end))
        return hintLabel
    end

    -- Botao que pede um segundo toque (acoes destrutivas)
    local function rowConfirmButton(pg, text, action)
        local armedAt = 0
        rowButton(pg, text, function(hintLabel)
            if armedAt ~= 0 and os.clock() - armedAt < 3 then
                armedAt = 0
                hintLabel.Text = ""
                action()
            else
                armedAt = os.clock()
                hintLabel.Text = "toque de novo"
                task.delay(3, function()
                    if armedAt ~= 0 and os.clock() - armedAt >= 3 then
                        armedAt = 0
                        hintLabel.Text = ""
                    end
                end)
            end
        end)
    end

    local function rowDual(pg, aText, aFn, bText, bFn)
        local row = newInstance("Frame", {
            Size = UDim2.new(1, 0, 0, ROW_H),
            BackgroundTransparency = 1,
            LayoutOrder = nextOrder(pg),
            ZIndex = 13,
        }, pg.frame)
        local function mk(text, xScale, fn)
            local b = newInstance("TextButton", {
                Position = UDim2.new(xScale, xScale == 0 and 0 or 3, 0, 0),
                Size = UDim2.new(0.5, -3, 1, 0),
                BackgroundColor3 = C.row,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = C.text,
                Text = text,
                AutoButtonColor = false,
                ZIndex = 14,
            }, row)
            corner(b, 6)
            stroke(b, C.line2, 1)
            track(b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = C.rowHi }, 0.1) end))
            track(b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = C.row }, 0.1) end))
            track(b.MouseButton1Click:Connect(fn))
            return b
        end
        return mk(aText, 0, aFn), mk(bText, 0.5, bFn)
    end

    -- --------------------------------------------------------
    -- Textos dinamicos
    -- --------------------------------------------------------

    local STATE_LABEL = {
        INITIALIZING = "Iniciando", IDLE = "Parado", LOADING = "Preparando", READY = "Pronto",
        ROLLING = "Girando", SAVING = "Salvando", REJOINING = "Reentrando", ERROR = "Erro",
        COMPLETED = "Concluído",
    }

    local rarityDefinitions = {
        {"Evo", "Encho|Ikasama", ""}, {"Ultra", "Akari|Hakka|Mamori|Ronin", ""},
        {"Secreto", "Feiko|Hidari|Ibara|Jinko|Kazana|Kijo|Kisuki|Kumo|Mikage|Riku|Roketto|Sanju|Shiro|Taichou|The Twins|Timeskip Hinto|Timeskip Kyamo|Timeskip Okazu|Yogan", "Shield Breaker|Magnetic Pull|Lead Feet|Extra Touch"},
        {"Godly", "Bakuri|Hirakumi|Kyamo|Okazu", "Godly|Redirection Jump|Curve Spike|Divine Strength"},
        {"Lendário", "Azmei|Kozai|Kyoshin|Sazuroku|Uchikai|Yokai|Yomosuke", "Legendary|Steel Block|Zero Gravity Set"},
        {"Raro", "Imaezi|Ninyoku|Oyatsu|Tsuchiro", "Rare|Boom Jump|Moonball"},
        {"Comum", "Hakochi|Hinto|Koshoti|Sagumi|Tonkura", "Common|Super Sprint|Team Spirit|Rolling Thunder"},
        {"Outros / não classificados", "", ""},
    }
    local rarityMaps = {Style={},Ability={}}
    for i,def in ipairs(rarityDefinitions) do
        for value in string.gmatch(def[2], "[^|]+") do rarityMaps.Style[nameKey(value)]=i end
        for value in string.gmatch(def[3], "[^|]+") do rarityMaps.Ability[nameKey(value)]=i end
    end
    local statusPanel = newInstance("Frame",{Name="StatusFlutuante",Position=UDim2.new(1,-246,0,18),Size=UDim2.fromOffset(230,154),BackgroundColor3=C.bg,BackgroundTransparency=.12,BorderSizePixel=0,ZIndex=55},ScreenGui)
    corner(statusPanel,10);stroke(statusPanel,C.line2,1)
    local statusTitle=newInstance("TextLabel",{Active=true,BackgroundTransparency=1,Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-24,0,20),Text="DAISHYN / STYLE METHOD",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=56},statusPanel)
    local indicator=newInstance("Frame",{Position=UDim2.fromOffset(12,37),Size=UDim2.fromOffset(8,8),BackgroundColor3=C.sub,BorderSizePixel=0,ZIndex=56},statusPanel);corner(indicator,4)
    local statusText=newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(27,30),Size=UDim2.new(1,-39,0,24),Text="Parado",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=56},statusPanel)
    local detail=newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,54),Size=UDim2.new(1,-24,0,20),Text="",Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=56},statusPanel)
    local function statusButton(text,x,color,action)
        local button=newInstance("TextButton",{Text=text,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Color3.new(1,1,1),BackgroundColor3=color,BorderSizePixel=0,Position=UDim2.new(x,x==0 and 12 or 4,0,80),Size=UDim2.new(.5,-16,0,30),ZIndex=56},statusPanel)
        corner(button,6);track(button.Activated:Connect(action));return button
    end
    local startStatus=statusButton("Iniciar",0,Color3.fromRGB(43,62,59),function() startSession(true) end)
    local stopStatus=statusButton("Parar",.5,Color3.fromRGB(62,47,53),function() stopSession() end)
    local showSession=false
    local sessionToggle=newInstance("TextButton",{Text="Mostrar sessão  +",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,BackgroundColor3=C.row,BorderSizePixel=0,Position=UDim2.fromOffset(12,118),Size=UDim2.new(1,-24,0,27),ZIndex=56},statusPanel);corner(sessionToggle,6)
    local sessionFrame=newInstance("Frame",{Visible=false,BackgroundTransparency=1,Position=UDim2.fromOffset(12,151),Size=UDim2.new(1,-24,0,0),ZIndex=56},statusPanel)
    local stats=newInstance("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,26),Text="",Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=57},sessionFrame)
    local historyList=newInstance("ScrollingFrame",{Position=UDim2.fromOffset(0,29),Size=UDim2.new(1,0,0,160),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=57},sessionFrame)
    vlist(historyList,4)
    local groups,historyRevision={},nil
    for i,def in ipairs(rarityDefinitions) do
        local wrapper=newInstance("Frame",{BackgroundColor3=C.panel,BorderSizePixel=0,Size=UDim2.new(1,-5,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=i,ZIndex=57},historyList);corner(wrapper,6);vlist(wrapper,0)
        local header=newInstance("TextButton",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,30),Text="",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=1,ZIndex=58},wrapper)
        padding(header,9,8,0,0)
        local list=newInstance("Frame",{Visible=false,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,ZIndex=58},wrapper);vlist(list,0)
        local group={header=header,list=list,open=false,name=def[1]};groups[i]=group
        track(header.Activated:Connect(function() group.open=not group.open;list.Visible=group.open;historyRevision=nil end))
    end
    track(sessionToggle.Activated:Connect(function()
        showSession=not showSession;sessionFrame.Visible=showSession
        statusPanel.Size=UDim2.fromOffset(230,showSession and 352 or 154)
        sessionToggle.Text=showSession and "Ocultar sessão  -" or "Mostrar sessão  +"
    end))
    makeDraggable(statusTitle,statusPanel,nil)
    local function refreshStatusPanel()
        statusText.Text=STATE_LABEL[Machine.state] or Machine.state
        detail.Text=Machine.detail or ""
        indicator.BackgroundColor3=Machine.state=="ERROR" and C.err or Session.active and C.ok or C.sub
        startStatus.BackgroundTransparency=Session.active and .55 or 0
        stopStatus.BackgroundTransparency=Session.active and 0 or .55
        if not showSession then return end
        local progress=P();local elapsed=progress.huntStartedAt>0 and math.max(0,os.time()-progress.huntStartedAt) or 0
        stats.Text=string.format("Tempo: %d min  |  Giros: %d", math.floor(elapsed/60), progress.totalRolls)
        local buckets={};for i=1,#groups do buckets[i]={} end
        for _,item in pairs(progress.rollHistory) do
            if type(item)=="table" and type(item.name)=="string" then
                local mode=item.mode=="Ability" and "Ability" or "Style"
                local group=rarityMaps[mode][nameKey(item.name)] or #groups
                buckets[group][#buckets[group]+1]={name=item.name,mode=mode,count=math.max(0,tonumber(item.count) or 0)}
            end
        end
        local parts={};for i,items in ipairs(buckets) do table.sort(items,function(a,b) return a.name<b.name end);for _,item in ipairs(items) do parts[#parts+1]=i..":"..item.mode..":"..item.name..":"..item.count end end
        local signature=table.concat(parts,"|")
        for i,group in ipairs(groups) do
            local count=0;for _,item in ipairs(buckets[i]) do count+=item.count end
            group.header.Text=group.name.." ("..count..")"..(group.open and "  -" or "  +")
            if signature~=historyRevision then
                for _,child in ipairs(group.list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
                for n,item in ipairs(buckets[i]) do
                    newInstance("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-14,0,24),Position=UDim2.fromOffset(7,0),Text=item.name..(item.mode=="Ability" and " · habilidade" or "").."  x"..item.count,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=n,ZIndex=59},group.list)
                end
            end
        end
        historyRevision=signature
    end
    ui.dynamic[#ui.dynamic+1]=refreshStatusPanel

    local function stateColor()
        local st = Machine.state
        if st == "ERROR" then return C.err end
        if st == "COMPLETED" then return C.ok end
        if st == "REJOINING" or st == "SAVING" then return C.warn end
        return C.text
    end

    local function completedText()
        local p = P()
        local lines = { "Concluídos" }
        for _, e in ipairs(p.done) do
            local where = (e.slot and e.slot ~= "-" and e.slot ~= "Atual") and ("  ·  slot " .. e.slot) or ""
            lines[#lines + 1] = e.name .. where
        end
        if p.pending then lines[#lines + 1] = p.pending.name .. "  ·  confirmando" end
        if #lines == 1 then lines[2] = "-" end
        return table.concat(lines, "\n")
    end

    -- --------------------------------------------------------
    -- Dashboard
    -- --------------------------------------------------------

    local pgD = newPage("dash", "Visão geral")

    local overview = newInstance("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,132),LayoutOrder=nextOrder(pgD),ZIndex=13},pgD.frame)
    local hero = newInstance("Frame",{BackgroundColor3=C.panel,BackgroundTransparency=.08,BorderSizePixel=0,Size=UDim2.new(.5,-4,1,0),ZIndex=13},overview);corner(hero,8);stroke(hero,C.line,1)
    local sessionCard = newInstance("Frame",{BackgroundColor3=C.panel,BackgroundTransparency=.08,BorderSizePixel=0,Position=UDim2.new(.5,4,0,0),Size=UDim2.new(.5,-4,1,0),ZIndex=13},overview);corner(sessionCard,8);stroke(sessionCard,C.line,1)
    local sessionTitle=newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-24,0,20),Text="Sessão",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14},sessionCard)
    local sessionStats=newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,31),Size=UDim2.new(1,-24,1,-36),Text="",Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=14},sessionCard)
    local function resizeOverview()
        local narrow=pgD.frame.AbsoluteSize.X<440
        overview.Size=UDim2.new(1,0,0,narrow and 248 or 132)
        hero.Size=narrow and UDim2.new(1,0,0,106) or UDim2.new(.5,-4,1,0)
        sessionCard.Position=narrow and UDim2.fromOffset(0,114) or UDim2.new(.5,4,0,0)
        sessionCard.Size=narrow and UDim2.new(1,0,0,134) or UDim2.new(.5,-4,1,0)
    end
    track(pgD.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeOverview));resizeOverview()
    local heroTitle = newInstance("TextLabel", {Position = UDim2.fromOffset(14,10), Size = UDim2.new(1,-28,0,18), BackgroundTransparency = 1, Text = "Progresso", TextColor3 = C.text, TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14}, hero)
    local heroValue = newInstance("TextLabel", {Position = UDim2.fromOffset(14,30), Size = UDim2.new(1,-28,0,32), BackgroundTransparency = 1, Text = "0 / 0", TextColor3 = C.text, TextSize = 26, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14}, hero)
    local barBg = newInstance("Frame", {Position = UDim2.fromOffset(14,78), Size = UDim2.new(1,-28,0,6), BackgroundColor3 = C.line, BorderSizePixel = 0, ZIndex = 14}, hero)
    corner(barBg,3)
    local fill = newInstance("Frame", {Size = UDim2.new(0,0,1,0), BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 15}, barBg)
    corner(fill,3)

    local heroStatus=newInstance("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(14,87),Size=UDim2.new(1,-28,0,18),Text="",Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=14},hero)
    ui.dynamic[#ui.dynamic+1] = function()
        heroStatus.Text=STATE_LABEL[Machine.state] or Machine.state
        local total = #activeTargets()
        local done = math.max(0,total - #remainingTargets())
        heroValue.Text = tostring(done) .. " / " .. tostring(total)
        fill.Size = UDim2.new(total > 0 and math.clamp(done/total,0,1) or 0,0,1,0)
        local elapsed=P().huntStartedAt>0 and math.max(0,os.time()-P().huntStartedAt) or 0
        sessionStats.Text=string.format("Tempo: %d min\nGiros confirmados: %d\nTentativas: %d\nObjetivo: %s",math.floor(elapsed/60),P().totalRolls,P().attempts,remainingTargets()[1] or "-")
    end
    local startBtn, stopBtn = rowDual(pgD, "INICIAR", function() startSession(true) end, "PARAR", function() stopSession() end)
    ui.dynamic[#ui.dynamic + 1] = function()
        startBtn.BackgroundColor3 = Session.active and C.row or C.accentSoft
        startBtn.TextColor3 = Session.active and C.dim or C.text
        stopBtn.BackgroundColor3 = Session.active and Color3.fromRGB(64,43,48) or C.row
        stopBtn.TextColor3 = Session.active and C.text or C.dim
    end


    local actions = newInstance("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),LayoutOrder=nextOrder(pgD),ZIndex=13},pgD.frame)
    local actionLayout=newInstance("UIGridLayout",{CellSize=UDim2.new(.333,-5,0,40),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},actions)
    local function sizeActions() actions.Size=UDim2.new(1,0,0,actionLayout.AbsoluteContentSize.Y) end
    track(actionLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(sizeActions))
    local actionRows={}
    local function addAction(row)
        row.Parent=actions;row.LayoutOrder=#actionRows+1;actionRows[#actionRows+1]=row
        for _,child in ipairs(row:GetChildren()) do
            if child:IsA("TextLabel") then
                if child.Text=="Executar ›" then child.Visible=false else child.Size=UDim2.new(1,-16,1,0);child.TextXAlignment=Enum.TextXAlignment.Center end
            end
        end
    end
    -- Iniciar e parar têm uma linha própria; as ações secundárias ficam abaixo.
    local function resizeActions()
        local wide=pgD.frame.AbsoluteSize.X>=480
        actionLayout.CellSize=wide and UDim2.new(1/3,-4,0,38) or UDim2.new(1,-6,0,38)
    end
    track(pgD.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeActions));resizeActions();sizeActions()
    local redeemHint = rowButton(pgD, "Resgatar códigos", function(hint)
        if codesBusy or Machine.state == "SAVING" or Machine.state == "REJOINING" then hint.Text="Aguarde"; return end
        hint.Text="Verificando..."
        task.spawn(function() runCodes(true); if hint.Parent then hint.Text="Executar >" end end)
    end)
    addAction(redeemHint.Parent)
    local rejoinHint = rowButton(pgD, "Rejoin manual", function(hint)
        if Session.active or Session.spinPending or Session.rollbackPending or Machine.state == "SAVING" or Machine.state == "REJOINING" then
            hint.Text = "Pare e aguarde"
            setDetail("Pare a sessão e aguarde antes de continuar.")
            return
        end
        Session.rollbackPending = true
        task.spawn(function()
            local function alive() return not superseded() and Session.rollbackPending end
            setState("IDLE", "")
            TRANSITIONS.IDLE.REJOINING = true
            persist()
            local ok, result, err = pcall(teleportRejoin, alive, "rejoin manual")
            Session.rollbackPending = false
            if not superseded() and (not ok or not result) then fail("Rejoin não concluído.", ok and err or result) end
        end)
    end, {normal=Color3.fromRGB(30,32,37),hover=Color3.fromRGB(43,45,50),text=Color3.fromRGB(218,190,130)})
    addAction(rejoinHint.Parent)
    local rollbackHint = rowButton(pgD, "Rollback manual", function(hint)
        if Session.active or Session.spinPending or Session.rollbackPending or Machine.state == "SAVING" or Machine.state == "REJOINING" then
            hint.Text = "Pare e aguarde"
            setDetail("Pare a sessão e aguarde antes de continuar.")
            return
        end
        Session.rollbackPending = true
        task.spawn(function()
            local function alive() return not superseded() and Session.rollbackPending end
            setState("IDLE", "")
            TRANSITIONS.IDLE.REJOINING = true
            local ok, result, err = pcall(rollbackAndRejoin, alive)
            Session.rollbackPending = false
            if not superseded() and (not ok or not result) then fail("Rollback não concluído.", ok and err or result) end
        end)
    end, {normal=Color3.fromRGB(30,32,37),hover=Color3.fromRGB(43,45,50),text=Color3.fromRGB(216,149,153)})
    addAction(rollbackHint.Parent)
    rowConfirmButton(pgD, "Limpar dados da sessão", function()
        if Session.active or Session.spinPending or Session.rollbackPending or Machine.state == "SAVING" or Machine.state == "REJOINING" then
            setDetail("Pare a sessão e aguarde antes de limpar os dados.")
            return
        end
        local progress = P()
        progress.huntStartedAt = 0; progress.totalRolls = 0; progress.attempts = 0; progress.rollHistory = {}; progress.cycles = 0
        saveStore(); Hooks.refresh()
    end)
    rowInfo(pgD, function()
        if Machine.state == "ERROR" then return Machine.detail end
        return ""
    end, C.err, true)
    section(pgD, "Histórico de giros confirmados")
    local history = newInstance("Frame", {BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=nextOrder(pgD),ZIndex=13},pgD.frame)
    vlist(history,5)
    local dashboardGroups={}
    for i,definition in ipairs(rarityDefinitions) do
        local wrap=newInstance("Frame",{BackgroundColor3=C.panel,BorderSizePixel=0,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=i,ZIndex=13},history);corner(wrap,6);stroke(wrap,C.line,1);vlist(wrap,0)
        local header=newInstance("TextButton",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,32),Text="",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=1,ZIndex=14},wrap);padding(header,10,10,0,0)
        local content=newInstance("Frame",{Visible=false,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,ZIndex=14},wrap);vlist(content,0)
        local group={header=header,content=content,open=false,name=definition[1]};dashboardGroups[i]=group
        track(header.Activated:Connect(function() group.open=not group.open;content.Visible=group.open end))
    end
    local lastHistorySignature
    ui.dynamic[#ui.dynamic+1]=function()
        local buckets={};for i=1,#dashboardGroups do buckets[i]={} end
        for _,item in pairs(P().rollHistory) do
            if type(item)=="table" and type(item.name)=="string" then
                local mode=item.mode=="Ability" and "Ability" or "Style"
                local rarity=rarityMaps[mode][nameKey(item.name)] or #dashboardGroups
                buckets[rarity][#buckets[rarity]+1]={name=item.name,mode=mode,count=math.max(0,tonumber(item.count) or 0)}
            end
        end
        local parts={}
        for i,items in ipairs(buckets) do
            table.sort(items,function(a,b) return a.name..a.mode<b.name..b.mode end)
            for _,item in ipairs(items) do parts[#parts+1]=i..":"..item.mode..":"..item.name..":"..item.count end
        end
        local signature=table.concat(parts,"|")
        if signature==lastHistorySignature then return end
        lastHistorySignature=signature
        for i,group in ipairs(dashboardGroups) do
            local count=0;for _,item in ipairs(buckets[i]) do count+=item.count end
            group.header.Text=group.name.." ("..count..")"
            for _,child in ipairs(group.content:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
            for n,item in ipairs(buckets[i]) do
                local label=newInstance("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,26),Text=item.name..(item.mode=="Ability" and " · habilidade" or "").."  x"..item.count,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=n,ZIndex=14},group.content);padding(label,18,10,0,0)
            end
        end
    end
    rowKV(pgD, "Estilo equipado", function()
        local primary, shirt = Identity.read()
        if primary then return primary end
        if shirt then return shirt .. " (camisa)" end
        return "Não identificado"
    end)
    rowKV(pgD, "Nível", function() return tostring(parseLevel(Identity.levelText()) or LocalPlayer:GetAttribute("Level") or "—") end)
    rowKV(pgD, "Objetivo atual", function() return remainingTargets()[1] or "-" end)
    rowInfo(pgD, completedText, C.sub)

    -- --------------------------------------------------------
    -- Alvos
    -- --------------------------------------------------------

    local pgT = newPage("targets", "Alvos")
    rowInfo(pgT, function() return S.mode == "Style" and "Estilos permanentes e limitados confirmados. Alvos antigos continuam salvos." or "Catálogo de habilidades." end, C.sub)
    do
        local pg = pgT
        local selectedOnly = false
        local search, summary, addButton, clearButton, filterButton, catalogBody
        local rows, headers, membership, groupFrames = {}, {}, {}, {}
        local groupNames = {"Evo", "Ultra", "Secreto", "Godly", "Lendário", "Raro", "Comum", "Outros"}
        local groupColors = {
            Color3.fromRGB(241,208,117), Color3.fromRGB(183,143,255), Color3.fromRGB(240,115,135),
            Color3.fromRGB(236,160,91), Color3.fromRGB(220,193,98), Color3.fromRGB(109,166,241),
            Color3.fromRGB(166,172,186), C.sub,
        }
        local rarityStyles = {"Encho|Ikasama", "Akari|Hakka|Mamori|Ronin", "Feiko|Hidari|Ibara|Jinko|Kazana|Kijo|Kisuki|Kumo|Mikage|Riku|Roketto|Sanju|Shiro|Taichou|The Twins|Timeskip Hinto|Timeskip Kyamo|Timeskip Okazu|Yogan", "Bakuri|Hirakumi|Kyamo|Okazu", "Azmei|Kozai|Kyoshin|Sazuroku|Uchikai|Yokai|Yomosuke", "Imaezi|Ninyoku|Oyatsu|Tsuchiro", "Hakochi|Hinto|Koshoti|Sagumi|Tonkura"}
        local rarityAbilities = {"", "", "Shield Breaker|Magnetic Pull|Lead Feet|Extra Touch", "Godly|Redirection Jump|Curve Spike|Divine Strength", "Legendary|Steel Block|Zero Gravity Set", "Rare|Boom Jump|Moonball", "Common|Super Sprint|Team Spirit|Rolling Thunder"}
        -- Estilos permanentes e limitados confirmados; a seleção salva não é alterada.
        local availableStyles = {Ronin=true,Feiko=true,["Timeskip Hinto"]=true,Kisuki=true,Sanju=true,Bakuri=true,Hirakumi=true,Kyamo=true,Okazu=true,Azmei=true,Kozai=true,Kyoshin=true,Sazuroku=true,Uchikai=true,Yokai=true,Yomosuke=true,Imaezi=true,Ninyoku=true,Oyatsu=true,Tsuchiro=true,Hakochi=true,Hinto=true,Koshoti=true,Sagumi=true,Tonkura=true,Yakisukai=true,Encho=true,Hidari=true,Ikasama=true,Hakka=true,Yogan=true}
        local function modeList()
            if S.mode == "Ability" then return ABILITY_LIST end
            local result={}
            for _,name in ipairs(STYLE_LIST) do if availableStyles[name] then result[#result+1]=name end end
            return result
        end
        local function picked() return S.mode == "Ability" and S.targetAbilities or S.targetStyles end
        local function selected(name)
            for i, n in ipairs(picked()) do if nameKey(n) == nameKey(name) then return i end end
        end
        local function setPicked(list)
            if S.mode == "Ability" then S.targetAbilities = list else S.targetStyles = list end
            saveAll()
        end
        local function btn(parent, label, pos, size)
            local b = newInstance("TextButton", {Position = pos, Size = size, BackgroundColor3 = C.panel,
                BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
                Text = label, AutoButtonColor = true, ZIndex = 15}, parent)
            corner(b, 7); stroke(b, C.line, 1)
            return b
        end
        local rebuild, paint
        local modeRow = baseRow(pg, 45)
        local a = btn(modeRow, "Personagens", UDim2.new(0,5,0,5), UDim2.new(0.5,-8,1,-10))
        local b = btn(modeRow, "Habilidades", UDim2.new(0.5,3,0,5), UDim2.new(0.5,-8,1,-10))
        local spinRow = baseRow(pg, 45)
        local normal = btn(spinRow, "Normal", UDim2.new(0,5,0,5), UDim2.new(0.5,-8,1,-10))
        local lucky = btn(spinRow, "Lucky", UDim2.new(0.5,3,0,5), UDim2.new(0.5,-8,1,-10))
        local function paintTabs()
            a.BackgroundColor3 = S.mode == "Style" and C.accentSoft or C.panel
            b.BackgroundColor3 = S.mode == "Ability" and C.accentSoft or C.panel
            normal.BackgroundColor3 = not modeInfo().lucky and C.accentSoft or C.panel
            lucky.BackgroundColor3 = modeInfo().lucky and C.accentSoft or C.panel
        end
        local function modeChange(mode)
            if Session.active then stopSession() end
            S.mode = mode; saveAll(); search.Text = ""; selectedOnly = false; rebuild()
        end
        track(a.Activated:Connect(function() modeChange("Style") end))
        track(b.Activated:Connect(function() modeChange("Ability") end))
        local function spinChange(kind)
            if Session.active then stopSession() end
            if S.mode == "Ability" then S.abilityType = kind else S.spinType = kind end
            saveAll(); paintTabs()
        end
        track(normal.Activated:Connect(function() spinChange("Normal") end))
        track(lucky.Activated:Connect(function() spinChange("Lucky") end))
        local controls = baseRow(pg, 96)
        summary = newInstance("TextLabel", {Position = UDim2.fromOffset(10,4), Size = UDim2.new(1,-20,0,22),
            BackgroundTransparency = 1, TextColor3 = C.text, TextSize = 12, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 14}, controls)
        search = newInstance("TextBox", {Position = UDim2.fromOffset(8,32), Size = UDim2.new(1,-100,0,33),
            BackgroundColor3 = C.panel, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = C.text, PlaceholderColor3 = C.dim, PlaceholderText = "Buscar ou adicionar nome exato…",
            Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15}, controls)
        corner(search,7); padding(search,8,8,0,0); stroke(search,C.line,1)
        addButton = btn(controls, "+ Adicionar", UDim2.new(1,-88,0,32), UDim2.fromOffset(80,33))
        filterButton = btn(controls, "Todos", UDim2.fromOffset(8,65), UDim2.new(0.5,-12,0,25))
        clearButton = btn(controls, "Limpar seleção", UDim2.new(0.5,4,0,65), UDim2.new(0.5,-12,0,25))
        catalogBody = newInstance("Frame", {Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = nextOrder(pg), ZIndex = 13}, pg.frame)
        vlist(catalogBody, 4)
        local lastMode, lastCount
        local function toggle(name, onlyAdd)
            if Session.active then stopSession() end
            local list = deepCopy(picked())
            local i = selected(name)
            if i and not onlyAdd then table.remove(list,i) elseif not i then list[#list+1] = name end
            setPicked(list); paint()
        end
        paint = function()
            paintTabs()
            summary.Text = tostring(#picked()) .. " selecionado(s)  •  " .. tostring(#modeList()) .. " no catálogo"
            filterButton.Text = selectedOnly and "Selecionados" or "Todos"
            filterButton.BackgroundColor3 = selectedOnly and C.accentSoft or C.panel
            local q = norm(search.Text)
            local counts = {}
            for name, row in pairs(rows) do
                local gi = membership[name]
                local on = selected(name) ~= nil
                local visible = (not selectedOnly or on) and (q == "" or nameKey(name):find(nameKey(q),1,true) ~= nil or norm(groupNames[gi]):find(q,1,true) ~= nil)
                row.Visible = visible
                row.BackgroundColor3 = on and C.accentSoft or C.row
                row.TextColor3 = on and groupColors[gi] or C.text
                row.Text = (on and "✓   " or "○   ") .. name
                if visible then counts[gi] = (counts[gi] or 0)+1 end
            end
            for i, header in ipairs(headers) do
                groupFrames[i].Visible = (counts[i] or 0) > 0
                header.Text = groupNames[i] .. "  ·  " .. tostring(counts[i] or 0)
            end
        end
        rebuild = function()
            for _, child in ipairs(catalogBody:GetChildren()) do if not child:IsA("UIListLayout") then child:Destroy() end end
            rows, headers, membership, groupFrames = {}, {}, {}, {}
            local map = {}
            for i, values in ipairs(S.mode == "Ability" and rarityAbilities or rarityStyles) do
                for n in values:gmatch("[^|]+") do map[norm(n)] = i end
            end
            local grids={}
            for i, label in ipairs(groupNames) do
                local group = newInstance("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=C.panel,BackgroundTransparency=.25,BorderSizePixel=0,LayoutOrder=i,ZIndex=13},catalogBody)
                corner(group,8);stroke(group,C.line,1);padding(group,8,8,6,8);vlist(group,4)
                groupFrames[i]=group
                headers[i] = newInstance("TextLabel", {Size = UDim2.new(1,0,0,20), BackgroundTransparency = 1,
                    TextColor3 = groupColors[i], Font = Enum.Font.GothamBold, TextSize = 11, Text = label,
                    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 14}, group)
                local grid = newInstance("Frame",{Size=UDim2.new(1,0,0,0),BackgroundTransparency=1,LayoutOrder=2,ZIndex=14},group)
                local layout=newInstance("UIGridLayout",{CellSize=UDim2.new(.5,-3,0,29),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},grid)
                track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() grid.Size=UDim2.new(1,0,0,layout.AbsoluteContentSize.Y) end))
                grids[i]=grid
            end
            for i, name in ipairs(modeList()) do
                local n = name
                local gi = map[norm(n)] or 8
                membership[n] = gi
                local row = newInstance("TextButton", {Size = UDim2.new(1,0,0,29), BackgroundColor3 = C.row,
                    BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
                    Text = n, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd, AutoButtonColor = true,
                    LayoutOrder = i, ZIndex = 15}, grids[gi])
                corner(row,6); padding(row,8,6,0,0); stroke(row,C.line,1)
                rows[n] = row
                row.Activated:Connect(function() toggle(n,false) end)
            end
            lastMode, lastCount = S.mode, #modeList()
            paint()
        end
        local function addTyped()
            local name
            for _,available in ipairs(modeList()) do if nameKey(available)==nameKey(search.Text) then name=available; break end end
            if not name then return end
            toggle(name,true); search.Text = ""; selectedOnly = true; rebuild()
        end
        track(addButton.Activated:Connect(addTyped))
        track(search.FocusLost:Connect(function(enter) if enter then addTyped() end end))
        track(search:GetPropertyChangedSignal("Text"):Connect(paint))
        track(filterButton.Activated:Connect(function() selectedOnly = not selectedOnly; paint() end))
        track(clearButton.Activated:Connect(function()
            if Session.active then stopSession() end
            setPicked({}); paint()
        end))
        rebuild()
        table.insert(ui.dynamic, function()
            if lastMode ~= S.mode or lastCount ~= #modeList() then rebuild() end
        end)
    end


    -- --------------------------------------------------------
    -- Automacao
    -- --------------------------------------------------------

    local pgA = newPage("auto", "Automação")

    section(pgA, "Ritmo da sessão")
    rowInput(pgA, "Spins por rollback",
        function() return S.spinsPerCycle end,
        function(t)
            local n = tonumber(t)
            if n then S.spinsPerCycle = math.clamp(math.floor(n), 1, 9999) end
            saveAll()
        end)
    rowInput(pgA, "Intervalo (s)",
        function() return S.interval end,
        function(t)
            local n = tonumber(t)
            if n then S.interval = math.clamp(math.floor(n * 100 + 0.5) / 100, 0.1, 10) end
            saveAll()
        end)
    section(pgA, "Opções de sessão")
    rowSwitch(pgA, "Rollback se nada vier",
        function() return S.useRollback end,
        function(v)
            S.useRollback = v
            saveAll()
        end)
    rowSwitch(pgA, "Rejoin ao pegar",
        function() return S.rejoinOnHit end,
        function(v)
            S.rejoinOnHit = v
            saveAll()
        end)
    rowInput(pgA, "Espera do rejoin (s)",
        function() return S.saveWait end,
        function(t)
            local n = tonumber(t)
            if n then S.saveWait = math.clamp(math.floor(n * 10 + 0.5) / 10, 0, 30) end
            saveAll()
        end)

    -- --------------------------------------------------------
    -- Config
    -- --------------------------------------------------------

    local pgC = newPage("config", "Preferências")

    section(pgC, "Sons da interface")
    rowSwitch(pgC, "Sons de interação", function() return S.uiSounds end, function(v)
        S.uiSounds = v == true; saveAll()
    end)
    rowInput(pgC, "Volume dos sons (%)", function() return S.uiSoundVolume end, function(value)
        local n=tonumber(value); if n then S.uiSoundVolume=math.clamp(math.floor(n),0,100);saveAll() end
    end)
    section(pgC, "Inicialização")
    rowSwitch(pgC, "Iniciar automaticamente",
        function() return S.autoStart end,
        function(v)
            S.autoStart = v
            saveAll()
            if v and not Session.active and not P().huntDone and #activeTargets() > 0 then
                startSession(false)
            end
        end)
    rowKV(pgC, "Configuração", function() return saveStatus end)
    rowButton(pgC, "Salvar agora", function(hint)
        hint.Text = saveStore() and "Salvo" or "Não salvo"
        Hooks.refresh()
    end)
    section(pgC, "Discord • Notificações")
    rowKV(pgC, "Enviar objetivos obtidos", function()
        return Discord.config().enabled and "Ativo" or "Configure a webhook"
    end, function() return Discord.config().enabled and C.ok or C.sub end)
    rowInputWide(pgC, "URL da sua webhook (privada)", function()
        return Discord.validURL(Discord.config().url) and "•••••••• URL salva ••••••••" or ""
    end, function(value)
        local d = Discord.config()
        value = tostring(value or ""):match("^%s*(.-)%s*$")
        if value == "•••••••• URL salva ••••••••" or value == "" then return end
        if not Discord.validURL(value) then Discord.setStatus("URL inválida: use discord.com"); return end
        d.url = value
        d.enabled = true
        if Store.cfg.sharedWebhook ~= nil then Store.cfg.sharedWebhook = value end
        local saved = saveStore()
        Discord.setStatus(saved and "Webhook salva; envio ativo" or "Webhook apenas nesta sessão; envio ativo")
    end, "Cole sua URL do Discord")
    rowSwitch(pgC, "Usar webhook em outras contas", function()
        return Discord.validURL(Store.cfg.sharedWebhook)
    end, function(v)
        local d=Discord.config()
        if v and not Discord.validURL(d.url) then Discord.setStatus("Configure a URL primeiro"); return end
        local previous=Store.cfg.sharedWebhook
        Store.cfg.sharedWebhook = v and d.url or nil
        if not saveStore() then Store.cfg.sharedWebhook=previous; Discord.setStatus("Não foi possível salvar no executor"); return end
        Discord.setStatus(v and "Webhook disponível para outras contas" or "Compartilhamento desativado")
    end)
    rowButton(pgC, "Testar conexão", function(hint)
        local d = Discord.config()
        if Discord.testing then return end
        if not Discord.validURL(d.url) then Discord.setStatus("Configure a URL"); return end
        Discord.testing = true
        local url = d.url
        Discord.setStatus("Testando…")
        task.spawn(function()
            local targets = activeTargets()
            local targetText = #targets > 0 and table.concat(targets, ", ") or "Nenhum selecionado"
            local ok, sent, err = pcall(Discord.send, url, {test = true, at = os.time(), mode=S.mode, targets=targetText, enabled=d.enabled})
            Discord.testing = false
            if ok and sent and d.url == url then d.verifiedUrl=url; saveStore() end
            Discord.setStatus(ok and sent and "Conexão confirmada" or (ok and err or "Falha no teste"))
        end)
    end)
    rowButton(pgC, "Remover webhook", function(hint)
        local d = Discord.config()
        d.enabled = false
        d.url = ""
        d.verifiedUrl = nil
        Store.cfg.sharedWebhook = nil
        saveStore()
        Discord.setStatus("Webhook removida")
    end)
    rowKV(pgC, "Status Discord", function() return Discord.status end)
    rowInfo(pgC, function() return "Com uma URL válida, seu nick público, avatar, alvo, horário e métricas serão enviados ao canal escolhido. A URL é salva localmente em texto simples; não compartilhe a configuração. Lucky Spins: giros aceitos, não gasto líquido. Contagem reinicia a cada sessão." end, C.sub)
    local pgCodes = newPage("codes", "Recompensas")
    section(pgCodes, "Recompensas de nível")
    rowSwitch(pgCodes, "Coletar níveis automaticamente", function() return S.autoLevelRewards end, function(v)
        S.autoLevelRewards = v
        saveAll()
        if v then task.spawn(claimLevelRewards, false) else rewards.status = "Automático desligado" end
    end)
    rowButton(pgCodes, "Coletar níveis agora", function(hint)
        hint.Text = "Consultando…"
        task.spawn(function()
            claimLevelRewards(true)
            if hint.Parent then hint.Text = "Coletar ›" end
        end)
    end)
    rowKV(pgCodes, "Recompensas", function() return rewards.status end)
    section(pgCodes, "Códigos • nível " .. CODE_MIN_LEVEL .. "+")
    rowSwitch(pgCodes, "Resgatar códigos automaticamente",
        function() return S.autoCodes end,
        function(v) S.autoCodes = v; saveAll() end)
    rowButton(pgCodes, "Resgatar agora", function(hint)
        if codesBusy or Machine.state == "SAVING" or Machine.state == "REJOINING" then
            hint.Text = "Aguarde"
            task.delay(2, function() if hint.Parent then hint.Text = "" end end)
            return
        end
        hint.Text = "Verificando…"
        task.spawn(function()
            runCodes(true)
            if hint.Parent then hint.Text = "" end
        end)
    end)
    rowInfo(pgCodes, function() return codeRuntime.status .. "\n" .. codeFeed.status end, C.sub)
    rowKV(pgCodes, "Resgatados", function() local a = codeSummary(); return a end, function() return C.ok end)
    rowKV(pgCodes, "Aguardando nível", function() return pendingCodesCount() end)
    rowKV(pgCodes, "Inválidos", function() local _, _, n = codeSummary(); return n end)
    rowKV(pgCodes, "Sem confirmação", function() local _, _, _, n = codeSummary(); return n end)
    -- A lista permanece no sistema de resgate; não ocupa espaço na interface.
    rowConfirmButton(pgC, "Descarregar script", function()
        if _G.ScyFeAutoRollback and _G.ScyFeAutoRollback.Unload then _G.ScyFeAutoRollback.Unload() end
    end)

    -- --------------------------------------------------------
    -- Abas
    -- --------------------------------------------------------

    local TAB_ORDER = { "dash", "targets", "auto", "codes", "config" }
    local TAB_LABEL = { dash = "Início", targets = "Alvos", auto = "Rotina", codes = "Resgates", config = "Ajustes" }
    local TAB_ICON = { ["Início"]="98755624629571", ["Alvos"]="81973586053257", ["Rotina"]="85538382643347", ["Resgates"]="111774323017047", ["Ajustes"]="80758916183665" }
    local tabButtons = {}

    local function makeTabButton(label, order, onClick)
        local btn = newInstance("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundTransparency = 0,
            BackgroundColor3 = C.bg,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = C.sub,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = order,
            ZIndex = 12,
        }, TabBar)
        corner(btn, 8)
        newInstance("TextLabel",{Name="TabText",Position=UDim2.fromOffset(40,0),Size=UDim2.new(1,-45,1,0),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text=label,ZIndex=13},btn)
        if TAB_ICON[label] then
            newInstance("ImageLabel", {Name="TabIcon",BackgroundTransparency=1,Position=UDim2.new(0,12,0.5,-8),Size=UDim2.fromOffset(16,16),Image="rbxassetid://"..TAB_ICON[label],ImageColor3=C.sub,ZIndex=13},btn)
        end
        local bar = newInstance("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 8, 1, 0),
            Size = UDim2.new(1, -16, 0, 2),
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 13,
        }, btn)
        track(btn.MouseButton1Click:Connect(onClick))
        return { btn = btn, bar = bar }
    end

    local lastRefresh = 0
    local refreshPending = false

    local function refreshNow()
        lastRefresh = os.clock()
        refreshPending = false
        for _, fn in ipairs(ui.dynamic) do pcall(fn) end
        if Machine.state == "ERROR" then
            FloatStroke.Color = C.err
        elseif Session.active then
            FloatStroke.Color = C.text
        else
            FloatStroke.Color = C.line2
        end
    end

    Hooks.refresh = function()
        if os.clock() - lastRefresh >= 0.1 then
            refreshNow()
        else
            refreshPending = true
        end
    end

    local function showPage(key)
        for k, pg in pairs(Pages) do pg.frame.Visible = (k == key) end
        for k, t in pairs(tabButtons) do
            local label=t.btn:FindFirstChild("TabText"); local icon=t.btn:FindFirstChild("TabIcon")
            if label then label.TextColor3=(k == key) and C.text or C.sub end
            if icon then icon.ImageColor3=(k == key) and C.text or C.sub end
            t.btn.BackgroundColor3 = (k == key) and C.accentSoft or C.bg
            t.bar.Visible = (k == key)
        end
        TitleLabel.Text = Pages[key].title
        refreshNow()
    end

    for i, key in ipairs(TAB_ORDER) do
        tabButtons[key] = makeTabButton(TAB_LABEL[key], i, function() showPage(key) end)
    end

    task.spawn(function()
        while not superseded() do
            task.wait(0.5)
            if guiVisible or refreshPending then refreshNow() else refreshStatusPanel() end
        end
    end)

    showPage("dash")

    return ScreenGui
end

if Discord.config().enabled then
    Discord.status = Discord.validURL(Discord.config().url) and "Aguardando objetivo" or "Configure a URL"
end
local ScreenGui = buildGui()

-- Sons locais: não alteram o volume geral do jogo.
do
    local ids={click="rbxassetid://13460252014",success="rbxassetid://13444899169",error="rbxassetid://17106177878"}
    local sounds={}
    for name,id in pairs(ids) do
        local sound=Instance.new("Sound")
        sound.Name="DaishynUI_"..name;sound.SoundId=id;sound.Volume=0;sound.Parent=ScreenGui;sounds[name]=sound
    end
    Hooks.sound=function(kind)
        if superseded() or not S.uiSounds then return end
        local sound=sounds[(kind=="success" or kind=="error") and kind or "click"]
        if not sound or not sound.Parent then return end
        sound.Volume=math.clamp(S.uiSoundVolume/100,0,1)*.45
        sound.PlaybackSpeed=kind=="off" and .86 or kind=="on" and 1.14 or 1
        pcall(function() sound.TimePosition=0;sound:Play() end)
    end
    local function bindButton(node)
        if not node:IsA("GuiButton") then return end
        node.Activated:Connect(function()
            if not node:GetAttribute("StyleMethodSoundManaged") then Hooks.sound("click") end
        end)
    end
    for _,node in ipairs(ScreenGui:GetDescendants()) do bindButton(node) end
    track(ScreenGui.DescendantAdded:Connect(bindButton))
end

-- Uma confirmação por conta e endereço; falhas só são repetidas em outra execução.
do
    local d=Discord.config()
    local url=d.url
    if Discord.validURL(url) and d.verifiedUrl~=url then
        task.spawn(function()
            Discord.testing=true
            Discord.setStatus("Verificando conexão...")
            local targets=activeTargets()
            local ok,sent,err=pcall(Discord.send,url,{test=true,at=os.time(),mode=S.mode,targets=#targets>0 and table.concat(targets,", ") or "Nenhum selecionado",enabled=d.enabled})
            Discord.testing=false
            if superseded() or d.url~=url then return end
            if ok and sent then
                d.verifiedUrl=url
                local saved=saveStore()
                Discord.setStatus(saved and "Conexão confirmada" or "Conexão confirmada; não foi possível salvar")
            else Discord.setStatus(ok and (err or "Falha no teste") or "Falha no teste") end
        end)
    end
end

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
