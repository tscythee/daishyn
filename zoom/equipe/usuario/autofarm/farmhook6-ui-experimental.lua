-- Daishyn Auto Farm | standalone
-- Core de Auto Farm preservado do DaishynV8.lua
local env = (type(getgenv)=="function" and getgenv()) or _G
if type(env.DaishynFarmStop)=="function" then pcall(env.DaishynFarmStop) end

            local Players = game:GetService("Players")
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local RunService = game:GetService("RunService")
            local Workspace = game:GetService("Workspace")
            local LocalPlayer = Players.LocalPlayer
            local Camera = Workspace.CurrentCamera

            local function getRF(name)
                local ok1, rf = pcall(function()
                    return ReplicatedStorage.Packages._Index["sleitnick_knit@1.7.0"]
                        .knit.Services.BallService.RF[name]
                end)
                if ok1 and rf then return rf end
                local ok2, rf2 = pcall(function()
                    local Index = ReplicatedStorage.Packages._Index
                    for _, folder in Index:GetChildren() do
                        if folder.Name:find("knit") then
                            local knit = folder:FindFirstChild("knit")
                            if knit then
                                local svc = knit:FindFirstChild("Services")
                                    and knit.Services:FindFirstChild("BallService")
                                if svc then
                                    local RF = svc:FindFirstChild("RF")
                                    if RF then return RF:FindFirstChild(name) end
                                end
                            end
                        end
                    end
                    return nil
                end)
                return ok2 and rf2 or nil
            end

            local remoteNames = {"CreateHitbox", "Interact", "Jump", "UpdateTilt"}
            local Remotes = {}
            local remoteLastCheck = 0
            local diagnostics = { status = "Aguardando", errors = 0 }
            local function refreshRemotes(force)
                if not force and os.clock() - remoteLastCheck < 2 then return end
                remoteLastCheck = os.clock()
                for _, name in ipairs(remoteNames) do
                    if not Remotes[name] or not Remotes[name].Parent then
                        Remotes[name] = getRF(name)
                    end
                end
            end
            local function invoke(name, ...)
                local remote = Remotes[name]
                if not remote or not remote.Parent then
                    refreshRemotes(true)
                    remote = Remotes[name]
                end
                if not remote then
                    diagnostics.status = name .. ": remote ausente"
                    return false
                end
                local ok, result = pcall(remote.InvokeServer, remote, ...)
                if not ok then
                    diagnostics.errors += 1
                    diagnostics.status = name .. ": " .. tostring(result):sub(1, 90)
                    Remotes[name] = nil
                    return false
                end
                diagnostics.status = "Acoes enviadas; resposta do servidor nao garante sucesso"
                return true, result
            end
            refreshRemotes(true)

            local AF = {
                tp = true, block = true, spike = true, jump = true,
                interval = 0.04, tpOffset = 0, jumpState = false, running = false,
            }

            -- Entrada automatica: Home/Away, P1 a P6.
            local Join = { enabled = true, active = false, confirmed = false, token = 0,
                delay = 0.45, retryDelay = 3, status = "Aguardando" }
            local positionIds = {4, 3, 2, 1, 6, 5}
            local joinRemote = nil
            local function getJoinRemote()
                if joinRemote and joinRemote.Parent then return joinRemote end
                local ok, remote = pcall(function()
                    return ReplicatedStorage:WaitForChild("Packages", 3)
                        :WaitForChild("_Index", 3)
                        :WaitForChild("sleitnick_knit@1.7.0", 3)
                        :WaitForChild("knit", 3)
                        :WaitForChild("Services", 3)
                        :WaitForChild("GameService", 3)
                        :WaitForChild("RF", 3)
                        :WaitForChild("RequestJoin", 3)
                end)
                if ok and remote then joinRemote = remote end
                return joinRemote
            end
            local function joinedByPlayerState()
                -- So aceita sinais explicitos; uma bola no mapa nao prova entrada.

                for _, attr in ipairs({"InMatch", "InGame", "IsPlaying"}) do
                    if LocalPlayer:GetAttribute(attr) == true then return true end
                end
                return false
            end
            local function joinSucceeded(response)
                if joinedByPlayerState() then return true end
                if response == true then return true end
                if type(response) == "table" then
                    return response.Success == true or response.success == true
                        or response.Joined == true or response.joined == true
                end
                return false
            end
            local function stopJoin()
                Join.token += 1
                Join.active = false
            end
            local function startJoin(onSuccess, forceRetry)
                if Join.active or Join.confirmed or not Join.enabled then return end
                Join.active = true
                Join.token += 1
                local mine = Join.token
                task.spawn(function()
                    while Join.enabled and mine == Join.token and not Join.confirmed do
                        if not forceRetry and joinedByPlayerState() then
                            Join.confirmed = true
                            break
                        end
                        local remote = getJoinRemote()
                        if not remote then
                            Join.status = "RequestJoin indisponivel"
                            task.wait(Join.retryDelay)
                        else
                            for teamId = 1, 2 do
                                if Join.confirmed or mine ~= Join.token then break end
                                for _, positionId in ipairs(positionIds) do
                                    if Join.confirmed or mine ~= Join.token then break end
                                    Join.status = (teamId == 1 and "Home" or "Away") .. " / ID " .. positionId
                                    local ok, response = pcall(function()
                                        return remote:InvokeServer(teamId, positionId)
                                    end)
                                    if (ok and (response == true or (type(response) == "table" and (response.Success == true or response.success == true or response.Joined == true or response.joined == true)))) or (not forceRetry and joinedByPlayerState()) then
                                        Join.confirmed = true
                                        break
                                    end
                                    task.wait(Join.delay)
                                end
                            end
                            if not Join.confirmed then
                                Join.status = "Sem vaga confirmada; tentando novamente"
                                task.wait(Join.retryDelay)
                            end
                        end
                    end
                    if mine == Join.token then
                        Join.active = false
                        if Join.confirmed then
                            Join.status = "Entrada confirmada"
                            onSuccess()
                        end
                    end
                end)
            end

            -- Uma varredura periodica; o Heartbeat reutiliza o resultado.
            local cachedBall, cachedId, lastScan = nil, 0, -1
            local function getBall()
                local now = os.clock()
                if now - lastScan < 0.15 then
                    if cachedBall and cachedBall.Parent then return cachedBall, cachedId end
                    return nil, 0
                end
                lastScan = now
                cachedBall, cachedId = nil, 0
                for _, value in ipairs(Workspace:GetDescendants()) do
                    if value.Name:sub(1, 12) == "CLIENT_BALL_" then
                        local part = value:IsA("BasePart") and value or value:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            local id = value:GetAttribute("ServerId") or part:GetAttribute("ServerId")
                                or value:GetAttribute("Id") or part:GetAttribute("Id")
                                or tonumber(value.Name:sub(13))
                            if id then cachedBall, cachedId = part, id; break end
                        end
                    end
                end
                return cachedBall, cachedId
            end

            local function getHRP()
                local c = LocalPlayer.Character
                return c and c:FindFirstChild("HumanoidRootPart")
            end

            local function getTimestamp()
                local okT, t = pcall(function() return Workspace:GetServerTimeNow() end)
                if okT and typeof(t) == "number" then return t end
                return tick()
            end


            local tpConn, mainThread, generation = nil, nil, 0

            local function startTP()
                if tpConn then tpConn:Disconnect() end
                tpConn = RunService.Heartbeat:Connect(function()
                    if not AF.running or not AF.tp then return end
                    local ball = getBall()
                    local hrp = getHRP()
                    if ball and hrp then
                        local target = ball.Position + Vector3.new(0, AF.tpOffset, 0)
                        pcall(function()
                            local look = Camera and Camera.CFrame.LookVector or Vector3.new(0, 0, -1)
                            local horizontal = Vector3.new(look.X, 0, look.Z)
                            if horizontal.Magnitude < .01 then horizontal = Vector3.new(0, 0, -1) end
                            hrp.CFrame = CFrame.lookAt(target, target + horizontal.Unit) * CFrame.Angles(-os.clock() * math.rad(65), 0, 0)
                            -- Evita acumulo de velocidade vertical entre reposicionamentos.
                            local velocity = hrp.AssemblyLinearVelocity
                            hrp.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
                        end)
                    end
                end)
            end

            local auxiliaryBusy = {}
            local function invokeAuxiliary(name, ...)
                if auxiliaryBusy[name] then return end
                local args = table.pack(...)
                auxiliaryBusy[name] = true
                task.spawn(function()
                    invoke(name, table.unpack(args, 1, args.n))
                    auxiliaryBusy[name] = nil
                end)
            end
            local function startLoop()
                if mainThread then return end
                startTP()
                generation += 1
                local mine = generation
                mainThread = task.spawn(function()
                    while AF.running and mine == generation do
                        local waitT = AF.interval or 0.05
                        refreshRemotes(false)
                        local ball, bid = getBall()
                        if not ball or bid == 0 then
                            diagnostics.status = "Bola ou BallId nao identificado"
                        end
                        local hrp = getHRP()
                        local look = Camera and Camera.CFrame.LookVector or Vector3.new(0, 0, -1)
                        local move = hrp and hrp.CFrame.LookVector or Vector3.zero
                        if AF.tp then
                            local flat = Vector3.new(look.X, 0, look.Z)
                            move = flat.Magnitude > .01 and flat.Unit or Vector3.zero
                        end
                        local tilt = Vector3.new(0, 1, 0)
                        local ts = getTimestamp()

                        if AF.block and bid ~= 0 and ball and Remotes.CreateHitbox and Remotes.Interact then
                            local key = "Block" .. math.random(1000000, 9999999)
                            invoke("CreateHitbox", {
                                    BallId = bid, Charge = 1, Key = key,
                                    ClientTimestamp = ts, Move = "Block",
                                })
                            invoke("Interact", {
                                    Charge = 1, Move = "Block", SpecialCharge = 0,
                                    TiltDirection = tilt, BallId = bid, MoveDirection = move,
                                    Key = key, From = "Client", LookVector = look,
                                    Timestamp = ts, ClientCanRunSpecial = false,
                                    CustomClient = {},
                                })
                            if Remotes.UpdateTilt then invokeAuxiliary("UpdateTilt", tilt) end
                        end

                        if AF.spike and not AF.block and bid ~= 0 and ball and Remotes.Interact then
                            local realTilt = Vector3.new(look.X, 1, look.Z)
                            invoke("Interact", {
                                    Charge = 1, Move = "Spike", SpecialCharge = 0,
                                    TiltDirection = realTilt, LookVector = look,
                                    MoveDirection = move, ClientCanRunSpecial = false,
                                    From = "Client", Timestamp = ts, BallId = bid,
                                    CustomClient = {},
                                })
                            if Remotes.UpdateTilt then invokeAuxiliary("UpdateTilt", realTilt) end
                        end

                        if AF.jump and Remotes.Jump and not auxiliaryBusy.Jump then
                            AF.jumpState = not AF.jumpState
                            invokeAuxiliary("Jump", AF.jumpState)
                        end

                        task.wait(waitT)
                    end
                    if mine == generation then mainThread = nil end
                end)
            end



