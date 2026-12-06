local Players=game:GetService('Players')
local base='https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/nova-linha/src/'
local env=type(getgenv)=='function' and getgenv() or _G
local old=env.DaishynNovaLinha
if type(old)=='table' and type(old.destroy)=='function' then pcall(old.destroy) end
local token={alive=true,modules={}}
env.DaishynNovaLinha=token
local window
function token.destroy()
 if not token.alive then return end
 token.alive=false
 for _,module in pairs(token.modules) do if type(module.destroy)=='function' then pcall(module.destroy) end end
 if window then pcall(function() window:destroy() end);window=nil end
 if env.DaishynNovaLinha==token then env.DaishynNovaLinha=nil end
end
local function report(message) warn('[Daishyn] '..tostring(message)) end
local function load(path)
 local ok,source=pcall(function() return game:HttpGet(base..path..'.lua') end)
 if not token.alive then error('Carregamento cancelado') end
 if not ok or type(source)~='string' then error('Não foi possível baixar '..path) end
 local chunk,err=loadstring(source,'DaishynNovaLinha/'..path);if not chunk then error(err) end
 local success,result=pcall(chunk);if not success then error(result) end
 if type(result)~='function' then error('Módulo inválido: '..path) end
 return result
end
local ok,problem=pcall(function()
 local guiFactory=load('gui/Janela')
 local constructors={}
 for _,name in ipairs({'Principal','IndicadorDaBola','ESPDePulo','Linhas'}) do constructors[name]=load('systems/'..name) end
 local buildPrincipal=load('functions/Principal')
 local player=Players.LocalPlayer;local parent=player and player:FindFirstChildOfClass('PlayerGui')
 if not parent then error('PlayerGui indisponível') end
 window=guiFactory(parent,token.destroy)
 for name,constructor in pairs(constructors) do token.modules[name]=constructor(report) end
 local home=window:page('Início');home:section('Daishyn Zoom'):label('Interface modular independente.')
 buildPrincipal(window,token.modules,report)
 window:show()
end)
if not ok then token.destroy();report(problem) end
