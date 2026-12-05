-- Diagnóstico de leitura, sem hooks, rede, arquivos ou captura do texto integral.
-- Executa por até 20 segundos e agrupa erros em categorias.
local LogService = game:GetService('LogService')
local RunService = game:GetService('RunService')
local env = getgenv and getgenv() or _G
if type(env.__DaishynDiagStop)=='function' then pcall(env.__DaishynDiagStop,'substituído') end
local alive=true
local conn,frameConn
local counts={overflow=0,camera=0,controle=0,bola=0,outros=0}
local elapsed,frames,worst=0,0,0
local panel, status, closeButton
local guiOk, guiError=pcall(function()
 local player=game:GetService('Players').LocalPlayer
 local playerGui=player and player:FindFirstChildOfClass('PlayerGui')
 if not playerGui then error('PlayerGui indisponível') end
 local prior=playerGui:FindFirstChild('DaishynMonitorLocal');if prior then prior:Destroy() end
 local gui=Instance.new('ScreenGui');gui.Name='DaishynMonitorLocal';gui.ResetOnSpawn=false;gui.DisplayOrder=1000;gui.Parent=playerGui;panel=gui
 local box=Instance.new('Frame');box.Size=UDim2.new(1,-24,0,130);box.Position=UDim2.new(.5,0,0,20);box.AnchorPoint=Vector2.new(.5,0);box.BackgroundColor3=Color3.fromRGB(27,28,32);box.BorderSizePixel=0;box.Parent=gui
 local max=Instance.new('UISizeConstraint');max.MaxSize=Vector2.new(440,130);max.Parent=box
 local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,8);corner.Parent=box
 status=Instance.new('TextLabel');status.BackgroundTransparency=1;status.Position=UDim2.fromOffset(12,8);status.Size=UDim2.new(1,-55,1,-16);status.Font=Enum.Font.Gotham;status.TextSize=14;status.TextColor3=Color3.new(1,1,1);status.TextWrapped=true;status.TextXAlignment=Enum.TextXAlignment.Left;status.TextYAlignment=Enum.TextYAlignment.Top;status.Text='Diagnóstico iniciado. Aguardando por até 20 segundos...';status.Parent=box
 closeButton=Instance.new('TextButton');closeButton.Size=UDim2.fromOffset(34,30);closeButton.Position=UDim2.new(1,-40,0,6);closeButton.Text='X';closeButton.Font=Enum.Font.Gotham;closeButton.TextSize=16;closeButton.TextColor3=Color3.new(1,1,1);closeButton.BackgroundColor3=Color3.fromRGB(54,55,60);closeButton.Parent=box
end)
if not guiOk then warn('[Diagnóstico Zoom] Não foi possível mostrar painel: '..tostring(guiError)) end
local function finish(reason)
 if not alive then return end
 alive=false
 if conn then conn:Disconnect() end
 if frameConn then frameConn:Disconnect() end
 if env.__DaishynDiagStop==finish then env.__DaishynDiagStop=nil end
 if status and status.Parent then status.Text=string.format('Diagnóstico: %s\nOverflow: %d | Câmera: %d | Controles: %d\nBola: %d | Outros erros: %d\nDuração: %.1fs | Maior intervalo: %.0fms',reason,counts.overflow,counts.camera,counts.controle,counts.bola,counts.outros,elapsed,worst*1000) end
 print('[Diagnóstico Zoom] Resultado: '..reason)
 print(string.format('[Diagnóstico Zoom] Overflow=%d | câmera=%d | controles=%d | bola=%d | outros erros=%d',counts.overflow,counts.camera,counts.controle,counts.bola,counts.outros))
 print(string.format('[Diagnóstico Zoom] Duração=%.1fs | quadros=%d | maior intervalo=%.0fms',elapsed,frames,worst*1000))
 print('[Diagnóstico Zoom] Contagens podem se sobrepor; erros anteriores ao início não são incluídos.')
end
env.__DaishynDiagStop=finish
if closeButton then closeButton.Activated:Connect(function() finish('fechado');if panel then panel:Destroy() end end) end
conn=LogService.MessageOut:Connect(function(message,kind)
 if not alive or type(message)~='string' or kind~=Enum.MessageType.MessageError then return end
 local text=string.lower(message)
 local overflow=string.find(text,'stack overflow',1,true)~=nil
 if overflow then counts.overflow+=1 end
 local category=false
 if string.find(text,'cameramodule',1,true) or string.find(text,'classiccamera',1,true) then counts.camera+=1;category=true end
 if string.find(text,'controlmodule',1,true) then counts.controle+=1;category=true end
 if string.find(text,'ballcontroller',1,true) then counts.bola+=1;category=true end
 if not category and not overflow then counts.outros+=1 end
 if overflow then task.defer(finish,'interrompido após stack overflow') end
end)
frameConn=RunService.Heartbeat:Connect(function(dt)
 if not alive then return end
 elapsed+=dt;frames+=1;worst=math.max(worst,dt)
 if elapsed>=20 then finish('20 segundos concluídos') end
end)
task.delay(25,function() finish('tempo limite') end)
print('[Diagnóstico Zoom] Monitoramento iniciado; sem hooks. Teste por até 20 segundos e copie as linhas [Diagnóstico Zoom] do F9.')