-- Discord: opt-in, somente dados publicos da propria conta.
local HttpService = game:GetService("HttpService")
local Discord = {
    enabled = false, url = "", sent = false, busy = false,
    startedAt = os.clock(), level = nil, style = nil, source = nil, below = false,
    status = "Desativado", avatar = nil, rejoinEnabled = false,
    elapsedBase = 0, lastLevel = nil, lastLevelAt = nil, lastJob = "",
    pendingRejoin = nil, rejoins = 0, color = 0xFFFFFF,
    autoRejoin=false, rejoinMinutes=15, verifiedUrl="", shareWebhook=true,
    uiSounds=true, soundVolume=25
}
local sharedPath = "Daishyn_AutoFarm_Webhook.json"
local configPath = "Daishyn_AutoFarm_Discord_" .. tostring(LocalPlayer.UserId) .. ".json"
local function validWebhook(url)
    return type(url) == "string" and #url <= 300
        and url:match("^https://discord%.com/api/webhooks/%d+/[%w_%-]+$") ~= nil
end
local function loadDiscord()
    if type(readfile) ~= "function" then return end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(configPath))
    end)
    if ok and type(data) == "table" then
        Discord.url = validWebhook(data.url) and data.url or ""
        Discord.enabled = data.enabled == true and Discord.url ~= ""
        Discord.sent = data.sent == true
        Discord.rejoinEnabled = data.rejoinEnabled == true
        Discord.autoRejoin = data.autoRejoin == true
        Discord.rejoinMinutes = math.clamp(tonumber(data.rejoinMinutes) or 15,1,1440)
        Discord.verifiedUrl = type(data.verifiedUrl)=="string" and data.verifiedUrl or ""
        Discord.shareWebhook = data.shareWebhook ~= false
        Discord.uiSounds = data.uiSounds ~= false
        Discord.soundVolume = math.clamp(tonumber(data.soundVolume) or 25,0,100)
        Discord.elapsedBase = math.max(0, math.min(tonumber(data.elapsed) or 0, 31536000))
        local n = tonumber(data.lastLevel)
        if n and n >= 0 and n < 1000000 and n == math.floor(n) then Discord.lastLevel = n end
        Discord.lastLevelAt = tonumber(data.lastLevelAt)
        Discord.lastJob = type(data.lastJob) == "string" and data.lastJob or ""
        Discord.rejoins = math.max(0, math.floor(tonumber(data.rejoins) or 0))
        Discord.color = data.color == 0 and 0 or 0xFFFFFF
        if type(data.pendingRejoin) == "table" and type(data.pendingRejoin.job) == "string" and type(data.pendingRejoin.at) == "number" then
            Discord.pendingRejoin = data.pendingRejoin
        end
    end
end
local function elapsedTotal()
    return Discord.elapsedBase + math.max(0, os.clock() - Discord.startedAt)
end
local function saveDiscord()
    if type(writefile) ~= "function" then return false end
    return pcall(function()
        writefile(configPath, HttpService:JSONEncode({
            enabled = Discord.enabled, url = Discord.url, sent = Discord.sent,
            rejoinEnabled = Discord.rejoinEnabled, elapsed = math.floor(elapsedTotal()),
            lastLevel = Discord.lastLevel, lastLevelAt = Discord.lastLevelAt,
            lastJob = Discord.lastJob, pendingRejoin = Discord.pendingRejoin,
            rejoins = Discord.rejoins, color = test and 0x2EAD64 or 0xD84545, autoRejoin=Discord.autoRejoin,
            rejoinMinutes=Discord.rejoinMinutes, verifiedUrl=Discord.verifiedUrl, shareWebhook=Discord.shareWebhook,
            uiSounds=Discord.uiSounds, soundVolume=Discord.soundVolume
        }))
    end)
end
loadDiscord()
if Discord.shareWebhook and Discord.url=="" and type(readfile)=="function" then
    local ok,data=pcall(function() return HttpService:JSONDecode(readfile(sharedPath)) end)
    if ok and type(data)=="table" and validWebhook(data.url) then Discord.url=data.url end
end
-- Migra uma URL já salva para o arquivo compartilhado quando ele ainda não existe.
if Discord.shareWebhook and Discord.url~="" and type(writefile)=="function" and type(isfile)=="function" then
    local ok,exists=pcall(isfile,sharedPath)
    if ok and not exists then pcall(function() writefile(sharedPath,HttpService:JSONEncode({url=Discord.url})) end) end
end
-- JobId diferente confirma entrada em outro servidor, nao apenas nova execucao da GUI.
local currentJob = tostring(game.JobId or "")
if currentJob ~= "" then
    if Discord.lastJob ~= "" and Discord.lastJob ~= currentJob then
        Discord.rejoins = Discord.rejoins + 1
        if Discord.enabled and Discord.rejoinEnabled and validWebhook(Discord.url) then
            Discord.pendingRejoin = {job=currentJob, at=os.time(), previousLevel=Discord.lastLevel, count=Discord.rejoins}
        else
            Discord.pendingRejoin = nil
        end
    end
    Discord.lastJob = currentJob
end
saveDiscord()

