-- Entrada estável da reconstrução. O código da interface fica em GUI/interface.lua.
local url = 'https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/reconstrucao/GUI/interface.lua'
local ok, source = pcall(function() return game:HttpGet(url) end)
if not ok or type(source) ~= 'string' or source == '' then warn('[Daishyn] Não foi possível carregar a interface da reconstrução.'); return end
local chunk, err = loadstring(source)
if not chunk then warn('[Daishyn] Não foi possível interpretar a interface: '..tostring(err)); return end
chunk()
