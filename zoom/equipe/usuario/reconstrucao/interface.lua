-- Entrada da reconstrução: controla a execução antes de qualquer carregamento de rede.
local env = getgenv and getgenv() or _G
local previous=env.__DaishynRebuildStart
if type(previous)=='table' and type(previous.cancel)=='function' then pcall(previous.cancel) end
if type(env.__DaishynRebuildCleanup)=='function' then pcall(env.__DaishynRebuildCleanup) end
-- Encerra somente ciclos de vida conhecidos de versões anteriores do Daishyn.
local oldBootstrap=env.__DaishynBootstrap
if type(oldBootstrap)=='table' and type(oldBootstrap.cancel)=='function' then pcall(oldBootstrap.cancel) end
local oldState=env.__DaishynState
if type(oldState)=='table' and type(oldState.teardown)=='function' then pcall(oldState.teardown) end
local legacy=env.__ScyFeState
if type(legacy)=='table' and type(legacy.teardown)=='function' then pcall(legacy.teardown) end
local boot={cancelled=false,modules={}}
function boot.cancel(skipDestroy)
 if boot.cancelled then return end
 boot.cancelled=true
 if boot.dispose then pcall(boot.dispose) end
 for _,module in ipairs(boot.modules) do if type(module)=='table' and type(module.destroy)=='function' then local ok,err=pcall(module.destroy);if not ok then warn('[Daishyn] Falha ao encerrar módulo: '..tostring(err)) end end end
 table.clear(boot.modules)
 if boot.gui and not skipDestroy then pcall(function() boot.gui:Destroy() end) end
 if env.__DaishynRebuildStart==boot then env.__DaishynRebuildStart=nil end
 if env.__DaishynRebuildCleanup==boot.cancel then env.__DaishynRebuildCleanup=nil end
end
env.__DaishynRebuildStart=boot
env.__DaishynRebuildCleanup=boot.cancel
local url='https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/reconstrucao/GUI/interface.lua'
local ok,source=pcall(function() return game:HttpGet(url) end)
if boot.cancelled then return end
if not ok or type(source)~='string' or source=='' then boot.cancel();warn('[Daishyn] Não foi possível carregar a interface da reconstrução.');return end
local chunk,err=loadstring(source)
if not chunk then boot.cancel();warn('[Daishyn] Não foi possível interpretar a interface: '..tostring(err));return end
local ran,problem=pcall(chunk,boot)
if not ran then boot.cancel();warn('[Daishyn] Falha ao iniciar a interface: '..tostring(problem)) end