-- Aceita RichText e o formato observado: Lvl 1 - Hinto.
local function parseLevel(text)
    local clean = tostring(text or ""):gsub("<[^>]+>", ""):gsub("&nbsp;", " "):gsub(" ", " ")
    clean = clean:gsub("–", "-"):gsub("—", "-")
    local lower = clean:lower()
    local n, last = lower:match("^%s*lvl%.?%s*:?%s*(%d+)%s*%-%s*()")
    if not n then
        n, last = lower:match("^%s*level%s*:?%s*(%d+)%s*%-%s*()")
    end
    if n then
        return tonumber(n)
    end
    n = lower:match("^%s*lvl%.?%s*:?%s*(%d+)%s*$")
        or lower:match("^%s*level%s*:?%s*(%d+)%s*$")
        or lower:match("^%s*nivel%s*:?%s*(%d+)%s*$")
    return tonumber(n)
end
local function validLevel(v)
    return type(v) == "number" and v >= 0 and v < 1000000 and v == math.floor(v)
end
local function ownBillboard(billboard, character)
    if not billboard:IsA("BillboardGui")  then return false end
    local adornee = billboard.Adornee
    if adornee then return adornee == character or adornee:IsDescendantOf(character) end
    return billboard:IsDescendantOf(character)
end
local function readOwnTag()
    local character = LocalPlayer.Character
    if not character then return nil end
    local foundLevel, levelConflict
    local function scan(root)
        if not root then return end
        for _, billboard in ipairs(root:GetDescendants()) do
            if ownBillboard(billboard, character) then
                for _, item in ipairs(billboard:GetDescendants()) do
                    if item:IsA("TextLabel") or item:IsA("TextButton") then
                        local n = parseLevel(item.Text)
                        if validLevel(n) then
                            if foundLevel and foundLevel ~= n then levelConflict = true end
                            foundLevel = n
                        end
                    end
                end
            end
        end
    end
    scan(character)
    scan(LocalPlayer:FindFirstChild("PlayerGui"))
    scan(workspace)
    return not levelConflict and foundLevel or nil
end
local function readOwnData()
    local n, source
    local levelKeys = {"Level", "LVL", "Lvl", "Nivel"}
    local function read(root, label, allowValues)
        if not root then return end
        for _, name in ipairs(levelKeys) do
            local v = root:GetAttribute(name)
            if not validLevel(v) and allowValues then
                local item = root:FindFirstChild(name)
                if item and (item:IsA("IntValue") or item:IsA("NumberValue")) then v = item.Value end
            end
            if validLevel(v) and not n then n, source = v, label end
        end

    end
    read(LocalPlayer,"Dados da conta",true)
    read(LocalPlayer:FindFirstChild("leaderstats"),"leaderstats",true)
    for _, folder in ipairs({"Data", "PlayerData", "Stats"}) do
        read(LocalPlayer:FindFirstChild(folder),"Dados locais / "..folder,true)
    end
    read(LocalPlayer.Character,"Atributos do avatar",false)
    return n, nil, source
end
local function getPlayerLevel()
    local dataLevel, _, dataSource = readOwnData()
    local tagLevel = readOwnTag()
    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    local candidate, conflict
    if gui then
        for _, d in ipairs(gui:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and not d:FindFirstAncestorWhichIsA("BillboardGui") then
                local path = d:GetFullName():lower()
                if not (path:find("leaderboard",1,true) or path:find("scoreboard",1,true) or path:find("friends",1,true) or path:find("playerlist",1,true) or path:find("daishyn",1,true)) then
                    local n = parseLevel(d.Text)
                    if validLevel(n) then
                        if candidate and candidate ~= n then conflict = true end
                        candidate = n
                    end
                end
            end
        end
    end
    if validLevel(dataLevel) then return dataLevel, nil, dataSource end
    if validLevel(tagLevel) then return tagLevel, nil, "Identificação do avatar" end
    if not conflict and validLevel(candidate) then return candidate, nil, "HUD local" end
    return nil, nil
end
local function discordRequest(options)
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
local function getAvatar()
    if Discord.avatar then return Discord.avatar end
    local response = discordRequest({
        Url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
            .. tostring(LocalPlayer.UserId) .. "&size=150x150&format=Png&isCircular=false",
        Method = "GET"
    })
    if not response then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(response.Body or response.body or "") end)
    local item = ok and type(data) == "table" and type(data.data) == "table" and data.data[1]
    local url = type(item) == "table" and item.state == "Completed" and item.imageUrl
    if type(url) == "string" and url:match("^https://[%w%-]+%.rbxcdn%.com/") then
        Discord.avatar = url
        return url
    end
    return nil
