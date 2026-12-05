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
local function finish(reason)
 if not alive then return end
 alive=false
 if conn then conn:Disconnect() end
 if frameConn then frameConn:Disconnect() end
 if env.__DaishynDiagStop==finish then env.__DaishynDiagStop=nil end
 print('[Diagnóstico Zoom] Resultado: '..reason)
 print(string.format('[Diagnóstico Zoom] Overflow=%d | câmera=%d | controles=%d | bola=%d | outros erros=%d',counts.overflow,counts.camera,counts.controle,counts.bola,counts.outros))
 print(string.format('[Diagnóstico Zoom] Duração=%.1fs | quadros=%d | maior intervalo=%.0fms',elapsed,frames,worst*1000))
 print('[Diagnóstico Zoom] Contagens podem se sobrepor; erros anteriores ao início não são incluídos.')
end
env.__DaishynDiagStop=finish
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
