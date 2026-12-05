-- Daishyn Zoom: diagnóstico temporário, local e sem alterar controles.
-- Execute APÓS o problema ocorrer; durante 15 segundos tente mover, pular e clicar.
-- Encerra as conexões sozinho. Não envia dados ou grava arquivos.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
if not player then warn("[Diagnostico Zoom] Jogador local indisponivel.");return end
local shared=type(getgenv)=="function" and getgenv() or _G
if type(shared.__DaishynDiagnosticStop)=="function" then pcall(shared.__DaishynDiagnosticStop) end
local connections={}
local running=true
local function stop()
    if not running then return end
    running=false
    for _,conn in ipairs(connections) do conn:Disconnect() end
    table.clear(connections)
    if shared.__DaishynDiagnosticStop==stop then shared.__DaishynDiagnosticStop=nil end
    print("[Diagnostico Zoom] Encerrado; copie as linhas do diagnostico no F9.")
end
shared.__DaishynDiagnosticStop=stop
local function probe()
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local camera=workspace.CurrentCamera
    local pg=player:FindFirstChildOfClass("PlayerGui")
    local gui=pg and pg:FindFirstChild("DaishynZoomDemo")
    local modal=gui and gui:FindFirstChild("DaishynDialogs",true)
    local catcher=gui and gui:FindFirstChild("DaishynInputCatcher",true)
    local window=gui and gui:FindFirstChild("Window")
    local palette=window and window:FindFirstChild("PaletteBackdrop",true)
    local focus=UIS:GetFocusedTextBox()
    local focusKind=focus and ((gui and focus:IsDescendantOf(gui)) and "zoom" or "outro") or "nenhum"
    local state=hum and hum:GetState().Name or "indisponivel"
    local floor=hum and hum.FloorMaterial.Name or "indisponivel"
    local subject=camera and camera.CameraSubject
    local subjectKind=subject and (subject:IsA("Humanoid") and (subject==hum and "humanoid-local" or "outro-humanoid") or subject.ClassName) or "nenhum"
    print(string.format("[Diagnostico Zoom] estado=%s piso=%s vida=%s walk=%s jumpPower=%s jumpHeight=%s useJumpPower=%s platform=%s autorotate=%s rootAnchored=%s camera=%s alvo=%s mouse=%s foco=%s janela=%s paleta=%s dialogo=%s captura=%s",
        state,floor,tostring(hum and hum.Health),tostring(hum and hum.WalkSpeed),tostring(hum and hum.JumpPower),tostring(hum and hum.JumpHeight),tostring(hum and hum.UseJumpPower),tostring(hum and hum.PlatformStand),tostring(hum and hum.AutoRotate),tostring(root and root.Anchored),camera and camera.CameraType.Name or "nenhuma",subjectKind,UIS.MouseBehavior.Name,focusKind,tostring(window and window.Visible),tostring(palette and palette.Visible and window.Visible and gui.Enabled),tostring(modal and modal.Visible and gui.Enabled),tostring(catcher and catcher.Visible and gui.Enabled)))
end
print("[Diagnostico Zoom] Iniciado por 15 segundos; tente mover, pular e clicar. Sem dados de texto ou rede.")
probe()
connections[#connections+1]=UIS.InputBegan:Connect(function(input,processed)
    if UIS:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if key==Enum.KeyCode.Space or key==Enum.KeyCode.W or key==Enum.KeyCode.A or key==Enum.KeyCode.S or key==Enum.KeyCode.D then
        print("[Diagnostico Zoom] tecla="..key.Name.." processada="..tostring(processed))
    elseif input.UserInputType==Enum.UserInputType.MouseButton1 then
        print("[Diagnostico Zoom] clique-esquerdo processado="..tostring(processed))
    elseif input.UserInputType==Enum.UserInputType.Touch then
        print("[Diagnostico Zoom] toque processado="..tostring(processed))
    end
end)
connections[#connections+1]=UIS.InputEnded:Connect(function(input,processed)
    if UIS:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if key==Enum.KeyCode.Space or key==Enum.KeyCode.W or key==Enum.KeyCode.A or key==Enum.KeyCode.S or key==Enum.KeyCode.D then
        print("[Diagnostico Zoom] tecla-liberada="..key.Name.." processada="..tostring(processed))
    elseif input.UserInputType==Enum.UserInputType.MouseButton1 then
        print("[Diagnostico Zoom] clique-liberado processado="..tostring(processed))
    end
end)
local elapsed,lastSample,worstFrame=0,0,0
connections[#connections+1]=RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt;worstFrame=math.max(worstFrame,dt)
    if elapsed-lastSample>=3 then
        lastSample=elapsed
        print(string.format("[Diagnostico Zoom] maior intervalo de frame em 3s: %.0f ms",worstFrame*1000))
        worstFrame=0
        probe()
    end
    if elapsed>=15 then stop() end
end)