end
local function duration(seconds)
    seconds = math.max(0, math.floor(seconds))
    return string.format("%02dh %02dm %02ds",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
end
local function sendDiscord(url, test, level, at, elapsed, isClosed, style, rejoin)
    if not validWebhook(url) then return false,"URL inválida" end
    local embed = {
        title = test and "Conexão sincronizada" or (rejoin and "Rejoin realizado" or "Nível 15 alcançado!"),
        description = test and "Canal conectado ao Daishyn Auto Farm. Confira os dados atuais abaixo." or (rejoin and "Uma nova sessão de servidor foi identificada. O acompanhamento da conta continua." or "Objetivo de nível concluído."),
        color = Discord.color,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ",at),
        footer = {text = "DAISHYN / AUTO FARM"}
    }
    do
        embed.fields = {
            {name="Nick da conta",value=LocalPlayer.Name,inline=true},
            {name="UserId",value=tostring(LocalPlayer.UserId),inline=true},
            {name="Nível atual",value=level and tostring(level) or "Aguardando sincronização",inline=true},
            {name="Tempo acumulado",value=duration(elapsed),inline=true},
            {name="Horário",value="<t:"..tostring(at)..":F>",inline=false}
        }
        if rejoin then
            table.insert(embed.fields,{name="Nível anterior salvo",value=rejoin.previousLevel and tostring(rejoin.previousLevel) or "Não detectado",inline=true})
            table.insert(embed.fields,{name="Reconexões detectadas",value=tostring(rejoin.count or 1),inline=true})
        end
        if test or rejoin then
            table.insert(embed.fields,{name="Status da conta",value=AF.running and "Farm ativo" or (Join.active and "Entrando na partida" or "Pausado"),inline=true})
            table.insert(embed.fields,{name="Leitura do nível",value=level and (Discord.source or "Leitura atual") or "Aguardando atualização do jogo",inline=true})
            if test then
                table.insert(embed.fields,{name="Notificações",value=Discord.enabled and "Ativadas" or "Desativadas",inline=true})
                table.insert(embed.fields,{name="Avisos de reconexão",value=Discord.rejoinEnabled and "Ativados" or "Desativados",inline=true})
                table.insert(embed.fields,{name="Objetivo",value=level and level >= 15 and "Nível 15 confirmado" or "Acompanhando progresso",inline=true})
            end
        end
        local avatar = getAvatar()
        if avatar then embed.thumbnail = {url=avatar} end
    end
    if isClosed() or Discord.url ~= url or (not test and not Discord.enabled) or (rejoin and not Discord.rejoinEnabled) then
        return false,"Envio cancelado"
    end
    local response, err = discordRequest({
        Url=url.."?wait=true", Method="POST",
        Headers={["Content-Type"]="application/json"},
        Body=HttpService:JSONEncode({
            username="Daishyn Logs", embeds={embed}, allowed_mentions={parse={}}
        })
    })
    return response ~= nil, err
end


-- Interface Daishyn | Midnight
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local gui = Instance.new("ScreenGui")
gui.Name = "DaishynAutoFarmStandalone"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game:GetService("CoreGui")
local uiSounds={}
local soundService=game:GetService("SoundService")
for name,id in pairs({click="rbxasset://sounds/action_jump.mp3",success="rbxasset://sounds/action_jump.mp3",error="rbxasset://sounds/action_jump.mp3"}) do
    local sound=Instance.new("Sound")
    sound.Name="DaishynAutoFarmUI_"..name;sound.SoundId=id;sound.Parent=soundService;uiSounds[name]=sound
end
local function playUISound(kind)
    if not Discord.uiSounds or not gui.Parent then return end
    local sound=uiSounds[(kind=="success" or kind=="error") and kind or "click"]
    if not sound then return end
    sound.Volume=math.clamp(Discord.soundVolume/100,0,1)
    sound.PlaybackSpeed=kind=="off" and .85 or kind=="success" and 1.4 or kind=="error" and .7 or 1.15
    pcall(function() sound:Stop();sound.TimePosition=0;sound:Play() end)
end
local function bindSound(node)
    if node:IsA("GuiButton") then node.Activated:Connect(function() if not node:GetAttribute("DaishynManagedSound") then playUISound("click") end end) end
end
gui.DescendantAdded:Connect(bindSound)
local function make(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local colors = {
    bg=Color3.fromRGB(12,12,12), panel=Color3.fromRGB(24,24,24),
    line=Color3.fromRGB(145,145,145), white=Color3.fromRGB(244,244,244),
    muted=Color3.fromRGB(166,166,166), accent=Color3.fromRGB(205,205,205),
    off=Color3.fromRGB(53,53,53), dark=Color3.fromRGB(11,11,11),
    green=Color3.fromRGB(200,200,200)
}
local function corner(parent, n)
    make("UICorner",parent,{CornerRadius=UDim.new(0,n)})
end
local function stroke(parent, color)
    return make("UIStroke",parent,{Color=color or colors.line,Thickness=1,Transparency=.72,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function animate(obj, props, duration)
    TweenService:Create(obj,TweenInfo.new(duration or 0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function label(parent, text, size, font, color, pos, dimensions)
    return make("TextLabel",parent,{Text=text,TextSize=size,Font=font,TextColor3=color,
        Position=pos,Size=dimensions,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd})
end
-- A bolha permanece acessivel mesmo com o painel recolhido.
local bubble = make("TextButton",gui,{Name="LogoBubble",Size=UDim2.fromOffset(54,54),
    AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,16,0.5,0),
    BackgroundColor3=colors.dark,BorderSizePixel=0,Text="D",TextColor3=colors.white,
    Font=Enum.Font.GothamBold,TextSize=29,AutoButtonColor=false,ZIndex=10})
make("UICorner",bubble,{CornerRadius=UDim.new(1,0)})
stroke(bubble,colors.accent)
make("UIGradient",bubble,{Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,170)),Rotation=110})
local bubbleDot=make("Frame",bubble,{Size=UDim2.fromOffset(7,7),Position=UDim2.new(1,-11,1,-12),
    BackgroundColor3=colors.accent,BorderSizePixel=0,ZIndex=11})
corner(bubbleDot,5)

local frame = make("Frame",gui,{Name="MainPanel",Size=UDim2.fromOffset(800,520),BackgroundTransparency=.14,
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=colors.bg,BorderSizePixel=0,Active=true,Visible=true})
corner(frame,13)
stroke(frame)
local scale=make("UIScale",frame,{Scale=1})
local header=make("Frame",frame,{Name="Header",Size=UDim2.new(1,0,0,72),BackgroundTransparency=1,Active=true})
local mark=make("TextLabel",header,{Position=UDim2.fromOffset(16,17),Size=UDim2.fromOffset(38,38),
    BackgroundColor3=colors.panel,BorderSizePixel=0,Text="D",TextSize=23,Font=Enum.Font.GothamBold,TextColor3=colors.white})
corner(mark,10)
stroke(mark)
label(header,"DAISHYN",15,Enum.Font.GothamBold,colors.white,UDim2.fromOffset(65,15),UDim2.fromOffset(110,23))
label(header,"Auto Farm",19,Enum.Font.GothamBold,colors.white,UDim2.fromOffset(198,14),UDim2.fromOffset(300,24))
label(header,"FARM METHOD",10,Enum.Font.GothamMedium,colors.muted,UDim2.fromOffset(65,38),UDim2.fromOffset(110,18))
label(header,"Controles e sessão",11,Enum.Font.Gotham,colors.muted,UDim2.fromOffset(198,40),UDim2.fromOffset(300,18))
local function headerButton(text,x)
    local b=make("TextButton",header,{Size=UDim2.fromOffset(32,32),Position=UDim2.new(1,x,0,20),
        BackgroundColor3=colors.panel,BorderSizePixel=0,Text=text,TextSize=19,
        TextColor3=colors.muted,Font=Enum.Font.GothamMedium,AutoButtonColor=false})
    corner(b,8)
    b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=colors.off,TextColor3=colors.white}) end)
    b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=colors.panel,TextColor3=colors.muted}) end)
    return b
end
local minimize=headerButton("–",-86)
local close=headerButton("×",-46)
local line=make("Frame",frame,{Position=UDim2.fromOffset(16,70),Size=UDim2.new(1,-32,0,1),BackgroundColor3=colors.line,BorderSizePixel=0})
-- Perfil e progresso permanecem visíveis em todas as abas.
local sidebar=make("Frame",frame,{Position=UDim2.fromOffset(0,72),Size=UDim2.new(0,182,1,-72),BackgroundColor3=colors.dark,BackgroundTransparency=.2,BorderSizePixel=0})
local divider=make("Frame",frame,{Position=UDim2.fromOffset(182,72),Size=UDim2.new(0,1,1,-72),BackgroundColor3=colors.line,BorderSizePixel=0})
local overview=make("Frame",frame,{Position=UDim2.fromOffset(198,83),Size=UDim2.new(1,-214,0,88),BackgroundColor3=colors.panel,BackgroundTransparency=.2,BorderSizePixel=0})
corner(overview,12); stroke(overview)
local avatar=make("ImageLabel",overview,{Position=UDim2.fromOffset(12,12),Size=UDim2.fromOffset(43,43),BackgroundColor3=colors.dark,BorderSizePixel=0,Image="rbxthumb://type=AvatarHeadShot&id="..LocalPlayer.UserId.."&w=150&h=150"})
corner(avatar,9)
label(overview,LocalPlayer.Name,14,Enum.Font.GothamBold,colors.white,UDim2.fromOffset(66,12),UDim2.new(1,-200,0,20))
local styleLabel=label(overview,"Auto Farm · acompanhamento de nível",12,Enum.Font.Gotham,colors.muted,UDim2.fromOffset(66,34),UDim2.new(1,-180,0,20))
local levelLabel=label(overview,"LVL — / 15",15,Enum.Font.GothamBold,colors.white,UDim2.new(1,-123,0,13),UDim2.fromOffset(111,22))
levelLabel.TextXAlignment=Enum.TextXAlignment.Right
local timeLabel=label(overview,"00h 00m 00s",11,Enum.Font.GothamMedium,colors.muted,UDim2.new(1,-123,0,34),UDim2.fromOffset(111,20))
timeLabel.TextXAlignment=Enum.TextXAlignment.Right
local track=make("Frame",overview,{Position=UDim2.fromOffset(12,59),Size=UDim2.new(1,-24,0,3),BackgroundColor3=colors.off,BorderSizePixel=0,ClipsDescendants=true})
corner(track,3)
local fill=make("Frame",track,{Size=UDim2.fromScale(0,1),BackgroundColor3=colors.accent,BorderSizePixel=0});corner(fill,3)
local sourceLabel=label(overview,"Aguardando leitura do nível",10,Enum.Font.Gotham,colors.muted,UDim2.fromOffset(12,67),UDim2.new(1,-24,0,15))
local tabBar=make("Frame",sidebar,{Position=UDim2.fromOffset(12,16),Size=UDim2.new(1,-24,0,150),BackgroundTransparency=1})
local pages, tabButtons, pageColumns, currentSection = {}, {}, {}, {}
local scroll
local function selectTab(name)
    for key,page in pairs(pages) do
        page.Visible=key==name
        animate(tabButtons[key],{BackgroundColor3=key==name and colors.off or colors.dark,BackgroundTransparency=key==name and .12 or 1})
        local text=tabButtons[key]:FindFirstChild("TabText")
        local icon=tabButtons[key]:FindFirstChild("TabIcon")
        if text then text.TextColor3=key==name and colors.white or colors.muted end
        if icon then icon.ImageColor3=key==name and colors.white or colors.muted end
    end
