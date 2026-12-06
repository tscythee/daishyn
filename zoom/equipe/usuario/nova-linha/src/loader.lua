-- Entrada isolada da nova linha; não carrega fontes anteriores do Daishyn.
local Players=game:GetService('Players')
local base='https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/nova-linha/src/'
local env=type(getgenv)=='function' and getgenv() or _G
local token={}
local prior=env.DaishynNovaLinha
if type(prior)=='table' and type(prior.destroy)=='function' then pcall(prior.destroy) end
env.DaishynNovaLinha=token
local ok,source=pcall(function() return game:HttpGet(base..'gui/Janela.lua') end)
if env.DaishynNovaLinha~=token then return end
if not ok or type(source)~='string' then warn('[Daishyn] Não foi possível carregar a interface.');return end
local compiled,compileError=loadstring(source,'DaishynNovaLinha/Janela')
if not compiled then warn('[Daishyn] Interface inválida: '..tostring(compileError));return end
local loaded,factory=pcall(compiled)
if not loaded or type(factory)~='function' then warn('[Daishyn] Não foi possível iniciar o módulo de interface.');return end
local player=Players.LocalPlayer
local playerGui=player and player:FindFirstChildOfClass('PlayerGui')
if not playerGui then warn('[Daishyn] PlayerGui indisponível.');return end
local created,window=pcall(factory,playerGui)
if not created then warn('[Daishyn] Não foi possível criar a janela: '..tostring(window));return end
if env.DaishynNovaLinha~=token then window:destroy();return end
token.destroy=function() window:destroy();if env.DaishynNovaLinha==token then env.DaishynNovaLinha=nil end end
local home=window:page('Início')
home:section('Daishyn Zoom'):label('Interface modular independente. Os sistemas serão integrados nas próximas etapas.')
window:show()