end
local tabIcons={Farm="98755624629571",Ajustes="80758916183665",Discord="81973586053257"}
for i,name in ipairs({"Farm","Ajustes","Discord"}) do
    local button=make("TextButton",tabBar,{Position=UDim2.fromOffset(0,(i-1)*43),Size=UDim2.new(1,0,0,37),BackgroundColor3=colors.dark,BackgroundTransparency=1,BorderSizePixel=0,Text="",TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=colors.muted,AutoButtonColor=false})
    corner(button,8); tabButtons[name]=button
    make("ImageLabel",button,{Name="TabIcon",Position=UDim2.fromOffset(12,10),Size=UDim2.fromOffset(16,16),BackgroundTransparency=1,Image="rbxassetid://"..tabIcons[name],ImageColor3=colors.muted})
    local tabText=label(button,name,13,Enum.Font.GothamMedium,colors.muted,UDim2.fromOffset(39,0),UDim2.new(1,-45,1,0))
    tabText.Name="TabText"
    button.MouseEnter:Connect(function() if not pages[name].Visible then animate(button,{BackgroundTransparency=.5}) end end)
    button.MouseLeave:Connect(function() if not pages[name].Visible then animate(button,{BackgroundTransparency=1}) end end)
    local page=make("ScrollingFrame",frame,{Position=UDim2.fromOffset(198,183),Size=UDim2.new(1,-214,1,-224),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=colors.off,CanvasSize=UDim2.fromOffset(0,0),ScrollingDirection=Enum.ScrollingDirection.Y,Visible=false})
    local columns, layouts = {}, {}
    for column=1,2 do
        local col=make("Frame",page,{Position=UDim2.new((column-1)*.5,column==2 and 5 or 0,0,0),Size=UDim2.new(.5,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1})
        layouts[column]=make("UIListLayout",col,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
        columns[column]=col
    end
    local function updateCanvas()
        page.CanvasSize=UDim2.fromOffset(0,math.max(layouts[1].AbsoluteContentSize.Y,layouts[2].AbsoluteContentSize.Y)+12)
    end
    for _,layout in ipairs(layouts) do layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas) end
    pageColumns[page]={columns=columns,count=0};pages[name]=page
    button.Activated:Connect(function() selectTab(name) end)
end
scroll=pages.Farm; selectTab("Farm")
local footer=label(frame,"DAISHYN  /  AUTO FARM",10,Enum.Font.GothamMedium,colors.muted,UDim2.new(0,198,1,-30),UDim2.new(1,-350,0,18))
local farmState=label(frame,"Aguardando",11,Enum.Font.GothamMedium,colors.muted,UDim2.new(1,-145,1,-30),UDim2.fromOffset(129,18))
farmState.TextXAlignment=Enum.TextXAlignment.Right
local order=0
local function section(title)
    local info=pageColumns[scroll]
    info.count+=1
    local column=info.columns[(info.count-1)%2+1]
    local card=make("Frame",column,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=colors.panel,BackgroundTransparency=.20,BorderSizePixel=0,LayoutOrder=info.count})
    corner(card,10)
    local outline=stroke(card)
    card.MouseEnter:Connect(function() animate(outline,{Transparency=.43}) end)
    card.MouseLeave:Connect(function() animate(outline,{Transparency=.72}) end)
    make("UIPadding",card,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,6),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
    make("UIListLayout",card,{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder})
    local t=label(card,title,11,Enum.Font.GothamBold,colors.white,UDim2.fromOffset(0,0),UDim2.new(1,0,0,20))
    t.LayoutOrder=-1000000
    currentSection[scroll]=card
end
local function row(title,desc,wide)
    order+=1
    local r=make("Frame",currentSection[scroll],{Size=UDim2.new(1,0,0,wide and 64 or 42),BackgroundColor3=colors.panel,BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=order})
    local t=label(r,title,13,Enum.Font.GothamMedium,colors.white,UDim2.fromOffset(2,4),UDim2.new(1,wide and -4 or -67,0,18))
    if not wide then
        label(r,desc,10,Enum.Font.Gotham,colors.muted,UDim2.fromOffset(2,23),UDim2.new(1,-67,0,15))
    end
    return r
end
local function toggle(title,desc,callback,initial)
    local r=row(title,desc)
    local on=({["Teleport para bola"]=AF.tp,["Block automático"]=AF.block,["Spike automático"]=AF.spike,["Pular"]=AF.jump,["Iniciar Auto Farm"]=true,["Entrada automatica"]=Join.enabled})[title] or false
    if initial ~= nil then on = initial == true end
    local btn=make("TextButton",r,{Size=UDim2.fromOffset(44,24),Position=UDim2.new(1,-57,.5,-12),
        BackgroundColor3=on and colors.accent or colors.off,BorderSizePixel=0,Text="",AutoButtonColor=false})
    corner(btn,12)
    local knob=make("Frame",btn,{Size=UDim2.fromOffset(16,16),Position=UDim2.fromOffset(on and 24 or 4,4),
        BackgroundColor3=on and colors.dark or colors.white,BorderSizePixel=0})
    corner(knob,8)
    btn.MouseEnter:Connect(function() animate(btn,{BackgroundTransparency=.15}) end)
    btn.MouseLeave:Connect(function() animate(btn,{BackgroundTransparency=0}) end)
    local function flip()
        on=not on
        playUISound(on and "on" or "off")
        animate(btn,{BackgroundColor3=on and colors.accent or colors.off})
        animate(knob,{Position=UDim2.fromOffset(on and 24 or 4,4),BackgroundColor3=on and colors.dark or colors.white})
        callback(on)
    end
    btn:SetAttribute("DaishynManagedSound",true)
    btn.Activated:Connect(flip)
    local hit=make("TextButton",r,{Size=UDim2.new(1,-70,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=3})
    hit:SetAttribute("DaishynManagedSound",true)
    hit.Activated:Connect(flip)
    btn:GetAttributeChangedSignal("ForceOff"):Connect(function()
        if btn:GetAttribute("ForceOff") then
            on=false
            animate(btn,{BackgroundColor3=colors.off})
            animate(knob,{Position=UDim2.fromOffset(4,4),BackgroundColor3=colors.white})
            btn:SetAttribute("ForceOff",false)
        end
    end)
    return btn
end
local function number(title,desc,value,min,max,callback)
    local r=row(title,desc)
    local input=make("TextBox",r,{Size=UDim2.fromOffset(68,29),Position=UDim2.new(1,-81,.5,-14),
        BackgroundColor3=colors.dark,BorderSizePixel=0,Text=tostring(value),TextSize=13,
        Font=Enum.Font.GothamMedium,TextColor3=colors.white,ClearTextOnFocus=false})
    corner(input,7)
    stroke(input)
    input.FocusLost:Connect(function()
        local n=tonumber(input.Text)
        if n then value=math.clamp(n,min,max);callback(value) end
        input.Text=tostring(value)
    end)
end
local function showPanel(visible)
    frame.Visible=visible
    animate(bubble,{BackgroundColor3=visible and colors.panel or colors.dark})
end
minimize.Activated:Connect(function() showPanel(false) end)
-- Arrastar a bolha ou o cabecalho; toque simples na bolha abre/recolhe.
local drag, dragMoved, suppressBubbleClick
local uiConnections={}
local function beginDrag(input,target)
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    drag={input=input,target=target,start=input.Position,position=target.Position}
    dragMoved=false
    if target==bubble then suppressBubbleClick=false end
end
bubble.InputBegan:Connect(function(input) beginDrag(input,bubble) end)
header.InputBegan:Connect(function(input) beginDrag(input,frame) end)
table.insert(uiConnections,UserInputService.InputChanged:Connect(function(input)
    if not drag then return end
    if drag.input.UserInputType==Enum.UserInputType.Touch then
        if input~=drag.input then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local delta=input.Position-drag.start
    if delta.Magnitude>5 then dragMoved=true end
    if not dragMoved then return end
    if drag.target==bubble then suppressBubbleClick=true end
    local view=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
    local p=drag.position
    local x=p.X.Scale*view.X+p.X.Offset+delta.X
    local y=p.Y.Scale*view.Y+p.Y.Offset+delta.Y
    local size=drag.target.AbsoluteSize
    local a=drag.target.AnchorPoint
    x=math.clamp(x,size.X*a.X,math.max(size.X*a.X,view.X-size.X*(1-a.X)))
    y=math.clamp(y,size.Y*a.Y,math.max(size.Y*a.Y,view.Y-size.Y*(1-a.Y)))
    drag.target.Position=UDim2.fromOffset(x,y)
end))
table.insert(uiConnections,UserInputService.InputEnded:Connect(function(input)
    if drag and (input==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)) then
        drag=nil
    end
end))
bubble.Activated:Connect(function()
    if suppressBubbleClick then suppressBubbleClick=false; return end
    showPanel(not frame.Visible)
end)
local function resizePanel()
    local camera=Workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        scale.Scale=math.min(1,math.max(.25,(v.X-24)/800),math.max(.25,(v.Y-40)/520))
    end
end
resizePanel()
if Workspace.CurrentCamera then
    table.insert(uiConnections,Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizePanel))
end
gui.Destroying:Connect(function()
    for _,c in ipairs(uiConnections) do c:Disconnect() end
    for _,sound in pairs(uiSounds) do sound:Destroy() end
end)
section("FARM")
toggle("Teleport para bola","Centraliza e gira o personagem na bola.",function(v) AF.tp=v end)
toggle("Block automático","Executa o bloqueio original.",function(v) AF.block=v end)
toggle("Spike automático","Executa o ataque original.",function(v) AF.spike=v end)
toggle("Pular","Alterna o pulo automaticamente.",function(v) AF.jump=v end)
scroll=pages.Ajustes
section("AJUSTES")
number("Intervalo","Tempo entre ações (segundos).",0.04,0.03,0.3,function(v) AF.interval=v end)
number("Offset do TP","Altura relativa ao centro da bola.",0,-8,8,function(v) AF.tpOffset=v end)
local requested = true
local lastConfirmed = os.clock()
local closed = false
local function disableFarm()
    AF.running = false
    generation += 1
    if tpConn then tpConn:Disconnect();tpConn = nil end
    mainThread = nil
end
local function enableFarm()
    lastConfirmed = os.clock()
    AF.running = true
    startLoop()
end
scroll=pages.Farm
section("PARTIDAS")
local autoJoinButton = toggle("Entrada automatica", "Tenta Home e Away antes do farm.", function(v)
    Join.enabled = v
    if not v then
        stopJoin()
        Join.status = "Entrada automatica desativada"
    elseif AF.running and not Join.confirmed then
        disableFarm()
        startJoin(enableFarm)
    end
end)
local statusRow = row("Status da entrada", "", true)
local statusText = make("TextLabel", statusRow, {
    Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 29),
    BackgroundTransparency = 1, Text = "Aguardando", TextWrapped = true,
    TextColor3 = colors.muted, TextSize = 11, Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
})
local debugRow = row("Diagnóstico das ações", "", true)
local debugText = make("TextLabel", debugRow, {
    Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 29),
    BackgroundTransparency = 1, Text = "Aguardando", TextWrapped = true,
    TextColor3 = colors.muted, TextSize = 10, Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
})
local lastStatusUpdate=0
local statusConn = RunService.Heartbeat:Connect(function()
    if os.clock()-lastStatusUpdate<.25 then return end
    lastStatusUpdate=os.clock()
    if debugText.Parent and debugText.Text ~= diagnostics.status then
        debugText.Text = diagnostics.status
    end
    if statusText.Parent and statusText.Text ~= Join.status then
        statusText.Text = Join.status
    end
end)
local farmButton = toggle("Iniciar Auto Farm", "Inicia apos confirmar entrada.", function(v)
    requested = v
    if v then
        if Join.enabled and not Join.confirmed then
            startJoin(enableFarm)
        else
            enableFarm()
        end
    else
        stopJoin()
        disableFarm()
    end
end)
farmButton.Parent.LayoutOrder = -1

scroll=pages.Farm
section("SESSÃO")
local function actionButton(title, callback)
    local r=row("","",true); r.Size=UDim2.new(1,0,0,38)
    local b=make("TextButton",r,{Size=UDim2.fromScale(1,1),BackgroundColor3=colors.off,BackgroundTransparency=.48,Text=title,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=colors.white,BorderSizePixel=0,AutoButtonColor=false})
    corner(b,8);stroke(b)
    b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=colors.line,BackgroundTransparency=.3}) end)
    b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=colors.off,BackgroundTransparency=.48}) end)
    b.Activated:Connect(function() callback(b) end);return b
end
local rejoinBusy=false
actionButton("Rejoin",function(button)
    if rejoinBusy then return end
    rejoinBusy=true;button.Text="Reentrando...";saveDiscord()
    local ok=pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LocalPlayer) end)
    if not ok then rejoinBusy=false;button.Text="Falha ao reentrar";task.delay(3,function() if button.Parent then button.Text="Rejoin" end end) end
    task.delay(15,function() if button.Parent then rejoinBusy=false;button.Text="Rejoin" end end)
end)
actionButton("Atualizar nível",function(button)
    button.Text="Consultando nível..."
    task.spawn(function()
        local ok,level,_,source=pcall(getPlayerLevel)
        if ok and validLevel(level) then
            Discord.level=level;Discord.source=source;Discord.lastLevel=level;Discord.lastLevelAt=os.time();saveDiscord()
            if button.Parent then button.Text="Nível atual: "..level end
        elseif button.Parent then button.Text="Nível não identificado" end
        task.delay(4,function() if button.Parent then button.Text="Atualizar nível" end end)
    end)
end)
local codeBusy=false
local codeRunSucceeded=false
local function runCodes(button)
    if codeBusy then return end;codeBusy=true;codeRunSucceeded=false;button.Text="Buscando códigos..."
    task.spawn(function()
        local ok,html=pcall(function() return game:HttpGet("https://beebom.com/haikyuu-legends-codes/") end)
        local codes,seen={},{}
        if ok and type(html)=="string" then
            for item in html:gmatch("<li[^>]*>(.-)</li>") do
                local text=item:gsub("<[^>]+>"," "):gsub("&nbsp;"," ")
                if text:upper():find("%(%s*NEW%s*%)") then
                    local code=text:match("([A-Z][A-Z0-9_]+)")
                    if code and code~="NEW" and #code>=3 and #code<=64 and not seen[code] then seen[code]=true;codes[#codes+1]=code end
                end
                if #codes>=20 then break end
            end
        end
        local success,result=pcall(function()
            local packages=ReplicatedStorage:FindFirstChild("Packages");local index=packages and packages:FindFirstChild("_Index");if not index then return nil end
            for _,folder in ipairs(index:GetChildren()) do
                if folder.Name:find("knit") then
                    local knit=folder:FindFirstChild("knit");local services=knit and knit:FindFirstChild("Services")
                    local service=services and services:FindFirstChild("CodeService");local rf=service and service:FindFirstChild("RF");local remote=rf and rf:FindFirstChild("Redeem")
                    if remote and remote:IsA("RemoteFunction") then return remote end
                end
            end
        end)
        if not success or not result or #codes==0 then button.Text="Códigos indisponíveis";codeBusy=false;task.delay(3,function() if button.Parent then button.Text="Resgatar códigos" end end);return end
        local confirmed=0
        local transportFailed=false
        for _,code in ipairs(codes) do
            if closed then break end
            button.Text="Resgatando "..code
            local sent,response=pcall(result.InvokeServer,result,code)
            if not sent then transportFailed=true;break end
            if sent and (response==true or (type(response)=="table" and (response.Success==true or response.success==true))) then confirmed+=1 end
            task.wait(.5)
        end
        codeRunSucceeded=not closed and not transportFailed;codeBusy=false;if button.Parent then button.Text="Confirmados: "..confirmed.." / "..#codes;task.delay(5,function() if button.Parent then button.Text="Resgatar códigos" end end) end
    end)
end
local codeButton=actionButton("Resgatar códigos",runCodes)
local function getServiceRemote(serviceName,remoteName)
    local packages=ReplicatedStorage:FindFirstChild("Packages");local index=packages and packages:FindFirstChild("_Index")
    if not index then return nil end
    for _,folder in ipairs(index:GetChildren()) do
        if folder.Name:find("knit") then
            local knit=folder:FindFirstChild("knit");local services=knit and knit:FindFirstChild("Services")
            local service=services and services:FindFirstChild(serviceName);local rf=service and service:FindFirstChild("RF");local remote=rf and rf:FindFirstChild(remoteName)
            if remote and remote:IsA("RemoteFunction") then return remote end
        end
    end
end
local rewardsBusy=false
local function claimRewards(button)
    if rewardsBusy then return false end
    rewardsBusy=true;button.Text="Solicitando recompensas..."
    local remote=getServiceRemote("LevelService","ClaimLevelRewards")
    if not remote then rewardsBusy=false;button.Text="Serviço indisponível";return false end
    local ok,result=pcall(remote.InvokeServer,remote)
    rewardsBusy=false;button.Text=ok and result~=false and "Solicitação enviada" or "Recompensas não confirmadas"
    return ok and result~=false
end
local rewardButton=actionButton("Resgatar recompensas de nível",function(button) task.spawn(claimRewards,button) end)
local rejoinTimerStart=os.clock()
scroll=pages.Ajustes
section("SONS DA INTERFACE")
toggle("Sons de interação","Cliques e avisos locais.",function(v) Discord.uiSounds=v;saveDiscord() end,Discord.uiSounds)
number("Volume dos sons (%)","Volume independente do jogo.",Discord.soundVolume,0,100,function(v) Discord.soundVolume=math.floor(v);saveDiscord() end)
actionButton("Testar som",function(button)
    if not Discord.uiSounds then button.Text="Ative os sons em Ajustes" else playUISound("success");button.Text="Som reproduzido" end
    task.delay(2,function() if button.Parent then button.Text="Testar som" end end)
end)
section("REJOIN AUTOMÁTICO")
toggle("Rejoin automático","Reentra após o tempo escolhido.",function(v) Discord.autoRejoin=v;rejoinTimerStart=os.clock();saveDiscord() end,Discord.autoRejoin)
number("Intervalo (minutos)","Tempo entre reentradas.",Discord.rejoinMinutes,1,1440,function(v) Discord.rejoinMinutes=math.floor(v);rejoinTimerStart=os.clock();saveDiscord() end)
scroll=pages.Discord
section("DISCORD")
local discordEnabledButton = toggle("Notificações Discord","Envia o objetivo de nível 15.",function(v)
    Discord.enabled = v
    if not v then Discord.pendingRejoin = nil end
    Discord.status = v and (validWebhook(Discord.url) and "Monitorando nível" or "Configure uma URL") or "Desativado"
    if not saveDiscord() then Discord.status = Discord.status .. " / apenas sessão" end
end, Discord.enabled)
local rejoinButton = toggle("Avisar reconexões","Notifica entrada em outro servidor.",function(v)
    Discord.rejoinEnabled = v
    if not v then Discord.pendingRejoin = nil end
    saveDiscord()
end,Discord.rejoinEnabled)
toggle("Embed branco","Desative para usar a cor preta.",function(v)
    Discord.color = v and 0xFFFFFF or 0
    saveDiscord()
end,Discord.color == 0xFFFFFF)
local webhookRow = row("Webhook privada", "", true)
webhookRow.Size = UDim2.new(1,-4,0,72)
local webhookInput = make("TextBox",webhookRow,{
    Position=UDim2.fromOffset(12,31),Size=UDim2.new(1,-24,0,30),
    BackgroundColor3=colors.dark,BorderSizePixel=0,Text="",
    PlaceholderText=Discord.url ~= "" and "URL salva • cole para substituir" or "Cole a URL da sua webhook",
    TextColor3=colors.white,PlaceholderColor3=colors.muted,TextSize=11,
    Font=Enum.Font.Gotham,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left
})
corner(webhookInput,7)
stroke(webhookInput)
webhookInput.FocusLost:Connect(function()
    local url = webhookInput.Text:match("^%s*(.-)%s*$")
    webhookInput.Text = ""
    if url == "" then return end
    if not validWebhook(url) then Discord.status = "URL inválida"; return end
    if Discord.url ~= url then Discord.pendingRejoin = nil;Discord.verifiedUrl="" end
    Discord.url = url
    if Discord.shareWebhook and type(writefile)=="function" then pcall(function() writefile(sharedPath,HttpService:JSONEncode({url=url})) end) end
    webhookInput.PlaceholderText = "URL salva • cole para substituir"
    Discord.status = saveDiscord() and "Webhook salva" or "Webhook salva apenas nesta sessão"
end)
toggle("Usar em outras contas","Salva a URL no mesmo executor.",function(v)
    Discord.shareWebhook=v
    if v and validWebhook(Discord.url) and type(writefile)=="function" then pcall(function() writefile(sharedPath,HttpService:JSONEncode({url=Discord.url})) end)
    elseif not v then if type(delfile)=="function" then pcall(delfile,sharedPath) elseif type(writefile)=="function" then pcall(writefile,sharedPath,"{}") end end
    saveDiscord()
end,Discord.shareWebhook)
local function discordButton(text, callback)
    local r = row("","",true)
    r.Size = UDim2.new(1,0,0,38)
    local b = make("TextButton",r,{
        Size=UDim2.new(1,0,1,0), BackgroundColor3=colors.off,BackgroundTransparency=.48,Text=text,
        Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=colors.white,
        BorderSizePixel=0,AutoButtonColor=false
    })
    corner(b,9)
    b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=colors.off}) end)
    b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=colors.off}) end)
    b.Activated:Connect(function() callback(b) end)
    return b
end
discordButton("Testar conexão",function(button)
    if Discord.busy then return end
    if not validWebhook(Discord.url) then Discord.status="Configure uma URL";return end
    Discord.busy=true
    Discord.status="Testando..."
    button.Text="Sincronizando..."
    local url=Discord.url
    task.spawn(function()
        local ok, result, err = pcall(sendDiscord,url,true,Discord.source and Discord.level or nil,os.time(),elapsedTotal(),function() return closed end,Discord.style)
        Discord.busy=false
        if ok and result and Discord.url==url then Discord.verifiedUrl=url;saveDiscord() end
        Discord.status=ok and result and "Conexão sincronizada" or (ok and (err or "Falha no teste") or "Falha no teste")
        if button.Parent then
            button.Text=ok and result and "Sincronizado" or "Falha • tentar novamente"
            button.TextColor3=ok and result and colors.green or colors.white
            task.delay(3,function() if button.Parent and not Discord.busy then button.Text="Testar conexão";button.TextColor3=colors.white end end)
        end
    end)
end)
discordButton("Remover webhook",function()
    Discord.url=""
    if type(delfile)=="function" then pcall(delfile,sharedPath) elseif type(writefile)=="function" then pcall(writefile,sharedPath,"{}") end
    Discord.enabled=false
    Discord.pendingRejoin=nil
    Discord.status=saveDiscord() and "Webhook removida" or "Webhook removida nesta sessão"
    webhookInput.Text=""
    webhookInput.PlaceholderText="Cole a URL da sua webhook"
    -- Atualiza o estado visual do switch sem disparar outra ação.
    if discordEnabledButton then
        discordEnabledButton:SetAttribute("ForceOff",true)
    end
end)
local discordRow=row("Status do Discord","",true)
local discordText=make("TextLabel",discordRow,{
    Size=UDim2.new(1,-24,0,34), Position=UDim2.fromOffset(12,29),
    BackgroundTransparency=1,Text="Aguardando nível",TextWrapped=true,
    TextColor3=colors.muted,TextSize=11,Font=Enum.Font.Gotham,
    TextXAlignment=Enum.TextXAlignment.Left
})
if Discord.enabled then
    Discord.status = Discord.sent and "Objetivo já notificado" or "Monitorando nível"
end
-- Mantem o ultimo nivel salvo como historico, nunca como prova de conquista nova.
local levelNoticeShown=false
local levelNoticeOpen=false
local noticeBusy=false
local function showLevelNotice(level)
    if closed or levelNoticeShown then return end
    levelNoticeShown=true;levelNoticeOpen=true;playUISound("success")
    local shade=make("Frame",gui,{Name="Nivel15",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.36,BorderSizePixel=0,Active=true,ZIndex=90})
    local panel=make("Frame",shade,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.9,0,0,220),BackgroundColor3=colors.bg,BorderSizePixel=0,ZIndex=91})
    make("UISizeConstraint",panel,{MaxSize=Vector2.new(420,220)});corner(panel,12);stroke(panel)
    local title=label(panel,"Nível "..tostring(level).." alcançado",18,Enum.Font.GothamBold,colors.white,UDim2.fromOffset(16,14),UDim2.new(1,-32,0,25));title.ZIndex=92
    local message=label(panel,"Resgatar códigos e recompensas de nível antes de reentrar?",12,Enum.Font.Gotham,colors.muted,UDim2.fromOffset(16,44),UDim2.new(1,-32,0,38));message.TextWrapped=true;message.ZIndex=92
    local function button(text,y,callback)
        local b=make("TextButton",panel,{Text=text,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=colors.white,BackgroundColor3=colors.off,BorderSizePixel=0,Position=UDim2.new(0,16,0,y),Size=UDim2.new(1,-32,0,34),ZIndex=92,AutoButtonColor=false});corner(b,7)
        b.MouseEnter:Connect(function() animate(b,{BackgroundColor3=colors.accent}) end)
        b.MouseLeave:Connect(function() animate(b,{BackgroundColor3=colors.off}) end)
        b.Activated:Connect(function() callback(b) end);return b
    end
    button("Resgatar e reentrar",88,function(b)
        if noticeBusy or codeBusy or rewardsBusy then return end;noticeBusy=true;b.Text="Resgatando códigos..."
        runCodes(codeButton)
        task.spawn(function()
            local deadline=os.clock()+60
            while codeBusy and not closed and os.clock()<deadline do task.wait(.2) end
            if closed then return end
            if codeBusy or not codeRunSucceeded then noticeBusy=false;b.Text="Códigos não confirmados; tente novamente";return end
            b.Text="Solicitando recompensas..."
            if not claimRewards(rewardButton) then noticeBusy=false;b.Text="Recompensas não confirmadas";return end
            if closed then return end
            b.Text="Reentrando...";saveDiscord()
            local ok=pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LocalPlayer) end)
            if not ok then noticeBusy=false;b.Text="Rejoin falhou" end
        end)
    end)
    button("Carregar Style Hook",128,function(b)
        if noticeBusy then return end;b.Text="Carregando..."
        task.spawn(function()
            local ok=pcall(function()
                local source=game:HttpGet("https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/referencias/secretforn/Stylehook81.lua")
                local fn,err=loadstring(source);if not fn then error(err) end;fn()
            end)
            if b.Parent then b.Text=ok and "Style Hook carregado" or "Falha ao carregar" end
        end)
    end)
    button("Agora não",168,function() if not noticeBusy then levelNoticeOpen=false;shade:Destroy() end end)
end
if validWebhook(Discord.url) and Discord.verifiedUrl~=Discord.url then
    local url=Discord.url
    Discord.busy=true
    task.spawn(function()
        local ok,sent=pcall(sendDiscord,url,true,Discord.source and Discord.level or nil,os.time(),elapsedTotal(),function() return closed end,nil,nil)
        Discord.busy=false
        if not closed and ok and sent and Discord.url==url then Discord.verifiedUrl=url;saveDiscord();Discord.status="Conexão confirmada" end
    end)
end
local nextAttempt = 0
local nextCheckpoint = 0
local firstRead = os.clock()
local function dispatch(rejoin, level, style)
    Discord.busy = true
    Discord.status = rejoin and "Enviando reconexão..." or "Enviando objetivo..."
    local url, at, elapsed = Discord.url, rejoin and rejoin.at or os.time(), elapsedTotal()
    nextAttempt = os.clock() + 30
    task.spawn(function()
        local safe, result, err = pcall(sendDiscord,url,false,level,at,elapsed,function() return closed end,style,rejoin)
        Discord.busy = false
        if safe and result then
            if rejoin then
                if Discord.pendingRejoin == rejoin then Discord.pendingRejoin = nil end
            else
                Discord.sent = true
            end
            local saved = saveDiscord()
            Discord.status = (rejoin and "Reconexão notificada" or "Nível 15 notificado") .. (saved and "" or " / apenas sessão")
        else
            Discord.status = safe and (err or "Falha no envio") or "Falha no envio"
        end
    end)
end
task.spawn(function()
    while not closed and gui.Parent do
        local ok, level, style, source = pcall(getPlayerLevel)
        local live = ok and validLevel(level)
        if ok then Discord.style = style end
        if live then
            if level >= 15 then showLevelNotice(level) end
            Discord.level, Discord.source = level, source
            if Discord.lastLevel ~= level or not Discord.lastLevelAt then
                Discord.lastLevel, Discord.lastLevelAt = level, os.time()
                saveDiscord()
            end
        else
            Discord.level, Discord.source = Discord.lastLevel, nil
        end
        if Discord.enabled and validWebhook(Discord.url) and not Discord.busy and os.clock() >= nextAttempt then
            if live and level >= 15 and not Discord.sent then
                dispatch(nil,level,Discord.style)
            elseif Discord.pendingRejoin and Discord.rejoinEnabled and (live or os.clock()-firstRead >= 20) then
                dispatch(Discord.pendingRejoin,live and level or nil,Discord.style)
            end
        end
        if os.clock() >= nextCheckpoint then
            nextCheckpoint = os.clock() + 10
            saveDiscord()
        end
        if discordText.Parent then
            discordText.Text="Nível: "..(Discord.level and tostring(Discord.level) or "não detectado").." • "..Discord.status
            levelLabel.Text=Discord.level and ("LVL "..Discord.level.." / 15") or "LVL — / 15"
            styleLabel.Text="Auto Farm · acompanhamento de nível"
            local stamp = Discord.lastLevelAt and os.date("%H:%M:%S",Discord.lastLevelAt) or "—"
            sourceLabel.Text=live and (source.." • alteração às "..stamp) or (Discord.level and ("Último nível salvo • "..stamp) or "Aguardando sincronização")
            fill.BackgroundColor3=Discord.level and Discord.level>=15 and colors.green or colors.accent
            animate(fill,{Size=UDim2.fromScale(math.clamp((Discord.level or 0)/15,0,1),1)},.2)
        end
        task.wait(2)
    end
end)

task.spawn(function()
    while not closed and gui.Parent do
        timeLabel.Text=duration(elapsedTotal())
        farmState.Text=AF.running and "Farm ativo" or (Join.active and "Entrando..." or "Pausado")
        farmState.TextColor3=AF.running and colors.green or colors.muted
        bubbleDot.BackgroundColor3=AF.running and colors.green or colors.accent
        task.wait(1)
    end
end)

local function stop()
    saveDiscord()
    closed = true
    requested = false
    stopJoin()
    if statusConn then statusConn:Disconnect() end
    AF.running=false
    generation += 1
    if tpConn then tpConn:Disconnect();tpConn=nil end
    mainThread=nil
    if gui.Parent then gui:Destroy() end
end
local teleportConnection = LocalPlayer.OnTeleport:Connect(function()
    if not closed then saveDiscord() end
end)
gui.Destroying:Connect(function() teleportConnection:Disconnect() end)
env.DaishynFarmStop=stop
close.Activated:Connect(stop)
if Join.enabled then
    startJoin(enableFarm)
else
    enableFarm()
end


-- Watchdog: revalida a entrada periodicamente sem interromper o farm ativo.
task.spawn(function()
    while not closed do
        task.wait(5)
        if not closed and Discord.autoRejoin and not levelNoticeOpen and not noticeBusy and not codeBusy and not rewardsBusy and not rejoinBusy and os.clock()-rejoinTimerStart>=Discord.rejoinMinutes*60 then
            rejoinTimerStart=os.clock();rejoinBusy=true;saveDiscord()
            local ok=pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LocalPlayer) end)
            if not ok then Discord.status="Rejoin automático falhou" end
            task.delay(15,function() rejoinBusy=false end)
        end
        if not closed and requested and Join.enabled and not Join.active and Join.confirmed and os.clock() - lastConfirmed >= 120 then
            Join.confirmed = false
            Join.status = "Revalidando entrada"
            startJoin(enableFarm, true)
        end
    end
end)
